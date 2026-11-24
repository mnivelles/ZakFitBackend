//
//  UserJWTAuthenticator.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 23/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import JWT
import Vapor

extension User: ModelAuthenticatable {
  static var usernameKey: KeyPath<User, FluentKit.FieldProperty<User, String>> {
    \User.$email
  }
  
  static var passwordHashKey: KeyPath<User, FluentKit.FieldProperty<User, String>> {
    \User.$passwordHash
  }
  
  func verify(password: String) throws -> Bool {
    try Bcrypt.verify(password, created: passwordHash)
  }
}

struct UserJWTAuthenticator: JWTAuthenticator {
  func authenticate(jwt: UserJWTPayload, for req: Request) async throws {
    guard let userID = UUID(uuidString: jwt.subject.value) else {
      return
    }
    
    guard let user = try await User.find(userID, on: req.db) else {
      return
    }

    req.auth.login(user)
  }
}

extension User {
  static func jwtAuthenticator() -> any AsyncAuthenticator {
    UserJWTAuthenticator()
  }
}
