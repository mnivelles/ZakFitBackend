//
//  DailyMacronutrientGoalDTO.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 09/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct DailyMacronutrientGoalInput: Content {
  let category: DailyMacronutrientGoal.Category
  let massInGrams: UInt16
}

extension DailyMacronutrientGoalInput: Validatable {
  static func validations(_ validations: inout Validations) {
    validations.add("massInGrams",
                    as: UInt16.self,
                    is: Constraints.MacronutrientGoal.MassInGrams.validator)
  }
}

struct DailyMacronutrientGoalOutput: Content {
  let id: UUID
  let category: DailyMacronutrientGoal.Category
  let targetMassInGrams: UInt16
  let currentMassInGrams: UInt16
}

extension DailyMacronutrientGoalOutput {
  init(_ goal: DailyMacronutrientGoal, currentMassInGrams: UInt16) throws {
    self.id = try goal.requireID()
    self.category = goal.category
    self.targetMassInGrams = goal.massInGrams
    self.currentMassInGrams = currentMassInGrams
  }
}
