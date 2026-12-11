//
//  CreatePhysicalActivityGoalMigration.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 07/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct CreatePhysicalActivityGoalMigration: AsyncMigration {
  func prepare(on database: any Database) async throws {
    var cBuilder = database.enum(PhysicalActivityGoal.Category.schema)
    for currentCategory in PhysicalActivityGoal.Category.allCases {
      cBuilder = cBuilder.case(currentCategory.rawValue)
    }
    let category = try await cBuilder.create()
    
    var pBuilder = database.enum(PhysicalActivityGoal.Period.schema)
    for currentPeriod in PhysicalActivityGoal.Period.allCases {
      pBuilder = pBuilder.case(currentPeriod.rawValue)
    }
    let period = try await pBuilder.create()
    
    try await database.schema(PhysicalActivityGoal.schema)
      .id()
      .field("category", category, .required)
      .field("period", period, .required)
      .field("target_value", .uint32, .required)
      .field("physical_activities", .json, .required)
      .field("user_id",
             .uuid,
             .required,
             .references(User.schema, "id", onDelete: .cascade))
      .field("created_at", .datetime)
      .create()
  }
  
  func revert(on database: any Database) async throws {
    try await database.schema(PhysicalActivityGoal.schema)
      .delete()
    
    try await database.enum(PhysicalActivityGoal.Category.schema)
      .delete()
    
    try await database.enum(PhysicalActivityGoal.Period.schema)
      .delete()
  }
}
