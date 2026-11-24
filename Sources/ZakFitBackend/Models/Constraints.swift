//
//  Constraints.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 23/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Vapor

enum Constraints {
  
  enum User {
    enum FirstName {
      static let validator: Validator<String> = .count(1...50)
    }
    
    enum LastName {
      static let validator: Validator<String> = .count(1...50)
    }
    
    enum Email {
      static let validator: Validator<String> = .count(1...254) && .email
    }
    
    enum Password {
      static let validator: Validator<String> = .count(8...100)
    }
    
    enum BirthYear {
      static let validator: Validator<UInt16> = .range(1900...2020)
    }
    
    enum MassInKilograms {
      static let validator: Validator<UInt8> = .range(40...240)
    }
    
    enum HeightInCentimeters {
      static let validator: Validator<UInt8> = .range(75...250)
    }
  }
}
