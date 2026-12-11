//
//  DailyCalorieGoalError.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 04/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Vapor

enum DailyCalorieGoalError: AbortError {
  case alreadyExists
  case notFound
  
  var status: HTTPResponseStatus {
    switch self {
    case .alreadyExists:
        .conflict
    case .notFound:
        .notFound
    }
  }
  
  var reason: String {
    switch self {
    case .alreadyExists:
      "A daily calorie goal already exists for this user"
    case .notFound:
      "Daily calorie goal not found"
    }
  }
}
