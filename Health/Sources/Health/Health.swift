internal import HealthKit
internal import Overture

public struct Health: Sendable {
  public static let live = with(HKHealthStore()) {
    Self(
      authorization: .init(store: $0),
      bodyMeasurements: .init(store: $0),
      meals: .init(store: $0)
    )
  }
  
  public var authorization: Authorization
  public var bodyMeasurements: BodyMeasurements
  public var meals: Meals
}
