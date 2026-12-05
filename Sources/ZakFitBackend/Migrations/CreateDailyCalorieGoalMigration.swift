//
//  CreateDailyCalorieGoalMigration.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 04/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct CreateDailyCalorieGoalMigration: AsyncMigration {
  func prepare(on database: any Database) async throws {
    var cBuilder = database.enum(DailyCalorieGoal.Category.schema)
    for currentCategory in DailyCalorieGoal.Category.allCases {
      cBuilder = cBuilder.case(currentCategory.rawValue)
    }
    let category = try await cBuilder.create()
    
    var palBuilder = database.enum(PhysicalActivityLevel.schema)
    for currentLevel in PhysicalActivityLevel.allCases {
      palBuilder = palBuilder.case(currentLevel.rawValue)
    }
    let level = try await palBuilder.create()
    
    try await database.schema(DailyCalorieGoal.schema)
      .id()
      .field("category", category, .required)
      .field("physical_activity_level", level)
      .field("custom_energy_in_kilocalories", .uint16)
      .field("user_id",
             .uuid,
             .required,
             .references(User.schema, "id", onDelete: .cascade))
      .unique(on: "user_id")
      .create()
  }
  
  func revert(on database: any Database) async throws {
    try await database.schema(DailyCalorieGoal.schema)
      .delete()
    
    try await database.enum(DailyCalorieGoal.Category.schema)
      .delete()
    
    try await database.enum(PhysicalActivityLevel.schema)
      .delete()
  }
}
