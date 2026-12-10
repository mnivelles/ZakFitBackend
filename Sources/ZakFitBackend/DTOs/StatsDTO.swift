//
//  StatsDTO.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 10/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct WeeklyStatsOutput: Content {
  let startDate: Date
  let endDate: Date
  let caloriesBurned: UInt
  let workoutsCount: UInt
  let mealsCount: UInt
  let caloriesConsumed: UInt
  let dailyCaloriesBurned: [UInt]
}

struct MonthlyStatsOutput: Content {
  let startDate: Date
  let caloriesBurned: UInt
  let workoutsCount: UInt
  let mealsCount: UInt
  let caloriesConsumed: UInt
  let dailyCaloriesBurned: [UInt]
}
