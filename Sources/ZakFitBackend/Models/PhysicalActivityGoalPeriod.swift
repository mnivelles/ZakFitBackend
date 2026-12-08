//
//  PhysicalActivityGoalCategory.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 07/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

extension PhysicalActivityGoal {
  
  enum Period: String, Codable, CaseIterable {
    case daily
    case weekly
    case monthly
    case session
    
    static let schema: String = "physical_activity_goal_periods"
  }
}
