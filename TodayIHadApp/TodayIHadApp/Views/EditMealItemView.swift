import SwiftUI
import Models

struct EditMealItemView: View {
  typealias OnSave = (MealItem) -> Void
  typealias OnDelete = () -> Void
  fileprivate enum Mode {
    case add, edit
  }
  
  @Environment(\.dismiss) private var dismiss
  
  @State private var mealItem: MealItem
  @State private var isDeleteConfirmationShown = false
  
  private let onSaveAction: OnSave
  private let onDeleteAction: OnDelete
  private let mode: Mode
  private var isSaveDisabled: Bool {
    mealItem.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }
  
  init(
    editing existingMealItem: MealItem? = nil,
    onSave: @escaping OnSave,
    onDelete: @escaping OnDelete
  ) {
    _mealItem = State(initialValue: existingMealItem ?? .init())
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
        LabeledNumberField(title: "Calories (kcal)", value: $mealItem.macros.calories.kcal, format: .number)
        LabeledNumberField(title: "Protein (g)", value: $mealItem.macros.proteins.gram, format: .number)
        LabeledNumberField(title: "Carbs (g)", value: $mealItem.macros.carbs.gram, format: .number)
        LabeledNumberField(title: "Fats (g)", value: $mealItem.macros.fats.gram, format: .number)
      }
      
      if mode == .edit {
        Section {
          Button(role: .destructive) {
            isDeleteConfirmationShown = true
          } label: {
            CardLabel(title: "Delete Meal Item", systemImage: "trash")
          }
          .confirmationDialog(
            "Delete Meal Item",
            isPresented: $isDeleteConfirmationShown,
            titleVisibility: .visible
          ) {
            Button("Delete", role: .destructive, action: onDelete)
            Button("Cancel", role: .cancel) {}
          }
        }
      }
    }
    .navigationTitle(mode.titleText)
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
  var titleText: String {
    switch self {
    case .add: "Add Meal Item"
    case .edit: "Update Meal Item"
    }
  }
  var saveText: String {
    "Save"
  }
}
