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

    var body: some View {
        ZStack {
            if let scene {
                SpriteView(scene: scene, options: [.ignoresSiblingOrder])
                    .ignoresSafeArea()
            }

            hud

            if model.isPaused {
                PauseOverlay(onResume: { scene?.setPaused(false) }, onHome: onHome)
                    .transition(.opacity)
            }

            if model.phase == .over {
                GameOverView(model: model,
                             onPlayAgain: { scene?.restart() },
                             onContinue: { scene?.continueRun() },
                             onPlayers: { showPlayers = true },
                             onHome: onHome)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .animation(.easeOut(duration: 0.2), value: model.phase)
        .animation(.easeOut(duration: 0.2), value: model.isPaused)
        .sheet(isPresented: $showPlayers) { PlayersView() }
        .onAppear {
            guard scene == nil else { return }
            let screen = UIScreen.main.bounds.size
            let width: CGFloat = 390
            let newScene = GameScene(size: CGSize(width: width, height: (width * screen.height / screen.width).rounded()), model: model)
            scene = newScene
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            if model.phase == .playing { scene?.setPaused(true) }
        }
        .statusBarHidden(true)
    }

    private var hud: some View {
        VStack(spacing: 0) {
            if model.phase != .over {
                BannerAdView(width: 320)
                    .frame(width: 320, height: 50)
                    .padding(.top, 4)
            }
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
                .accessibilityLabel("Pause")
                Spacer()
                JFChip(icon: "trophy.fill", text: "\(max(model.best, model.score))", tint: JF.coin)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            Text("\(model.score)")
                .font(.system(size: 96, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: JF.ink.opacity(0.35), radius: 0, x: 0, y: 5)
                .scaleEffect(scorePop ? 1.18 : 1)
                .contentTransition(.numericText())
                .opacity(model.phase == .over ? 0 : 1)
                .onChange(of: model.score) { _ in
                    withAnimation(.spring(response: 0.18, dampingFraction: 0.5)) { scorePop = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) { scorePop = false }
                    }
                }
                .accessibilityLabel("Score \(model.score)")

            Spacer()

            if model.phase == .ready {
                VStack(spacing: 6) {
                    Image(systemName: "hand.tap.fill")
                        .font(.system(size: 30, weight: .bold))
                    Text(model.score == 0 ? "Tap anywhere to kick!" : "Tap to keep going!")
                        .font(.system(size: 20, weight: .black, design: .rounded))
                }
                .foregroundStyle(.white)
                .shadow(color: JF.ink.opacity(0.4), radius: 0, x: 0, y: 3)
                .padding(.bottom, 60)
                .allowsHitTesting(false)
            }
        }
    }
}

private struct PauseOverlay: View {
    let onResume: () -> Void
    let onHome: () -> Void

    var body: some View {
        ZStack {
            JF.ink.opacity(0.45).ignoresSafeArea()
            VStack(spacing: 14) {
                Text("Paused")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(JF.ink)
                Button("Resume", action: onResume)
                    .buttonStyle(JFButtonStyle(color: JF.brand))
                Button("Home", action: onHome)
                    .buttonStyle(JFButtonStyle(color: .white, textColor: JF.ink))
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
