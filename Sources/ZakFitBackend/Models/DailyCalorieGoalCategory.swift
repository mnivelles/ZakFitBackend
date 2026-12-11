//
//  DailyCalorieGoalCategory.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 04/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

extension DailyCalorieGoal {
  
  enum Category: String, Codable, CaseIterable {
    case automatic
    case custom
    
    static let schema: String = "daily_calorie_goal_categories"
  }
}
