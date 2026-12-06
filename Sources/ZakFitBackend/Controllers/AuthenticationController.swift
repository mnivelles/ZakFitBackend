//
//  AuthenticationController.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 23/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct AuthenticationController: RouteCollection {
  func boot(routes: any RoutesBuilder) throws {
    let api = routes.grouped("api", "v0")
    
    let publicAuth = api.grouped("auth")
    publicAuth.post("register", use: register)
    publicAuth.post("login", use: logIn)
  }
  
  @Sendable
  func register(req: Request) async throws -> Response {
    try AuthRegisterInput.validate(content: req)
    
    let input = try req.content.decode(AuthRegisterInput.self)
    
    guard try await User
      .query(on: req.db)
      .filter(\.$email == input.email)
      .first() == nil else {
      // Note: une réponse non spécifique pour ne pas dire que
      // le courriel est dèjà utilisé
      throw AuthError.passwordOrEmailFailed
    }
    
    let passwordHash = try await req.password.async.hash(input.password)
    
    let user = input.toModel(passwordHash: passwordHash)
    
    try await user.create(on: req.db)

    return try await AuthenticationController.makeAuthResponse(for: user,
                                                               req: req)
      .encodeResponse(status: .created, for: req)
  }
  
  @Sendable
  func logIn(req: Request) async throws -> AuthOutput {
    try AuthLogInInput.validate(content: req)
    
    let input = try req.content.decode(AuthLogInInput.self)
    
    guard let user = try await User
      .query(on: req.db)
      .filter(\.$email == input.email)
      .first() else {
      throw AuthError.unauthorized
    }
    
    guard try await req.password.async.verify(input.password,
                                              created: user.passwordHash) else {
      throw AuthError.unauthorized
    }
    
    return try await AuthenticationController.makeAuthResponse(for: user,
                                                               req: req)
  }
  
  static func makeAuthResponse(for user: User,
                                req: Request) async throws -> AuthOutput {
    let token = try await UserJWTPayload.generateToken(for: user,
                                                       req: req)
    
    return try AuthOutput(token: token,
                          user: UserOutput(user))
  }
}
