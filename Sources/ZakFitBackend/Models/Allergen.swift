//
//  Allergen.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 22/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

enum Allergen: String, Codable, CaseIterable {
  case cerealsContainingGluten = "cereals_containing_gluten"
  case crustaceans
  case eggs
  case fish
  case peanuts
  case soybeans
  case milk
  case nuts
  case celery
  case mustard
  case sesameSeeds = "sesame_seeds"
  case sulphurDioxideAndSulphites = "sulphur_dioxide_and_sulphites"
  case lupin
  case molluscs
}
