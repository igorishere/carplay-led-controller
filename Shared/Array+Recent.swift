extension Array where Element: Equatable {
    func pushingFront(_ element: Element, limit: Int) -> [Element] {
        Array(([element] + filter { $0 != element }).prefix(limit))
    }
}
