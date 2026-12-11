//
//  HealthGoal.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 10/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

enum HealthGoal: String, Codable, CaseIterable {
  case massLoss = "mass_loss"
  case muscleGain = "muscle_gain"
  case massMaintenance = "mass_maintenance"
  
  static let schema: String = "health_goals"
}
