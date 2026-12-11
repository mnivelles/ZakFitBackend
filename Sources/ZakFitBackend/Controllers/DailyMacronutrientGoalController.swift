//
//  DailyMacronutrientGoalController.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 09/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct DailyMacronutrientGoalController: RouteCollection {
  func boot(routes: any RoutesBuilder) throws {
    let api = routes.grouped("api", "v0")
    
    let protectedGoals = api
      .grouped("daily-macronutrient-goals")
      .authenticated()
    
    protectedGoals.post(use: save)
    protectedGoals.get(use: list)
    protectedGoals.delete(":category", use: delete)
  }
  
  @Sendable
  func save(req: Request) async throws -> DailyMacronutrientGoalOutput {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    try DailyMacronutrientGoalInput.validate(content: req)
    let input = try req.content.decode(DailyMacronutrientGoalInput.self)
    
    let goal: DailyMacronutrientGoal
    if let existing = try await DailyMacronutrientGoal.query(on: req.db)
      .filter(\.$user.$id == userID)
      .filter(\.$category == input.category)
      .first() {
      existing.massInGrams = input.massInGrams
      try await existing.update(on: req.db)
      goal = existing
    } else {
      let newGoal = DailyMacronutrientGoal(
        category: input.category,
        massInGrams: input.massInGrams,
        userID: userID
      )
      try await newGoal.create(on: req.db)
      goal = newGoal
    }
    
    let calendar = resolveCalendar(from: req)
    let totals = try await computeTodayMacros(
      for: userID,
      calendar: calendar,
      on: req.db
    )
    
    return try DailyMacronutrientGoalOutput(
      goal,
      currentMassInGrams: totals.mass(for: goal.category)
    )
  }
  
  @Sendable
  func list(req: Request) async throws -> [DailyMacronutrientGoalOutput] {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    let goals = try await DailyMacronutrientGoal.query(on: req.db)
      .filter(\.$user.$id == userID)
      .all()
    
    guard goals.isNotEmpty else {
      return []
    }
    
    let calendar = resolveCalendar(from: req)
    let totals = try await computeTodayMacros(
      for: userID,
      calendar: calendar,
      on: req.db
    )
    
    return try goals.map { goal in
      try DailyMacronutrientGoalOutput(
        goal,
        currentMassInGrams: totals.mass(for: goal.category)
      )
    }
  }
  
  @Sendable
  func delete(req: Request) async throws -> HTTPStatus {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    guard let rawCategory = req.parameters.get("category"),
          let category = DailyMacronutrientGoal.Category(rawValue: rawCategory) else {
      throw DailyMacronutrientGoalError.invalidCategory
    }
    
    guard let goal = try await DailyMacronutrientGoal.query(on: req.db)
      .filter(\.$user.$id == userID)
      .filter(\.$category == category)
      .first() else {
      throw DailyMacronutrientGoalError.notFound
    }
    
    try await goal.delete(on: req.db)
    
    return .noContent
  }
  
  private struct TodayMacroTotals {
    var proteins: Double = 0
    var carbohydrates: Double = 0
    var fats: Double = 0
    
    func mass(for category: DailyMacronutrientGoal.Category) -> UInt16 {
      let value: Double = switch category {
      case .proteins: proteins
      case .carbohydrates: carbohydrates
      case .fat: fats
      }
      return UInt16(clamping: Int(value.rounded()))
    }
  }
  
  private func resolveCalendar(from req: Request) -> Calendar {
    let tzIdentifier = (try? req.query.get(String.self, at: "timezone")) ?? "Europe/Paris"
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: tzIdentifier) ?? .gmt
    return calendar
  }
  
  private func computeTodayMacros(
    for userID: User.IDValue,
    calendar: Calendar,
    on db: any Database
  ) async throws -> TodayMacroTotals {
    let now = Date()
    let startOfDay = calendar.startOfDay(for: now)
    guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else {
      return TodayMacroTotals()
    }
    
    let meals = try await Meal.query(on: db)
      .filter(\.$user.$id == userID)
      .filter(\.$dateTime >= startOfDay)
      .filter(\.$dateTime < endOfDay)
      .with(\.$foodItems) { item in
        item.with(\.$ciqualFood)
      }
      .all()
    
    var totals = TodayMacroTotals()
    
    for item in meals.flatMap(\.foodItems) {
      guard item.foodSource == .ciqual,
            let ciqual = item.ciqualFood else {
        continue
      }
      
      let quantity = Double(item.quantity)
      
      if let proteinsPer100g = ciqual.proteinsPer100g {
        totals.proteins += NutritionUtils.getProteins(
          quantityInGrams: quantity,
          proteinsPer100g: proteinsPer100g
        )
      }
      
      if let carbsPer100g = ciqual.carbohydratesPer100g {
        totals.carbohydrates += NutritionUtils.getCarbohydrates(
          quantityInGrams: quantity,
          carbohydratesPer100g: carbsPer100g
        )
      }
      
      if let fatPer100g = ciqual.fatPer100g {
        totals.fats += NutritionUtils.getFat(
          quantityInGrams: quantity,
          fatPer100g: fatPer100g
        )
      }
    }
    
    return totals
  }
}
