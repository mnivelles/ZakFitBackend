//
//  PhysicalActivity.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 25/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Vapor

enum PhysicalActivity: String, Codable, CaseIterable {
  // Cardio
  case running = "running"
  case cycling = "cycling"
  case swimming = "swimming"
  case briskWalking = "brisk_walking"
  case hiking = "hiking"
  case jumpRope = "jump_rope"
  case rowing = "rowing"
  case elliptical = "elliptical"
  case hiit = "hiit"
  
  // Strength Training
  case weightlifting = "weightlifting"
  case freeWeights = "free_weights"
  case resistanceTraining = "resistance_training"
  case bodyweightTraining = "bodyweight_training"
  case crossTraining = "cross_training"
  case coreTraining = "core_training"
  
  // Mobility & Wellness
  case yoga = "yoga"
  case pilates = "pilates"
  case stretching = "stretching"
  case taiChiQiGong = "tai_chi_qi_gong"
  
  // Combat & Expression
  case boxing = "boxing"
  case martialArts = "martial_arts"
  case dance = "dance"
  
  // Other
  case walking = "walking"
  case climbing = "climbing"
  case activeGardening = "active_gardening"
  
  static let schema: String = "physical_activities"
  
  var frName: String {
    switch self {
      // Cardio
    case .running:
      return "Course à pied"
    case .cycling:
      return "Vélo"
    case .swimming:
      return "Natation"
    case .briskWalking:
      return "Marche rapide"
    case .hiking:
      return "Randonnée"
    case .jumpRope:
      return "Corde à sauter"
    case .rowing:
      return "Rameur"
    case .elliptical:
      return "Elliptique"
    case .hiit:
      return "HIIT"
      
      // Strength Training
    case .weightlifting:
      return "Haltérophilie"
    case .freeWeights:
      return "Musculation libre (haltères, barres, kettlebells)"
    case .resistanceTraining:
      return "Exercices de résistance (élastiques, machines)"
    case .bodyweightTraining:
      return "Entraînement au poids du corps (pompes, tractions, squats)"
    case .crossTraining:
      return "Cross-training / CrossFit"
    case .coreTraining:
      return "Gainage"
      
      // Mobility & Wellness
    case .yoga:
      return "Yoga"
    case .pilates:
      return "Pilates"
    case .stretching:
      return "Étirements"
    case .taiChiQiGong:
      return "Tai-chi / Qi Gong"
      
      // Combat & Expression
    case .boxing:
      return "Boxe"
    case .martialArts:
      return "Arts martiaux"
    case .dance:
      return "Danse"
      
      // Other
    case .walking:
      return "Marche (promenade, balade quotidienne)"
    case .climbing:
      return "Escalade"
    case .activeGardening:
      return "Jardinage actif"
    }
  }
}
