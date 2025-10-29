//
//  ItemSheetView.swift
//  Pantry
//
//  Created by Aaron Nguyen on 16/10/2025.
//

import SwiftUI
import AVFoundation

enum ItemSheetType {
    case add
    case edit
    
    func toTitle() -> String {
        switch self {
        case .add:
            return "Add Item"
        case .edit:
            return "Edit Item"
        }
    }
}

enum MarkType: String {
    case wasted = "Mark Wasted"
    case consumed = "Mark Consumed"
}

struct ItemSheetView: View {
    @Environment(\.dismiss) var dismiss
    
//    var title: String
    var itemSheetType: ItemSheetType
    @Binding var foodItem: Food
    @Binding var selectedEditMarkButton: MarkType?
    var onSubmit: (Food) -> Void
    
    var body: some View {
        NavigationStack {
            VStack {
                Form {
                    Section {
                        TextField("Food item name", text: $foodItem.name)
                        DatePicker("Expiry date", selection: $foodItem.expiryDate, displayedComponents: [.date])
                    }
                    if itemSheetType == .edit {
                        Section {
                            HStack(spacing: 8) {
                                SelectButton(title: MarkType.wasted.rawValue, isSelected: selectedEditMarkButton == .wasted) {
                                    // If selected button is this button, then unselect, otherwise change selection to this button
                                    selectedEditMarkButton = selectedEditMarkButton == .wasted ? nil : .wasted
                                }
                                SelectButton(title: MarkType.consumed.rawValue, isSelected: selectedEditMarkButton == .consumed) {
                                    // If selected button is this button, then unselect, otherwise change selection to this button
                                    selectedEditMarkButton = selectedEditMarkButton == .consumed ? nil : .consumed
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
                
            }
            .navigationTitle(itemSheetType.toTitle())
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Label("Cancel", systemImage: "xmark")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        // Ensure name isn't empty
                        foodItem.name = $foodItem.name.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !foodItem.name.isEmpty else { return }
                        
                        onSubmit(foodItem)

                        dismiss()
                    } label: {
                        Label("OK", systemImage: "checkmark")
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .presentationDetents([.medium])
        }
    }
}

struct SelectButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)  // ensures each button takes up equal width
                .background(isSelected ? Color.accentColor : Color.secondary)
                .foregroundColor(isSelected ? Color.white : Color.primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
