//
//  DailyCalorieGoalDTO.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 04/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct DailyCalorieGoalInput: Content {
  let category: DailyCalorieGoal.Category
  let physicalActivityLevel: PhysicalActivityLevel
  let customEnergyInKilocalories: UInt16
}

extension DailyCalorieGoalInput: Validatable {
  static func validations(_ validations: inout Validations) {
    validations.add("customEnergyInKilocalories",
                    as: UInt16.self,
                    is: Constraints.CalorieGoal.EnergyInKilocalories.validator)
  }
}

extension DailyCalorieGoalInput {
  func toModel(userID: User.IDValue) -> DailyCalorieGoal {
    DailyCalorieGoal(
      category: category,
      physicalActivityLevel: category == .automatic
                             ? physicalActivityLevel
                             : nil,
      customEnergyInKilocalories: category == .custom
                                  ? customEnergyInKilocalories
                                  : nil,
      userID: userID
    )
  }
}

struct DailyCalorieGoalOutput: Content {
  let id: UUID
  let category: DailyCalorieGoal.Category
  let physicalActivityLevel: PhysicalActivityLevel?
  let customEnergyInKilocalories: UInt16?
  let currentValue: UInt16?
}

extension DailyCalorieGoalOutput {
  init(_ goal: DailyCalorieGoal, currentValue: UInt16? = nil) throws {
    self.id = try goal.requireID()
    self.category = goal.category
    self.physicalActivityLevel = goal.physicalActivityLevel
    self.customEnergyInKilocalories = goal.customEnergyInKilocalories
    self.currentValue = currentValue
  }
}
