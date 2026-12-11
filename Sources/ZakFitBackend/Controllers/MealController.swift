//
//  MealController.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 01/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct MealController: RouteCollection {
  func boot(routes: any RoutesBuilder) throws {
    let api = routes.grouped("api", "v0")
    
    let protectedMeals = api
      .grouped("meals")
      .authenticated()
    
    protectedMeals.get(":mealID", use: showMeal)
    protectedMeals.get(":mealID", "items", use: listMealFoodItems)
    
    protectedMeals.post(use: create)
    
    protectedMeals.group("days") { mealDays in
      mealDays.get(use: listDays)
      mealDays.get(":date", use: showDay)
      mealDays.get(":date", "meals", use: listMealsForDay)
    }
  }
  
  @Sendable
  func showMeal(req: Request) async throws -> MealSummaryOutput {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    let meal = try await findMeal(req: req,
                                  userID: userID)
    
    return try MealSummaryOutput(meal: meal)
  }
  
  @Sendable
  func listMealFoodItems(req: Request) async throws -> MealFoodItemsOutput {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    let meal = try await findMeal(req: req,
                                  userID: userID)
    
    return try MealFoodItemsOutput(meal: meal)
  }
  
  @Sendable
  func create(req: Request) async throws -> Response {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    try MealInput.validate(content: req)
    let input = try req.content.decode(MealInput.self)
    
    let result = try await req.db.transaction { db in
      let meal = input.toModel(userID: userID)
      try await meal.create(on: db)
      
      let mealID = try meal.requireID()
      
      var outputCiqualFoods: [MealOutput.CiqualFoodItem] = []
      for ciqualFood in input.ciqualFoods {
        let food = ciqualFood.toModel(mealID: mealID)
        
        try await food.create(on: db)
        
        try await food.$ciqualFood.load(on: db)
        
        let output = try MealOutput.CiqualFoodItem(food)
        outputCiqualFoods.append(output)
      }
      
      var outputCustomFoods: [MealOutput.CustomFoodItem] = []
      for customFood in input.customFoods {
        let food = customFood.toModel(mealID: mealID)
        
        try await food.create(on: db)
        
        let output = try MealOutput.CustomFoodItem(food)
        outputCustomFoods.append(output)
      }
      
      return try MealOutput(meal: meal,
                            ciqualFoods: outputCiqualFoods,
                            customFoods: outputCustomFoods)
    }
    
    return try await result
      .encodeResponse(status: .created,
                      for: req)
  }
  
  @Sendable
  func listDays(req: Request) async throws -> [DayMealSummaryOutput] {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    let meals = try await Meal.query(on: req.db)
      .filter(\.$user.$id == userID)
      .with(\.$foodItems) { item in
        item.with(\.$ciqualFood)
      }
      .sort(\.$dateTime, .descending)
      .all()
    
    let calendar = resolveCalendar(from: req)
    
    let mealsByDay = Dictionary(grouping: meals) { meal in
      calendar.startOfDay(for: meal.dateTime)
    }
    
    let summaries: [DayMealSummaryOutput] = try mealsByDay
      .map { dayDate, dayMeals in
        try DayMealSummaryOutput(date: dayDate, meals: dayMeals)
      }
    
    return summaries.sorted { $0.date < $1.date }
  }
  
  @Sendable
  func showDay(req: Request) async throws -> DayMealSummaryOutput {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    guard let dateString = req.parameters.get("date") else {
      throw MealError.missingDate
    }
    
    let calendar = resolveCalendar(from: req)
    let (startOfDay, meals) = try await fetchMeals(
      on: req.db,
      userID: userID,
      dateString: dateString,
      calendar: calendar
    )
    
    guard meals.isNotEmpty else {
      throw MealError.dayWithoutMeal
    }
    
    return try DayMealSummaryOutput(date: startOfDay,
                                    meals: meals)
  }
  
  @Sendable
  func listMealsForDay(req: Request) async throws -> [MealSummaryOutput] {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    guard let dateString = req.parameters.get("date") else {
      throw MealError.missingDate
    }
    
    let calendar = resolveCalendar(from: req)
    let (_, meals) = try await fetchMeals(
      on: req.db,
      userID: userID,
      dateString: dateString,
      calendar: calendar
    )
    
    return try meals.map {
      try MealSummaryOutput(meal: $0)
    }
  }
  
  private func resolveCalendar(from req: Request) -> Calendar {
    let tzIdentifier = (try? req.query.get(String.self, at: "timezone")) ?? "Europe/Paris"
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: tzIdentifier) ?? .gmt
    return calendar
  }
  
  private func findMeal(req: Request,
                        userID: User.IDValue) async throws -> Meal {
    let mealID = try req.parameters.require("mealID", as: UUID.self)
    
    let meal = try await Meal.query(on: req.db)
      .filter(\.$id == mealID)
      .filter(\.$user.$id == userID)
      .with(\.$foodItems) { item in
        item.with(\.$ciqualFood)
      }
      .first()
    
    guard let meal else {
      throw MealError.notFound
    }
    
    return meal
  }
  
  private func fetchMeals(
    on db: any Database,
    userID: UUID,
    dateString: String,
    calendar: Calendar
  ) async throws -> (startOfDay: Date, meals: [Meal]) {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd"
    formatter.timeZone = calendar.timeZone
    formatter.locale = Locale(identifier: "en_US_POSIX")
    
    guard let parsedDate = formatter.date(from: dateString) else {
      throw MealError.invalidDateFormat
    }
    
    let startOfDay = calendar.startOfDay(for: parsedDate)
    guard let nextDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else {
      throw Abort(.internalServerError)
    }
    
    let meals = try await Meal.query(on: db)
      .filter(\.$user.$id == userID)
      .filter(\.$dateTime >= startOfDay)
      .filter(\.$dateTime < nextDay)
      .with(\.$foodItems) { item in
        item.with(\.$ciqualFood)
      }
      .sort(\.$dateTime, .ascending)
      .all()
    
    return (startOfDay, meals)
  }
}
