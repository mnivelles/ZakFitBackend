//
//  NutritionUtils.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 03/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Foundation

enum NutritionUtils {
  
  static func getKilocalories(quantityInGrams: Double,
                              kcalPer100g: Double) -> Double {
    (kcalPer100g * quantityInGrams) / 100
  }
  
  static func getCarbohydrates(quantityInGrams: Double,
                               carbohydratesPer100g: Double) -> Double {
    (carbohydratesPer100g * quantityInGrams) / 100
  }
  
  static func getFat(quantityInGrams: Double,
                     fatPer100g: Double) -> Double {
    (fatPer100g * quantityInGrams) / 100
  }
  
  static func getProteins(quantityInGrams: Double,
                          proteinsPer100g: Double) -> Double {
    (proteinsPer100g * quantityInGrams) / 100
  }
}
