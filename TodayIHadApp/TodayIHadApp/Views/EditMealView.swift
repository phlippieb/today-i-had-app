import SwiftUI
import Models

// TODO: Bug: time field is sometimes not pre-populated with current time

// TODO: Focus name field on appear in add mode; same for edit item view

// TODO: Idea: use view navigation title as name text field?

// TODO: Show as sheet, not pushed to stack? would then want to confirm on pull down after edits, not just dismiss and discard (unless empty for add)

// TODO: Idea: more compact view using above:
// - nav title = meal name, editable
// - not a Form
// - date and time pickers side-by-side below name
// - instead of full macro summary view, a compact pill-based percent summary next to date/time
// - most of screen is meal items list
// - items are more compact: just name + macro percent pills; no disclosure indicator
// - not sure where to put delete button; maybe in toolbar (probably not a frequently-used feature from this screen; easier from list views)
// - toolbar could have other options, like duplicate, duplicate in today (if not in today); same options when long-pressing in list
// - different layout for single-item vs multi-item:
//   - single-item: edit macros directly here
//   - multi-item: list items
// - or:
//   - always edit items inline, remove EditMealItemView, but
//   - single-item meals: no name field (only meal has name); "add meal item" below the item
//   - on tap "add meal item: first item gets a visible name field with meal name; second item added and name focused
// - or some variation thereof, eg start with single item name focused + bind to meal name in title; become separately editable after adding second item, but keep meal name seeded as first item
// - compact vs inline editing: maybe expand/collapse + focus textfield on tap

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
  
  private enum Field: CaseIterable {
    case mealName
  }
  
  @FocusState private var focused: Field?
  
  /// - Parameter existingMeal: Pass nil to create a new meal, or an existing meal to edit it.
  init(editing existingMeal: Meal? = nil) {
    _meal = State(initialValue: existingMeal ?? .init())
    mode = (existingMeal == nil) ? .add : .edit
  }
  
  var body: some View {
    Form {
      detailsSection()
      mealsListSection()
      macrosSummarySection()
      if mode == .edit {
        deleteSection()
      }
    }
    .navigationTitle(mode.titleText)
    .toolbar {
      Button(mode.saveText, action: onSave)
        .disabled(isSaveDisabled)
    }
    .toolbar { FormKeyboardToolbar(focused: $focused) }
  }
  
  private func detailsSection() -> some View {
    Section {
      TextFieldRow(
        title: "Meal Name",
        field: Field.mealName,
        focused: $focused,
        text: $meal.name
      )
      DatePicker("Date", selection: $meal.date, displayedComponents: .date)
      DatePicker("Time", selection: $meal.date, displayedComponents: .hourAndMinute)
    }
  }
  
  private func mealsListSection() -> some View {
    Section {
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
      NavigationLink {
        EditMealItemView(onSave: onSaveMealItem(_:)) {}
      } label: {
        CardLabel(title: "Add Meal Item", usecase: .add)
          .foregroundStyle(.tint)
      }
    } header: {
      HStack {
        Image(for: .mealItemsList)
        Text("Items")
      }
    }
  }
  
  private func macrosSummarySection() -> some View {
    Section {
      MacrosSummaryView(macros: meal.macrosTotal)
    } header: {
      HStack {
        Image(for: .macros)
        Text("Macro Totals")
      }
    }
  }
  
  private func deleteSection() -> some View {
    Section {
      Button(role: .destructive) {
        isDeleteConfirmationShown = true
      } label: {
        CardLabel(title: "Delete Meal", usecase: .delete)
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
  
  private func onSave() {
    store.save(meal)
    dismiss()
  }
  
  private func onDelete() {
    store.delete(meal)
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
      LabeledContent("Calories (kcal)") {
        Text(mealItem.macros.calories.kcal.formatted(precision: 1))
      }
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
