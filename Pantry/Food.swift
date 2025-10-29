//
//  Food.swift
//  Pantry
//
//  Created by Aaron Nguyen on 21/10/2025.
//

import SwiftUI

struct Food: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var expiryDate: Date
}

struct FoodRow: View {
    let food: Food
    
    let onTap: () -> Void
    
    var body: some View {
        VStack(alignment: .leading) {
            Button(action: onTap) {
                VStack(alignment: .leading) {
                    Text(food.name)
                        .font(.headline)
                    Text("Expires: \(food.expiryDate, style: .date)")
                        .font(.subheadline)
                        .foregroundStyle(dateToColor(food.expiryDate))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
    
    func dateToColor(_ date: Date) -> Color {
        let dateOrder = Calendar.current.compare(date, to: Date(), toGranularity: .day)
        switch dateOrder {
        case .orderedAscending:  // Expired before today
            return .red
        case .orderedSame:  // Expires today
            return .red
        case .orderedDescending:  // Expires after today
            if date <= Date().addingTimeInterval(60 * 60 * 24 * 7) {  // Within 7 days
                return .yellow
            } else {
                return .primary
            }
        }
    }
}
