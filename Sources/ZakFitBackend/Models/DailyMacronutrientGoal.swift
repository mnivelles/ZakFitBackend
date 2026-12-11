//
//  DailyMacronutrientGoal.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 09/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

final class DailyMacronutrientGoal: Model, @unchecked Sendable {
  static let schema: String = "daily_macronutrient_goals"
  
  @ID(key: .id)
  var id: UUID?
  
  @Enum(key: "category")
  var category: DailyMacronutrientGoal.Category
  
  @Field(key: "mass_in_grams")
  var massInGrams: UInt16
  
  @Parent(key: "user_id")
  var user: User
  
  init() {}
  
  init(
    id: UUID? = nil,
    category: DailyMacronutrientGoal.Category,
    massInGrams: UInt16,
    userID: User.IDValue
  ) {
    self.id = id
    self.category = category
    self.massInGrams = massInGrams
    self.$user.id = userID
  }
}
