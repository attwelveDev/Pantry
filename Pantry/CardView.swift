//
//  CardView.swift
//  Pantry
//
//  Created by Aaron Nguyen on 21/10/2025.
//

import SwiftUI

struct CardView: View {
    let imageName: String
    let title: String
    let description: String
    let largeText: String
    let smallText: String
    let colour: Color

    var body: some View {
        VStack(alignment: .leading) {
            HStack(spacing: 6) {
                Image(systemName: imageName)
                    .font(.title2)
                    .foregroundStyle(colour)
                    .frame(width: 28, height: 28)
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(colour)
            }
            
            Text(description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 2)
            
            // Only display "highlighted stat" text if at least one of them has been provided
            if !largeText.isEmpty || !smallText.isEmpty {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(largeText)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(colour)
                    Text(smallText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(.primary.opacity(0.06))
        }
    }
}

#Preview {
    CardView(imageName: "star", title: "Points", description: "You have", largeText: "95", smallText: "/ 250", colour: .green)
}
