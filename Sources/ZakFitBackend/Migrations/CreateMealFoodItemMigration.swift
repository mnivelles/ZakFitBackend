//
//  CreateMealFoodItemMigration.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 30/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct CreateMealFoodItemMigration: AsyncMigration {
  func prepare(on database: any Database) async throws {
    var fsBuilder = database.enum(Meal.FoodSource.schema)
    for currentSource in Meal.FoodSource.allCases {
      fsBuilder = fsBuilder.case(currentSource.rawValue)
    }
    let source = try await fsBuilder.create()
    
    var quBuilder = database.enum(Meal.QuantityUnit.schema)
    for currentUnit in Meal.QuantityUnit.allCases {
      quBuilder = quBuilder.case(currentUnit.rawValue)
    }
    let unit = try await quBuilder.create()
    
    try await database.schema(MealFoodItem.schema)
      .id()
      .field(
        "meal_id",
        .uuid,
        .required,
          .references(Meal.schema,
                      "id",
                      onDelete: .cascade))
      .field("food_source", source, .required)
      .field(
        "ciqual_food_id",
        .uuid,
        .references(CiqualFood.schema,
                    "id",
                    onDelete: .noAction))
      .field("custom_name", .string)
      .field("custom_energy_in_kilocalories", .uint16)
      .field("quantity", .uint16, .required)
      .field("quantity_unit", unit, .required)
      .create()
  }
  
  func revert(on database: any Database) async throws {
    try await database.schema(MealFoodItem.schema)
      .delete()
    
    try await database.enum(Meal.FoodSource.schema)
      .delete()
    
    try await database.enum(Meal.QuantityUnit.schema)
      .delete()
  }
}
