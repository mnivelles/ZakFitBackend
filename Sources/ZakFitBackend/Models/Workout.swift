//
//  Workout.swift
//  ZakFitBackend
//
//  Created by Mathieu Nivelles on 25/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//

import Fluent
import Vapor

final class Workout: Model, @unchecked Sendable {
  static let schema: String = "workouts"
  
  @ID(key: .id)
  var id: UUID?
  
  @Enum(key: "physical_activity") 
  var physicalActivity: PhysicalActivity
  
  @Field(key: "date_time")
  var dateTime: Date
  
  @Field(key: "duration_in_minutes")
  var durationInMinutes: UInt16
  
  @OptionalField(key: "energy_burned_in_kilocalories")
  var energyBurnedInKilocalories: UInt16?
  
  @Parent(key: "user_id")
  var user: User
  
  @Timestamp(key: "created_at", on: .create)
  var createdAt: Date?
  
  @Timestamp(key: "updated_at", on: .update)
  var updatedAt: Date?
  
  init() {}
  
  init(
    id: UUID? = nil,
    physicalActivity: PhysicalActivity,
    dateTime: Date,
    durationInMinutes: UInt16,
    energyBurnedInKilocalories: UInt16? = nil,
    userID: User.IDValue) {
      self.id = id
      self.physicalActivity = physicalActivity
      self.dateTime = dateTime
      self.durationInMinutes = durationInMinutes
      
      self.energyBurnedInKilocalories = if let energyBurnedInKilocalories,
                                           energyBurnedInKilocalories > 0 {
        energyBurnedInKilocalories
      } else {
        nil
      }
      
      self.$user.id = userID
    }
}
