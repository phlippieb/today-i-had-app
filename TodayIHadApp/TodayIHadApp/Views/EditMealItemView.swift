import SwiftUI
import Models

// TODO: UI:
// use colored dots to the left of each macro label throughout app (same colors as lines view)
// also for macro summary views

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
  
  enum Field: CaseIterable, Hashable {
    case mealName, calories, proteins, carbs, fats
  }
  
  @FocusState private var focused: Field?
  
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
        .focused($focused, equals: .mealName)
      }
      
      Section {
        NumberFieldRow(
          title: "Calories (kcal)",
          value: $mealItem.macros.calories.kcal,
          field: Field.calories,
          focused: $focused,
          format: .number.precision(.fractionLength(1))
        )
        NumberFieldRow(
          title: "Proteins (g)",
          value: $mealItem.macros.proteins.gram,
          field: Field.proteins,
          focused: $focused,
          format: .number.precision(.fractionLength(1))
        )
        NumberFieldRow(
          title: "Carbs (g)",
          value: $mealItem.macros.carbs.gram,
          field: Field.carbs,
          focused: $focused,
          format: .number.precision(.fractionLength(1))
        )
        NumberFieldRow(
          title: "Fats (g)",
          value: $mealItem.macros.fats.gram,
          field: Field.fats,
          focused: $focused,
          format: .number.precision(.fractionLength(1))
        )
      } header: {
        HStack {
          Image(for: .macros)
          Text("Macros")
        }
      }
      
      if mode == .edit {
        Section {
          Button(role: .destructive) {
            isDeleteConfirmationShown = true
          } label: {
            CardLabel(title: "Delete Meal Item", usecase: .delete)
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
    .toolbar { FormKeyboardToolbar(focused: $focused) }
  }
  
  private func onSave() {
    onSaveAction(mealItem)
    dismiss()
  }
  
  private func onDelete() {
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
