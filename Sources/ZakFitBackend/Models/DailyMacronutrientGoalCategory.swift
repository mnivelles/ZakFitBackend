//
//  DailyMacronutrientGoalCategory.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 09/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

extension DailyMacronutrientGoal {
  
  enum Category: String, Codable, CaseIterable {
    case proteins
    case carbohydrates
    case fat
    
    static let schema: String = "daily_macronutrient_goal_categories"
  }
}
