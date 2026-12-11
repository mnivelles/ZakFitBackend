//
//  MealDTO.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 01/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

struct MealInput: Content, Validatable {
  let category: Meal.Category
  let dateTime: Date
  let ciqualFoods: [MealInput.CiqualFoodItem]
  let customFoods: [MealInput.CustomFoodItem]
  
  static func validations(_ validations: inout Validations) {
    validations.add("dateTime",
                    as: Date.self,
                    is: Constraints.Meal.DateTime.validator)
    validations.add(each: "ciqualFoods") { _, itemValidations in
      MealInput.CiqualFoodItem.validations(&itemValidations)
    }
    
    validations.add(each: "customFoods") { _, itemValidations in
      MealInput.CustomFoodItem.validations(&itemValidations)
    }
  }
  
  struct CiqualFoodItem: Codable, Validatable {
    let ciqualFoodID: UUID
    let quantityInGrams: UInt16
    
    static func validations(_ validations: inout Validations) {
      validations.add("quantityInGrams",
                      as: UInt16.self,
                      is: Constraints.Meal.Food.QuantityInGrams.validator)
    }
  }
  
  struct CustomFoodItem: Codable, Validatable {
    let name: String
    var quantityUnit: Meal.QuantityUnit
    var quantityInGrams: UInt16
    var quantityInUnit: UInt16
    var energyInKilocalories: UInt16?
    
    static func validations(_ validations: inout Validations) {
      validations.add("name",
                      as: String.self,
                      is: Constraints.Meal.Food.Name.validator)
      validations.add("quantityInGrams",
                      as: UInt16.self,
                      is: Constraints.Meal.Food.QuantityInGrams.validator)
      validations.add("quantityInUnit",
                      as: UInt16.self,
                      is: Constraints.Meal.Food.QuantityInUnit.validator)
      validations.add("energyInKilocalories",
                      as: UInt16.self,
                      is: Constraints.Meal.Food.EnergyInKilocalories.validator,
                      required: false)
    }
  }
}

extension MealInput {
  func toModel(userID: User.IDValue) -> Meal {
    Meal(category: category,
         dateTime: dateTime,
         userID: userID)
  }
}
 
extension MealInput.CiqualFoodItem {
  func toModel(mealID: Meal.IDValue) -> MealFoodItem {
    MealFoodItem(
      mealID: mealID,
      foodSource: .ciqual,
      ciqualFoodID: ciqualFoodID,
      quantity: quantityInGrams,
      quantityUnit: .gram
    )
  }
}

extension MealInput.CustomFoodItem {
  func toModel(mealID: Meal.IDValue) -> MealFoodItem {
    let quantity = quantityUnit == .gram ? quantityInGrams : quantityInUnit
    return MealFoodItem(
      mealID: mealID,
      foodSource: .custom,
      customName: name,
      customEnergyInKilocalories: energyInKilocalories,
      quantity: quantity,
      quantityUnit: quantityUnit
    )
  }
}

struct MealOutput: Content {
  let id: UUID
  let category: Meal.Category
  let dateTime: Date
  let ciqualFoods: [MealOutput.CiqualFoodItem]
  let customFoods: [MealOutput.CustomFoodItem]
  
  struct CiqualFoodItem: Codable {
    let id: UUID
    let ciqualFoodID: UUID
    let ciqualCode: String
    let name: String
    let category: String
    let quantityInGrams: UInt16
    let kilocaloriesPer100g: Double?
    let proteinsPer100g: Double?
    let carbohydratesPer100g: Double?
    let fatPer100g: Double?
  }
  
  struct CustomFoodItem: Codable {
    let id: UUID
    let name: String
    let energyInKilocalories: UInt16?
    let quantityUnit: Meal.QuantityUnit
    let quantity: UInt16
  }
}

extension MealOutput {
  init(meal: Meal,
       ciqualFoods: [MealOutput.CiqualFoodItem],
       customFoods: [MealOutput.CustomFoodItem]) throws {
    self.id = try meal.requireID()
    self.category = meal.category
    self.dateTime = meal.dateTime
    self.ciqualFoods = ciqualFoods
    self.customFoods = customFoods
  }
}

extension MealOutput.CiqualFoodItem {
  init(_ food: MealFoodItem) throws {
    guard let ciqualFood = food.ciqualFood else {
      throw Abort(.badRequest)
    }
    
    self.id = try food.requireID()
    self.ciqualFoodID = try ciqualFood.requireID()
    self.ciqualCode = ciqualFood.ciqualCode
    self.name = ciqualFood.name
    self.category = ciqualFood.category
    self.quantityInGrams = food.quantity
    self.kilocaloriesPer100g = ciqualFood.kilocaloriesPer100g
    self.proteinsPer100g = ciqualFood.proteinsPer100g
    self.carbohydratesPer100g = ciqualFood.carbohydratesPer100g
    self.fatPer100g = ciqualFood.fatPer100g
  }
}

extension MealOutput.CustomFoodItem {
  init(_ food: MealFoodItem) throws {
    self.id = try food.requireID()
    self.name = food.customName ?? "[missing name]"
    self.energyInKilocalories = food.customEnergyInKilocalories
    self.quantityUnit = food.quantityUnit
    self.quantity = food.quantity
  }
}

struct DayMealSummaryOutput: Content {
  let date: Date
  let mealCount: UInt16
  let kilocalories: UInt16
  let carbohydrates: Double
  let fat: Double
  let proteins: Double
}

