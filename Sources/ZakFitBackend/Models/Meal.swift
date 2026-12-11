//
//  Meal.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 30/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

final class Meal: Model, @unchecked Sendable {
  static let schema: String = "meals"
  
  @ID(key: .id)
  var id: UUID?
  
  @Enum(key: "category")
  var category: Meal.Category
  
  @Field(key: "date_time")
  var dateTime: Date
  
  @Children(for: \.$meal)
  var foodItems: [MealFoodItem]
  
  @Parent(key: "user_id")
  var user: User
  
  @Timestamp(key: "created_at", on: .create)
  var createdAt: Date?
  
  @Timestamp(key: "updated_at", on: .update)
  var updatedAt: Date?
  
  init() {}
  
  init(
    id: UUID? = nil,
    category: Meal.Category,
    dateTime: Date,
    userID: User.IDValue) {
    self.id = id
    self.category = category
    self.dateTime = dateTime
    self.$user.id = userID
  }
}

extension Meal {
  var totalKilocalories: Double {
    foodItems.reduce(0.0) { $0 + $1.kilocalories }
  }
}
