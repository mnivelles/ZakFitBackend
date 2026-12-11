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
    protectedUsers.patch("me", use: updateProfile)
    protectedUsers.patch("update-email", use: updateEmail)
    protectedUsers.patch("update-password", use: updatePassword)
  }
  
  @Sendable
  func profile(req: Request) async throws -> UserOutput {
    let user = try req.auth.require(User.self)
    
    return try UserOutput(user)
  }
  
  @Sendable
  func updateProfile(req: Request) async throws -> UserOutput {
    let user = try req.auth.require(User.self)
    
    try UpdateUserProfileInput.validate(content: req)
    let input = try req.content.decode(UpdateUserProfileInput.self)
    
    apply(input: input,
          to: user)
    
    try await user.update(on: req.db)
    
    return try UserOutput(user)
  }
  
  @Sendable
  func updateEmail(req: Request) async throws -> UserOutput {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    try UpdateUserEmailInput.validate(content: req)
    let input = try req.content.decode(UpdateUserEmailInput.self)
    
    guard try await req.password.async.verify(input.currentPassword,
                                              created: user.passwordHash) else {
      throw UserError.passwordOrEmailFailed
    }
    
    let emailExists = try await User.query(on: req.db)
      .filter(\.$email == input.newEmail)
      .filter(\.$id != userID)
      .first() != nil
    
    guard !emailExists else {
      throw UserError.passwordOrEmailFailed
    }
    
    user.email = input.newEmail
    try await user.update(on: req.db)
    
    return try UserOutput(user)
  }
  
  @Sendable
  func updatePassword(req: Request) async throws -> AuthOutput {
    let user = try req.auth.require(User.self)
    
    try UpdateUserPasswordInput.validate(content: req)
    let input = try req.content.decode(UpdateUserPasswordInput.self)
    
    guard try await req.password.async.verify(input.currentPassword,
                                              created: user.passwordHash) else {
      throw UserError.invalidPassword
    }
    
    user.passwordHash = try await req.password.async.hash(input.newPassword)
    try await user.update(on: req.db)
    
    return try await AuthenticationController.makeAuthResponse(for: user,
                                                               req: req)
  }
  
  private func apply(input: UpdateUserProfileInput, to user: User) {
    user.firstName = input.firstName
    user.lastName = input.lastName
    user.personGender = input.personGender
    user.birthYear = input.birthYear
    user.massInKilograms = input.massInKilograms
    user.heightInCentimeters = input.heightInCentimeters
    user.healthGoal = input.healthGoal
    user.dietaryPreferences = Set(input.dietaryPreferences)
    user.allergens = Set(input.allergens)
  }
}
