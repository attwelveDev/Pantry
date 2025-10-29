//
//  ProfileView.swift
//  Pantry
//
//  Created by Aaron Nguyen on 21/10/2025.
//

import SwiftUI

let dummyProfile = Profile(userStats: UserStats(level: Level(level: 3, currPoints: 5, maxPoints: 150), currStreak: 16, maxStreak: 45), savings: Savings(itemsSaved: 4, costSaved: 31.5, co2Ssaved: 3.1, carDistanceSaved: 8.2))

struct ProfileView: View {
    @ObservedObject var level: Level
    @ObservedObject var userStats: UserStats
    @ObservedObject var savings: Savings
    
    var body: some View {
        NavigationStack {
            ScrollView {
                Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 16) {
                    CardView(imageName: "hand.wave", title: "Welcome back!", description: "Your fridge has been keeping things chill! 😎", largeText: "", smallText: "", colour: .yellow)
                        .gridCellColumns(2)
                    
                    
                    GridSectionHeading(heading: "Your Stats")
                    GridRow {
                        CardView(imageName: "star.hexagon", title: "Level", description: "You are at", largeText: String(level.level), smallText: "", colour: .blue)
                        CardView(imageName: "star", title: "Points", description: "You have", largeText: String(level.currPoints), smallText: "/ \(level.maxPoints)", colour: .cyan)
                    }
                    GridRow {
                        CardView(imageName: "flame", title: "Daily Streak", description: "You have a streak of", largeText: String(userStats.currStreak), smallText: "days", colour: .orange)
                        CardView(imageName: "calendar", title: "Max Streak", description: "Your max streak is", largeText: String(userStats.maxStreak), smallText: "days", colour: .yellow)
                    }
                    
                    GridSectionHeading(heading: "Weekly Savings")
                    GridRow {
                        CardView(imageName: "trash.slash", title: "Less Waste", description: "You've saved", largeText: String(savings.itemsSaved), smallText: "food items", colour: .indigo)
                        CardView(imageName: "dollarsign", title: "Cost Savings", description: "That's about", largeText: "$\(savings.costSaved)", smallText: "saved", colour: .purple)
                    }
                    GridRow {
                        CardView(imageName: "carbon.dioxide.cloud", title: "Less CO₂", description: "And is about", largeText: String(savings.co2Ssaved), smallText: "kg of CO₂", colour: .green)
                        CardView(imageName: "car", title: "Emissions", description: "The same as driving", largeText: String(savings.carDistanceSaved), smallText: "km", colour: .mint)
                    }
                    
                    GridSectionHeading(heading: "Daily Fun Fact")
                    CardView(imageName: "refrigerator", title: "Did you know?", description: "You can freeze milk to extend its shelf life, and you can defrost it in the fridge later 🥛❄️", largeText: "", smallText: "", colour: .teal)
                        .gridCellColumns(2)
                }
                .padding()
            }
            .navigationTitle("Profile")
        }
    }
}

private struct GridSectionHeading: View {
    var heading: String
    
    var body: some View {
        Text(heading)
            .font(.title2)
            .fontWeight(.semibold)
            .padding(.top, 8)
    }
}

//#Preview {
//    ProfileView(profile: .constant(dummyProfile))
//}

// arrow.3.triangle.path
