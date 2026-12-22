//
//  StartViewNew.swift
//  fruitball
//
//  Created by Diego Henrick on 16/04/24.
//

import SwiftUI

// MARK: - Design tokens and shared pieces

enum JF {
    static let ink = Color(jf: JFColor.ink)
    static let cream = Color(jf: JFColor.cream)
    static let brand = Color(jf: JFColor.brand)
    static let coin = Color(jf: JFColor.coin)
    static let grass = Color(jf: JFColor.grass)
    static let sky = Color(jf: JFColor.skyTop)
    static let skyLight = Color(jf: JFColor.skyBottom)
}

extension View {
    func jfShadow() -> some View { shadow(color: JF.ink.opacity(0.18), radius: 14, x: 0, y: 8) }
}

/// Big rounded button with a darker "lip" underneath, like a game button.
struct JFButtonStyle: ButtonStyle {
    var color: Color
    var textColor: Color = .white
    var height: CGFloat = 58

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: height > 52 ? 21 : 17, weight: .black, design: .rounded))
            .foregroundStyle(textColor)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 20, style: .continuous).fill(JF.ink.opacity(0.22)).offset(y: configuration.isPressed ? 1 : 5)
                    RoundedRectangle(cornerRadius: 20, style: .continuous).fill(color)
                }
            )
            .offset(y: configuration.isPressed ? 4 : 0)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
            .contentShape(Rectangle())
    }
}

