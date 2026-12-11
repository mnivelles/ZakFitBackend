//
//  CiqualFoodController.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 30/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct CiqualFoodController: RouteCollection {
  func boot(routes: any RoutesBuilder) throws {
    let api = routes.grouped("api", "v0")
    
    let protectedFoods = api
      .grouped("ciqual-foods")
      .authenticated()
    
    protectedFoods.get(use: list)
    protectedFoods.get("categories", use: categories)
  }
  
  @Sendable
  func list(req: Request) async throws -> [CiqualFoodOutput] {
    let limit = 60
    let minimumLength: UInt = 2
    
    let input = try req.query.decode(CiqualFoodSearchQuery.self)
    
    guard let searchText = input.q?.trimmed else {
      throw CiqualFoodError.invalidQuery(minLength: minimumLength)
    }
    
    guard searchText.count >= minimumLength else {
      throw CiqualFoodError.invalidQuery(minLength: minimumLength)
    }
    
    let query = CiqualFood.query(on: req.db)
    
    if let category = input.category {
      query
        .filter(\.$category == category)
    }
    
    let foods = try await query
      .filter(\.$name ~~ searchText)
      .limit(limit)
      .all()
    
    return try foods.map { try CiqualFoodOutput($0) }
  }
  
  @Sendable
  func categories(req: Request) async throws -> [String] {
    try await CiqualFood.query(on: req.db)
      .unique()
      .sort(\.$category)
      .all(\.$category)
  }
}
