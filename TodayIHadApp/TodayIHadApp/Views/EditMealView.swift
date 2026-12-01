import SwiftUI

struct EditMealView: View {
  // TODO: WIP: Only doing Add mode now; add Edit mode
  
  @State private var name: String = ""
  @State private var date: Date = Date()
  @State private var mealItems: [MealItem] = [
    .init(name: "Pizza", macros: .unit),
    .init(name: "Beer", macros: .unit),
  ]
  
  var body: some View {
    Form {
      Section {
        TextField(text: $name) {
          Text("Meal name")
        }
        DatePicker("Date", selection: $date, displayedComponents: .date)
        DatePicker("Time", selection: $date, displayedComponents: .hourAndMinute)
      }
      
      Section {
        NavigationLink {
          EditMealItemView()
        } label: {
          CardLabel(title: "Add meal item", systemImage: "plus.circle")
        }
      }
      
      Section("Items") {
        List {
          ForEach(mealItems) {
            MealItemView(mealItem: $0)
          }
        }
      }
    }
    .navigationTitle("Add meal")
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
