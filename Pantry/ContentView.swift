//
//  ContentView.swift
//  Pantry
//
//  Created by Aaron Nguyen on 14/10/2025.
//

import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var profile: Profile = dummyProfile
    
    @State private var isScanning: Bool = false
    @State private var showScanErrorAlert: Bool = false
    @State private var isFetchingProduct: Bool = false
    
    @State private var showingAddItemSheet: Bool = false
    
    @State private var foodList: [Food] = [
        Food(name: "Eggs", expiryDate: Date().addingTimeInterval(-60 * 60 * 24 * 3)),
        Food(name: "Chicken thighs", expiryDate: Date().addingTimeInterval(60 * 60 * 24 * 2)),
        Food(name: "Apple juice", expiryDate: Date().addingTimeInterval(60 * 60 * 24 * 7)),
        Food(name: "Lettuce", expiryDate: Date().addingTimeInterval(60 * 60 * 24 * 9)),
        Food(name: "Mozzarella cheese", expiryDate: Date().addingTimeInterval(60 * 60 * 24 * 20))
    ]
    @State private var foodItemSelected: Food? = nil

    @State private var foodItem: Food = Food(name: "", expiryDate: Date())
    
    @State private var showingEditItemSheet: Bool = false
    @State private var editingIndex: Int? = nil
    @State private var selectedEditMarkButton: MarkType? = nil
    
    @ObservedObject private var speechToItem = SpeechToItem()
    @State private var shouldSpeak: Bool = false
    @State private var voiceOpacityPulsing: Bool = false
    @State private var shouldShowVoiceError: Bool = false
    
    @State private var shouldShowPointGain: Bool = false
    @State private var shouldShowPointLoss: Bool = false
    @State private var pointGain: Int = 0
    @State private var pointLoss: Int = 0
    
    var body: some View {
        TabView {
            Tab("MyKitchen", systemImage: "refrigerator") {
                NavigationStack {
                    VStack {
                        if foodList.isEmpty {
                            ContentUnavailableView {
                                Label("No Items", systemImage: "cart")
                            } description: {
                                Text("Add a food item.")
                            }
                        } else {
                            List() {
                                ForEach(foodList.sorted {$0.expiryDate < $1.expiryDate}, id: \.self) { food in
                                    FoodRow(food: food) {
                                        foodItem = food
                                        showingEditItemSheet = true
                                        editingIndex = nil
                                    }
                                    .swipeActions {
                                        Button(role: .destructive) {
                                            deleteFood(food)
                                            incrementPoints(incrementType: .useItem)
                                        } label: {
                                            Label("Consumed", systemImage: "fork.knife")
                                        }
                                        .tint(.green)
                                        
                                        Button(role: .destructive) {
                                            deleteFood(food)
                                            decrementPoints(decrementType: .wasteItem)
                                        } label: {
                                            Label("Wasted", systemImage: "trash")
                                        }
                                        .tint(.red)
                                    }
                                }
                            }
                        }
                    }
                    .navigationTitle("MyKitchen")
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button {
                                isScanning = true
                            } label: {
                                Label("Scan Item", systemImage: "barcode.viewfinder")
                            }
                            .fullScreenCover(isPresented: $isScanning) {
                                ZStack {
                                    BarcodeScannerView(onScannedBarcode: { payload in
                                        isScanning = false
                                        
                                        // Try to get payload string from barcode scan result
                                        guard let barcodeString = payload else {
                                            showScanErrorAlert = true
                                            showingAddItemSheet = true
                                            foodItem = Food(name: "", expiryDate: Date())
                                            return
                                        }
                                        
                                        // If received payload string, try to fetch against API
                                        isFetchingProduct = true
                                        fetchProduct(barcode: barcodeString) { name in
                                            isFetchingProduct = false
                                            showingAddItemSheet = true
                                            
                                            // Try to get product name from API response
                                            guard let productName = name else {
                                                showScanErrorAlert = true
                                                foodItem = Food(name: "", expiryDate: Date())
                                                return
                                            }
                                            
                                            // Successfully fetched product name, display add item sheet with name
                                            foodItem = Food(name: productName, expiryDate: Date())
                                        }
                                    })
                                    .ignoresSafeArea()
                                    .overlay(alignment: .topLeading) {
                                        Button {
                                            isScanning = false
                                        } label: {
                                            Image(systemName: "xmark")
                                                .foregroundStyle(.white)
                                                .padding(10)
                                                .background(.ultraThinMaterial, in: Circle())
                                        }
                                        .padding(16)
                                    }
                                    .interactiveDismissDisabled()
                                    
                                    // Subtle overlay prompt
                                    PromptView(prompt: "To add an item, tap on its barcode.", shouldPersist: true, promptType: .info, parentShouldShow: $isScanning)
                                }
                            }
                        }
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button {
                                if !speechToItem.isProcessing {
                                    speechToItem.start()
                                }
                            } label: {
                                Label("Voice Add", systemImage: "microphone")
                            }
                        }
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button {
                                // Show the add food item sheet
                                showingAddItemSheet = true
                            } label: {
                                Label("Add Item", systemImage: "plus")
                            }
                        }
                    }
                }
                .sheet(isPresented: $showingAddItemSheet) {
                    ZStack {
                        ItemSheetView(itemSheetType: .add, foodItem: $foodItem, selectedEditMarkButton: $selectedEditMarkButton) { newFood in
                            foodList.append(newFood)
                            
                            if shouldSpeak {
                                speakAloudFood(newFood, pointsChange: PointsIncrementType.addItem.rawValue)
                            }
                            
                            incrementPoints(incrementType: .addItem)
                            
                            foodItem = Food(name: "", expiryDate: Date())
                        }
                        .onDisappear {
                            shouldSpeak = false
                        }
                        
                        if shouldShowVoiceError {
                            PromptView(prompt: foodItem.name.isEmpty ? "Sorry, I didn't quite get that." : "Sorry, I didn't get the expiry date.", shouldPersist: false, promptType: .assistant, parentShouldShow: $shouldShowVoiceError)
                        }
                        
                        if showScanErrorAlert {
                            PromptView(prompt: "Could not fetch item details.", shouldPersist: false, promptType: .info, parentShouldShow: $showScanErrorAlert)
                        }
                    }
                }
                .sheet(isPresented: $showingEditItemSheet) {
                    ItemSheetView(itemSheetType: .edit, foodItem: $foodItem, selectedEditMarkButton: $selectedEditMarkButton) { updatedFood in
                        if let selectedEditMarkButton = selectedEditMarkButton {
                            if selectedEditMarkButton == .wasted {
                                deleteFood(updatedFood)
                                decrementPoints(decrementType: .wasteItem)
                            } else if selectedEditMarkButton == .consumed {
                                deleteFood(updatedFood)
                                incrementPoints(incrementType: .useItem)
                            }
                            
                            return
                        }
                        
                        if let originalIndex = foodList.firstIndex(where: { $0.id == updatedFood.id }) {
                            foodList[originalIndex] = updatedFood
                        }
                    }
                    .onDisappear {
                        foodItem = Food(name: "", expiryDate: Date())
                        selectedEditMarkButton = nil
                    }
                }
                .overlay {
                    ZStack {
                        if isFetchingProduct {
                            Color.black.opacity(0.5).ignoresSafeArea()
                            ProgressView("Fetching item...")
                                .padding()
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                        }
                        
                        // TODO: add prompt manager/queue
                        
                        if shouldShowPointGain {
                            PromptView(prompt: "You earned \(pointGain) points!", shouldPersist: false, promptType: .pointsEarned, parentShouldShow: $shouldShowPointGain)
                        }
                        
                        if shouldShowPointLoss {
                            PromptView(prompt: "You lost \(-pointLoss) points!", shouldPersist: false, promptType: .pointsLost, parentShouldShow: $shouldShowPointLoss)
                        }
                        
                        if speechToItem.isProcessing {
                            PromptView(prompt: "Say 'Add [item] expires [date].'\nTap anywhere to finish.", shouldPersist: true, promptType: .assistant, parentShouldShow: $speechToItem.isProcessing)
                        }
                    }
                }
            }
            Tab("Profile", systemImage: "person") {
                ProfileView(level: profile.userStats.level, userStats: profile.userStats, savings: profile.savings)
            }
        }
        .disabled(speechToItem.isProcessing)
        .overlay {
            if speechToItem.isProcessing {
                // Full-screen tap catcher
                ZStack {
                    Color.blue
                        .ignoresSafeArea()
                        .contentShape(Rectangle())  // Ensure the clear area is hittable
                        .opacity(voiceOpacityPulsing ? 0.075 : 0.175)
                        .onAppear {
                            withAnimation(.easeInOut(duration: 1.25).repeatForever(autoreverses: true)) {
                                voiceOpacityPulsing.toggle()
                            }
                        }
                        .onTapGesture {
                            speechToItem.stop()
                            if speechToItem.recognisedFoodItem != nil && speechToItem.recognisedExpiryDate != nil {
                                let food = Food(name: speechToItem.recognisedFoodItem!, expiryDate: speechToItem.recognisedExpiryDate!)
                                foodList.append(food)
                                incrementPoints(incrementType: .addItem)
                                speakAloudFood(food, pointsChange: PointsIncrementType.addItem.rawValue)
                            } else {
                                shouldShowVoiceError = true
                                showingAddItemSheet = true
                                shouldSpeak = true
                                foodItem = Food(name: speechToItem.recognisedFoodItem ?? "", expiryDate: speechToItem.recognisedExpiryDate ?? Date())
                            }
                        }
                }
            }
        }
    }
    
    private func incrementPoints(incrementType: PointsIncrementType) {
        playSuccessEffect()
        
        pointGain = incrementType.rawValue
        shouldShowPointGain = true
        profile.userStats.level.incrementCurrPoints(incrementType: incrementType)
    }
    
    private func decrementPoints(decrementType: PointsDecrementType) {
        playFailureEffect()
        
        pointLoss = decrementType.rawValue
        shouldShowPointLoss = true
        profile.userStats.level.decrementCurrPoints(decrementType: decrementType)
    }
    
    private func deleteFood(_ food: Food) {
        foodList.removeAll { $0.id == food.id }
    }
}

#Preview {
    ContentView()
}
