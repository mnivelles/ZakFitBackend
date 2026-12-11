//
//  PhysicalActivityGoal.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 07/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

final class PhysicalActivityGoal: Model, @unchecked Sendable {
  static let schema: String = "physical_activity_goals"
  
  @ID(key: .id)
  var id: UUID?
  
  @Enum(key: "category")
  var category: PhysicalActivityGoal.Category
  
  @Field(key: "period")
  var period: PhysicalActivityGoal.Period
  
  @Field(key: "target_value")
  var targetValue: UInt32
  
  @Field(key: "physical_activities")
  var physicalActivities: Set<PhysicalActivity>
  
  @Parent(key: "user_id")
  var user: User
  
  @Timestamp(key: "created_at", on: .create)
  var createdAt: Date?
  
  init() {}
  
  init(
    id: UUID? = nil,
    category: PhysicalActivityGoal.Category,
    period: PhysicalActivityGoal.Period,
    targetValue: UInt32,
    physicalActivities: Set<PhysicalActivity>,
    userID: User.IDValue
  ) {
    self.id = id
    self.category = category
    self.period = period
    self.targetValue = targetValue
    self.physicalActivities = physicalActivities
    self.$user.id = userID
  }
}
