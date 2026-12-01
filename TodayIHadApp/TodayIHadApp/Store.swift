import Observation

@Observable class Store {
  var myPersonalHealthData = PersonalHealthData(
    height: 0,
    weight: 0,
    targetMacros: .init(
      lowerBound: .unit,
      upperBound: .unit
    )
  )
  
  var meals: [Meal] = []
}
