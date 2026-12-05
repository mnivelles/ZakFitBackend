//
//  CreateMealMigration.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 30/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct CreateMealMigration: AsyncMigration {
  func prepare(on database: any Database) async throws {
    var cBuilder = database.enum(Meal.Category.schema)
    for currentCategory in Meal.Category.allCases {
      cBuilder = cBuilder.case(currentCategory.rawValue)
    }
    let category = try await cBuilder.create()
    
    try await database.schema(Meal.schema)
      .id()
      .field("category", category, .required)
      .field("date_time", .datetime, .required)
      .field("user_id",
             .uuid,
             .required,
             .references(User.schema, "id", onDelete: .cascade))
      .field("created_at", .datetime)
      .field("updated_at", .datetime)
      .create()
  }
  
  func revert(on database: any Database) async throws {
    try await database.schema(Meal.schema)
      .delete()
    
    try await database.enum(Meal.Category.schema)
      .delete()
  }
}
