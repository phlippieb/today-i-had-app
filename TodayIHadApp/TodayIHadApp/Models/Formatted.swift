import Foundation

extension Double {
  func formatted(precision: Int) -> String {
    "\(self.formatted(.number.precision(.fractionLength(precision))))"
  }
}
