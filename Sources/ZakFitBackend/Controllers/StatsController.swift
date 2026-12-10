//
//  StatsController.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 10/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct StatsController: RouteCollection {
  func boot(routes: any RoutesBuilder) throws {
    let api = routes.grouped("api", "v0")
    
    let protectedStats = api
      .grouped("stats")
      .authenticated()
    
    protectedStats.get("weekly", use: weekly)
    protectedStats.get("monthly", use: monthly)
  }
  
  @Sendable
  func weekly(req: Request) async throws -> [WeeklyStatsOutput] {
    let calendar = resolveCalendar(from: req)
    let periods = try await computePeriods(
      for: req,
      calendar: calendar,
      component: .weekOfYear,
      maxYearsLookback: 1
    )
    
    return periods.map { interval, stats in
      let endDate = calendar.date(byAdding: .second, value: -1, to: interval.end) ?? interval.end
      return WeeklyStatsOutput(
        startDate: interval.start,
        endDate: endDate,
        caloriesBurned: stats.roundedCaloriesBurned,
        workoutsCount: stats.workoutsCount,
        mealsCount: stats.mealsCount,
        caloriesConsumed: stats.roundedCaloriesConsumed,
        dailyCaloriesBurned: stats.dailyCaloriesBurnedArray(for: interval, calendar: calendar)
      )
    }
  }
  
  @Sendable
  func monthly(req: Request) async throws -> [MonthlyStatsOutput] {
    let calendar = resolveCalendar(from: req)
    let periods = try await computePeriods(
      for: req,
      calendar: calendar,
      component: .month,
      maxYearsLookback: 5
    )
    
    return periods.map { interval, stats in
      MonthlyStatsOutput(
        startDate: interval.start,
        caloriesBurned: stats.roundedCaloriesBurned,
        workoutsCount: stats.workoutsCount,
        mealsCount: stats.mealsCount,
        caloriesConsumed: stats.roundedCaloriesConsumed,
        dailyCaloriesBurned: stats.dailyCaloriesBurnedArray(for: interval, calendar: calendar)
      )
    }
  }
  
  private struct PeriodAccumulator {
    var caloriesBurned: Double = 0
    var workoutsCount: UInt = 0
    var mealsCount: UInt = 0
    var caloriesConsumed: Double = 0
    var burnedCaloriesByDayStart: [Date: Double] = [:]
    
    var roundedCaloriesBurned: UInt { UInt(max(0, caloriesBurned.rounded())) }
    var roundedCaloriesConsumed: UInt { UInt(max(0, caloriesConsumed.rounded())) }
    
    func dailyCaloriesBurnedArray(for interval: DateInterval, calendar: Calendar) -> [UInt] {
      var dailyValues: [UInt] = []
      var cursorDay = calendar.startOfDay(for: interval.start)
      
      while cursorDay < interval.end {
        let kcal = burnedCaloriesByDayStart[cursorDay] ?? 0
        dailyValues.append(UInt(max(0, kcal.rounded())))
        
        guard let nextDay = calendar.date(byAdding: .day, value: 1, to: cursorDay),
              nextDay > cursorDay else {
          break
        }
        cursorDay = calendar.startOfDay(for: nextDay)
      }
      
      return dailyValues
    }
  }
  
  private func computePeriods(
    for req: Request,
    calendar: Calendar,
    component: Calendar.Component,
    maxYearsLookback: Int
  ) async throws -> [(interval: DateInterval, stats: PeriodAccumulator)] {
    let user = try req.auth.require(User.self)
    let userID = try user.requireID()
    
    guard let currentInterval = calendar.dateInterval(of: component, for: Date()) else {
      return []
    }
    
    let lookbackLimit = calendar.date(byAdding: .year, value: -maxYearsLookback, to: currentInterval.start) ?? currentInterval.start
    let (workouts, meals) = try await fetchActivities(userID: userID, from: lookbackLimit, to: currentInterval.end, on: req.db)
    
    guard let earliestDate = findEarliestDate(workouts: workouts, meals: meals),
          let firstInterval = calendar.dateInterval(of: component, for: earliestDate) else {
      return []
    }
    
    let accumulators = aggregate(workouts: workouts, meals: meals, calendar: calendar, component: component)
    
    var results: [(DateInterval, PeriodAccumulator)] = []
    var cursorStart = max(firstInterval.start, lookbackLimit)
    
    while cursorStart <= currentInterval.start {
      guard let interval = calendar.dateInterval(of: component, for: cursorStart) else {
        break
      }
      
      results.append((interval, accumulators[interval.start] ?? PeriodAccumulator()))
      
      guard let nextStart = calendar.date(byAdding: component, value: 1, to: cursorStart),
            nextStart > cursorStart else {
        break
      }
      cursorStart = nextStart
    }
    
    return results
  }
  
  private func fetchActivities(
    userID: User.IDValue,
    from startDate: Date,
    to endDate: Date,
    on db: any Database
  ) async throws -> ([Workout], [Meal]) {
    async let workouts = Workout.query(on: db)
      .filter(\.$user.$id == userID)
      .filter(\.$dateTime >= startDate)
      .filter(\.$dateTime < endDate)
      .all()
    
    async let meals = Meal.query(on: db)
      .filter(\.$user.$id == userID)
      .filter(\.$dateTime >= startDate)
      .filter(\.$dateTime < endDate)
      .with(\.$foodItems) { $0.with(\.$ciqualFood) }
      .all()
    
    return try await (workouts, meals)
  }
  
  private func findEarliestDate(workouts: [Workout], meals: [Meal]) -> Date? {
    [workouts.map(\.dateTime).min(), meals.map(\.dateTime).min()]
      .compactMap { $0 }
      .min()
  }
  
  private func aggregate(
    workouts: [Workout],
    meals: [Meal],
    calendar: Calendar,
    component: Calendar.Component
  ) -> [Date: PeriodAccumulator] {
    var accumulators: [Date: PeriodAccumulator] = [:]
    
    for workout in workouts {
      guard let periodStart = calendar.dateInterval(of: component, for: workout.dateTime)?.start else { continue }
      let burnedCalories = Double(workout.energyBurnedInKilocalories ?? 0)
      let dayStart = calendar.startOfDay(for: workout.dateTime)
      
      accumulators[periodStart, default: PeriodAccumulator()].workoutsCount += 1
      accumulators[periodStart, default: PeriodAccumulator()].caloriesBurned += burnedCalories
      accumulators[periodStart, default: PeriodAccumulator()].burnedCaloriesByDayStart[dayStart, default: 0] += burnedCalories
    }
    
    for meal in meals {
      guard let periodStart = calendar.dateInterval(of: component, for: meal.dateTime)?.start else { continue }
      accumulators[periodStart, default: PeriodAccumulator()].mealsCount += 1
      accumulators[periodStart, default: PeriodAccumulator()].caloriesConsumed += meal.totalKilocalories
    }
    
    return accumulators
  }
  
  private func resolveCalendar(from req: Request) -> Calendar {
    let tzIdentifier = (try? req.query.get(String.self, at: "timezone")) ?? "Europe/Paris"
    var calendar = Calendar(identifier: .gregorian)
    calendar.firstWeekday = 2
    calendar.timeZone = TimeZone(identifier: tzIdentifier) ?? .gmt
    return calendar
  }
}
