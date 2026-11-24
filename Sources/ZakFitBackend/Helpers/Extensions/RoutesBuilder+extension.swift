//
//  RoutesBuilder+extension.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 23/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Vapor

extension RoutesBuilder {
  func authenticated() -> any RoutesBuilder {
    grouped(User.jwtAuthenticator(),
            User.guardMiddleware())
  }
}
