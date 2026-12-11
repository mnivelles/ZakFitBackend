//
//  PhysicalActivityLevel.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 04/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

enum PhysicalActivityLevel: String, Codable, CaseIterable {
  case sedentary
  case lightlyActive = "lightly_active"
  case moderatelyActive = "moderately_active"
  case veryActive = "very_active"
  case extraActive = "extra_active"
  
  static let schema: String = "physical_activity_levels"
  
  var multiplier: Double {
    switch self {
    case .sedentary:
      return 1.2
    case .lightlyActive:
      return 1.375
    case .moderatelyActive:
      return 1.55
    case .veryActive:
      return 1.725
    case .extraActive:
      return 1.9
    }
  }
}
