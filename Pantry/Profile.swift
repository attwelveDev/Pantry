//
//  Profile.swift
//  Pantry
//
//  Created by Aaron Nguyen on 22/10/2025.
//

import SwiftUI
internal import Combine

class Profile: ObservableObject {
    @Published var userStats: UserStats
    @Published var savings: Savings
    
    init(userStats: UserStats, savings: Savings) {
        self.userStats = userStats
        self.savings = savings
    }
}

class UserStats: ObservableObject {
    @Published var level: Level
    @Published var currStreak: Int
    @Published var maxStreak: Int
    
    init(level: Level, currStreak: Int, maxStreak: Int) {
        self.level = level
        self.currStreak = currStreak
        self.maxStreak = maxStreak
    }
}

enum PointsIncrementType: Int {
    case addItem = 5
    case useItem = 10
}

enum PointsDecrementType: Int {
    case wasteItem = -10
}

class Level: ObservableObject {
    @Published var level: Int
    @Published var currPoints: Int
    @Published var maxPoints: Int
    
    init(level: Int, currPoints: Int, maxPoints: Int) {
        self.level = level
        self.currPoints = currPoints
        self.maxPoints = maxPoints
    }
    
    func incrementCurrPoints(incrementType: PointsIncrementType) {
        currPoints += incrementType.rawValue
    }
    
    func decrementCurrPoints(decrementType: PointsDecrementType) {
        currPoints += decrementType.rawValue
    }
}

class Savings: ObservableObject {
    @Published var itemsSaved: Int
    @Published var costSaved: Double
    @Published var co2Ssaved: Double
    @Published var carDistanceSaved: Double
    
    init(itemsSaved: Int, costSaved: Double, co2Ssaved: Double, carDistanceSaved: Double) {
        self.itemsSaved = itemsSaved
        self.costSaved = costSaved
        self.co2Ssaved = co2Ssaved
        self.carDistanceSaved = carDistanceSaved
    }
}
