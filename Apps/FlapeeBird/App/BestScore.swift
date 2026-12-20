import Foundation

struct BestScore {
    private let defaults: UserDefaults
    private static let key = "flapeebird.totalScore"
    private(set) var value = 0

    init(_ defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defer {
            recover()
            // Legacy unlocked profiles cannot distinguish ordinary and Royale bests.
            var profile = data
            if unlocked && profile["celebrated"] == nil {
                profile["celebrated"] = value > 34 ? 1 : 0
                defaults.set(profile, forKey: Self.profile)
            }
        }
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

extension BestScore {
    private static let profile = "flapeebird.royale.v1"
    private var data: [String: Int] {
        defaults.dictionary(forKey: Self.profile) as? [String: Int] ?? [:]
    }
    var unlocked: Bool { data["unlocked"] == 1 }
    var royale: Bool { unlocked && data["selected"] == 1 }
    var celebrated: Bool { data["celebrated"] == 1 }
    var unlimitedEggs: Bool { royale }
    var pending: Int { data["pending"] ?? 0 }

    func selectRoyale(_ selected: Bool) {
        var profile = data
        if selected {
            if !unlocked { profile["celebrated"] = 0 }
            profile["unlocked"] = 1
        }
        profile["selected"] = selected ? 1 : 0
        defaults.set(profile, forKey: Self.profile)
    }

    // A short-lived journal keeps reward and best consistent across interrupted writes.
    mutating func recover() {
        var profile = data
        guard let target = profile.removeValue(forKey: "settling"),
              let score = Int32(exactly: target) else { return }
        record(score)
        defaults.set(profile, forKey: Self.profile)
    }

    mutating func settle(_ score: Int32, prior: Int32) {
        guard royale, value == Int(prior), score > prior else { return }
        var profile = data
        profile["pending"] = pending + Int(score - prior)
        if score > 34 { profile["celebrated"] = 1 }
        profile["settling"] = Int(score)
        defaults.set(profile, forKey: Self.profile)
        recover()
    }

    var board: [(name: String, score: Int)] {
        var rows = [("Teddy",34), ("Calvin",29), ("Natasha H",21), ("Freddy T",15),
                    ("Scott",13), ("Samuel T",10), ("Cheah",9)]
        rows.insert(("You",value), at: rows.firstIndex { $0.1 < value } ?? rows.count)
        return rows
    }

    var friends: [String] { board.map(\.name).filter { $0 == "Teddy" || $0 == "You" } }
}

extension BestScore {
    func claimReward() -> Int {
        var profile = data
        guard royale, let amount = profile.removeValue(forKey: "pending"), amount > 0 else { return 0 }
        defaults.set(profile, forKey: Self.profile)
        return amount
    }
}
