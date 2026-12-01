import SwiftUI

struct EditMealItemView: View {
  typealias OnSave = (MealItem) -> Void
  typealias OnDelete = () -> Void
  fileprivate enum Mode {
    case add, edit
  }
  
  @Environment(\.dismiss) private var dismiss
  
  @State private var mealItem: MealItem
  private let onSaveAction: OnSave
  private let onDeleteAction: OnDelete
  
  private let mode: Mode
  private var isSaveDisabled: Bool {
    false // TODO: Implement
  }
  
  init(
    editing existingMealItem: MealItem? = nil,
    onSave: @escaping OnSave,
    onDelete: @escaping OnDelete
  ) {
    _mealItem = State(initialValue: existingMealItem ?? .newMealItem())
    mode = (existingMealItem == nil) ? .add : .edit
    onSaveAction = onSave
    onDeleteAction = onDelete
  }
  
  var body: some View {
    Form {
      Section {
        TextField(text: $mealItem.name) {
          Text("Item name")
        }
      }
      
      Section {
        LabeledNumberField(title: "Calories (kcal)", value: $mealItem.macros.kcals, format: .number)
        LabeledNumberField(title: "Protein (g)", value: $mealItem.macros.protein, format: .number)
        LabeledNumberField(title: "Carbs (g)", value: $mealItem.macros.carbs, format: .number)
        LabeledNumberField(title: "Fats (g", value: $mealItem.macros.fats, format: .number)
      }
      
      if mode == .edit {
        Section {
          Button(action: onDelete) {
            // TODO: Make destructive
            CardLabel(title: "Delete Meal Item", systemImage: "trash")
          }
        }
      }
    }
    .navigationTitle("Add Meal Item")
    .toolbar {
      Button(mode.saveText, action: onSave)
        .disabled(isSaveDisabled)
    }
  }
  
  private func onSave() {
    onSaveAction(mealItem)
    dismiss()
  }
  
  private func onDelete() {
    // TODO: Confirm
    onDeleteAction()
    dismiss()
  }
}

private extension EditMealItemView.Mode {
  var saveText: String {
    switch self {
    case .add: "Add Meal Item"
    case .edit: "Update Meal Item"
    }
  }
}
