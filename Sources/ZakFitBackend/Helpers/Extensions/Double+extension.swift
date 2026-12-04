//
//  Double+extension.swift
//  ZakFitBackend
//  
//  Created by Mathieu Nivelles on 03/12/2026.
//  Copyright © 2026 Mathieu Nivelles. All rights reserved.
//  

import Foundation

extension Double {
  
  func roundedToTenth(_ rule: FloatingPointRoundingRule = .toNearestOrAwayFromZero) -> Double {
    (self * 10).rounded(rule) / 10
  }
}
