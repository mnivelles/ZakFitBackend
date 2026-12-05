//
//  DailyCalorieGoalController.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 04/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct DailyCalorieGoalController: RouteCollection {
  func boot(routes: any RoutesBuilder) throws {
    let api = routes.grouped("api", "v0")
    
    let protectedGoals = api
      .grouped("daily-calorie-goals")
      .authenticated()
    
    protectedGoals.post(use: create)
    protectedGoals.get(use: show)
    protectedGoals.put(use: update)
    protectedGoals.delete(use: delete)
  }
  
  @Sendable
  func create(req: Request) async throws -> Response {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    try DailyCalorieGoalInput.validate(content: req)
    let input = try req.content.decode(DailyCalorieGoalInput.self)
    
    let existing = try await DailyCalorieGoal.query(on: req.db)
      .filter(\.$user.$id == userID)
      .first()
    
    guard existing == nil else {
      throw DailyCalorieGoalError.alreadyExists
    }
    
    let goal = input.toModel(userID: userID)
    
    do {
      try await goal.create(on: req.db)
    } catch let error as any DatabaseError where error.isConstraintFailure {
      throw DailyCalorieGoalError.alreadyExists
    }
    
    return try await DailyCalorieGoalOutput(goal)
      .encodeResponse(status: .created, for: req)
  }
  
  @Sendable
  func show(req: Request) async throws -> DailyCalorieGoalOutput {
    let user = try req.auth.require(User.self)
    
    guard let goal = try await user.$dailyCalorieGoal.get(on: req.db) else {
      throw DailyCalorieGoalError.notFound
    }
    
    return try DailyCalorieGoalOutput(goal)
  }
  
  @Sendable
  func update(req: Request) async throws -> DailyCalorieGoalOutput {
    let user = try req.auth.require(User.self)
    
    try DailyCalorieGoalInput.validate(content: req)
    let input = try req.content.decode(DailyCalorieGoalInput.self)
    
    guard let goal = try await user.$dailyCalorieGoal.get(on: req.db) else {
      throw DailyCalorieGoalError.notFound
    }
    
    apply(input: input, to: goal)
    
    try await goal.update(on: req.db)
    
    return try DailyCalorieGoalOutput(goal)
  }
  
  @Sendable
  func delete(req: Request) async throws -> HTTPStatus {
    let user = try req.auth.require(User.self)
    
    guard let goal = try await user.$dailyCalorieGoal.get(on: req.db) else {
      throw DailyCalorieGoalError.notFound
    }
    
    try await goal.delete(on: req.db)
    
    return .noContent
  }
  
  private func apply(input: DailyCalorieGoalInput, to goal: DailyCalorieGoal) {
    goal.category = input.category
    goal.physicalActivityLevel = input.category == .automatic
    ? input.physicalActivityLevel
    : nil
    goal.customEnergyInKilocalories = input.category == .custom
    ? input.customEnergyInKilocalories
    : nil
  }
}
