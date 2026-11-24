//
//  UserDTO.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 23/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct UserOutput: Content {
  let id: UUID
  let firstName: String
  let lastName: String
  let email: String
  let personGender: PersonGender
  let birthYear: UInt16
  let massInKilograms: UInt8
  let heightInCentimeters: UInt8
  let dietaryPreferences: Set<DietaryPreference>
  let allergens: Set<Allergen>
}

extension UserOutput {
  init(_ user: User) throws {
    self.id = try user.requireID()
    self.firstName = user.firstName
    self.lastName = user.lastName
    self.email = user.email
    self.personGender = user.personGender
    self.birthYear = user.birthYear
    self.massInKilograms = user.massInKilograms
    self.heightInCentimeters = user.heightInCentimeters
    self.dietaryPreferences = user.dietaryPreferences
    self.allergens = user.allergens
  }
}
