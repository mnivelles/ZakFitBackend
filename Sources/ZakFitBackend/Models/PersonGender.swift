//
//  PersonGender.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 22/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

enum PersonGender: String, Codable, CaseIterable {
  case male
  case female
  case other
  
  static let schema: String = "person_genders"
}
