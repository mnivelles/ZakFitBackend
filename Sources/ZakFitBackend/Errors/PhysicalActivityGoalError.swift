//
//  PhysicalActivityGoalError.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 08/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Vapor

enum PhysicalActivityGoalError: AbortError {
  case notFound
  
  var status: HTTPResponseStatus {
    switch self {
    case .notFound:
        .notFound
    }
  }
  
  var reason: String {
    switch self {
    case .notFound:
      "Physical activity goal not found"
    }
  }
}
