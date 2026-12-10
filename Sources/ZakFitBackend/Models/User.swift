//
//  User.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 22/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

final class User: Model, @unchecked Sendable {
  static let schema: String = "users"
  
  @ID(key: .id)
  var id: UUID?
  
  @Field(key: "first_name")
  var firstName: String
  
  @Field(key: "last_name")
  var lastName: String
  
  @Field(key: "email")
  var email: String
  
  @Field(key: "password_hash")
  var passwordHash: String
  
  @Enum(key: "person_gender")
  var personGender: PersonGender
  
  @Field(key: "birth_year")
  var birthYear: UInt16
  
  @Field(key: "mass_in_kilograms")
  var massInKilograms: UInt8
  
  @Field(key: "height_in_centimeters")
  var heightInCentimeters: UInt8
  
  @Field(key: "health_goal")
  var healthGoal: HealthGoal
  
  @Field(key: "dietary_preferences")
  var dietaryPreferences: Set<DietaryPreference>
  
  @Field(key: "allergens")
  var allergens: Set<Allergen>
  
  @Children(for: \.$user)
  var meals: [Meal]
  
  @Children(for: \.$user)
  var workouts: [Workout]
  
  @OptionalChild(for: \.$user)
  var dailyCalorieGoal: DailyCalorieGoal?
  
  @Children(for: \.$user)
  var physicalActivityGoals: [PhysicalActivityGoal]
  
  @Children(for: \.$user)
  var dailyMacronutrientGoals: [DailyMacronutrientGoal]
  
  @Timestamp(key: "created_at", on: .create)
  var createdAt: Date?
  
  @Timestamp(key: "updated_at", on: .update)
  var updatedAt: Date?
  
  init() {}
  
  init(
    id: UUID? = nil,
    firstName: String,
    lastName: String,
    email: String,
    passwordHash: String,
    personGender: PersonGender,
    birthYear: UInt16,
    massInKilograms: UInt8,
    heightInCentimeters: UInt8,
    healthGoal: HealthGoal,
    dietaryPreferences: Set<DietaryPreference>,
    allergens: Set<Allergen>
  ) {
    self.id = id
    self.firstName = firstName
    self.lastName = lastName
    self.email = email
    self.passwordHash = passwordHash
    self.personGender = personGender
    self.birthYear = birthYear
    self.massInKilograms = massInKilograms
    self.heightInCentimeters = heightInCentimeters
    self.healthGoal = healthGoal
    self.dietaryPreferences = dietaryPreferences
    self.allergens = allergens
  }
}
