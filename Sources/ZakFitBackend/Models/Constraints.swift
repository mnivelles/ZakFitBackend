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
      static let validator: Validator<String> = !.empty && .count(...50)
    }
    
    enum LastName {
      static let validator: Validator<String> = !.empty && .count(...50)
    }
    
    enum Email {
      static let validator: Validator<String> = !.empty && .count(...254) && .email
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
      static let max: Date = .now.addingTimeInterval(3600 * 24 * 30)
      static let validator: Validator<Date> = .range(min...max)
    }
    
    enum DurationInMinutes {
      static let validator: Validator<UInt16> = .range(1...1440) // 1min à 24h
    }
    
    enum EnergyBurnedInKilocalories {
      static let validator: Validator<UInt16> = .range(0...8_000)
    }
  }
  
  enum Meal {
    enum DateTime {
      static let min: Date = Date.from(year: 2001, month: 1, day: 1)
      static let max: Date = .now.addingTimeInterval(3600 * 24 * 30)
      static let validator: Validator<Date> = .range(min...max)
    }
    
    enum Food {
      enum Name {
        static let validator: Validator<String> = !.empty && .count(...70)
      }
      
      enum QuantityInGrams {
        static let validator: Validator<UInt16> = .range(10...2_000)
      }
      
      enum QuantityInUnit {
        static let validator: Validator<UInt16> = .range(1...200)
      }
      
      enum EnergyInKilocalories {
        static let validator: Validator<UInt16> = .range(0...8_000)
      }
    }
  }
  
  enum CalorieGoal {
    enum EnergyInKilocalories {
      static let validator: Validator<UInt16> = .range(100...8_000)
    }
  }
  
  enum PhysicalActivityGoal {
    enum TrainingFrequency {
      static let validator: Validator<UInt32> = .range(1...128)
    }
    
    enum BurnedCalories {
      static let validator: Validator<UInt32> = .range(10...320_000)
    }
    
    enum SessionDuration {
      static let validator: Validator<UInt32> = .range(1...36_000)
    }
  }
  
  enum MacronutrientGoal {
    enum MassInGrams {
      static let validator: Validator<UInt16> = .range(1...5_000)
    }
  }
}
