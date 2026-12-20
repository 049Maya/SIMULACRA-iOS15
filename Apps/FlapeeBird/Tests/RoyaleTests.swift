import Foundation

@main
enum RoyaleTests {
    static func main() {
        let suite = UUID().uuidString
        let db = UserDefaults(suiteName: suite)!
        defer { db.removePersistentDomain(forName: suite) }
        db.set(29, forKey: "flapeebird.totalScore")
        var b = BestScore(db)
        precondition(!b.unlocked && !b.royale && b.value == 29)
        b.selectRoyale(true)
        b = BestScore(db)
        precondition(b.unlimitedEggs && b.friends == ["Teddy","You"])
        precondition(b.board.map(\.name) == ["Teddy","Calvin","You","Natasha H","Freddy T","Scott","Samuel T","Cheah"])
        b.settle(32,prior:29)
        b.settle(32,prior:29)
        b.selectRoyale(false)
        b = BestScore(db)
        precondition(!b.royale && b.unlocked && b.pending == 3 && b.value == 32)
        b.record(40)
        b.selectRoyale(true)
        b = BestScore(db)
        precondition(!b.celebrated && b.value == 40 && b.friends.first == "You")
        b.settle(41,prior:40)
        precondition(BestScore(db).pending == 4 && BestScore(db).value == 41)
        precondition(b.claimReward() == 4 && b.claimReward() == 0)
        b.settle(41,prior:40)
        precondition(BestScore(db).pending == 0 && b.unlimitedEggs)
        db.set(["settling":44,"pending":7], forKey:"flapeebird.royale.v1")
        precondition(BestScore(db).value == 44 && BestScore(db).pending == 7)
        let profile = "flapeebird.royale.v1"
        let score = "flapeebird.totalScore"
        db.set(["unlocked":1,"selected":0,"pending":7], forKey:profile)
        b = BestScore(db)
        precondition(b.celebrated && b.unlocked && !b.royale && b.pending == 7 && b.value == 44)
        b.selectRoyale(true)
        b.settle(550, prior:44)
        b.settle(550, prior:44)
        b = BestScore(db)
        precondition(b.celebrated && b.value == 550 && b.claimReward() == 513 && b.pending == 0)
        db.removeObject(forKey:profile)
        b = BestScore(db)
        b.selectRoyale(true)
        precondition(!BestScore(db).celebrated)
        db.set(34, forKey:score)
        db.set(["unlocked":1,"selected":1], forKey:profile)
        b = BestScore(db)
        precondition(!b.celebrated)
        b.settle(35,prior:34)
        b.selectRoyale(false)
        b = BestScore(db)
        b.selectRoyale(true)
        precondition(BestScore(db).celebrated && b.pending == 1)
        db.set(["unlocked":1,"selected":1,"settling":39,"pending":5], forKey:profile)
        b = BestScore(db)
        precondition(b.celebrated && b.value == 39 && b.pending == 5)
        print("Royale profile passed")
    }
}
