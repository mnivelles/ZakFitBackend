//
//  WorkoutDTO.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 25/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct WorkoutInput: Content {
  let physicalActivity: PhysicalActivity
  let dateTime: Date
  let durationInMinutes: UInt16
  let energyBurnedInKilocalories: UInt16?
}

extension WorkoutInput: Validatable {
  static func validations(_ validations: inout Validations) {
    validations.add("dateTime",
                    as: Date.self,
                    is: Constraints.Workout.DateTime.validator)
    validations.add("durationInMinutes",
                    as: UInt16.self,
                    is: Constraints.Workout.DurationInMinutes.validator)
    
    validations.add("energyBurnedInKilocalories",
                    as: UInt16.self,
                    is: Constraints.Workout.EnergyBurnedInKilocalories.validator,
                    required: false)
  }
}

extension WorkoutInput {
  func toModel(userID: User.IDValue) -> Workout {
    Workout(
      physicalActivity: physicalActivity,
      dateTime: dateTime,
      durationInMinutes: durationInMinutes,
      energyBurnedInKilocalories: energyBurnedInKilocalories,
      userID: userID
    )
  }
}

struct WorkoutOutput: Content {
  let id: UUID
  let physicalActivity: PhysicalActivity
  let dateTime: Date
  let durationInMinutes: UInt16
  let energyBurnedInKilocalories: UInt16?
}

extension WorkoutOutput {
  init(_ workout: Workout) throws {
    self.id = try workout.requireID()
    self.physicalActivity = workout.physicalActivity
    self.dateTime = workout.dateTime
    self.durationInMinutes = workout.durationInMinutes
    self.energyBurnedInKilocalories = workout.energyBurnedInKilocalories
  }
}

struct WorkoutFilterQuery: Content {
  let physicalActivity: PhysicalActivity?
  let minimumDurationInMinutes: UInt16?
  let fromDateTime: Date?
  let toDateTime: Date?
  let sort: Sort?
  
  enum Sort: String, Codable {
    case dateTimeAscending = "date_time_ascending"
    case dateTimeDescending = "date_time_descending"
    case physicalActivity = "physical_activity"
    case durationAscending = "duration_ascending"
    case durationDescending = "duration_descending"
  }
  
  enum CodingKeys: String, CodingKey {
    case physicalActivity, minimumDurationInMinutes, fromDateTime, toDateTime, sort
  }
  
  init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.physicalActivity = try container.decodeIfNotEmpty(PhysicalActivity.self, forKey: .physicalActivity)
    self.minimumDurationInMinutes = try container.decodeIfNotEmpty(UInt16.self, forKey: .minimumDurationInMinutes)
    self.fromDateTime = try container.decodeIfNotEmpty(Date.self, forKey: .fromDateTime)
    self.toDateTime = try container.decodeIfNotEmpty(Date.self, forKey: .toDateTime)
    self.sort = try container.decodeIfNotEmpty(Sort.self, forKey: .sort)
  }
}
