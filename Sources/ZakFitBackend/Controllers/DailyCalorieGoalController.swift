//
//  DailyCalorieGoalController.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 04/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import FluentSQL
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
    
    guard let sql = req.db as? any SQLDatabase else {
      throw Abort(.internalServerError, reason: "Database does not support SQL")
    }
    
    let id = UUID()
    let activityLevel: PhysicalActivityLevel? = input.category == .automatic
    ? input.physicalActivityLevel : nil
    let customEnergy: UInt16? = input.category == .custom
    ? input.customEnergyInKilocalories : nil
    
    do {
      try await sql.raw("""
      INSERT INTO \(ident: DailyCalorieGoal.schema)
        (id, category, physical_activity_level, custom_energy_in_kilocalories, user_id)
      VALUES
        (\(bind: id),
         \(bind: input.category.rawValue),
         \(bind: activityLevel?.rawValue),
         \(bind: customEnergy.map { Int($0) }),
         \(bind: userID))
      """)
      .run()
    } catch let error as any DatabaseError where error.isConstraintFailure {
      throw DailyCalorieGoalError.alreadyExists
    }
    
    let output = DailyCalorieGoalOutput(
      id: id,
      category: input.category,
      physicalActivityLevel: activityLevel,
      customEnergyInKilocalories: customEnergy,
      currentValue: nil
    )
    
    return try await output.encodeResponse(status: .created, for: req)
  }
  
  @Sendable
  func createFluent(req: Request) async throws -> Response {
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
    let userID = try user.requireID()
    
    guard let sql = req.db as? any SQLDatabase else {
      throw Abort(.internalServerError, reason: "Database does not support SQL")
    }
    
    struct Row: Decodable {
      let id: UUID
      let category: DailyCalorieGoal.Category
      let physicalActivityLevel: PhysicalActivityLevel?
      let customEnergyInKilocalories: UInt16?
    }
    
    guard let row = try await sql.raw("""
    SELECT id, category, physical_activity_level, custom_energy_in_kilocalories
    FROM \(ident: DailyCalorieGoal.schema)
    WHERE user_id = \(bind: userID)
    LIMIT 1
    """)
      .first(
        decoding: Row.self,
        keyDecodingStrategy: .convertFromSnakeCase
      ) else {
      throw DailyCalorieGoalError.notFound
    }
    
    let calendar = resolveCalendar(from: req)
    let currentValue = try await computeTodayCalories(
      for: userID,
      calendar: calendar,
      on: req.db
    )
    
    return DailyCalorieGoalOutput(
      id: row.id,
      category: row.category,
      physicalActivityLevel: row.physicalActivityLevel,
      customEnergyInKilocalories: row.customEnergyInKilocalories,
      currentValue: currentValue
    )
  }
  
  @Sendable
  func showFluent(req: Request) async throws -> DailyCalorieGoalOutput {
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
  
  private func resolveCalendar(from req: Request) -> Calendar {
    let tzIdentifier = (try? req.query.get(String.self, at: "timezone")) ?? "Europe/Paris"
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: tzIdentifier) ?? .gmt
    return calendar
  }
  
  private func computeTodayCalories(
    for userID: User.IDValue,
    calendar: Calendar,
    on db: any Database
  ) async throws -> UInt16 {
    let now = Date()
    let startOfDay = calendar.startOfDay(for: now)
    guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else {
      return 0
    }
    
    let meals = try await Meal.query(on: db)
      .filter(\.$user.$id == userID)
      .filter(\.$dateTime >= startOfDay)
      .filter(\.$dateTime < endOfDay)
      .with(\.$foodItems) { item in
        item.with(\.$ciqualFood)
      }
      .all()
    
    let totalCalories = meals
      .flatMap(\.foodItems)
      .reduce(0.0) { partialResult, item in
        partialResult + calories(for: item)
      }
    
    return UInt16(clamping: Int(totalCalories.rounded()))
  }
  
  private func calories(for item: MealFoodItem) -> Double {
    switch item.foodSource {
    case .custom:
      return Double(item.customEnergyInKilocalories ?? 0)
      
    case .ciqual:
      guard let kcalPer100g = item.ciqualFood?.kilocaloriesPer100g else {
        return 0
      }
      return NutritionUtils.getKilocalories(
        quantityInGrams: Double(item.quantity),
        kcalPer100g: kcalPer100g
      )
    }
  }
}
