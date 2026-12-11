//
//  AuthError.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 23/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Vapor

enum AuthError: AbortError {
  case unableToCreateAccount
  case unauthorized
  
  var status: HTTPResponseStatus {
    switch self {
    case .unableToCreateAccount:
        .badRequest
    case .unauthorized:
        .unauthorized
    }
  }
  
  var reason: String {
    switch self {
    case .unableToCreateAccount:
      "Unable to create account"
    case .unauthorized:
      "Invalid credentials"
    }
  }
}
