//
//  MealCategory.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 30/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

extension Meal {
  
  enum Category: String, Codable, CaseIterable {
    case breakfast
    case lunch
    case dinner
    case snack
    
    static let schema: String = "meal_categories"
  }
}
