//
//  MealFoodSource.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 30/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

extension Meal {
  
  enum FoodSource: String, Codable, CaseIterable {
    case ciqual
    case custom
    
    static let schema: String = "meal_food_sources"
  }
}
