//
//  PromptView.swift
//  Pantry
//
//  Created by Aaron Nguyen on 21/10/2025.
//

import SwiftUI

enum PromptType {
    case info
    case assistant
    case pointsEarned
    case pointsLost
    
    func toBackgroundColor() -> Color {
        switch self {
        case .info:
            return .gray.opacity(0.15)
        case .assistant:
            return .blue.opacity(0.15)
        case .pointsEarned:
            return .green.opacity(0.15)
        case .pointsLost:
            return .red.opacity(0.15)
        }
    }
    
    func toSystemImage() -> String {
        switch self {
        case .info:
            return "info.circle"
        case .assistant:
            return "waveform"
        case .pointsEarned:
            return "arrow.up.right"
        case .pointsLost:
            return "arrow.down.right"
        }
    }
}

struct PromptView: View {
    @State var viewOpacity: Double = 0
    var prompt: String
    var shouldPersist: Bool
    var promptType: PromptType
    @Binding var parentShouldShow: Bool
    
    var body: some View {
        VStack {
            Spacer()
            Label(prompt, systemImage: promptType.toSystemImage())
                .font(.callout)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(promptType.toBackgroundColor(), in: Capsule())
                .padding(.bottom, 24)
                
        }
        .allowsHitTesting(false)  // Ensures taps go to the views behind
        .opacity(viewOpacity)
        .onAppear {
            withAnimation(.easeIn(duration: 0.25)) {
                viewOpacity = 1
            }
            if !shouldPersist {
                Timer.scheduledTimer(withTimeInterval: 5, repeats: false) { _ in
                    withAnimation(.easeOut(duration: 0.25)) {
                        viewOpacity = 0
                        
                        if !shouldPersist {
                            parentShouldShow = false
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    PromptView(viewOpacity: 1, prompt: "+5 points earned", shouldPersist: true, promptType: .pointsEarned, parentShouldShow: .constant(true))
}
