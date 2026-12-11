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
  let healthGoal: HealthGoal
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
    self.healthGoal = user.healthGoal
    self.dietaryPreferences = user.dietaryPreferences
    self.allergens = user.allergens
  }
}

struct UpdateUserEmailInput: Content {
  let currentPassword: String
  let newEmail: String
  
  enum CodingKeys: String, CodingKey {
    case currentPassword
    case newEmail
  }
  
  init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.currentPassword = try container.decode(String.self,
                                                forKey: .currentPassword)
    self.newEmail = try container.decode(String.self,
                                         forKey: .newEmail).trimmed.lowercased()
  }
}

extension UpdateUserEmailInput: Validatable {
  static func validations(_ validations: inout Validations) {
    validations.add("currentPassword",
                    as: String.self,
                    is: Constraints.User.Password.validator)
    validations.add("newEmail",
                    as: String.self,
                    is: Constraints.User.Email.validator)
  }
}

struct UpdateUserPasswordInput: Content {
  let currentPassword: String
  let newPassword: String
}

extension UpdateUserPasswordInput: Validatable {
  static func validations(_ validations: inout Validations) {
    validations.add("currentPassword",
                    as: String.self,
                    is: !.empty)
    validations.add("newPassword",
                    as: String.self,
                    is: Constraints.User.Password.validator)
  }
}

struct UpdateUserProfileInput: Content {
  let firstName: String
  let lastName: String
  let personGender: PersonGender
  let birthYear: UInt16
  let massInKilograms: UInt8
  let heightInCentimeters: UInt8
  let healthGoal: HealthGoal
  let dietaryPreferences: [DietaryPreference]
  let allergens: [Allergen]
  
  enum CodingKeys: String, CodingKey {
    case firstName
    case lastName
    case personGender
    case birthYear
    case massInKilograms
    case heightInCentimeters
    case healthGoal
    case dietaryPreferences
    case allergens
  }
  
  init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.firstName = try container.decode(String.self,
                                          forKey: .firstName).trimmed
    self.lastName = try container.decode(String.self,
                                         forKey: .lastName).trimmed
    self.personGender = try container.decode(PersonGender.self,
                                             forKey: .personGender)
    self.birthYear = try container.decode(UInt16.self,
                                          forKey: .birthYear)
    self.massInKilograms = try container.decode(UInt8.self,
                                                forKey: .massInKilograms)
    self.heightInCentimeters = try container.decode(UInt8.self,
                                                    forKey: .heightInCentimeters)
    self.healthGoal = try container.decode(HealthGoal.self,
                                           forKey: .healthGoal)
    self.dietaryPreferences = try container.decodeIfPresent([DietaryPreference].self,
                                                            forKey: .dietaryPreferences) ?? []
    self.allergens = try container.decodeIfPresent([Allergen].self,
                                                   forKey: .allergens) ?? []
  }
}

extension UpdateUserProfileInput: Validatable {
  static func validations(_ validations: inout Validations) {
    validations.add("firstName",
                    as: String.self,
                    is: Constraints.User.FirstName.validator)
    validations.add("lastName",
                    as: String.self,
                    is: Constraints.User.LastName.validator)
    validations.add("birthYear",
                    as: UInt16.self,
                    is: Constraints.User.BirthYear.validator)
    validations.add("massInKilograms",
                    as: UInt8.self,
                    is: Constraints.User.MassInKilograms.validator)
    validations.add("heightInCentimeters",
                    as: UInt8.self,
                    is: Constraints.User.HeightInCentimeters.validator)
  }
}
