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
    
    return try await PhysicalActivityGoalOutput(goal)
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
    
    return try goals.map(PhysicalActivityGoalOutput.init)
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
}
