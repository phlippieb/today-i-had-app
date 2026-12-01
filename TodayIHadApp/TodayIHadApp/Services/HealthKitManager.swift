import HealthKit

final class HealthKitManager {
  enum Error: Swift.Error {
    case unavailable
  }
  
  private let healthStore = HKHealthStore()
  
  func requestAuthorization() async throws {
      guard HKHealthStore.isHealthDataAvailable() else {
          throw Error.unavailable
      }

      let identifiers: [HKQuantityTypeIdentifier] = [
          .height,
          .bodyMass,
          .dietaryEnergyConsumed,
          .dietaryProtein,
          .dietaryCarbohydrates,
          .dietaryFatTotal
      ]

      let quantityTypes = Set(identifiers.compactMap {
          HKObjectType.quantityType(forIdentifier: $0)
      })

      let sampleTypes = Set(quantityTypes.map { $0 as HKSampleType })

      try await healthStore.requestAuthorization(
          toShare: sampleTypes,
          read: sampleTypes
      )
  }
  
  func getLatestHeight() async throws -> Double? {
    try await getLatestValue(for: .height, unit: .meter())
  }
  
  func setHeight(_ height: Meters) async throws {
    try await saveValue(height, for: .height, unit: .meter())
  }
  
  func getLatestWeight() async throws -> Double? {
    try await getLatestValue(for: .bodyMass, unit: .gramUnit(with: .kilo))
  }
  
  func setWeight(_ weight: Kilograms) async throws {
    try await saveValue(weight, for: .bodyMass, unit: .gramUnit(with: .kilo))
  }
  
  func getMeals() async throws -> [Meal] {
    let correlations = try await fetchFoodCorrelations()
    return makeMeals(from: correlations)
  }
  
  func saveMeal(_ meal: Meal) async throws {
    let correlations = try meal.mealItems.map { mealItem in
      try makeFoodCorrelation(
        meal: meal,
        item: mealItem
      )
    }
    for correlation in correlations {
      try await healthStore.save(correlation)
      
    }
  }
  
  func deleteMeal(_ meal: Meal) async throws {
    guard let foodType = HKObjectType.correlationType(
      forIdentifier: .food
    ) else {
      throw Error.unavailable
    }
    
    let predicate = HKQuery.predicateForObjects(
      withMetadataKey: "mealId",
      allowedValues: [meal.id.uuidString]
    )
    let samplePredicate = HKSamplePredicate.correlation(type: foodType, predicate: predicate)
    let descriptor = HKSampleQueryDescriptor<HKCorrelation>(
      predicates: [samplePredicate],
      sortDescriptors: [],
      limit: HKObjectQueryNoLimit
    )
    
    let correlations = try await descriptor.result(for: healthStore)
    try await healthStore.delete(correlations)
  }
}

private extension HealthKitManager {
  func getLatestValue(
    for identifier: HKQuantityTypeIdentifier,
    unit: HKUnit
  ) async throws -> Double? {
    guard let type = HKObjectType.quantityType(
      forIdentifier: identifier
    ) else {
      return nil
    }
    
    let descriptor = HKSampleQueryDescriptor<HKQuantitySample>(
      predicates: [.quantitySample(type: type)],
      sortDescriptors: [
        SortDescriptor(\.endDate, order: .reverse)
      ],
      limit: 1
    )
    
    let samples = try await descriptor.result(for: healthStore)
    
    return samples.first?.quantity.doubleValue(for: unit)
  }
  
  func saveValue(
    _ value: Double,
    for identifier: HKQuantityTypeIdentifier,
    unit: HKUnit
  ) async throws {
    guard let type = HKObjectType.quantityType(
      forIdentifier: identifier
    ) else { return }
    
    // Compare against the latest HealthKit value
    let existing = try await getLatestValue(
      for: identifier,
      unit: unit
    )
    guard existing != value else { return }
    
    let quantity = HKQuantity(unit: unit, doubleValue: value)
    
    let sample = HKQuantitySample(
      type: type,
      quantity: quantity,
      start: Date(),
      end: Date()
    )
    
    try await healthStore.save(sample)
  }
  
  func fetchFoodCorrelations() async throws -> [HKCorrelation] {
    guard let foodType = HKObjectType.correlationType(
      forIdentifier: .food
    ) else {
      throw Error.unavailable
    }
    
    return try await withCheckedThrowingContinuation { continuation in
      let query = HKSampleQuery(
        sampleType: foodType,
        predicate: nil,
        limit: HKObjectQueryNoLimit,
        sortDescriptors: [
          NSSortDescriptor(
            key: HKSampleSortIdentifierStartDate,
            ascending: false
          )
        ]
      ) { _, samples, error in
        if let error {
          continuation.resume(throwing: error)
          return
        }
        
        continuation.resume(
          returning: (samples as? [HKCorrelation]) ?? []
        )
      }
      
      healthStore.execute(query)
    }
  }
  
