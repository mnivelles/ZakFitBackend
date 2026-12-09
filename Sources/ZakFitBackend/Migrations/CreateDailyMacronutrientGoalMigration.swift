//
//  CreateDailyMacronutrientGoalMigration.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 09/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct CreateDailyMacronutrientGoalMigration: AsyncMigration {
  func prepare(on database: any Database) async throws {
    var cBuilder = database.enum(DailyMacronutrientGoal.Category.schema)
    for currentCategory in DailyMacronutrientGoal.Category.allCases {
      cBuilder = cBuilder.case(currentCategory.rawValue)
    }
    let category = try await cBuilder.create()
    
    try await database.schema(DailyMacronutrientGoal.schema)
      .id()
      .field("category", category, .required)
      .field("mass_in_grams", .uint16, .required)
      .field("user_id",
             .uuid,
             .required,
             .references(User.schema, "id", onDelete: .cascade))
      .unique(on: "user_id", "category")
      .create()
  }
  
  func revert(on database: any Database) async throws {
    try await database.schema(DailyMacronutrientGoal.schema)
      .delete()
    
    try await database.enum(DailyMacronutrientGoal.Category.schema)
      .delete()
  }
}
