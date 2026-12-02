//
//  CreateCiqualFoodMigration.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 30/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct CreateCiqualFoodMigration: AsyncMigration {
  func prepare(on database: any Database) async throws {
    try await database.schema(CiqualFood.schema)
      .id()
      .field("ciqual_code", .string, .required)
      .field("name", .string, .required)
      .field("category", .string, .required)
      .field("kilocalories_per_100g", .double)
      .field("proteins_per_100g", .double)
      .field("carbohydrates_per_100g", .double)
      .field("fat_per_100g", .double)
      .unique(on: "ciqual_code")
      .create()
    
    let items = CiqualParser.loadFoodItems()
    
    for item in items {
      let model = item.toModel()
      
      try await model.create(on: database)
    }
  }
  
  func revert(on database: any Database) async throws {
    try await database.schema(CiqualFood.schema)
      .delete()
  }
}
