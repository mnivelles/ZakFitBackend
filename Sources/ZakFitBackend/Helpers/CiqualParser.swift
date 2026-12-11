//
//  CiqualParser.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 30/11/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//

import Foundation

enum CiqualParser {
  
  struct Item: Decodable {
    let ciqualCode: String
    let category: String
    let name: String
    let kilocalories: Double?
    let proteins: Double?
    let carbohydrates: Double?
    let fat: Double?
  }
  
  static func loadFoodItems(filename: String = "table_ciqual") -> [Item] {
    guard let url = Bundle.module.url(forResource: filename,
                                      withExtension: "csv") else {
      return []
    }
    
    guard let content = try? String(contentsOf: url,
                                    encoding: .utf8) else {
      return []
    }
    
    return parse(csvString: content)
  }
  
  static func parse(csvString: String) -> [Item] {
    var items: [Item] = []
    
    // Ignorer l'en-tête
    let lines = csvString.components(separatedBy: .newlines).dropFirst()
    
    for line in lines {
      let trimmedLine = line.trimmed
      guard trimmedLine.isNotEmpty else {
        continue
      }
      
      let columns = trimmedLine.components(separatedBy: ";")
      guard columns.count >= 7 else {
        continue
      }
      
      let rawCategory = columns[0].trimmingCharacters(in: .whitespaces)
      let category = rawCategory.isEmpty ? "autre" : rawCategory
      
      let ciqualCode = columns[1].trimmingCharacters(in: .whitespaces)
      let name = columns[2].trimmingCharacters(in: .whitespaces)
      
      let item = Item(
        ciqualCode: ciqualCode,
        category: category,
        name: name,
        kilocalories: parseDouble(from: columns[3]),
        proteins: parseDouble(from: columns[4]),
        carbohydrates: parseDouble(from: columns[5]),
        fat: parseDouble(from: columns[6])
      )
      
      items.append(item)
    }
    
    return items
  }
  
  // 12,34 -> Double = 12.34
  private static func parseDouble(from rawValue: String) -> Double? {
    let cleaned = rawValue
      .trimmingCharacters(in: .whitespaces)
      .replacingOccurrences(of: ",", with: ".")
    
    return Double(cleaned)
  }
}

extension CiqualParser.Item {
  func toModel() -> CiqualFood {
    CiqualFood(
      ciqualCode: ciqualCode,
      name: name,
      category: category,
      kilocaloriesPer100g: kilocalories,
      proteinsPer100g: proteins,
      carbohydratesPer100g: carbohydrates,
      fatPer100g: fat
    )
  }
}
