import Foundation

struct BestScore {
    private let defaults: UserDefaults
    private static let key = "flapeebird.totalScore"
    private(set) var value = 0

    init(_ defaults: UserDefaults = .standard) {
        self.defaults = defaults
        guard let number = defaults.object(forKey: Self.key) as? NSNumber,
              CFGetTypeID(number) != CFBooleanGetTypeID(),
              let score = Int32(exactly: number.doubleValue), score >= 0 else { return }
        value = Int(score)
    }

    mutating func record(_ score: Int32) {
        guard Int(score) > value else { return }
        value = Int(score)
        defaults.set(value, forKey: Self.key)
    }
}
