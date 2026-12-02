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
    
    protectedMeals.post(use: create)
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
}
