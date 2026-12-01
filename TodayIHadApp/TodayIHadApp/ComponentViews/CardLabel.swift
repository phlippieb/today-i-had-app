import SwiftUI

struct CardLabel: View {
  let title: String
  let systemImage: String
  
  var body: some View {
    HStack(spacing: 12) {
      Image(systemName: systemImage)
        .font(.title3.weight(.semibold))
      Text(title)
        .font(.headline)
    }
    .padding(.vertical, 10)
  }
}
