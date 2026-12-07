import SwiftUI

struct CardLabel: View {
  let title: String
  let usecase: Symbol.Usecase
  
  var body: some View {
    HStack(spacing: 12) {
      Image(for: usecase)
        .font(.title3.weight(.semibold))
      Text(title)
        .font(.headline)
    }
    .padding(.vertical, 10)
  }
}
