//
//  CreateUserMigration.swift
//  ZakFitBackend
//
//  Created by Mathieu Nivelles on 23/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//

import Fluent
import FluentSQL
import Vapor

struct CreateUserMigration: AsyncMigration {
  func prepare(on database: any Database) async throws {
    var pgBuilder = database.enum(PersonGender.schema)
    for currentGender in PersonGender.allCases {
      pgBuilder = pgBuilder.case(currentGender.rawValue)
    }
    let personGender = try await pgBuilder.create()
    
    var hgBuilder = database.enum(HealthGoal.schema)
    for currentGoal in HealthGoal.allCases {
      hgBuilder = hgBuilder.case(currentGoal.rawValue)
    }
    let goal = try await hgBuilder.create()
    
    try await database.schema(User.schema)
      .id()
      .field("first_name", .sql(unsafeRaw: "VARCHAR(50)"), .required)
      .field("last_name", .sql(unsafeRaw: "VARCHAR(50)"), .required)
      .field("email", .sql(unsafeRaw: "VARCHAR(254)"), .required)
      .field("password_hash", .sql(unsafeRaw: "VARCHAR(100)"), .required)
      .field("person_gender", personGender, .required)
      .field("birth_year", .uint16, .required)
      .field("mass_in_kilograms", .uint8, .required)
      .field("height_in_centimeters", .uint8, .required)
      .field("health_goal", goal, .required)
      .field("dietary_preferences", .json, .required)
      .field("allergens", .json, .required)
      .field("created_at", .datetime)
      .field("updated_at", .datetime)
      .unique(on: "email")
      .create()
  }
  
  func revert(on database: any Database) async throws {
    try await database.schema(User.schema)
      .delete()
    
    try await database.enum(PersonGender.schema)
      .delete()
    
    try await database.enum(HealthGoal.schema)
      .delete()
  }
}
