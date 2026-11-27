//
//  CreateWorkoutMigration.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 25/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct CreateWorkoutMigration: AsyncMigration {
  func prepare(on database: any Database) async throws {
    var paBuilder = database.enum(PhysicalActivity.schema)
    for currentActivity in PhysicalActivity.allCases {
      paBuilder = paBuilder.case(currentActivity.rawValue)
    }
    let physicalActivity = try await paBuilder.create()
    
    try await database.schema(Workout.schema)
      .id()
      .field("physical_activity", physicalActivity, .required)
      .field("date_time", .datetime, .required)
      .field("duration_in_minutes", .uint16, .required)
      .field("energy_burned_in_kilocalories", .uint16)
      .field("user_id",
             .uuid,
             .required,
             .references(User.schema, "id", onDelete: .cascade))
      .field("created_at", .datetime)
      .field("updated_at", .datetime)
      .create()
  }
  
  func revert(on database: any Database) async throws {
    try await database.schema(Workout.schema)
      .delete()
    
    try await database.enum(PhysicalActivity.schema)
      .delete()
  }
}
