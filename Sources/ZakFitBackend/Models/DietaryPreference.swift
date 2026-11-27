//
//  DietaryPreference.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 22/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

enum DietaryPreference: String, Codable, CaseIterable {
  case vegetarianDiet = "vegetarian_diet"
  case lowAddedSugars = "low_added_sugars"
  case lowSalt = "low_salt"
  case highIron = "high_iron"
  case highFiber = "high_fiber"
  case highProtein = "high_protein"
}
