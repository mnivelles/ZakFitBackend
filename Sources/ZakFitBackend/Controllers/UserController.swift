//
//  UserController.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 27/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct UserController: RouteCollection {
  func boot(routes: any RoutesBuilder) throws {
    let api = routes.grouped("api", "v0")
    
    let protectedUsers = api
      .grouped("users")
      .authenticated()
    
    protectedUsers.get("me", use: profile)
  }
  
  @Sendable
  func profile(req: Request) async throws -> UserOutput {
    let user = try req.auth.require(User.self)
    
    return try UserOutput(user)
  }
}
