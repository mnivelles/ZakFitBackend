//
//  UserError.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 06/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Vapor

enum UserError: AbortError {
  // Note: une réponse non spécifique pour ne pas dire que
  // le courriel est dèjà utilisé
  case passwordOrEmailFailed
  case invalidPassword
  
  var status: HTTPResponseStatus {
    switch self {
    case .passwordOrEmailFailed:
        .badRequest
    case .invalidPassword:
        .unauthorized
    }
  }
  
  var reason: String {
    switch self {
    case .passwordOrEmailFailed:
      "Incorrect email or password"
    case .invalidPassword:
      "Password is not valid"
    }
  }
}
