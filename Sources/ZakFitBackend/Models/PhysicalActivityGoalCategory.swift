//
//  PhysicalActivityGoalCategory.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 07/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//

import Vapor

extension PhysicalActivityGoal {
  
  enum Category: String, Codable, CaseIterable {
    case trainingFrequency = "training_frequency"
    case burnedCalories = "burned_calories"
    case sessionDuration = "session_duration"
    
    static let schema: String = "physical_activity_goal_categories"
  }
}

extension PhysicalActivityGoal.Category {
  var targetValueValidator: Validator<UInt32> {
    switch self {
    case .trainingFrequency:
      return Constraints.PhysicalActivityGoal.TrainingFrequency.validator
    case .burnedCalories:
      return Constraints.PhysicalActivityGoal.BurnedCalories.validator
    case .sessionDuration:
      return Constraints.PhysicalActivityGoal.SessionDuration.validator
    }
  }
}
