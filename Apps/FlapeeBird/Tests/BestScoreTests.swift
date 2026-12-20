import Foundation

@main
enum BestScoreTests {
    static func main() {
        let suite = "score-test-" + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let key = "flapeebird.totalScore"
        precondition(BestScore(defaults).value == 0)
        for invalid: Any in [-1, true, 3.5, Int.max, "bad"] {
            defaults.set(invalid, forKey: key)
            precondition(BestScore(defaults).value == 0)
        }
        defaults.set(17, forKey: key)
        var best = BestScore(defaults)
        precondition(best.value == 17)
        best.record(18)
        precondition(BestScore(defaults).value == 18)
        best.record(2)
        precondition(defaults.integer(forKey: key) == 18)
        print("best score passed")
    }
}
