import SwiftUI

struct EditMealView: View {
  fileprivate enum Mode {
    case add, edit
  }
  
  @Environment(Store.self) private var store
  @Environment(\.dismiss) private var dismiss
  
  @State private var meal: Meal
  @State private var isDeleteConfirmationShown = false
  
  private let mode: Mode
  private var isSaveDisabled: Bool {
    meal.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }
  
  /// - Parameter existingMeal: Pass nil to create a new meal, or an existing meal to edit it.
  init(editing existingMeal: Meal? = nil) {
    _meal = State(initialValue: existingMeal ?? .newMeal())
    mode = (existingMeal == nil) ? .add : .edit
  }
  
  var body: some View {
    Form {
      Section {
        TextField(text: $meal.name) {
          Text("Meal Name")
        }
        DatePicker("Date", selection: $meal.date, displayedComponents: .date)
        DatePicker("Time", selection: $meal.date, displayedComponents: .hourAndMinute)
      }
      
      Section("Totals") {
        MacrosSummaryView(macros: meal.totalMacros)
      }
      
      Section {
        NavigationLink {
          EditMealItemView(onSave: onSaveMealItem(_:)) {}
        } label: {
          CardLabel(title: "Add Meal Item", systemImage: "plus.circle")
            .foregroundStyle(.tint)
        }
        
        if mode == .edit {
          Button(role: .destructive) {
            isDeleteConfirmationShown = true
          } label: {
            CardLabel(title: "Delete Meal", systemImage: "trash")
          }
          .confirmationDialog(
            "Delete Meal",
            isPresented: $isDeleteConfirmationShown,
            titleVisibility: .visible
          ) {
            Button("Delete", role: .destructive, action: onDelete)
            Button("Cancel", role: .cancel) {}
          }
        }
      }
      
      Section("Items") {
        List {
          ForEach(meal.mealItems) { mealItem in
            NavigationLink {
              EditMealItemView(editing: mealItem, onSave: onSaveMealItem(_:)) {
                onDeleteMealItem(mealItem)
              }
            } label: {
              MealItemView(mealItem: mealItem)
            }
          }
          .onDelete {
            meal.mealItems.remove(atOffsets: $0)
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
    store.save(meal, manager: HealthKitManager())
    dismiss()
  }
  
  private func onDelete() {
    store.delete(meal, manager: HealthKitManager())
    dismiss()
  }
  
  private func onSaveMealItem(_ mealItem: MealItem) {
    if let index = meal.mealItems.indexOf(mealItem) {
      meal.mealItems[index].name = mealItem.name
      meal.mealItems[index].macros = mealItem.macros
    } else {
      meal.mealItems.append(mealItem)
    }
  }
  
  private func onDeleteMealItem(_ mealItem: MealItem) {
    guard let index = meal.mealItems.indexOf(mealItem) else { return }
    meal.mealItems.remove(at: index)
  }
}

struct MealItemView: View {
  let mealItem: MealItem
  
  var body: some View {
    VStack(alignment: .leading) {
      Text(mealItem.name)
        .font(.headline)
      Spacer()
      MacrosSummaryView(macros: mealItem.macros)
    }
  }
}

private extension EditMealView.Mode {
  var titleText: String {
    switch self {
    case .add: "Add Meal"
    case .edit: "Edit Meal"
    }
  }
  var saveText: String {
    "Save"
  }
}