extension DayMealSummaryOutput {
  init(date dayDate: Date, meals: [Meal]) throws {
    let mealSummaries = try meals.map { try MealSummaryOutput(meal: $0) }
    
    let totalKilocalories = mealSummaries.reduce(0) { $0 + $1.kilocalories }
    let totalCarbohydrates = mealSummaries.reduce(0.0) { $0 + $1.carbohydrates }
    let totalFat = mealSummaries.reduce(0.0) { $0 + $1.fat }
    let totalProteins = mealSummaries.reduce(0.0) { $0 + $1.proteins }
    
    self.date = dayDate
    self.mealCount = UInt16(mealSummaries.count)
    self.kilocalories = totalKilocalories
    self.carbohydrates = totalCarbohydrates.roundedToTenth(.up)
    self.fat = totalFat.roundedToTenth(.up)
    self.proteins = totalProteins.roundedToTenth(.up)
  }
}

struct MealSummaryOutput: Content {
  let id: UUID
  let dateTime: Date
  let category: Meal.Category
  let kilocalories: UInt16
  let carbohydrates: Double
  let fat: Double
  let proteins: Double
}

extension MealSummaryOutput {
  init(meal: Meal) throws {
    var tempKilocalories: Double = 0
    var tempCarbohydrates: Double = 0
    var tempFat: Double = 0
    var tempProteins: Double = 0
    
    for item in meal.foodItems {
      switch item.foodSource {
      case .ciqual:
        guard let food = item.ciqualFood else {
          continue
        }
        
        if let kilocaloriesPer100g = food.kilocaloriesPer100g {
          tempKilocalories += NutritionUtils.getKilocalories(
            quantityInGrams: Double(item.quantity),
            kcalPer100g: kilocaloriesPer100g
          )
        }
        
        if let carbohydratesPer100g = food.carbohydratesPer100g {
          tempCarbohydrates += NutritionUtils.getCarbohydrates(
            quantityInGrams: Double(item.quantity),
            carbohydratesPer100g: carbohydratesPer100g
          )
        }
        
        if let fatPer100g = food.fatPer100g {
          tempFat += NutritionUtils.getFat(
            quantityInGrams: Double(item.quantity),
            fatPer100g: fatPer100g
          )
        }
        
        if let proteinsPer100g = food.proteinsPer100g {
          tempProteins += NutritionUtils.getProteins(
            quantityInGrams: Double(item.quantity),
            proteinsPer100g: proteinsPer100g
          )
        }
      case .custom:
        tempKilocalories += Double(item.customEnergyInKilocalories ?? 0)
      }
    }
    
    self.id = try meal.requireID()
    self.dateTime = meal.dateTime
    self.category = meal.category
    self.kilocalories = tempKilocalories < Double(UInt16.max) ? UInt16(tempKilocalories.rounded(.up)) : 0
    self.carbohydrates = tempCarbohydrates.roundedToTenth(.up)
    self.fat = tempFat.roundedToTenth(.up)
    self.proteins = tempProteins.roundedToTenth(.up)
  }
}

struct MealFoodItemsOutput: Content {
  let ciqualItems: [CiqualMealFoodItemOutput]
  let customItems: [CustomMealFoodItemOutput]
  
  struct CiqualMealFoodItemOutput: Content {
    let id: UUID
    let name: String
    let category: String
    let quantityInGrams: UInt16
    let kilocalories: UInt16
    let carbohydrates: Double
    let fat: Double
    let proteins: Double
  }
  
  struct CustomMealFoodItemOutput: Content {
    let id: UUID
    let name: String
    let quantity: UInt16
    let quantityUnit: Meal.QuantityUnit
    let kilocalories: UInt16
  }
}

extension MealFoodItemsOutput {
  init(meal: Meal) throws {
    var ciqualList: [MealFoodItemsOutput.CiqualMealFoodItemOutput] = []
    var customList: [MealFoodItemsOutput.CustomMealFoodItemOutput] = []
    
    for item in meal.foodItems {
      let itemID = try item.requireID()
      
      switch item.foodSource {
      case .ciqual:
        guard let food = item.ciqualFood else {
          continue
        }
        
        let quantityDouble = Double(item.quantity)
        
        let rawKcal = food.kilocaloriesPer100g.map {
          NutritionUtils.getKilocalories(quantityInGrams: quantityDouble, kcalPer100g: $0)
        } ?? 0
        
        let rawCarbs = food.carbohydratesPer100g.map {
          NutritionUtils.getCarbohydrates(quantityInGrams: quantityDouble, carbohydratesPer100g: $0)
        } ?? 0
        
        let rawFat = food.fatPer100g.map {
          NutritionUtils.getFat(quantityInGrams: quantityDouble, fatPer100g: $0)
        } ?? 0
        
        let rawProteins = food.proteinsPer100g.map {
          NutritionUtils.getProteins(quantityInGrams: quantityDouble, proteinsPer100g: $0)
        } ?? 0
        
        let kcal = rawKcal < Double(UInt16.max) ? UInt16(rawKcal.rounded(.up)) : 0
        
        ciqualList.append(
          CiqualMealFoodItemOutput(
            id: itemID,
            name: food.name,
            category: food.category,
            quantityInGrams: item.quantity,
            kilocalories: kcal,
            carbohydrates: rawCarbs.roundedToTenth(.up),
            fat: rawFat.roundedToTenth(.up),
            proteins: rawProteins.roundedToTenth(.up)
          )
        )
        
      case .custom:
        customList.append(
          CustomMealFoodItemOutput(
            id: itemID,
            name: item.customName ?? "[missing name]",
            quantity: item.quantity,
            quantityUnit: item.quantityUnit,
            kilocalories: item.customEnergyInKilocalories ?? 0
          )
        )
      }
    }
    
    self.ciqualItems = ciqualList
    self.customItems = customList
  }
}
