//
//  WorkoutController.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 25/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct WorkoutController: RouteCollection {
  func boot(routes: any RoutesBuilder) throws {
    let api = routes.grouped("api", "v0")
    
    let protectedWorkouts = api
      .grouped("workouts")
      .authenticated()
    
    protectedWorkouts.get(use: list)
    protectedWorkouts.post(use: create)
  }
  
  @Sendable
  func list(req: Request) async throws -> [WorkoutOutput] {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    let input = try req.query.decode(WorkoutFilterQuery.self)
    
    let query = Workout.query(on: req.db)
      .filter(\.$user.$id == userID)
    
    if let physicalActivity = input.physicalActivity {
      query
        .filter(\.$physicalActivity == physicalActivity)
    }
    
    if let minimumDurationInMinutes = input.minimumDurationInMinutes {
      query
        .filter(\.$durationInMinutes >= minimumDurationInMinutes)
    }
    
    if let fromDateTime = input.fromDateTime {
      let from = Calendar.current.startOfDay(for: fromDateTime)
      query
        .filter(\.$dateTime >= from)
    }
    
    if let toDateTime = input.toDateTime {
      let to = Calendar.current.date(
        byAdding: DateComponents(day: 1, second: -1),
        to: Calendar.current.startOfDay(for: toDateTime)
      ) ?? .distantFuture
      query
        .filter(\.$dateTime <= to)
    }
    
    if let sort = input.sort {
      switch sort {
      case .dateTimeAscending:
        query
          .sort(\.$dateTime, .ascending)
      case .dateTimeDescending:
        query
          .sort(\.$dateTime, .descending)
      case .physicalActivity: // Trier plus bas
        query
          .sort(\.$dateTime, .ascending)
      case .durationAscending:
        query
          .sort(\.$durationInMinutes, .ascending)
          .sort(\.$dateTime, .ascending)
      case .durationDescending:
        query
          .sort(\.$durationInMinutes, .descending)
          .sort(\.$dateTime, .ascending)
      }
    } else {
      query
        .sort(\.$dateTime, .ascending)
    }
    
    var workouts = try await query.all()
    
    if let sort = input.sort,
       sort == .physicalActivity {
      workouts
        .sort(by: { $0.physicalActivity.frName.localizedCaseInsensitiveCompare($1.physicalActivity.frName) == .orderedAscending })
    }
    
    return try workouts.map { try WorkoutOutput($0) }
  }
  
  @Sendable
  func create(req: Request) async throws -> Response {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    try WorkoutInput.validate(content: req)
    let input = try req.content.decode(WorkoutInput.self)
    
    let workout = input.toModel(userID: userID)
    try await workout.create(on: req.db)
    
    return try await WorkoutOutput(workout)
      .encodeResponse(status: .created, for: req)
  }
}
