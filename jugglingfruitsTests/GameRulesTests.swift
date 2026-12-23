import SpriteKit
import Testing
@testable import jugglingfruits

@MainActor struct GameRulesTests {
    @Test func perfectKicksBuildAComboUpToFive() {
        let model = GameModel()
        #expect((1...6).map { _ in model.recordKick(perfect: true) } == [2, 3, 4, 5, 5, 5])
        #expect(model.recordKick(perfect: false) == 1)
        #expect(model.recordKick(perfect: true) == 2)
        #expect(model.score == 27)
        #expect(model.coinsThisRun == 8, "one coin per kick, whatever the combo")
    }

    @Test func resetClearsTheRun() {
        let model = GameModel()
        _ = model.recordKick(perfect: true)
        model.usedContinue = true
        model.countdown = 2
        model.resetRun()
        #expect(model.score == 0 && model.coinsThisRun == 0 && !model.usedContinue && model.countdown == nil)
        #expect(model.phase == .ready)
        #expect(model.recordKick(perfect: true) == 2, "the combo starts over")
    }

    @Test func fruitChangesEveryTenPointsAndLoops() {
        #expect(FruitKind.forScore(0) == .orange)
        #expect(FruitKind.forScore(9) == .orange)
        #expect(FruitKind.forScore(10) == .apple)
        #expect(FruitKind.forScore(89) == .pineapple)
        #expect(FruitKind.forScore(90) == .orange)
    }

    @Test func rosterIsUsable() {
        let roster = PlayerSkin.roster
        #expect(roster.first?.price == 0)
        #expect(Set(roster.map(\.id)).count == roster.count)
        #expect(roster.map(\.price) == roster.map(\.price).sorted())
    }
}

@MainActor struct MissionTests {
    @Test func sameDaySameMissions() {
        #expect(DailyMissions.pick(for: "2026-12-23", best: 40) == DailyMissions.pick(for: "2026-12-23", best: 40))
    }

    @Test(arguments: [0, 10, 47, 97, 400]) func missionsAreDistinctAndReachable(best: Int) {
        for day in 1...28 {
            let picked = DailyMissions.pick(for: String(format: "2026-02-%02d", day), best: best)
            #expect(picked.count == 3 && Set(picked.map(\.id)).count == 3)
            for mission in picked {
                #expect(mission.target > 0 && mission.reward > 0 && !mission.isDone)
                #expect(!mission.title.isEmpty)
                if mission.kind == .scoreInRun || mission.kind == .reachFruit { #expect(mission.target <= max(best, 10)) }
            }
        }
    }
}

@MainActor struct PauseTests {
    private func playingScene() -> GameScene {
        let scene = GameScene(size: CGSize(width: 390, height: 844), model: GameModel())
        let view = SKView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        view.presentScene(scene)
        scene.model.phase = .playing
        return scene
    }

    @Test func resumeCountsDownBeforePlayingAgain() async throws {
        let scene = playingScene()
        scene.setPaused(true)
        #expect(scene.model.isPaused && scene.physicsWorld.speed == 0)
        scene.resume()
        #expect(!scene.model.isPaused && scene.model.countdown == 3 && scene.physicsWorld.speed == 0)
        for _ in 0..<60 where scene.model.countdown != nil { try await Task.sleep(nanoseconds: 100_000_000) }
        #expect(scene.model.countdown == nil && !scene.isPaused && scene.physicsWorld.speed == 1)
    }

    @Test func leavingTheAppDuringTheCountdownPausesAgain() async throws {
        let scene = playingScene()
        scene.setPaused(true)
        scene.resume()
        scene.setPaused(true)
        try await Task.sleep(nanoseconds: 2_200_000_000)
        #expect(scene.model.isPaused && scene.model.countdown == nil && scene.physicsWorld.speed == 0)
    }

    /// SpriteKit clears `isPaused` when the app returns to the front; the game must stay stopped.
    @Test func spriteKitCannotUnpauseTheGame() {
        let scene = playingScene()
        scene.setPaused(true)
        scene.isPaused = false
        scene.update(10)
        scene.update(10.1)
        #expect(scene.isPaused && scene.physicsWorld.speed == 0)
    }
}
