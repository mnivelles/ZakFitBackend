//
//  CiqualFoodError.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 30/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Vapor

enum CiqualFoodError: AbortError {
  case invalidQuery(minLength: UInt)
  
  var status: HTTPResponseStatus {
    switch self {
    case .invalidQuery:
        .badRequest
    }
  }
  
  var reason: String {
    switch self {
    case .invalidQuery(let minLength):
      "The search term must be at least \(minLength) characters long, excluding spaces"
    }
  }
}
