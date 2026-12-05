//
//  DailyCalorieGoal.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 04/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

final class DailyCalorieGoal: Model, @unchecked Sendable {
  static let schema: String = "daily_calorie_goals"
  
  @ID(key: .id)
  var id: UUID?
  
  @Enum(key: "category")
  var category: DailyCalorieGoal.Category
  
  @OptionalField(key: "physical_activity_level")
  var physicalActivityLevel: PhysicalActivityLevel?
  
  @OptionalField(key: "custom_energy_in_kilocalories")
  var customEnergyInKilocalories: UInt16?
  
  @Parent(key: "user_id")
  var user: User
  
  init() {}
  
  init(
    id: UUID? = nil,
    category: DailyCalorieGoal.Category,
    physicalActivityLevel: PhysicalActivityLevel? = nil,
    customEnergyInKilocalories: UInt16? = nil,
    userID: User.IDValue) {
    self.id = id
    self.category = category
    self.physicalActivityLevel = physicalActivityLevel
    self.customEnergyInKilocalories = customEnergyInKilocalories
      self.$user.id = userID
  }
}
