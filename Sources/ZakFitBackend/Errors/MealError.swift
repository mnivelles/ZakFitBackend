//
//  MealError.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 03/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Vapor

enum MealError: AbortError {
  case missingDate
  case invalidDateFormat
  case dayWithoutMeal
  case notFound
  
  var status: HTTPResponseStatus {
    switch self {
    case .missingDate:
        .badRequest
    case .invalidDateFormat:
        .badRequest
    case .dayWithoutMeal:
        .notFound
    case .notFound:
        .notFound
    }
  }
  
  var reason: String {
    switch self {
    case .missingDate:
      "The date parameter is required"
    case .invalidDateFormat:
      "The date is invalid. Correct format is yyyy-MM-dd."
    case .dayWithoutMeal:
      "No meals for this day"
    case .notFound:
      "Meal not found"
    }
  }
}
