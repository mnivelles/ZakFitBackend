//
//  AuthenticationDTO.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 23/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Vapor

struct AuthRegisterInput: Content {
  let firstName: String
  let lastName: String
  let email: String
  let password: String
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
    case email
    case password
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
    self.email = try container.decode(String.self,
                                      forKey: .email).trimmed.lowercased()
    self.password = try container.decode(String.self,
                                         forKey: .password)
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

extension AuthRegisterInput: Validatable {
  static func validations(_ validations: inout Validations) {
    validations.add("firstName",
                    as: String.self,
                    is: Constraints.User.FirstName.validator)
    validations.add("lastName",
                    as: String.self,
                    is: Constraints.User.LastName.validator)
    validations.add("email",
                    as: String.self,
                    is: Constraints.User.Email.validator)
    validations.add("password",
                    as: String.self,
                    is: Constraints.User.Password.validator)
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

extension AuthRegisterInput {
  func toModel(passwordHash: String) -> User {
    User(
      firstName: firstName.trimmed,
      lastName: lastName.trimmed,
      email: email.trimmed,
      passwordHash: passwordHash,
      personGender: personGender,
      birthYear: birthYear,
      massInKilograms: massInKilograms,
      heightInCentimeters: heightInCentimeters,
      healthGoal: healthGoal,
      dietaryPreferences: Set(dietaryPreferences),
      allergens: Set(allergens)
    )
  }
}

struct AuthLogInInput: Content {
  let email: String
  let password: String
  
  enum CodingKeys: String, CodingKey {
    case email
    case password
  }
  
  init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.email = try container.decode(String.self,
                                      forKey: .email).trimmed.lowercased()
    self.password = try container.decode(String.self,
                                         forKey: .password)
  }
}

extension AuthLogInInput: Validatable {
  static func validations(_ validations: inout Validations) {
    validations.add("email",
                    as: String.self,
                    is: Constraints.User.Email.validator)
    validations.add("password",
                    as: String.self,
                    is: Constraints.User.Password.validator)
  }
}

struct AuthOutput: Content {
  let token: String
  let user: UserOutput
}
