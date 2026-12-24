//
//  GameSceneView.swift
//
//  Created by Diego Henrick on 19/03/24.
//

import SwiftUI
import SpriteKit

/// The game: the SpriteKit scene plus a SwiftUI HUD, pause and game over on top.
struct GameSceneView: View {
    var onHome: () -> Void = {}

    @StateObject private var model = GameModel()
    @ObservedObject private var store = SkinStore.shared
    @State private var scene: GameScene?
    @State private var showPlayers = false
    @State private var scorePop = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var missions = DailyMissions.shared
    @State private var lastScore = 0

    var body: some View {
        ZStack {
            if let scene {
                SpriteView(scene: scene, options: [.ignoresSiblingOrder])
                    .ignoresSafeArea()
                    .accessibilityLabel(Text("Game"))
                    .accessibilityHint(Text("Tap anywhere to kick"))
                    .accessibilityAddTraits(.allowsDirectInteraction)
            }

            hud

            if model.isPaused {
                PauseOverlay(onResume: { scene?.resume() }, onHome: onHome)
                    .accessibilityElement(children: .contain)
                    .accessibilityAddTraits(.isModal)
                    .transition(.opacity)
            }

            if let n = model.countdown {
                Text(verbatim: "\(n)")
                    .font(.system(size: 120, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .jfOutline(width: 3, drop: 6)
                    .id(n)
                    .transition(reduceMotion ? .opacity : .scale(scale: 1.5).combined(with: .opacity))
                    .allowsHitTesting(false)
            }

            if model.phase == .over {
                GameOverView(model: model,
                             onPlayAgain: {
                                 // A natural break: the next run waits for a tap, so nothing is missed under an ad.
                                 AdMobManager.shared.showInterstitialIfDue()
                                 scene?.restart()
                             },
                             onContinue: { scene?.continueRun() },
                             onPlayers: { showPlayers = true },
                             onHome: onHome)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    .accessibilityElement(children: .contain)
                    .accessibilityAddTraits(.isModal)
            }
        }
        .overlay(alignment: .top) {
            if let done = missions.justCompleted {
                MissionToast(mission: done)
                    .padding(.top, 120)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .allowsHitTesting(false)
                    .task(id: done.id) {
                        try? await Task.sleep(nanoseconds: 2_200_000_000)
                        withAnimation { missions.justCompleted = nil }
                    }
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: missions.justCompleted)
        .onChange(of: model.phase) { phase in
            guard !ScreenshotMode.isOn else { return }
            switch phase {
            case .playing where model.score == 0: missions.runStarted()
            // A rewarded continue ends the same run twice; count the run once.
            case .over where !model.usedContinue: missions.runEnded()
            default: break
            }
        }
        .onChange(of: model.score) { score in
            defer { lastScore = score }
            guard !ScreenshotMode.isOn, model.phase == .playing else { return }
            missions.scoreChanged(from: lastScore, to: score, perfect: model.lastKickWasPerfect)
        }
        .animation(.easeOut(duration: 0.2), value: model.phase)
        .animation(.easeOut(duration: 0.2), value: model.isPaused)
        .animation(.easeOut(duration: 0.18), value: model.countdown)
        .sheet(isPresented: $showPlayers) { PlayersView() }
        .onAppear {
            guard scene == nil else { return }
            let screen = UIScreen.main.bounds.size
            let width: CGFloat = 288 // the 2.1 scene width
            let newScene = GameScene(size: CGSize(width: width, height: (width * screen.height / screen.width).rounded()), model: model)
            scene = newScene
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            if model.phase == .playing, !ScreenshotMode.isOn { scene?.setPaused(true) }
        }
        .statusBarHidden(true)
    }

    private var hud: some View {
        VStack(spacing: 0) {
            // No banner while the fruit is in the air: the whole screen is the kick button there,
            // and an ad under fast taps invites accidental clicks.
            BannerAdView(width: 320)
                .frame(width: 320, height: 50)
                .padding(.top, 4)
                .opacity(model.phase == .ready ? 1 : 0)
                .allowsHitTesting(model.phase == .ready)
                .accessibilityHidden(model.phase != .ready)
            HStack {
                Button {
                    scene?.setPaused(true)
                } label: {
                    Image(systemName: "pause.fill")
                        .font(.system(size: 17, weight: .black))
                        .foregroundStyle(JF.ink)
                        .frame(width: 44, height: 44)
                        .background(.white, in: Circle())
                        .jfShadow()
                }
                .opacity(model.phase == .playing ? 1 : 0)
                .allowsHitTesting(model.phase == .playing)
                .accessibilityHidden(model.phase != .playing)
                .accessibilityLabel(Text("Pause"))
                Spacer()
                JFChip(icon: "trophy.fill", text: "\(max(model.best, model.score))", tint: JF.coin)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text("Best score: \(max(model.best, model.score))"))
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            Text(verbatim: "\(model.score)")
                .font(.system(size: 96, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .jfOutline(width: 3, drop: 6)
                .scaleEffect(scorePop ? 1.18 : 1)
                .contentTransition(.numericText())
                .opacity(model.phase == .over ? 0 : 1)
                .onChange(of: model.score) { _ in
                    guard !reduceMotion else { return }
                    withAnimation(.spring(response: 0.18, dampingFraction: 0.5)) { scorePop = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) { scorePop = false }
                    }
                }
                .accessibilityLabel(Text("Score: \(model.score)"))

            Spacer()

            if model.phase == .ready {
                VStack(spacing: 6) {
                    Image(systemName: "hand.tap.fill")
                        .font(.system(size: 30, weight: .bold))
                    Text(model.score == 0 ? "Tap anywhere to kick!" : "Tap to keep going!")
                        .jfFont(20, .black)
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(.white)
                .jfOutline(width: 2, drop: 3)
                .padding(.horizontal, 24)
                .padding(.bottom, 60)
                .allowsHitTesting(false)
            }
        }
    }
}

private struct PauseOverlay: View {
    let onResume: () -> Void
    let onHome: () -> Void
    @ObservedObject private var sound = SFX.shared
    @AccessibilityFocusState private var headingFocused: Bool

    var body: some View {
        ZStack {
            JF.ink.opacity(0.45).ignoresSafeArea()
            VStack(spacing: 14) {
                Text("Paused")
                    .jfFont(34, .black, relativeTo: .largeTitle)
                    .foregroundStyle(JF.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($headingFocused)
                    .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { headingFocused = true } }
                Button(action: onResume) { Label("Resume", systemImage: "play.fill") }
                    .buttonStyle(JFButtonStyle(color: JF.brand))
                Button(action: onHome) { Label("Home", systemImage: "house.fill") }
                    .buttonStyle(JFButtonStyle(color: .white, textColor: JF.ink))
                Button { sound.isMuted.toggle() } label: {
                    Label(sound.isMuted ? "Sound off" : "Sound on",
                          systemImage: sound.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                }
                .buttonStyle(JFButtonStyle(color: .white, textColor: JF.ink, height: 48))
                .accessibilityLabel(Text("Sound"))
                .accessibilityValue(Text(sound.isMuted ? "Off" : "On"))
            }
            .padding(24)
            .frame(maxWidth: 320)
            .background(JF.cream, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .jfShadow()
            .padding(.horizontal, 32)
        }
    }
}

struct GameSceneView_Previews: PreviewProvider {
    static var previews: some View { GameSceneView() }
}
