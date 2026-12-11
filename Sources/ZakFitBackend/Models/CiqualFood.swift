//
//  CiqualFood.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 30/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

final class CiqualFood: Model, @unchecked Sendable {
  static let schema: String = "ciqual_foods"
  
  @ID(key: .id)
  var id: UUID?
  
  @Field(key: "ciqual_code")
  var ciqualCode: String
  
  @Field(key: "name")
  var name: String
  
  @Field(key: "category")
  var category: String
  
  @OptionalField(key: "kilocalories_per_100g")
  var kilocaloriesPer100g: Double?
  
  @OptionalField(key: "proteins_per_100g")
  var proteinsPer100g: Double?
  
  @OptionalField(key: "carbohydrates_per_100g")
  var carbohydratesPer100g: Double?
  
  @OptionalField(key: "fat_per_100g")
  var fatPer100g: Double?
  
  init() {}
  
  init(
    id: UUID? = nil,
    ciqualCode: String,
    name: String,
    category: String,
    kilocaloriesPer100g: Double? = nil,
    proteinsPer100g: Double? = nil,
    carbohydratesPer100g: Double? = nil,
    fatPer100g: Double? = nil
  ) {
    self.id = id
    self.ciqualCode = ciqualCode
    self.name = name
    self.category = category
    self.kilocaloriesPer100g = kilocaloriesPer100g
    self.proteinsPer100g = proteinsPer100g
    self.carbohydratesPer100g = carbohydratesPer100g
    self.fatPer100g = fatPer100g
  }
}

