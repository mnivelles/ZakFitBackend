//
//  AddMockDataMigration.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 11/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//

import Fluent
import Vapor

struct AddMockDataMigration: AsyncMigration {
  
  private let mockEmails = [
    "hiroyuki@sawano.jp",
    "camille@durand.fr",
    "sasha@hamel.me"
  ]
  
  func prepare(on database: any Database) async throws {
    let defaultPasswordHash = try Bcrypt.hash("Mot2Passe")
    
    let hiroyuki = User(
      firstName: "Hiroyuki",
      lastName: "Sawano",
      email: "hiroyuki@sawano.jp",
      passwordHash: defaultPasswordHash,
      personGender: .male,
      birthYear: 1980,
      massInKilograms: 74,
      heightInCentimeters: 176,
      healthGoal: .massMaintenance,
      dietaryPreferences: [.lowAddedSugars],
      allergens: [.celery, .sesameSeeds]
    )
    
    let camille = User(
      firstName: "Camille",
      lastName: "Durand",
      email: "camille@durand.fr",
      passwordHash: defaultPasswordHash,
      personGender: .other,
      birthYear: 2006,
      massInKilograms: 62,
      heightInCentimeters: 170,
      healthGoal: .muscleGain,
      dietaryPreferences: [.highFiber],
      allergens: [.peanuts, .nuts, .sesameSeeds]
    )
    
    let sasha = User(
      firstName: "Sasha",
      lastName: "Hamel",
      email: "sasha@hamel.me",
      passwordHash: defaultPasswordHash,
      personGender: .female,
      birthYear: 1998,
      massInKilograms: 65,
      heightInCentimeters: 168,
      healthGoal: .massLoss,
      dietaryPreferences: [.lowSalt],
      allergens: [.eggs]
    )
    
    let users = [hiroyuki, camille, sasha]
    try await users.create(on: database)
    
    let hiroyukiID = try hiroyuki.requireID()
    let camilleID = try camille.requireID()
    let sashaID = try sasha.requireID()
    
    // MARK: - Daily Calorie Goals
    let dailyCalorieGoals = [
      DailyCalorieGoal(
        category: .automatic,
        physicalActivityLevel: .moderatelyActive,
        userID: hiroyukiID
      ),
      DailyCalorieGoal(
        category: .custom,
        customEnergyInKilocalories: 2450,
        userID: camilleID
      ),
      DailyCalorieGoal(
        category: .automatic,
        physicalActivityLevel: .lightlyActive,
        userID: sashaID
      )
    ]
    
    try await dailyCalorieGoals.create(on: database)
    
    // MARK: - Daily Macronutrient Goals
    let dailyMacronutrientGoals = [
      // Hiroyuki (Maintien)
      DailyMacronutrientGoal(category: .proteins, massInGrams: 135, userID: hiroyukiID),
      DailyMacronutrientGoal(category: .carbohydrates, massInGrams: 290, userID: hiroyukiID),
      DailyMacronutrientGoal(category: .fat, massInGrams: 75, userID: hiroyukiID),
      
      // Camille (Prise de muscle - 2450 kcal)
      DailyMacronutrientGoal(category: .proteins, massInGrams: 130, userID: camilleID),
      DailyMacronutrientGoal(category: .carbohydrates, massInGrams: 315, userID: camilleID),
      DailyMacronutrientGoal(category: .fat, massInGrams: 75, userID: camilleID),
      
      // Sasha (Perte de masse)
      DailyMacronutrientGoal(category: .proteins, massInGrams: 120, userID: sashaID),
      DailyMacronutrientGoal(category: .carbohydrates, massInGrams: 165, userID: sashaID),
      DailyMacronutrientGoal(category: .fat, massInGrams: 55, userID: sashaID)
    ]
    
    try await dailyMacronutrientGoals.create(on: database)
    
    // MARK: - Physical Activity Goals pour Hiroyuki Sawano
    let hiroyukiActivityGoals = [
      // 1. Fréquence d'entraînement hebdomadaire (cardio)
      PhysicalActivityGoal(
        category: .trainingFrequency,
        period: .weekly,
        targetValue: 4,
        physicalActivities: [.running, .cycling, .rowing, .swimming],
        userID: hiroyukiID
      ),
      // 2. Fréquence d'entraînement mensuelle (renforcement musculaire)
      PhysicalActivityGoal(
        category: .trainingFrequency,
        period: .monthly,
        targetValue: 12,
        physicalActivities: [.freeWeights, .weightlifting, .bodyweightTraining, .resistanceTraining],
        userID: hiroyukiID
      ),
      // 3. Durée hebdomadaire de mobilité & récupération
      PhysicalActivityGoal(
        category: .sessionDuration,
        period: .weekly,
        targetValue: 90,
        physicalActivities: [.yoga, .pilates, .stretching, .taiChiQiGong],
        userID: hiroyukiID
      ),
      // 4. Durée quotidienne de marche active
      PhysicalActivityGoal(
        category: .sessionDuration,
        period: .daily,
        targetValue: 30,
        physicalActivities: [.walking, .briskWalking],
        userID: hiroyukiID
      ),
      // 5. Calories brûlées par séance intense
      PhysicalActivityGoal(
        category: .burnedCalories,
        period: .session,
        targetValue: 450,
        physicalActivities: [.running, .hiit, .boxing, .crossTraining],
        userID: hiroyukiID
      ),
      // 6. Calories brûlées par semaine (toutes activités)
      PhysicalActivityGoal(
        category: .burnedCalories,
        period: .weekly,
        targetValue: 2200,
        physicalActivities: Set(PhysicalActivity.allCases),
        userID: hiroyukiID
      )
    ]
    
    try await hiroyukiActivityGoals.create(on: database)
    
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Europe/Paris") ?? .current
    
    func makeDate(month: Int, day: Int, hour: Int, minute: Int) -> Date {
      var components = DateComponents()
      components.year = 2026
      components.month = month
      components.day = day
      components.hour = hour
      components.minute = minute
      return calendar.date(from: components) ?? Date()
    }
    
    // MARK: - Workouts pour Hiroyuki Sawano (Octobre, Novembre & Décembre 2026)
    struct SeedWorkout {
      let month: Int
      let day: Int
      let hour: Int
      let minute: Int
      let activity: PhysicalActivity
      let duration: UInt16
      let calories: UInt16?
    }
    
    let hiroyukiWorkouts: [SeedWorkout] = [
      // ===================== OCTOBRE 2026 =====================
      SeedWorkout(month: 10, day: 5, hour: 18, minute: 0, activity: .running, duration: 40, calories: 425),
      SeedWorkout(month: 10, day: 9, hour: 18, minute: 30, activity: .freeWeights, duration: 50, calories: 315),
      SeedWorkout(month: 10, day: 12, hour: 10, minute: 0, activity: .cycling, duration: 70, calories: 580),
      SeedWorkout(month: 10, day: 16, hour: 18, minute: 15, activity: .swimming, duration: 45, calories: 410),
      SeedWorkout(month: 10, day: 20, hour: 18, minute: 0, activity: .rowing, duration: 35, calories: 330),
      SeedWorkout(month: 10, day: 24, hour: 11, minute: 0, activity: .hiking, duration: 110, calories: 640),
      SeedWorkout(month: 10, day: 28, hour: 18, minute: 30, activity: .bodyweightTraining, duration: 40, calories: 250),
      SeedWorkout(month: 10, day: 30, hour: 19, minute: 0, activity: .yoga, duration: 30, calories: 95),
      
      // ===================== NOVEMBRE 2026 =====================
      SeedWorkout(month: 11, day: 1, hour: 10, minute: 30, activity: .cycling, duration: 65, calories: 540),
      SeedWorkout(month: 11, day: 2, hour: 18, minute: 0, activity: .running, duration: 40, calories: 430),
      SeedWorkout(month: 11, day: 4, hour: 12, minute: 15, activity: .briskWalking, duration: 30, calories: 150),
      SeedWorkout(month: 11, day: 5, hour: 18, minute: 30, activity: .freeWeights, duration: 55, calories: 340),
      SeedWorkout(month: 11, day: 8, hour: 10, minute: 0, activity: .cycling, duration: 75, calories: 620),
      SeedWorkout(month: 11, day: 10, hour: 18, minute: 0, activity: .hiit, duration: 30, calories: 355),
      SeedWorkout(month: 11, day: 11, hour: 18, minute: 15, activity: .rowing, duration: 30, calories: 290),
      SeedWorkout(month: 11, day: 13, hour: 18, minute: 30, activity: .weightlifting, duration: 50, calories: 320),
      SeedWorkout(month: 11, day: 14, hour: 11, minute: 0, activity: .bodyweightTraining, duration: 45, calories: 280),
      SeedWorkout(month: 11, day: 14, hour: 17, minute: 30, activity: .stretching, duration: 20, calories: 60),
      SeedWorkout(month: 11, day: 16, hour: 19, minute: 0, activity: .pilates, duration: 40, calories: 160),
      SeedWorkout(month: 11, day: 17, hour: 18, minute: 0, activity: .running, duration: 50, calories: 540),
      SeedWorkout(month: 11, day: 19, hour: 12, minute: 0, activity: .walking, duration: 35, calories: 130),
      SeedWorkout(month: 11, day: 20, hour: 19, minute: 0, activity: .swimming, duration: 45, calories: 410),
      SeedWorkout(month: 11, day: 22, hour: 16, minute: 0, activity: .climbing, duration: 60, calories: 440),
      SeedWorkout(month: 11, day: 23, hour: 18, minute: 30, activity: .crossTraining, duration: 50, calories: 490),
      SeedWorkout(month: 11, day: 25, hour: 18, minute: 15, activity: .boxing, duration: 45, calories: 465),
      SeedWorkout(month: 11, day: 26, hour: 18, minute: 0, activity: .coreTraining, duration: 25, calories: 140),
      SeedWorkout(month: 11, day: 28, hour: 9, minute: 30, activity: .hiking, duration: 120, calories: 680),
      SeedWorkout(month: 11, day: 30, hour: 18, minute: 15, activity: .elliptical, duration: 35, calories: 310),
      
      // ===================== DÉCEMBRE 2026 (1er au 11 décembre) =====================
      // 1 décembre (3 séances)
      SeedWorkout(month: 12, day: 1, hour: 7, minute: 0, activity: .stretching, duration: 15, calories: 45),
      SeedWorkout(month: 12, day: 1, hour: 12, minute: 0, activity: .briskWalking, duration: 30, calories: 150),
      SeedWorkout(month: 12, day: 1, hour: 18, minute: 15, activity: .running, duration: 45, calories: 485),
      
      // 2 décembre (3 séances)
      SeedWorkout(month: 12, day: 2, hour: 7, minute: 15, activity: .coreTraining, duration: 20, calories: 115),
      SeedWorkout(month: 12, day: 2, hour: 18, minute: 0, activity: .freeWeights, duration: 60, calories: 380),
      SeedWorkout(month: 12, day: 2, hour: 21, minute: 15, activity: .yoga, duration: 25, calories: 80),
      
      // 3 décembre (2 séances)
      SeedWorkout(month: 12, day: 3, hour: 12, minute: 0, activity: .walking, duration: 35, calories: 130),
      SeedWorkout(month: 12, day: 3, hour: 18, minute: 30, activity: .rowing, duration: 40, calories: 390),
      
      // 4 décembre (3 séances)
      SeedWorkout(month: 12, day: 4, hour: 7, minute: 0, activity: .jumpRope, duration: 15, calories: 185),
      SeedWorkout(month: 12, day: 4, hour: 18, minute: 0, activity: .resistanceTraining, duration: 50, calories: 310),
      SeedWorkout(month: 12, day: 4, hour: 19, minute: 0, activity: .stretching, duration: 15, calories: 45),
      
      // 5 décembre (3 séances)
      SeedWorkout(month: 12, day: 5, hour: 9, minute: 30, activity: .cycling, duration: 80, calories: 670),
      SeedWorkout(month: 12, day: 5, hour: 15, minute: 0, activity: .walking, duration: 45, calories: 165),
      SeedWorkout(month: 12, day: 5, hour: 18, minute: 30, activity: .yoga, duration: 30, calories: 95),
      
      // 6 décembre (2 séances)
      SeedWorkout(month: 12, day: 6, hour: 10, minute: 0, activity: .swimming, duration: 50, calories: 460),
      SeedWorkout(month: 12, day: 6, hour: 17, minute: 30, activity: .pilates, duration: 40, calories: 160),
      
      // 7 décembre (3 séances)
      SeedWorkout(month: 12, day: 7, hour: 7, minute: 10, activity: .coreTraining, duration: 20, calories: 110),
      SeedWorkout(month: 12, day: 7, hour: 12, minute: 0, activity: .briskWalking, duration: 30, calories: 155),
      SeedWorkout(month: 12, day: 7, hour: 18, minute: 15, activity: .hiit, duration: 30, calories: 360),
      
      // 8 décembre (3 séances)
      SeedWorkout(month: 12, day: 8, hour: 7, minute: 20, activity: .stretching, duration: 15, calories: 45),
      SeedWorkout(month: 12, day: 8, hour: 18, minute: 0, activity: .weightlifting, duration: 55, calories: 350),
      SeedWorkout(month: 12, day: 8, hour: 19, minute: 5, activity: .elliptical, duration: 20, calories: 180),
      
      // 9 décembre (3 séances)
      SeedWorkout(month: 12, day: 9, hour: 12, minute: 0, activity: .walking, duration: 30, calories: 110),
      SeedWorkout(month: 12, day: 9, hour: 18, minute: 15, activity: .boxing, duration: 45, calories: 470),
      SeedWorkout(month: 12, day: 9, hour: 21, minute: 0, activity: .taiChiQiGong, duration: 25, calories: 75),
      
      // 10 décembre (3 séances)
      SeedWorkout(month: 12, day: 10, hour: 7, minute: 10, activity: .bodyweightTraining, duration: 25, calories: 170),
      SeedWorkout(month: 12, day: 10, hour: 18, minute: 0, activity: .running, duration: 50, calories: 535),
      SeedWorkout(month: 12, day: 10, hour: 19, minute: 0, activity: .stretching, duration: 15, calories: 45),
      
      // 11 décembre (aujourd'hui - matin avant 11h)
      SeedWorkout(month: 12, day: 11, hour: 7, minute: 15, activity: .coreTraining, duration: 20, calories: 115),
      SeedWorkout(month: 12, day: 11, hour: 9, minute: 30, activity: .briskWalking, duration: 35, calories: 180)
    ]
    
    let workoutsToSave = hiroyukiWorkouts.map { seed in
      Workout(
        physicalActivity: seed.activity,
        dateTime: makeDate(month: seed.month, day: seed.day, hour: seed.hour, minute: seed.minute),
        durationInMinutes: seed.duration,
        energyBurnedInKilocalories: seed.calories,
        userID: hiroyukiID
      )
    }
    
    try await workoutsToSave.create(on: database)
    
    // MARK: - Meals & MealFoodItems pour Hiroyuki Sawano (Octobre, Novembre & Décembre 2026)
    let ciqualCodes = [
      // Féculents, céréales & légumineuses
      "32140", // Flocon d'avoine précuit
      "7425",  // Pain grillé, tranches, multicéréale
      "9104",  // Riz blanc, cuit, non salé
      "9341",  // Quinoa, bouilli/cuit à l'eau, non salé
      "20587", // Lentille verte, bouillie/cuite à l'eau
      "4102",  // Patate douce, cuite
      
      // Viandes, volailles, poissons, oeufs & produits laitiers
      "36017", // Poulet, filet, sans peau, cru
      "36308", // Dinde, escalope, rôtie/cuite au four
      "28964", // Jambon de dinde ou Blanc de dinde en tranche
      "6211",  // Boeuf, bavette d'aloyau, grillée/poêlée
      "26038", // Saumon, cuit à la vapeur
      "26023", // Cabillaud, rôti/cuit au four
      "26136", // Sardine, grillée
      "10021", // Crevette, crue
      "22010", // Oeuf, dur
      "22014", // Oeuf, à la coque
      "19646", // Fromage blanc nature, 3% MG environ
      "19644", // Fromage blanc nature, 0% MG
      "12110", // Comté
      "19590", // Mozzarella au lait de vache
      
      // Légumes, fruits, lipides & boissons
      "20304", // Brocoli, cuit à la vapeur
      "20313", // Courgette, pulpe et peau, rôtie/cuite au four
      "20307", // Carotte, cuite à la vapeur
      "20071", // Haricot vert, surgelé, cuit
      "13005", // Banane, pulpe, crue
      "13004", // Avocat, pulpe, cru
      "17270", // Huile d'olive vierge extra
      "31030", // Chocolat noir sans sucres ajoutés, avec édulcorants, en tablette
      "18071", // Café expresso, non instantané, non sucré, prêt à boire
      "18155"  // Thé vert, infusé, non sucré
    ]
    
    let ciqualItems = try await CiqualFood.query(on: database)
      .filter(\.$ciqualCode ~~ ciqualCodes)
      .all()
    
    let foodsByCode = Dictionary(uniqueKeysWithValues: ciqualItems.map { ($0.ciqualCode, $0) })
    
    enum SeedFoodItem {
      case ciqual(code: String, grams: UInt16)
      case custom(name: String, kcal: UInt16, quantity: UInt16, unit: Meal.QuantityUnit)
    }
    
    struct SeedMeal {
      let month: Int
      let day: Int
      let hour: Int
      let minute: Int
      let category: Meal.Category
      let items: [SeedFoodItem]
    }
    
    let hiroyukiMeals: [SeedMeal] = [
      // ===================== OCTOBRE 2026 =====================
      // 5 octobre
      SeedMeal(month: 10, day: 5, hour: 8, minute: 0, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 75),
        .ciqual(code: "19646", grams: 150),
        .ciqual(code: "13005", grams: 110)
      ]),
      SeedMeal(month: 10, day: 5, hour: 12, minute: 30, category: .lunch, items: [
        .ciqual(code: "36017", grams: 165),
        .ciqual(code: "9104", grams: 190),
        .ciqual(code: "20304", grams: 150),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 10, day: 5, hour: 20, minute: 0, category: .dinner, items: [
        .ciqual(code: "26023", grams: 175),
        .ciqual(code: "4102", grams: 200),
        .ciqual(code: "20071", grams: 150)
      ]),
      
      // 11 octobre
      SeedMeal(month: 10, day: 11, hour: 8, minute: 45, category: .breakfast, items: [
        .ciqual(code: "7425", grams: 70),
        .ciqual(code: "22014", grams: 120),
        .ciqual(code: "13004", grams: 65),
        .ciqual(code: "18071", grams: 100)
      ]),
      SeedMeal(month: 10, day: 11, hour: 13, minute: 0, category: .lunch, items: [
        .ciqual(code: "6211", grams: 155),
        .ciqual(code: "9341", grams: 200),
        .ciqual(code: "20313", grams: 160),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 10, day: 11, hour: 20, minute: 15, category: .dinner, items: [
        .ciqual(code: "26038", grams: 145),
        .ciqual(code: "9104", grams: 170),
        .ciqual(code: "20307", grams: 150)
      ]),
      
      // 16 octobre
      SeedMeal(month: 10, day: 16, hour: 7, minute: 50, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 80),
        .ciqual(code: "19644", grams: 180),
        .ciqual(code: "18155", grams: 250)
      ]),
      SeedMeal(month: 10, day: 16, hour: 12, minute: 40, category: .lunch, items: [
        .ciqual(code: "36308", grams: 160),
        .ciqual(code: "20587", grams: 170),
        .ciqual(code: "20304", grams: 150),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 10, day: 16, hour: 16, minute: 30, category: .snack, items: [
        .ciqual(code: "19646", grams: 150),
        .ciqual(code: "31030", grams: 20)
      ]),
      SeedMeal(month: 10, day: 16, hour: 20, minute: 0, category: .dinner, items: [
        .ciqual(code: "10021", grams: 175),
        .ciqual(code: "4102", grams: 210),
        .ciqual(code: "20071", grams: 150)
      ]),
      
      // 22 octobre
      SeedMeal(month: 10, day: 22, hour: 8, minute: 10, category: .breakfast, items: [
        .ciqual(code: "7425", grams: 75),
        .ciqual(code: "28964", grams: 60),
        .ciqual(code: "12110", grams: 35),
        .ciqual(code: "18071", grams: 100)
      ]),
      SeedMeal(month: 10, day: 22, hour: 12, minute: 30, category: .lunch, items: [
        .ciqual(code: "26136", grams: 150),
        .ciqual(code: "9104", grams: 195),
        .ciqual(code: "20307", grams: 160),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 10, day: 22, hour: 20, minute: 10, category: .dinner, items: [
        .ciqual(code: "22010", grams: 120),
        .ciqual(code: "9341", grams: 180),
        .ciqual(code: "20313", grams: 170)
      ]),
      
      // 28 octobre
      SeedMeal(month: 10, day: 28, hour: 8, minute: 0, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 75),
        .ciqual(code: "13005", grams: 115),
        .ciqual(code: "19646", grams: 150)
      ]),
      SeedMeal(month: 10, day: 28, hour: 12, minute: 45, category: .lunch, items: [
        .ciqual(code: "36017", grams: 170),
        .ciqual(code: "9104", grams: 200),
        .ciqual(code: "20304", grams: 160),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 10, day: 28, hour: 20, minute: 0, category: .dinner, items: [
        .ciqual(code: "26023", grams: 180),
        .ciqual(code: "4102", grams: 200),
        .ciqual(code: "19590", grams: 65)
      ]),
      
      // ===================== NOVEMBRE 2026 =====================
      // 1 novembre
      SeedMeal(month: 11, day: 1, hour: 8, minute: 30, category: .breakfast, items: [
        .ciqual(code: "7425", grams: 75),
        .ciqual(code: "22014", grams: 120),
        .ciqual(code: "13004", grams: 70),
        .ciqual(code: "18071", grams: 100)
      ]),
      SeedMeal(month: 11, day: 1, hour: 13, minute: 0, category: .lunch, items: [
        .ciqual(code: "6211", grams: 160),
        .ciqual(code: "9104", grams: 200),
        .ciqual(code: "20071", grams: 150),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 11, day: 1, hour: 20, minute: 0, category: .dinner, items: [
        .ciqual(code: "26038", grams: 145),
        .ciqual(code: "9341", grams: 180),
        .ciqual(code: "20313", grams: 160)
      ]),
      
      // 3 novembre
      SeedMeal(month: 11, day: 3, hour: 8, minute: 0, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 70),
        .ciqual(code: "19646", grams: 150),
        .ciqual(code: "13005", grams: 110)
      ]),
      SeedMeal(month: 11, day: 3, hour: 12, minute: 30, category: .lunch, items: [
        .ciqual(code: "36017", grams: 160),
        .ciqual(code: "9104", grams: 190),
        .ciqual(code: "20304", grams: 150),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 11, day: 3, hour: 20, minute: 0, category: .dinner, items: [
        .ciqual(code: "26023", grams: 170),
        .ciqual(code: "4102", grams: 200),
        .ciqual(code: "20071", grams: 150)
      ]),
      
      // 5 novembre
      SeedMeal(month: 11, day: 5, hour: 7, minute: 55, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 75),
        .ciqual(code: "19644", grams: 180),
        .ciqual(code: "18071", grams: 100)
      ]),
      SeedMeal(month: 11, day: 5, hour: 12, minute: 30, category: .lunch, items: [
        .ciqual(code: "36308", grams: 165),
        .ciqual(code: "9104", grams: 195),
        .ciqual(code: "20307", grams: 160),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 11, day: 5, hour: 16, minute: 30, category: .snack, items: [
        .ciqual(code: "13005", grams: 115),
        .ciqual(code: "31030", grams: 20)
      ]),
      SeedMeal(month: 11, day: 5, hour: 20, minute: 0, category: .dinner, items: [
        .ciqual(code: "22010", grams: 120),
        .ciqual(code: "20587", grams: 170),
        .ciqual(code: "20304", grams: 150)
      ]),
      
      // 7 novembre
      SeedMeal(month: 11, day: 7, hour: 8, minute: 30, category: .breakfast, items: [
        .ciqual(code: "7425", grams: 60),
        .ciqual(code: "22014", grams: 120),
        .ciqual(code: "28964", grams: 60),
        .ciqual(code: "18071", grams: 100)
      ]),
      SeedMeal(month: 11, day: 7, hour: 13, minute: 0, category: .lunch, items: [
        .ciqual(code: "6211", grams: 150),
        .ciqual(code: "9341", grams: 190),
        .ciqual(code: "20313", grams: 160),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 11, day: 7, hour: 16, minute: 45, category: .snack, items: [
        .ciqual(code: "19644", grams: 200),
        .ciqual(code: "31030", grams: 20)
      ]),
      SeedMeal(month: 11, day: 7, hour: 20, minute: 15, category: .dinner, items: [
        .ciqual(code: "26038", grams: 150),
        .ciqual(code: "9104", grams: 160),
        .ciqual(code: "20307", grams: 150)
      ]),
      
      // 10 novembre
      SeedMeal(month: 11, day: 10, hour: 8, minute: 0, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 75),
        .ciqual(code: "19646", grams: 160),
        .ciqual(code: "13005", grams: 110)
      ]),
      SeedMeal(month: 11, day: 10, hour: 12, minute: 40, category: .lunch, items: [
        .ciqual(code: "10021", grams: 175),
        .ciqual(code: "9104", grams: 200),
        .ciqual(code: "20071", grams: 160),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 11, day: 10, hour: 20, minute: 10, category: .dinner, items: [
        .ciqual(code: "36017", grams: 160),
        .ciqual(code: "4102", grams: 200),
        .ciqual(code: "20313", grams: 160)
      ]),
      
      // 12 novembre
      SeedMeal(month: 11, day: 12, hour: 7, minute: 45, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 80),
        .ciqual(code: "19644", grams: 180),
        .ciqual(code: "18155", grams: 250)
      ]),
      SeedMeal(month: 11, day: 12, hour: 12, minute: 45, category: .lunch, items: [
        .ciqual(code: "36308", grams: 160),
        .ciqual(code: "20587", grams: 180),
        .ciqual(code: "20304", grams: 150),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 11, day: 12, hour: 19, minute: 45, category: .dinner, items: [
        .custom(name: "Ramen maison au bouillon de poulet, porc chashu et oeuf mollet", kcal: 620, quantity: 1, unit: .unit),
        .ciqual(code: "18155", grams: 250)
      ]),
      
      // 15 novembre
      SeedMeal(month: 11, day: 15, hour: 9, minute: 0, category: .breakfast, items: [
        .ciqual(code: "7425", grams: 75),
        .ciqual(code: "22014", grams: 120),
        .ciqual(code: "12110", grams: 30),
        .ciqual(code: "18071", grams: 100)
      ]),
      SeedMeal(month: 11, day: 15, hour: 13, minute: 10, category: .lunch, items: [
        .ciqual(code: "26136", grams: 150),
        .ciqual(code: "9341", grams: 195),
        .ciqual(code: "20304", grams: 160),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 11, day: 15, hour: 16, minute: 30, category: .snack, items: [
        .ciqual(code: "19646", grams: 150),
        .ciqual(code: "13005", grams: 110)
      ]),
      SeedMeal(month: 11, day: 15, hour: 20, minute: 0, category: .dinner, items: [
        .ciqual(code: "6211", grams: 150),
        .ciqual(code: "4102", grams: 210),
        .ciqual(code: "20071", grams: 150)
      ]),
      
      // 18 novembre
      SeedMeal(month: 11, day: 18, hour: 8, minute: 10, category: .breakfast, items: [
        .ciqual(code: "7425", grams: 75),
        .ciqual(code: "12110", grams: 35),
        .ciqual(code: "28964", grams: 60),
        .ciqual(code: "18071", grams: 120)
      ]),
      SeedMeal(month: 11, day: 18, hour: 13, minute: 15, category: .lunch, items: [
        .ciqual(code: "10021", grams: 180),
        .ciqual(code: "9341", grams: 200),
        .ciqual(code: "20313", grams: 180),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 11, day: 18, hour: 20, minute: 0, category: .dinner, items: [
        .ciqual(code: "36017", grams: 150),
        .ciqual(code: "4102", grams: 210),
        .ciqual(code: "20071", grams: 150)
      ]),
      
      // 21 novembre
      SeedMeal(month: 11, day: 21, hour: 8, minute: 20, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 80),
        .ciqual(code: "19644", grams: 180),
        .ciqual(code: "13005", grams: 115)
      ]),
      SeedMeal(month: 11, day: 21, hour: 12, minute: 45, category: .lunch, items: [
        .ciqual(code: "26023", grams: 175),
        .ciqual(code: "9104", grams: 200),
        .ciqual(code: "20307", grams: 160),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 11, day: 21, hour: 20, minute: 15, category: .dinner, items: [
        .ciqual(code: "22010", grams: 120),
        .ciqual(code: "9341", grams: 185),
        .ciqual(code: "13004", grams: 65),
        .ciqual(code: "19590", grams: 60)
      ]),
      
      // 24 novembre
      SeedMeal(month: 11, day: 24, hour: 8, minute: 0, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 75),
        .ciqual(code: "13005", grams: 120),
        .ciqual(code: "19646", grams: 150)
      ]),
      SeedMeal(month: 11, day: 24, hour: 12, minute: 30, category: .lunch, items: [
        .ciqual(code: "26136", grams: 150),
        .ciqual(code: "9104", grams: 190),
        .ciqual(code: "20307", grams: 160),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 11, day: 24, hour: 16, minute: 30, category: .snack, items: [
        .custom(name: "Poignée d'amandes nature", kcal: 175, quantity: 30, unit: .gram),
        .ciqual(code: "18155", grams: 250)
      ]),
      SeedMeal(month: 11, day: 24, hour: 20, minute: 10, category: .dinner, items: [
        .ciqual(code: "36308", grams: 150),
        .ciqual(code: "20304", grams: 180),
        .ciqual(code: "12110", grams: 30)
      ]),
      
      // 26 novembre
      SeedMeal(month: 11, day: 26, hour: 8, minute: 5, category: .breakfast, items: [
        .ciqual(code: "7425", grams: 70),
        .ciqual(code: "28964", grams: 60),
        .ciqual(code: "19646", grams: 150),
        .ciqual(code: "18071", grams: 100)
      ]),
      SeedMeal(month: 11, day: 26, hour: 12, minute: 35, category: .lunch, items: [
        .ciqual(code: "36017", grams: 170),
        .ciqual(code: "20587", grams: 170),
        .ciqual(code: "20313", grams: 160),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 11, day: 26, hour: 16, minute: 30, category: .snack, items: [
        .ciqual(code: "19644", grams: 180),
        .ciqual(code: "31030", grams: 20)
      ]),
      SeedMeal(month: 11, day: 26, hour: 20, minute: 0, category: .dinner, items: [
        .ciqual(code: "26038", grams: 145),
        .ciqual(code: "9104", grams: 175),
        .ciqual(code: "20071", grams: 150)
      ]),
      
      // 29 novembre
      SeedMeal(month: 11, day: 29, hour: 9, minute: 0, category: .breakfast, items: [
        .ciqual(code: "7425", grams: 70),
        .ciqual(code: "13004", grams: 70),
        .ciqual(code: "22014", grams: 120)
      ]),
      SeedMeal(month: 11, day: 29, hour: 13, minute: 0, category: .lunch, items: [
        .ciqual(code: "6211", grams: 160),
        .ciqual(code: "9341", grams: 200),
        .ciqual(code: "20313", grams: 150)
      ]),
      SeedMeal(month: 11, day: 29, hour: 20, minute: 0, category: .dinner, items: [
        .ciqual(code: "26023", grams: 180),
        .ciqual(code: "4102", grams: 210),
        .ciqual(code: "20071", grams: 140)
      ]),
      
      // ===================== DÉCEMBRE 2026 (1er au 11 décembre) =====================
      // 1 décembre
      SeedMeal(month: 12, day: 1, hour: 7, minute: 50, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 75),
        .ciqual(code: "19646", grams: 160),
        .ciqual(code: "13005", grams: 115),
        .ciqual(code: "18071", grams: 100)
      ]),
      SeedMeal(month: 12, day: 1, hour: 12, minute: 30, category: .lunch, items: [
        .ciqual(code: "36017", grams: 170),
        .ciqual(code: "9104", grams: 200),
        .ciqual(code: "20304", grams: 150),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 12, day: 1, hour: 16, minute: 30, category: .snack, items: [
        .ciqual(code: "19644", grams: 180),
        .ciqual(code: "31030", grams: 20)
      ]),
      SeedMeal(month: 12, day: 1, hour: 19, minute: 50, category: .dinner, items: [
        .ciqual(code: "26038", grams: 140),
        .ciqual(code: "4102", grams: 210),
        .ciqual(code: "20071", grams: 160)
      ]),
      
      // 2 décembre
      SeedMeal(month: 12, day: 2, hour: 8, minute: 10, category: .breakfast, items: [
        .ciqual(code: "7425", grams: 70),
        .ciqual(code: "22014", grams: 120),
        .ciqual(code: "13004", grams: 65),
        .ciqual(code: "18155", grams: 250)
      ]),
      SeedMeal(month: 12, day: 2, hour: 12, minute: 45, category: .lunch, items: [
        .ciqual(code: "6211", grams: 150),
        .ciqual(code: "9341", grams: 210),
        .ciqual(code: "20313", grams: 170),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 12, day: 2, hour: 17, minute: 0, category: .snack, items: [
        .ciqual(code: "13005", grams: 120),
        .custom(name: "Noix de Grenoble", kcal: 165, quantity: 25, unit: .gram)
      ]),
      SeedMeal(month: 12, day: 2, hour: 20, minute: 15, category: .dinner, items: [
        .ciqual(code: "26023", grams: 170),
        .ciqual(code: "9104", grams: 160),
        .ciqual(code: "20307", grams: 150),
        .ciqual(code: "19590", grams: 60)
      ]),
      
      // 3 décembre
      SeedMeal(month: 12, day: 3, hour: 8, minute: 0, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 80),
        .ciqual(code: "19644", grams: 200),
        .ciqual(code: "18071", grams: 100)
      ]),
      SeedMeal(month: 12, day: 3, hour: 12, minute: 20, category: .lunch, items: [
        .custom(name: "Oyakodon maison (bol de riz au poulet et oeuf)", kcal: 610, quantity: 1, unit: .unit),
        .ciqual(code: "20304", grams: 130)
      ]),
      SeedMeal(month: 12, day: 3, hour: 16, minute: 15, category: .snack, items: [
        .ciqual(code: "19646", grams: 150),
        .ciqual(code: "31030", grams: 15)
      ]),
      SeedMeal(month: 12, day: 3, hour: 20, minute: 0, category: .dinner, items: [
        .ciqual(code: "36308", grams: 160),
        .ciqual(code: "4102", grams: 190),
        .ciqual(code: "20071", grams: 150),
        .ciqual(code: "17270", grams: 10)
      ]),
      
      // 4 décembre
      SeedMeal(month: 12, day: 4, hour: 7, minute: 45, category: .breakfast, items: [
        .ciqual(code: "7425", grams: 75),
        .ciqual(code: "28964", grams: 60),
        .ciqual(code: "12110", grams: 30),
        .ciqual(code: "18071", grams: 100)
      ]),
      SeedMeal(month: 12, day: 4, hour: 12, minute: 40, category: .lunch, items: [
        .ciqual(code: "10021", grams: 180),
        .ciqual(code: "9104", grams: 210),
        .ciqual(code: "20307", grams: 160),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 12, day: 4, hour: 16, minute: 45, category: .snack, items: [
        .custom(name: "Shaker Whey Isolat vanille sans sucre", kcal: 130, quantity: 1, unit: .unit)
      ]),
      SeedMeal(month: 12, day: 4, hour: 20, minute: 10, category: .dinner, items: [
        .ciqual(code: "22010", grams: 120),
        .ciqual(code: "9341", grams: 180),
        .ciqual(code: "20313", grams: 170),
        .ciqual(code: "13004", grams: 60)
      ]),
      
      // 5 décembre
      SeedMeal(month: 12, day: 5, hour: 8, minute: 30, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 75),
        .ciqual(code: "19646", grams: 150),
        .ciqual(code: "13005", grams: 120)
      ]),
      SeedMeal(month: 12, day: 5, hour: 13, minute: 0, category: .lunch, items: [
        .ciqual(code: "36017", grams: 175),
        .ciqual(code: "9104", grams: 190),
        .ciqual(code: "20304", grams: 160),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 12, day: 5, hour: 16, minute: 30, category: .snack, items: [
        .ciqual(code: "19644", grams: 200),
        .custom(name: "Amandes effilées", kcal: 120, quantity: 20, unit: .gram)
      ]),
      SeedMeal(month: 12, day: 5, hour: 20, minute: 30, category: .dinner, items: [
        .ciqual(code: "26136", grams: 150),
        .ciqual(code: "4102", grams: 220),
        .ciqual(code: "20071", grams: 150)
      ]),
      
      // 6 décembre
      SeedMeal(month: 12, day: 6, hour: 9, minute: 15, category: .breakfast, items: [
        .ciqual(code: "7425", grams: 80),
        .ciqual(code: "22014", grams: 120),
        .ciqual(code: "13004", grams: 75),
        .ciqual(code: "18071", grams: 120)
      ]),
      SeedMeal(month: 12, day: 6, hour: 13, minute: 15, category: .lunch, items: [
        .ciqual(code: "6211", grams: 160),
        .ciqual(code: "20587", grams: 160),
        .ciqual(code: "20307", grams: 150),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 12, day: 6, hour: 17, minute: 0, category: .snack, items: [
        .ciqual(code: "31030", grams: 25),
        .ciqual(code: "18155", grams: 250)
      ]),
      SeedMeal(month: 12, day: 6, hour: 20, minute: 0, category: .dinner, items: [
        .ciqual(code: "26038", grams: 145),
        .ciqual(code: "9104", grams: 170),
        .ciqual(code: "20313", grams: 180)
      ]),
      
      // 7 décembre
      SeedMeal(month: 12, day: 7, hour: 7, minute: 55, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 75),
        .ciqual(code: "19644", grams: 180),
        .ciqual(code: "13005", grams: 110),
        .ciqual(code: "18071", grams: 100)
      ]),
      SeedMeal(month: 12, day: 7, hour: 12, minute: 30, category: .lunch, items: [
        .ciqual(code: "36308", grams: 170),
        .ciqual(code: "9104", grams: 200),
        .ciqual(code: "20304", grams: 170),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 12, day: 7, hour: 16, minute: 20, category: .snack, items: [
        .ciqual(code: "19646", grams: 150),
        .ciqual(code: "7425", grams: 30)
      ]),
      SeedMeal(month: 12, day: 7, hour: 19, minute: 55, category: .dinner, items: [
        .ciqual(code: "26023", grams: 180),
        .ciqual(code: "4102", grams: 200),
        .ciqual(code: "20071", grams: 160),
        .ciqual(code: "13004", grams: 60)
      ]),
      
      // 8 décembre
      SeedMeal(month: 12, day: 8, hour: 8, minute: 5, category: .breakfast, items: [
        .ciqual(code: "7425", grams: 70),
        .ciqual(code: "28964", grams: 60),
        .ciqual(code: "19644", grams: 150),
        .ciqual(code: "18155", grams: 250)
      ]),
      SeedMeal(month: 12, day: 8, hour: 12, minute: 45, category: .lunch, items: [
        .ciqual(code: "36017", grams: 165),
        .ciqual(code: "9341", grams: 210),
        .ciqual(code: "20304", grams: 150),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 12, day: 8, hour: 16, minute: 40, category: .snack, items: [
        .ciqual(code: "13005", grams: 125),
        .ciqual(code: "31030", grams: 20)
      ]),
      SeedMeal(month: 12, day: 8, hour: 20, minute: 10, category: .dinner, items: [
        .ciqual(code: "22010", grams: 120),
        .ciqual(code: "20587", grams: 170),
        .ciqual(code: "20307", grams: 170),
        .ciqual(code: "17270", grams: 10)
      ]),
      
      // 9 décembre
      SeedMeal(month: 12, day: 9, hour: 7, minute: 50, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 80),
        .ciqual(code: "19646", grams: 160),
        .ciqual(code: "13005", grams: 105),
        .ciqual(code: "18071", grams: 100)
      ]),
      SeedMeal(month: 12, day: 9, hour: 12, minute: 30, category: .lunch, items: [
        .custom(name: "Sauté de boeuf teriyaki maison sans sucre ajouté et légumes", kcal: 540, quantity: 1, unit: .unit),
        .ciqual(code: "9104", grams: 180)
      ]),
      SeedMeal(month: 12, day: 9, hour: 16, minute: 30, category: .snack, items: [
        .ciqual(code: "19644", grams: 180),
        .custom(name: "Noix de cajou nature", kcal: 155, quantity: 25, unit: .gram)
      ]),
      SeedMeal(month: 12, day: 9, hour: 20, minute: 0, category: .dinner, items: [
        .ciqual(code: "10021", grams: 170),
        .ciqual(code: "20313", grams: 180),
        .ciqual(code: "9341", grams: 170),
        .ciqual(code: "17270", grams: 10)
      ]),
      
      // 10 décembre
      SeedMeal(month: 12, day: 10, hour: 8, minute: 0, category: .breakfast, items: [
        .ciqual(code: "7425", grams: 75),
        .ciqual(code: "22014", grams: 120),
        .ciqual(code: "13004", grams: 70),
        .ciqual(code: "18071", grams: 100)
      ]),
      SeedMeal(month: 12, day: 10, hour: 12, minute: 35, category: .lunch, items: [
        .ciqual(code: "6211", grams: 155),
        .ciqual(code: "9104", grams: 200),
        .ciqual(code: "20071", grams: 160),
        .ciqual(code: "17270", grams: 10)
      ]),
      SeedMeal(month: 12, day: 10, hour: 16, minute: 25, category: .snack, items: [
        .ciqual(code: "19646", grams: 160),
        .ciqual(code: "31030", grams: 20)
      ]),
      SeedMeal(month: 12, day: 10, hour: 20, minute: 5, category: .dinner, items: [
        .ciqual(code: "36308", grams: 160),
        .ciqual(code: "4102", grams: 200),
        .ciqual(code: "20304", grams: 160),
        .ciqual(code: "12110", grams: 25)
      ]),
      
      // 11 décembre (aujourd'hui - matin)
      SeedMeal(month: 12, day: 11, hour: 8, minute: 15, category: .breakfast, items: [
        .ciqual(code: "32140", grams: 75),
        .ciqual(code: "19644", grams: 180),
        .ciqual(code: "13005", grams: 115),
        .ciqual(code: "18071", grams: 100)
      ])
    ]
    
    for seedMeal in hiroyukiMeals {
      let mealDate = makeDate(
        month: seedMeal.month,
        day: seedMeal.day,
        hour: seedMeal.hour,
        minute: seedMeal.minute
      )
      
      let meal = Meal(
        category: seedMeal.category,
        dateTime: mealDate,
        userID: hiroyukiID
      )
      try await meal.save(on: database)
      let mealID = try meal.requireID()
      
      var foodItemsToSave: [MealFoodItem] = []
      
      for item in seedMeal.items {
        switch item {
        case .ciqual(let code, let grams):
          guard let ciqualFoodID = foodsByCode[code]?.id else { continue }
          foodItemsToSave.append(
            MealFoodItem(
              mealID: mealID,
              foodSource: .ciqual,
              ciqualFoodID: ciqualFoodID,
              quantity: grams,
              quantityUnit: .gram
            )
          )
        case .custom(let name, let kcal, let quantity, let unit):
          foodItemsToSave.append(
            MealFoodItem(
              mealID: mealID,
              foodSource: .custom,
              customName: name,
              customEnergyInKilocalories: kcal,
              quantity: quantity,
              quantityUnit: unit
            )
          )
        }
      }
      
      try await foodItemsToSave.create(on: database)
    }
  }
  
  func revert(on database: any Database) async throws {
    try await User.query(on: database)
      .filter(\.$email ~~ mockEmails)
      .delete()
  }
}
