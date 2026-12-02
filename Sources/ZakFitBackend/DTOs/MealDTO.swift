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