  func makeMealItem(from correlation: HKCorrelation) -> MealItem? {
    let metadata = correlation.metadata ?? [:]
    
    guard
      let name = metadata[HKMetadataKeyFoodType] as? String,
      let idString = metadata["mealItemId"] as? String,
      let id = UUID(uuidString: idString) else {
      return nil
    }
    
    return MealItem(
      id: id,
      name: name,
      macros: Macros(
        kcals: Kcals(
          getQuantity(
            .dietaryEnergyConsumed,
            from: correlation
          )?.doubleValue(for: .kilocalorie()) ?? 0
        ),
        protein: Grams(
          getQuantity(
            .dietaryProtein,
            from: correlation
          )?.doubleValue(for: .gram()) ?? 0
        ),
        carbs: Grams(
          getQuantity(
            .dietaryCarbohydrates,
            from: correlation
          )?.doubleValue(for: .gram()) ?? 0
        ),
        fats: Grams(
          getQuantity(
            .dietaryFatTotal,
            from: correlation
          )?.doubleValue(for: .gram()) ?? 0
        )
      )
    )
  }
  
  private func getQuantity(
    _ id: HKQuantityTypeIdentifier,
    from correlation: HKCorrelation
  ) -> HKQuantity? {
    correlation.objects
      .compactMap { $0 as? HKQuantitySample }
      .first {
        HKQuantityTypeIdentifier(rawValue: $0.quantityType.identifier) == id
      }?.quantity
  }
  
  func makeMeals(from correlations: [HKCorrelation]) -> [Meal] {
    let groups = Dictionary(grouping: correlations) { correlation in
      correlation.metadata?["mealId"] as? String ?? ""
    }
    
    return groups.compactMap { key, correlations in
      guard
        let id = UUID(uuidString: key),
        let first = correlations.first,
        let name = first.metadata?["mealName"] as? String
          else {
        return nil
      }
      
      let items = correlations.compactMap {
        makeMealItem(from: $0)
      }
      
      return Meal(
        id: id,
        name: name,
        date: first.startDate,
        mealItems: items
      )
    }
  }
  
  func makeFoodCorrelation(
    meal: Meal,
    item: MealItem
  ) throws -> HKCorrelation {
    let samples: Set<HKSample> = [
      try makeSample(
        .dietaryEnergyConsumed,
        value: Double(item.macros.kcals),
        unit: .kilocalorie(),
        date: meal.date
      ),
      try makeSample(
        .dietaryProtein,
        value: Double(item.macros.protein),
        unit: .gram(),
        date: meal.date
      ),
      try makeSample(
        .dietaryCarbohydrates,
        value: Double(item.macros.carbs),
        unit: .gram(),
        date: meal.date
      ),
      try makeSample(
        .dietaryFatTotal,
        value: Double(item.macros.fats),
        unit: .gram(),
        date: meal.date
      )
    ]
    
    let metadata: [String: Any] = [
      HKMetadataKeyFoodType: item.name,
      "mealItemId": item.id.uuidString,
      "mealId": meal.id.uuidString,
      "mealName": meal.name
    ]
    
    return HKCorrelation(
      type: try .foodType(),
      start: meal.date,
      end: meal.date,
      objects: samples,
      metadata: metadata
    )
  }
  
  func makeSample(
    _ identifier: HKQuantityTypeIdentifier,
    value: Double,
    unit: HKUnit,
    date: Date
  ) throws -> HKQuantitySample {
    guard let type = HKObjectType.quantityType(
      forIdentifier: identifier
    ) else {
      throw Error.unavailable
    }
    
    let quantity = HKQuantity(unit: unit, doubleValue: value)
    
    return HKQuantitySample(
      type: type,
      quantity: quantity,
      start: date,
      end: date
    )
  }
  
  func deleteMealItem(_ correlation: HKCorrelation) async throws {
    try await healthStore.delete(correlation)
  }
}

private extension HKCorrelationType {
  static func foodType() throws -> HKCorrelationType {
    guard let foodType = HKObjectType.correlationType(
      forIdentifier: .food
    ) else {
      throw HealthKitManager.Error.unavailable
    }
    return foodType
  }
}
