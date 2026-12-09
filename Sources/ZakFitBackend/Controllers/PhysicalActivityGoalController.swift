//
//  PhysicalActivityGoalController.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 07/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct PhysicalActivityGoalController: RouteCollection {
  func boot(routes: any RoutesBuilder) throws {
    let api = routes.grouped("api", "v0")
    
    let protectedGoals = api
      .grouped("physical-activity-goals")
      .authenticated()
    
    protectedGoals.post(use: create)
    protectedGoals.get(use: list)
    protectedGoals.delete(":id", use: delete)
  }
  
  @Sendable
  func create(req: Request) async throws -> Response {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    let input = try req.content.decode(PhysicalActivityGoalInput.self)
    try input.validateTargetValue()
    
    let goal = input.toModel(userID: userID)
    try await goal.create(on: req.db)
    
    return try await PhysicalActivityGoalOutput(goal, currentValue: 0)
      .encodeResponse(status: .created, for: req)
  }
  
  @Sendable
  func list(req: Request) async throws -> [PhysicalActivityGoalOutput] {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    let goals = try await PhysicalActivityGoal.query(on: req.db)
      .filter(\.$user.$id == userID)
      .sort(\.$createdAt, .descending)
      .all()
    
    guard !goals.isEmpty else {
      return []
    }
    
    let calendar = resolveCalendar(from: req)
    let now = Date()
    
    var workoutQuery = Workout.query(on: req.db)
      .filter(\.$user.$id == userID)
      .filter(\.$dateTime <= now)
      .sort(\.$dateTime, .descending)
    
    // Si il y a un physicalActivities vide -> pas de filtrage
    let hasWildcardGoal = goals.contains { $0.physicalActivities.isEmpty }
    if !hasWildcardGoal {
      let allTargetedActivities = goals.reduce(into: Set<PhysicalActivity>()) { result, goal in
        result.formUnion(goal.physicalActivities)
      }
      workoutQuery = workoutQuery.filter(\.$physicalActivity ~~ allTargetedActivities)
    }
    
    let hasSessionGoal = goals.contains { $0.period == .session }
    if !hasSessionGoal,
       let earliestDate = goals.compactMap({ startDate(for: $0.period, now: now, calendar: calendar) }).min() {
      workoutQuery = workoutQuery.filter(\.$dateTime >= earliestDate)
    }
    
    let workouts = try await workoutQuery.all()
    
    return try goals.map { goal in
      let currentValue = computeCurrentValue(
        for: goal,
        workouts: workouts,
        now: now,
        calendar: calendar
      )
      return try PhysicalActivityGoalOutput(goal, currentValue: currentValue)
    }
  }
  
  @Sendable
  func delete(req: Request) async throws -> HTTPStatus {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    let id = try req.parameters.require("id", as: UUID.self)
    
    guard let goal = try await PhysicalActivityGoal.query(on: req.db)
      .filter(\.$id == id)
      .filter(\.$user.$id == userID)
      .first() else {
      throw PhysicalActivityGoalError.notFound
    }
    
    try await goal.delete(on: req.db)
    
    return .noContent
  }
  
  private func resolveCalendar(from req: Request) -> Calendar {
    let tzIdentifier = (try? req.query.get(String.self, at: "timezone")) ?? "Europe/Paris"
    var calendar = Calendar(identifier: .gregorian)
    
    // Assure que la semaine commence le lundi (standard ISO / Europe)
    calendar.firstWeekday = 2
    calendar.timeZone = TimeZone(identifier: tzIdentifier) ?? .gmt
    return calendar
  }
  
  private func startDate(
    for period: PhysicalActivityGoal.Period,
    now: Date,
    calendar: Calendar
  ) -> Date? {
    switch period {
    case .daily:
      return calendar.startOfDay(for: now)
    case .weekly:
      return calendar.dateInterval(of: .weekOfYear, for: now)?.start
    case .monthly:
      return calendar.dateInterval(of: .month, for: now)?.start
    case .session:
      return nil
    }
  }
  
  private func computeCurrentValue(
    for goal: PhysicalActivityGoal,
    workouts: [Workout],
    now: Date,
    calendar: Calendar
  ) -> UInt32 {
    let matchingWorkouts = if goal.physicalActivities.isNotEmpty {
      workouts.filter {
        goal.physicalActivities.contains($0.physicalActivity)
      }
    } else {
      workouts
    }
    
    // session
    if goal.period == .session {
      // Les workouts étant triés par date décroissante, .first est le dernier workout
      guard let lastWorkout = matchingWorkouts.first else {
        return 0
      }
      
      switch goal.category {
      case .burnedCalories:
        return UInt32(lastWorkout.energyBurnedInKilocalories ?? 0)
      case .sessionDuration:
        return UInt32(lastWorkout.durationInMinutes)
      case .trainingFrequency:
        return 1
      }
    }
    
    // daily, weekly, monthly
    guard let periodStart = startDate(for: goal.period, now: now, calendar: calendar) else {
      return 0
    }
    
    let periodWorkouts = matchingWorkouts.filter {
      $0.dateTime >= periodStart && $0.dateTime <= now
    }
    
    switch goal.category {
    case .trainingFrequency:
      return UInt32(periodWorkouts.count)
      
    case .burnedCalories:
      return periodWorkouts.reduce(0) { sum, workout in
        sum + UInt32(workout.energyBurnedInKilocalories ?? 0)
      }
      
    case .sessionDuration:
      return periodWorkouts.reduce(0) { sum, workout in
        sum + UInt32(workout.durationInMinutes)
      }
    }
  }
}
