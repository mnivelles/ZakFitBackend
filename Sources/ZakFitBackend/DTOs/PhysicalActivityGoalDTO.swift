//
//  PhysicalActivityGoalDTO.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 07/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct PhysicalActivityGoalInput: Content {
  let category: PhysicalActivityGoal.Category
  let physicalActivities: Set<PhysicalActivity>
  let period: PhysicalActivityGoal.Period
  let targetValue: UInt32
  
  enum CodingKeys: String, CodingKey {
    case category
    case physicalActivities
    case period
    case targetValue
  }
}

extension PhysicalActivityGoalInput {
  func validateTargetValue() throws {
    let validator: Validator<UInt32> = category.targetValueValidator
    
    let result = validator.validate(targetValue)
    if result.isFailure {
      throw Abort(
        .badRequest,
        reason: "targetValue \(result.failureDescription ?? "is invalid")"
      )
    }
  }
}

extension PhysicalActivityGoalInput {
  func toModel(userID: User.IDValue) -> PhysicalActivityGoal {
    PhysicalActivityGoal(
      category: category,
      period: period,
      targetValue: targetValue,
      physicalActivities: physicalActivities,
      userID: userID
    )
  }
}

struct PhysicalActivityGoalOutput: Content {
  let id: UUID
  let category: PhysicalActivityGoal.Category
  let physicalActivities: Set<PhysicalActivity>
  let period: PhysicalActivityGoal.Period
  let targetValue: UInt32
}

extension PhysicalActivityGoalOutput {
  init(_ goal: PhysicalActivityGoal) throws {
    self.id = try goal.requireID()
    self.category = goal.category
    self.physicalActivities = goal.physicalActivities
    self.period = goal.period
    self.targetValue = goal.targetValue
  }
}
