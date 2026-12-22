//
//  Missions.swift
//  jugglingfruits
//
//  Three small goals a day that pay coins: a reason to come back that doesn't depend on
//  beating the best score.
//

import SwiftUI

struct Mission: Identifiable, Equatable {
    enum Kind: String { case scoreInRun, kicksToday, reachFruit, perfectsInRun, runsToday }

    let kind: Kind
    let target: Int
    let reward: Int
    var progress: Int = 0

    var id: String { kind.rawValue }
    var isDone: Bool { progress >= target }

    var title: String {
        switch kind {
        case .scoreInRun: return String(localized: "Score \(target) in one run")
        case .kicksToday: return String(localized: "Kick \(target) times today")
        case .reachFruit: return String(localized: "Reach \(FruitKind.allCases[min(target / 10, FruitKind.allCases.count - 1)].name)")
        case .perfectsInRun: return String(localized: "\(target) PERFECT kicks in one run")
        case .runsToday: return String(localized: "Play \(target) runs")
        }
    }

    /// Progress as shown: fruit goals count points toward the fruit's first score.
    var shownProgress: Int { min(progress, target) }
}

/// Today's missions and their progress, kept in UserDefaults and replaced at local midnight.
@MainActor
final class DailyMissions: ObservableObject {
    static let shared = DailyMissions()

    @Published private(set) var missions: [Mission] = []
    /// The mission just finished, for a short toast in the game.
    @Published var justCompleted: Mission?

    private let defaults = UserDefaults.standard
    private var day = ""
    private var runPerfects = 0

    private init() { refreshIfNewDay() }

    var doneCount: Int { missions.filter(\.isDone).count }

    /// Picks today's three missions. The day's date seeds the pick, so they stay the same all day,
    /// and the targets grow a little with the player's best score.
    func refreshIfNewDay() {
        let today = Self.dayKey(Date())
        guard today != day else { return }
        day = today
        if defaults.string(forKey: "missions.day") == today,
           let saved = defaults.dictionary(forKey: "missions.progress") as? [String: Int] {
            missions = Self.pick(for: today, best: defaults.integer(forKey: "missions.best")).map {
                var m = $0; m.progress = saved[m.id] ?? 0; return m
            }
            return
        }
        let best = defaults.integer(forKey: "highscore")
        defaults.set(today, forKey: "missions.day")
        defaults.set(best, forKey: "missions.best")
        missions = Self.pick(for: today, best: best)
        save()
    }

    // MARK: Events from the game

    func runStarted() {
        refreshIfNewDay()
        runPerfects = 0
    }

    /// Called on every score change; two or more points represent one PERFECT kick.
    func scoreChanged(from old: Int, to new: Int) {
        guard new > old else { return }
        if new - old >= 2 { runPerfects += 1 }
        update(.kicksToday) { $0 + 1 }
        update(.scoreInRun) { max($0, new) }
        update(.reachFruit) { max($0, new) }
        update(.perfectsInRun) { [runPerfects] in max($0, runPerfects) }
    }

    func runEnded() {
        update(.runsToday) { $0 + 1 }
    }

    private func update(_ kind: Mission.Kind, _ change: (Int) -> Int) {
        guard let i = missions.firstIndex(where: { $0.kind == kind }), !missions[i].isDone else { return }
        missions[i].progress = change(missions[i].progress)
        if missions[i].isDone {
            SkinStore.shared.addCoins(missions[i].reward)
            justCompleted = missions[i]
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            SFX.shared.play(.coin)
            UIAccessibility.post(notification: .announcement,
                                 argument: String(localized: "Mission complete! +\(missions[i].reward) coins"))
        }
        save()
    }

    private func save() {
        defaults.set(Dictionary(uniqueKeysWithValues: missions.map { ($0.id, $0.progress) }), forKey: "missions.progress")
    }

    // MARK: Picking

    private static func dayKey(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func pick(for day: String, best: Int) -> [Mission] {
        var seed = UInt64(abs(day.hashValueStable))
        func next(_ n: Int) -> Int {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Int((seed >> 33) % UInt64(n))
        }
        // Targets sit a bit under the best score so most days are doable; new players get easy ones.
        let level = max(10, min(best, 120))
        let scoreTarget = max(8, (level * 3 / 4) / 5 * 5)
        let fruitTarget = max(10, min(80, (level / 10) * 10))
        let pool: [Mission] = [
            Mission(kind: .scoreInRun, target: scoreTarget, reward: 40),
            Mission(kind: .kicksToday, target: [60, 80, 100, 150][next(4)], reward: 30),
            Mission(kind: .reachFruit, target: fruitTarget, reward: 50),
            Mission(kind: .perfectsInRun, target: [3, 4, 5][next(3)], reward: 40),
            Mission(kind: .runsToday, target: [3, 5][next(2)], reward: 20),
        ]
        var picked: [Mission] = []
        var left = pool
        while picked.count < 3 { picked.append(left.remove(at: next(left.count))) }
        return picked
    }
}

private extension String {
    /// FNV-1a: `hashValue` changes between launches, the day's missions must not.
    var hashValueStable: Int64 {
        var h: UInt64 = 0xcbf29ce484222325
        for b in utf8 { h = (h ^ UInt64(b)) &* 0x100000001b3 }
        return Int64(bitPattern: h & 0x7fff_ffff_ffff_ffff)
    }
}

// MARK: - Views

/// One mission: title, a progress bar and the reward, or a check once done.
struct MissionRow: View {
    let mission: Mission

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: mission.isDone ? "checkmark.circle.fill" : "target")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(mission.isDone ? JF.grassText : JF.ink)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: mission.title)
                    .jfFont(14, .heavy)
                    .foregroundStyle(JF.ink)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                ProgressView(value: Double(mission.shownProgress), total: Double(mission.target))
                    .tint(mission.isDone ? JF.grass : JF.coin)
            }
            HStack(spacing: 3) {
                CoinIcon(size: 14)
                Text(verbatim: "\(mission.reward)")
                    .jfFont(13, .black)
                    .foregroundStyle(mission.isDone ? JF.inkSoft : JF.ink)
            }
            .fixedSize()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: mission.title))
        .accessibilityValue(mission.isDone
            ? Text("Done")
            : Text(verbatim: "\(mission.shownProgress) / \(mission.target), ") + Text("+\(mission.reward) coins"))
    }
}

/// Today's missions as a white card, for the game over screen and the start screen sheet.
struct MissionsCard: View {
    @ObservedObject private var missions = DailyMissions.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Daily missions")
                    .jfFont(15, .black)
                    .foregroundStyle(JF.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text(verbatim: "\(missions.doneCount)/\(missions.missions.count)")
                    .jfFont(14, .black)
                    .foregroundStyle(JF.inkSoft)
                    .accessibilityHidden(true)
            }
            ForEach(missions.missions) { MissionRow(mission: $0) }
            if missions.doneCount == missions.missions.count {
                Text("New missions tomorrow")
                    .jfFont(13, .semibold)
                    .foregroundStyle(JF.inkSoft)
            }
        }
        .padding(14)
        .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .onAppear { missions.refreshIfNewDay() }
    }
}

/// Toast at the top of the game when a mission is finished.
struct MissionToast: View {
    let mission: Mission

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.seal.fill").foregroundStyle(JF.coin)
            Text("Mission complete! +\(mission.reward) coins")
                .jfFont(15, .black)
                .foregroundStyle(.white)
                .lineLimit(2)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 16).padding(.vertical, 10)
        .background(JF.ink.opacity(0.92), in: Capsule())
        .padding(.horizontal, 20)
        .accessibilityHidden(true) // announced by DailyMissions
    }
}