struct CoinIcon: View {
    var size: CGFloat = 18
    var body: some View {
        ZStack {
            Circle().fill(JF.coin)
            Circle().stroke(Color(jf: UIColor(hex: 0xE0A100)), lineWidth: size * 0.12).padding(size * 0.12)
            Text("$").font(.system(size: size * 0.55, weight: .black, design: .rounded)).foregroundStyle(Color(jf: UIColor(hex: 0xB07A00)))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

struct JFChip: View {
    var icon: String? = nil
    var coin = false
    let text: String
    var tint: Color = JF.ink

    var body: some View {
        HStack(spacing: 6) {
            if coin { CoinIcon(size: 20) }
            if let icon { Image(systemName: icon).foregroundStyle(tint) }
            Text(text)
                .foregroundStyle(JF.ink)
                .contentTransition(.numericText())
        }
        .font(.system(size: 17, weight: .black, design: .rounded))
        .padding(.horizontal, 14)
        .frame(height: 40)
        .background(.white, in: Capsule())
        .jfShadow()
    }
}

/// Sky, sun, hills and grass, drawn in code.
struct FieldBackground: View {
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                LinearGradient(colors: [JF.sky, JF.skyLight], startPoint: .top, endPoint: .bottom)
                Ellipse().fill(Color(jf: JFColor.hillFar)).frame(width: geo.size.width * 1.4, height: 260)
                    .offset(x: -geo.size.width * 0.3, y: -geo.size.height * 0.16)
                Ellipse().fill(Color(jf: JFColor.hill)).frame(width: geo.size.width * 1.3, height: 240)
                    .offset(x: geo.size.width * 0.35, y: -geo.size.height * 0.14)
                Rectangle().fill(JF.grass).frame(height: geo.size.height * 0.24)
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Start screen

struct StartViewNew: View {
    let gameService = GameService()
    @ObservedObject private var store = SkinStore.shared
    @State private var playing = false
    @State private var showPlayers = false
    @State private var bounce = false
    @State private var best = UserDefaults.standard.integer(forKey: "highscore")

    var body: some View {
        ZStack {
            FieldBackground()

            VStack(spacing: 0) {
                HStack {
                    JFChip(icon: "trophy.fill", text: "\(best)", tint: JF.coin)
                    Spacer()
                    JFChip(coin: true, text: "\(store.coins)")
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                Spacer(minLength: 10)

                logo

                Spacer(minLength: 10)

                Button { showPlayers = true } label: {
                    VStack(spacing: 6) {
                        Image(uiImage: PlayerArt.preview(store.selected))
                            .resizable()
                            .scaledToFit()
                            .frame(height: 190)
                        HStack(spacing: 6) {
                            Text(store.selected.name)
                            Image(systemName: "chevron.right").font(.system(size: 13, weight: .black))
                        }
                        .font(.system(size: 17, weight: .black, design: .rounded))
                        .foregroundStyle(JF.ink)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(.white, in: Capsule())
                        .jfShadow()
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Player: \(store.selected.name). Change player")

                Spacer(minLength: 16)

                VStack(spacing: 12) {
                    Button { playing = true } label: {
                        Label("PLAY", systemImage: "play.fill")
                    }
                    .buttonStyle(JFButtonStyle(color: JF.brand, height: 64))

                    HStack(spacing: 12) {
                        Button { showPlayers = true } label: { Label("Players", systemImage: "tshirt.fill") }
                            .buttonStyle(JFButtonStyle(color: .white, textColor: JF.ink, height: 52))
                        Button { gameService.showLeaderboard() } label: { Label("Ranking", systemImage: "trophy.fill") }
                            .buttonStyle(JFButtonStyle(color: .white, textColor: JF.ink, height: 52))
                    }
                }
                .padding(.horizontal, 28)

                BannerAdView(width: 320)
                    .frame(width: 320, height: 50)
                    .padding(.top, 14)
                    .padding(.bottom, 4)
            }
        }
        .fullScreenCover(isPresented: $playing, onDismiss: {
            best = UserDefaults.standard.integer(forKey: "highscore")
        }) {
            GameSceneView(onHome: { playing = false })
        }
        .sheet(isPresented: $showPlayers) { PlayersView() }
        .onAppear {
            best = UserDefaults.standard.integer(forKey: "highscore")
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-autoplay") { playing = true }
            #endif
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) { bounce = true }
            gameService.authenticate { error in
                if let error { print("Game Center: \(error)") }
            }
        }
    }

    private var logo: some View {
        VStack(spacing: -10) {
            HStack(spacing: 4) {
                ForEach([FruitKind.apple, .orange, .watermelon], id: \.self) { kind in
                    Image(uiImage: kind.image(size: 46))
                        .rotationEffect(.degrees(kind == .orange ? 0 : (kind == .apple ? -14 : 14)))
                        .offset(y: bounce ? (kind == .orange ? -12 : -4) : 0)
                }
            }
            .padding(.bottom, 14)
            Text("JUGGLING")
                .font(.system(size: 46, weight: .black, design: .rounded))
            Text("FRUITS")
                .font(.system(size: 62, weight: .black, design: .rounded))
                .foregroundStyle(JF.brand)
        }
        .foregroundStyle(.white)
        .shadow(color: JF.ink.opacity(0.35), radius: 0, x: 0, y: 5)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Juggling Fruits")
    }
}

// MARK: - Players

struct PlayersView: View {
    @ObservedObject private var store = SkinStore.shared
    @Environment(\.dismiss) private var dismiss
    @State private var shakeID: String?
    @State private var message: String?

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 14)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Every kick earns a coin. Spend them on new players.")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(JF.ink.opacity(0.6))

                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(PlayerSkin.roster) { skin in
                            card(skin)
                        }
                    }

                    Text("Parody players, made for fun. Not affiliated with any real player, club or league.")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(JF.ink.opacity(0.45))
                        .padding(.top, 6)
                }
                .padding(20)
            }
            .background(JF.cream.ignoresSafeArea())
            .navigationTitle("Players")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").font(.system(size: 14, weight: .black)).foregroundStyle(JF.ink)
                    }
                    .accessibilityLabel("Close")
                }
                ToolbarItem(placement: .primaryAction) {
                    HStack(spacing: 6) {
                        CoinIcon(size: 18)
                        Text("\(store.coins)").font(.system(size: 16, weight: .black, design: .rounded)).foregroundStyle(JF.ink)
                    }
                }
            }
            .overlay(alignment: .bottom) {
                if let message {
                    Text(message)
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(JF.ink, in: Capsule())
                        .padding(.bottom, 24)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }

    private func card(_ skin: PlayerSkin) -> some View {
        let owned = store.owned.contains(skin.id)
        let selected = store.selectedID == skin.id
        let affordable = store.coins >= skin.price
        return Button {
            if store.buyOrSelect(skin) {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            } else {
                UINotificationFeedbackGenerator().notificationOccurred(.warning)
                withAnimation(.default) { shakeID = skin.id }
                show("\(skin.price - store.coins) more coins for \(skin.name)")
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { shakeID = nil }
            }
        } label: {
            VStack(spacing: 8) {
                Image(uiImage: PlayerArt.preview(skin))
                    .resizable().scaledToFit()
                    .frame(height: 130)
                    .saturation(owned ? 1 : 0.5)
                    .opacity(owned ? 1 : 0.85)
                    .overlay(alignment: .topTrailing) {
                        if !owned {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 13, weight: .black))
                                .foregroundStyle(.white)
                                .frame(width: 28, height: 28)
                                .background(JF.ink.opacity(0.7), in: Circle())
                        }
                    }
                Text(skin.name)
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(JF.ink)
                    .lineLimit(1).minimumScaleFactor(0.75)
                Group {
                    if selected {
                        Label("Playing", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(JF.grass)
                    } else if owned {
                        Text("Select").foregroundStyle(JF.brand)
                    } else {
                        HStack(spacing: 4) {
                            CoinIcon(size: 16)
                            Text("\(skin.price)").foregroundStyle(affordable ? JF.ink : JF.ink.opacity(0.45))
                        }
                    }
                }
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .frame(height: 22)
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(selected ? JF.sky.opacity(0.25) : Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(selected ? JF.sky : .clear, lineWidth: 3)
            )
            .offset(x: shakeID == skin.id ? 6 : 0)
            .animation(shakeID == skin.id ? .default.repeatCount(3, autoreverses: true).speed(4) : .default, value: shakeID)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(owned ? "\(skin.name), \(selected ? "playing" : "owned")" : "\(skin.name), \(skin.price) coins")
    }

    private func show(_ text: String) {
        withAnimation { message = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { if message == text { message = nil } }
        }
    }
}

#Preview {
    StartViewNew()
}
