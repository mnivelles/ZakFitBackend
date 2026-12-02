//
//  CiqualFoodDTO.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 30/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct CiqualFoodOutput: Content {
  let id: UUID
  let ciqualCode: String
  let name: String
  let category: String
  let kilocaloriesPer100g: Double?
  let proteinsPer100g: Double?
  let carbohydratesPer100g: Double?
  let fatPer100g: Double?
}

extension CiqualFoodOutput {
  init(_ food: CiqualFood) throws {
    self.id = try food.requireID()
    self.ciqualCode = food.ciqualCode
    self.name = food.name
    self.category = food.category
    self.kilocaloriesPer100g = food.kilocaloriesPer100g
    self.proteinsPer100g = food.proteinsPer100g
    self.carbohydratesPer100g = food.carbohydratesPer100g
    self.fatPer100g = food.fatPer100g
  }
}

struct CiqualFoodSearchQuery: Content {
  let q: String?
  let category: String?
}
