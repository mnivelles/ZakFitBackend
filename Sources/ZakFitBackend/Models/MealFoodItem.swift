//
//  MealFoodItem.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 30/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Fluent
import Vapor

final class MealFoodItem: Model, @unchecked Sendable {
  
  static let schema: String = "meal_food_items"
  
  @ID(key: .id)
  var id: UUID?
  
  @Parent(key: "meal_id")
  var meal: Meal
  
  @Enum(key: "food_source")
  var foodSource: Meal.FoodSource
  
  @OptionalParent(key: "ciqual_food_id")
  var ciqualFood: CiqualFood?

  @OptionalField(key: "custom_name")
  var customName: String?
  
  @OptionalField(key: "custom_energy_in_kilocalories")
  var customEnergyInKilocalories: UInt16?
  
  @Field(key: "quantity")
  var quantity: UInt16
  
  @Enum(key: "quantity_unit")
  var quantityUnit: Meal.QuantityUnit
  
  init() { }
  
  init(
    id: UUID? = nil,
    mealID: Meal.IDValue,
    foodSource: Meal.FoodSource,
    ciqualFoodID: UUID? = nil,
    customName: String? = nil,
    customEnergyInKilocalories: UInt16? = nil,
    quantity: UInt16,
    quantityUnit: Meal.QuantityUnit
  ) {
    self.id = id
    self.$meal.id = mealID
    self.foodSource = foodSource
    self.$ciqualFood.id = ciqualFoodID
    self.customName = customName
    
    self.customEnergyInKilocalories = if let customEnergyInKilocalories,
                                         customEnergyInKilocalories > 0 {
      customEnergyInKilocalories
    } else {
      nil
    }
    
    self.quantity = quantity
    self.quantityUnit = quantityUnit
  }
}

extension MealFoodItem {
  var kilocalories: Double {
    switch foodSource {
    case .ciqual:
      guard let kcalPer100g = ciqualFood?.kilocaloriesPer100g else { return 0 }
      return NutritionUtils.getKilocalories(quantityInGrams: Double(quantity), kcalPer100g: kcalPer100g)
    case .custom:
      return Double(customEnergyInKilocalories ?? 0)
    }
  }
}
