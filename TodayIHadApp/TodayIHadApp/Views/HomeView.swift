import SwiftUI
import Models
import Domain

// TODO: As a separate feature:
// - make screen horizontally paging to navigate other days
// - Ivy-style semi-independent header pager with neighbouring days peeking off the edges
// - will then need buttons somewhere to navigate back to today + nav to a specific day (calendar popup, maybe with indicator of logged/notlogged days)

// Another idea:
// - macroslines takes up a lot of space now
// - nice when at the top of screen -- the main use case is "how much have I had?"
// - could collapse to a mini view when scrolling though; always visible, but unintrusive

// Another idea:
// - Today's Meals as an Apple Reminders-style list with sections for breakfast, lunch, dinner, other, (workout-related?)
// - Drag and drop items between sections
// - Make meal rows much smaller, less detailed, to free up space
// - Long-press any whitespace in a section to add a meal there; remove "add meal" button?

// TODO: Main feature missing to make this really useful for myself:
// (Much) nicer, AI-assisted, frictionless "add meal" flows
// - different flows: manual (current), take a photo, start a chat, some way to use past entries
// - manual: single-item by default; start with add-item flow, not add-meal; back-populate to meal and show meal screen; from here, user can add more meal items
// - chat: big feature!
//   - Could use AppleAI, but my phone doesn't support, so needs BYOAI. Needs setup in profile
//   - Need a way to get macros from chat when done; maybe a current guess that gets updated as you go; will need to investigate what's possible
//   - whole chat interface!
// - photo: just a way to start a chat; ai might have follow-up questions
// - past entries: could be fuzzy search on past items, then add selected one, or could be explicit favourites list
//   - with nicer manual mode, suggestions could come up when you type the name, or even before then from recent/frequent added items
// should also be able to edit existing ones with ai, somehow. not sure if need to persist chat history.

struct HomeView: View {
  @Environment(Store.self) private var store
  
  var body: some View {
    @Bindable var store = store
    Form {
      Section {
        if let target = store.targetMacros {
          MacrosLinesView(
            macros: store.todaysMacros,
            target: target
          )
        } else if store.isLoadingMeasurements {
          ProgressView()
            .frame(maxWidth: .infinity, alignment: .center)
        } else {
          NavigationLink {
            ProfileView(measurements: store.measurementsDraft)
          } label: {
            CardLabel(
              title: "Complete your profile to see targets",
              usecase: .profileIncomplete
            )
            .foregroundStyle(.tint)
          }
        }
      }
      
      Section {
        ForEach(store.meals.filter {
          Calendar.current.isDateInToday($0.date)
        }) { meal in
          NavigationLink {
            EditMealView(editing: meal)
          } label: {
            MealRowItem(meal: meal)
          }
        }
        NavigationLink {
          EditMealView()
        } label: {
          CardLabel(title: "Add meal", usecase: .add)
            .foregroundStyle(.tint)
        }
      } header: {
        HStack {
          Image(systemName: "sun.min")
          Text("Today's Meals")
        }
      }
      
      Section {
        NavigationLink {
          MealsLogView()
        } label: {
          CardLabel(title: "All Meals", usecase: .mealsList)
            .foregroundStyle(.tint)
        }
      }
    }
    .toolbar {
      NavigationLink {
        ProfileView(measurements: store.measurementsDraft)
      } label: {
        if let _ = try? store.measurementsDraft.validatedMeasurements().get(),
           let _ = store.targetMacros {
          Image(for: .profile)
        } else {
          Image(for: .profileIncomplete)
        }
      }
    }
  }
}

private extension Store {
  // TODO: sort by time ascending
  var todaysMacros: Macros {
    meals
      .filter { Calendar.current.isDateInToday($0.date) }
      .map { $0.macrosTotal }
      .reduce(.zero) { $0 + $1 }
  }
}
