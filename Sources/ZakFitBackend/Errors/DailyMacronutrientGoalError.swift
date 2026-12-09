//
//  DailyMacronutrientGoalError.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 09/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Vapor

enum DailyMacronutrientGoalError: AbortError {
  case notFound
  case invalidCategory
  
  var status: HTTPResponseStatus {
    switch self {
    case .notFound:
        .notFound
    case .invalidCategory:
        .badRequest
    }
  }
  
  var reason: String {
    switch self {
    case .notFound:
      "Daily macronutrient goal not found"
    case .invalidCategory:
      "Invalid category parameter"
    }
  }
}
