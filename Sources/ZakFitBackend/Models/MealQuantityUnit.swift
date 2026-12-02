//
//  MealQuantityUnit.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 30/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

extension Meal {
  
  enum QuantityUnit: String, Codable, CaseIterable {
    case gram
    case unit
    
    static let schema: String = "meal_quantity_units"
  }
}
