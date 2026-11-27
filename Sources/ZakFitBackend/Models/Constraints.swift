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
  
  enum Workout {
    enum DateTime {
      static let min: Date = Date.from(year: 2001, month: 1, day: 1)
      static let max: Date = .now.addingTimeInterval(3600 * 24 * 365)
      static let validator: Validator<Date> = .range(min...max)
    }
    
    enum DurationInMinutes {
      static let validator: Validator<UInt16> = .range(1...720) // 1min à 12h
    }
    
    enum EnergyBurnedInKilocalories {
      static let validator: Validator<UInt16> = .range(0...5_000)
    }
  }
}
