//
//  GameOverView.swift
//  fruitball
//
//  Created by Diego Henrick on 06/04/24.
//

import SwiftUI

/// Card shown when the fruit hits the grass: score, best, coins and what to do next.
struct GameOverView: View {
    @ObservedObject var model: GameModel
    let onPlayAgain: () -> Void
    let onContinue: () -> Void
    let onPlayers: () -> Void
    let onHome: () -> Void

    @ObservedObject private var adMobManager = AdMobManager.shared
    @ObservedObject private var store = SkinStore.shared
    @State private var appeared = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AccessibilityFocusState private var headingFocused: Bool

    /// Side by side normally; stacked at accessibility text sizes so labels don't truncate.
    private var buttonRow: AnyLayout {
        typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
    }

    private var nextPlayer: PlayerSkin? {
        PlayerSkin.roster.first { !store.owned.contains($0.id) }
    }

    var body: some View {
        ZStack {
            JF.ink.opacity(0.35).ignoresSafeArea()

            GeometryReader { geo in
                ScrollView(showsIndicators: false) {
                    card
                        .frame(maxWidth: .infinity, minHeight: geo.size.height)
                }
            }
        }
        .onAppear {
            withAnimation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.6).delay(0.05)) { appeared = true }
            // VoiceOver: move focus to the result instead of leaving it on the covered game.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { headingFocused = true }
            if model.coinsThisRun > 0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { SFX.shared.play(.coin, volume: 0.7) }
            }
            adMobManager.countGameOver()
        }
    }

    private var card: some View {
            VStack(spacing: 16) {
                ZStack {
                    Image(uiImage: model.fruit.image(size: 84))
                        .rotationEffect(.degrees(appeared ? -12 : 0))
                        .offset(y: appeared ? 0 : -20)
                    if model.isNewBest {
                        Text("NEW BEST!")
                            .jfFont(15, .black, relativeTo: .caption)
                            .lineLimit(1)
                            .fixedSize()
                            .foregroundStyle(JF.ink)
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(JF.coin, in: Capsule())
                            .rotationEffect(.degrees(-8))
                            .offset(x: 70, y: -30)
                            .scaleEffect(appeared ? 1 : 0.3)
                    }
                }
                .frame(height: 96)
                .accessibilityHidden(true)

                Text(model.isNewBest ? "What a run!" : "Splat!")
                    .jfFont(30, .black, relativeTo: .largeTitle)
                    .foregroundStyle(JF.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityLabel(model.isNewBest ? Text("What a run! New best!") : Text("Splat!"))
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($headingFocused)

                HStack(spacing: 12) {
                    stat(title: "Score", value: model.score, tint: JF.brandText)
                    stat(title: "Best", value: model.best, tint: JF.grassText)
                }

                HStack(spacing: 6) {
                    CoinIcon(size: 20)
                    Text("+\(model.coinsThisRun) coins")
                        .jfFont(17, .heavy)
                        .foregroundStyle(JF.ink)
                    Text("· \(store.coins) total")
                        .jfFont(15, .semibold)
                        .foregroundStyle(JF.inkSoft)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .accessibilityElement(children: .combine)

                MissionsCard()

                if let next = nextPlayer {
                    Button(action: onPlayers) {
                        HStack(spacing: 10) {
                            Image(uiImage: PlayerArt.portrait(next, size: 44))
                                .frame(width: 44, height: 44)
                                .background(JF.sky.opacity(0.35), in: Circle())
                                .clipShape(Circle())
                            VStack(alignment: .leading, spacing: 2) {
                                Text(verbatim: next.name)
                                    .jfFont(15, .heavy)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                                    .foregroundStyle(JF.ink)
                                ProgressView(value: Double(min(store.coins, next.price)), total: Double(max(next.price, 1)))
                                    .tint(JF.coin)
                            }
                            Text(store.coins >= next.price ? "Unlock!" : "\(next.price - store.coins) to go")
                                .jfFont(13, .heavy)
                                .lineLimit(1)
                                .fixedSize()
                                .foregroundStyle(store.coins >= next.price ? JF.grassText : JF.inkSoft)
                        }
                        .padding(10)
                        .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(store.coins >= next.price
                        ? Text("Unlock \(next.name) now")
                        : Text("Next player: \(next.name), \(next.price - store.coins) coins to go"))
                    .accessibilityAddTraits(.isButton)
                }

                VStack(spacing: 10) {
                    if !model.usedContinue && adMobManager.rewardedAdIsReady {
                        Button {
                            adMobManager.showRewardedContinue { onContinue() }
                        } label: {
                            Label("Continue (watch ad)", systemImage: "play.rectangle.fill")
                        }
                        .buttonStyle(JFButtonStyle(color: JF.grass))
                    }
                    Button(action: onPlayAgain) {
                        Label("Play again", systemImage: "arrow.counterclockwise")
                    }
                    .buttonStyle(JFButtonStyle(color: JF.brand))
                    buttonRow {
                        Button(action: onHome) { Label("Home", systemImage: "house.fill") }
                            .buttonStyle(JFButtonStyle(color: .white, textColor: JF.ink, height: 48))
                        Button(action: onPlayers) { Label("Players", systemImage: "tshirt.fill") }
                            .buttonStyle(JFButtonStyle(color: .white, textColor: JF.ink, height: 48))
                    }
                    buttonRow {
                        Button {
                            GameService.shared.showLeaderboard()
                        } label: { textLabel("Leaderboard", icon: "list.number") }
                        ShareLink(item: "\(String(localized: "I scored \(model.score) in Juggling Fruits! Can you beat it?")) https://apps.apple.com/app/id6479994815") {
                            textLabel("Share", icon: "square.and.arrow.up")
                        }
                    }
                }
            }
            .padding(22)
            .frame(maxWidth: 360)
            .background(JF.cream, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
            .jfShadow()
            .padding(.horizontal, 22)
            .padding(.vertical, 12)
    }

    private func textLabel(_ title: LocalizedStringKey, icon: String) -> some View {
        Label(title, systemImage: icon)
            .jfFont(15, .heavy)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .foregroundStyle(JF.inkSoft)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
    }

    private func stat(title: LocalizedStringKey, value: Int, tint: Color) -> some View {
        VStack(spacing: 0) {
            Text(verbatim: "\(value)")
                .font(.system(size: 40, weight: .black, design: .rounded))
                .foregroundStyle(tint)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(title)
                .jfFont(13, .heavy)
                .textCase(.uppercase)
                .foregroundStyle(JF.inkSoft)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(title) + Text(verbatim: ": \(value)"))
    }
}
