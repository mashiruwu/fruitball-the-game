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
    /// Darker brand and grass for text on white or cream (4.5:1 and up); the bright ones fill shapes.
    static let brandText = Color(red: 0xC2 / 255, green: 0x41 / 255, blue: 0x0C / 255)
    static let grassText = Color(red: 0x2E / 255, green: 0x7D / 255, blue: 0x32 / 255)
    /// Secondary ink: the lightest that still reads at 4.5:1 on cream and white.
    static let inkSoft = Color(jf: JFColor.ink).opacity(0.7)
}

extension View {
    func jfShadow() -> some View { shadow(color: JF.ink.opacity(0.18), radius: 14, x: 0, y: 8) }

    /// Rounded system font that follows Dynamic Type, capped so game screens keep their shape.
    func jfFont(_ size: CGFloat, _ weight: Font.Weight, relativeTo style: Font.TextStyle = .body) -> some View {
        modifier(JFFont(size: size, weight: weight, style: style))
    }

    /// A solid ink outline plus a drop shadow, so white text reads over clouds and the sun.
    func jfOutline(width: CGFloat = 2.5, drop: CGFloat = 5) -> some View {
        let ink = JF.ink
        return self
            .shadow(color: ink, radius: 0, x: width, y: 0)
            .shadow(color: ink, radius: 0, x: -width, y: 0)
            .shadow(color: ink, radius: 0, x: 0, y: width)
            .shadow(color: ink, radius: 0, x: 0, y: -width)
            .shadow(color: ink.opacity(0.35), radius: 0, x: 0, y: drop)
    }
}

struct JFFont: ViewModifier {
    @ScaledMetric private var scaled: CGFloat
    private let size: CGFloat
    private let weight: Font.Weight

    init(size: CGFloat, weight: Font.Weight, style: Font.TextStyle) {
        self.size = size
        self.weight = weight
        _scaled = ScaledMetric(wrappedValue: size, relativeTo: style)
    }

    func body(content: Content) -> some View {
        content.font(.system(size: min(scaled, size * 1.5), weight: weight, design: .rounded))
    }
}

/// Speaker button that mutes or unmutes every sound; the choice is kept between launches.
struct SoundToggle: View {
    @ObservedObject private var sound = SFX.shared
    var size: CGFloat = 40

    var body: some View {
        Button {
            sound.isMuted.toggle()
            SFX.shared.play(.tap)
        } label: {
            Image(systemName: sound.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                .font(.system(size: size * 0.42, weight: .black))
                .foregroundStyle(JF.ink)
                .frame(width: size, height: size)
                .background(.white, in: Circle())
                .jfShadow()
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Sound"))
        .accessibilityValue(Text(sound.isMuted ? "Off" : "On"))
    }
}

/// Big rounded button with a darker "lip" underneath, like a game button.
struct JFButtonStyle: ButtonStyle {
    @Environment(\.dynamicTypeSize) private var typeSize
    var color: Color
    var textColor: Color = .white
    var height: CGFloat = 58

    init(color: Color, textColor: Color = .white, height: CGFloat = 58) {
        self.color = color
        self.textColor = textColor
        self.height = height
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .jfFont(height > 52 ? 21 : 17, .black, relativeTo: .headline)
            .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.7)
            .padding(.vertical, typeSize.isAccessibilitySize ? 6 : 0)
            .padding(.horizontal, 10)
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
            .onChange(of: configuration.isPressed) { pressed in
                if pressed { SFX.shared.play(.tap) }
            }
    }
}

struct CoinIcon: View {
    var size: CGFloat = 18
    var body: some View {
        ZStack {
            Circle().fill(JF.coin)
            Circle().stroke(Color(jf: UIColor(hex: 0xE0A100)), lineWidth: size * 0.12).padding(size * 0.12)
            Text(verbatim: "$").font(.system(size: size * 0.55, weight: .black, design: .rounded)).foregroundStyle(Color(jf: UIColor(hex: 0xB07A00)))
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
            Text(verbatim: text)
                .foregroundStyle(JF.ink)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .jfFont(16, .black)
        .padding(.horizontal, 11)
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
    private let gameService = GameService.shared
    @ObservedObject private var ads = AdMobManager.shared
    @ObservedObject private var store = SkinStore.shared
    @State private var playing = false
    @State private var showPlayers = false
    @State private var showMissions = false
    @ObservedObject private var missions = DailyMissions.shared
    @State private var bounce = false
    @State private var best = UserDefaults.standard.integer(forKey: "highscore")
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Short screens (iPhone SE, mini) get a smaller player so nothing is pushed off screen.
    private var tall: Bool { UIScreen.main.bounds.height > 840 }
    private var compactHeight: Bool { UIScreen.main.bounds.height < 700 || typeSize.isAccessibilitySize }

    var body: some View {
        ZStack {
            FieldBackground()

            VStack(spacing: 0) {
                HStack(spacing: 6) {
                    JFChip(icon: "trophy.fill", text: "\(best)", tint: JF.coin)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Text("Best score: \(best)"))
                    Button { showMissions = true } label: {
                        JFChip(icon: missions.doneCount == missions.missions.count ? "checkmark.seal.fill" : "target",
                               text: "\(missions.doneCount)/\(missions.missions.count)", tint: JF.grass)
                            .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text("Daily missions"))
                    .accessibilityValue(Text(verbatim: "\(missions.doneCount)/\(missions.missions.count)"))
                    .accessibilityAddTraits(.isButton)
                    Spacer(minLength: 0)
                    if ads.privacyOptionsRequired {
                        Button { ads.presentPrivacyOptions() } label: {
                            Image(systemName: "hand.raised.fill")
                                .font(.system(size: 16, weight: .black))
                                .foregroundStyle(JF.ink)
                                .frame(width: 40, height: 40)
                                .background(.white, in: Circle())
                                .jfShadow()
                                .frame(minWidth: 44, minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text("Privacy settings"))
                    }
                    SoundToggle()
                    JFChip(coin: true, text: "\(store.coins)")
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Text("\(store.coins) coins"))
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)

                Spacer(minLength: 10)

                logo

                Spacer(minLength: 10)

                Button { showPlayers = true } label: {
                    VStack(spacing: 6) {
                        Image(uiImage: PlayerArt.preview(store.selected))
                            .resizable()
                            .scaledToFit()
                            .frame(height: compactHeight ? 130 : tall ? 240 : 190)
                        HStack(spacing: 6) {
                            Text(verbatim: store.selected.name)
                            Image(systemName: "chevron.right").font(.system(size: 13, weight: .black))
                        }
                        .jfFont(17, .black)
                        .foregroundStyle(JF.ink)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(.white, in: Capsule())
                        .jfShadow()
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text("Player: \(store.selected.name). Change player"))

                Spacer(minLength: 16)

                VStack(spacing: 12) {
                    Button { playing = true } label: {
                        Label("PLAY", systemImage: "play.fill")
                    }
                    .buttonStyle(JFButtonStyle(color: JF.brand, height: 64))

                    (typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))) {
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
        .sheet(isPresented: $showMissions) {
            ScrollView {
                MissionsCard().padding(20)
            }
            .background(JF.cream.ignoresSafeArea())
            .presentationDetents([.medium, .large])
        }
        .onAppear {
            missions.refreshIfNewDay()
            best = UserDefaults.standard.integer(forKey: "highscore")
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-autoplay") { playing = true }
            if ProcessInfo.processInfo.arguments.contains("-renderIcon") { IconArt.export() }
            switch ScreenshotMode.scene {
            case "gameplay", "fruit", "gameover", "pause", "ready": playing = true
            case "players", "toast": showPlayers = true
            default: break
            }
            #endif
            if !ScreenshotMode.isOn && !reduceMotion {
                withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) { bounce = true }
            }
            guard !ScreenshotMode.isOn else { return }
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
            Text(verbatim: "JUGGLING")
                .font(.system(size: compactHeight ? 38 : 46, weight: .black, design: .rounded))
            Text(verbatim: "FRUITS")
                .font(.system(size: compactHeight ? 50 : 62, weight: .black, design: .rounded))
                .foregroundStyle(JF.brand)
        }
        .foregroundStyle(.white)
        .shadow(color: JF.ink.opacity(0.35), radius: 0, x: 0, y: 5)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "Juggling Fruits"))
        .accessibilityAddTraits(.isHeader)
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
                        .jfFont(15, .semibold)
                        .foregroundStyle(JF.inkSoft)

                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(PlayerSkin.roster) { skin in
                            card(skin)
                        }
                    }

                    Text("Parody players, made for fun. Not affiliated with any real player, club or league.")
                        .jfFont(12, .medium, relativeTo: .footnote)
                        .foregroundStyle(JF.inkSoft)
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
                    .accessibilityLabel(Text("Close"))
                }
                ToolbarItem(placement: .primaryAction) {
                    HStack(spacing: 6) {
                        CoinIcon(size: 18)
                        Text(verbatim: "\(store.coins)").jfFont(16, .black).foregroundStyle(JF.ink)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text("\(store.coins) coins"))
                }
            }
            #if DEBUG
            .onAppear {
                // QA scene: the "not enough coins" message for the priciest player.
                if ScreenshotMode.scene == "toast", let last = PlayerSkin.roster.last {
                    message = String(localized: "\(last.price - store.coins) more coins for \(last.name)")
                }
            }
            #endif
            .overlay(alignment: .bottom) {
                if let message {
                    Text(verbatim: message)
                        .jfFont(15, .heavy)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(JF.ink, in: Capsule())
                        .padding(.horizontal, 20)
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
            let wasOwned = owned
            if store.buyOrSelect(skin) {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                if wasOwned {
                    SFX.shared.play(.tap)
                } else {
                    SFX.shared.play(.coin)
                    show(String(localized: "\(skin.name) unlocked!"))
                }
            } else {
                UINotificationFeedbackGenerator().notificationOccurred(.warning)
                withAnimation(.default) { shakeID = skin.id }
                show(String(localized: "\(skin.price - store.coins) more coins for \(skin.name)"))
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
                Text(verbatim: skin.name)
                    .jfFont(15, .black)
                    .foregroundStyle(JF.ink)
                    .lineLimit(1).minimumScaleFactor(0.75)
                Group {
                    if selected {
                        Label("Playing", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(JF.grassText)
                    } else if owned {
                        Text("Select").foregroundStyle(JF.brandText)
                    } else {
                        HStack(spacing: 4) {
                            CoinIcon(size: 16)
                            Text(verbatim: "\(skin.price)").foregroundStyle(affordable ? JF.ink : JF.inkSoft)
                        }
                    }
                }
                .jfFont(14, .heavy)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(minHeight: 22)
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
        .accessibilityLabel(owned
            ? (selected ? Text("\(skin.name), playing") : Text("\(skin.name), owned"))
            : Text("\(skin.name), \(skin.price) coins"))
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityHint(selected ? Text(verbatim: "") : owned ? Text("Plays with this player") : Text("Buys this player"))
    }

    private func show(_ text: String) {
        withAnimation { message = text }
        UIAccessibility.post(notification: .announcement, argument: text)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { if message == text { message = nil } }
        }
    }
}

#if DEBUG
/// The app icon, drawn with the game's own art. `-renderIcon` writes icon.png to Documents.
enum IconArt {
    static func export() {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let image = UIGraphicsImageRenderer(size: CGSize(width: 1024, height: 1024), format: format).image { draw($0.cgContext) }
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("icon.png")
        try? image.pngData()?.write(to: url)
    }

    private static func draw(_ ctx: CGContext) {
        let colors = [JFColor.skyTop.cgColor, JFColor.skyBottom.cgColor] as CFArray
        let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1])!
        ctx.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: 900), options: .drawsAfterEndLocation)
        JFColor.sun.withAlphaComponent(0.35).setFill()
        UIBezierPath(ovalIn: CGRect(x: 690, y: -110, width: 460, height: 460)).fill()
        JFColor.sun.setFill()
        UIBezierPath(ovalIn: CGRect(x: 760, y: -40, width: 320, height: 320)).fill()
        JFColor.grass.setFill()
        UIBezierPath(rect: CGRect(x: 0, y: 870, width: 1024, height: 154)).fill()

        // Leg from the left edge, bent at the ankle, with the boot under the fruit.
        func limb(_ a: CGPoint, _ b: CGPoint, _ width: CGFloat, _ color: UIColor) {
            let path = UIBezierPath()
            path.move(to: a); path.addLine(to: b)
            path.lineWidth = width; path.lineCapStyle = .round
            color.setStroke(); path.stroke()
        }
        limb(CGPoint(x: -80, y: 560), CGPoint(x: 330, y: 790), 210, .white)
        limb(CGPoint(x: -80, y: 560), CGPoint(x: 120, y: 672), 214, JFColor.brand)
        let boot = UIBezierPath()
        boot.move(to: CGPoint(x: 250, y: 700))
        boot.addCurve(to: CGPoint(x: 520, y: 770), controlPoint1: CGPoint(x: 330, y: 700), controlPoint2: CGPoint(x: 420, y: 770))
        boot.addLine(to: CGPoint(x: 740, y: 742))
        boot.addCurve(to: CGPoint(x: 780, y: 900), controlPoint1: CGPoint(x: 880, y: 740), controlPoint2: CGPoint(x: 880, y: 890))
        boot.addLine(to: CGPoint(x: 330, y: 930))
        boot.addCurve(to: CGPoint(x: 250, y: 700), controlPoint1: CGPoint(x: 200, y: 930), controlPoint2: CGPoint(x: 190, y: 790))
        boot.close()
        JFColor.ink.setFill(); boot.fill()
        let sole = UIBezierPath(roundedRect: CGRect(x: 262, y: 888, width: 570, height: 50), cornerRadius: 25)
        JFColor.sun.setFill(); sole.fill()
        for i in 0..<3 {
            let x = 470 + CGFloat(i) * 62
            limb(CGPoint(x: x, y: 800), CGPoint(x: x + 34, y: 842), 18, .white)
        }

        // The fruit, tilted, big enough to read at 29 points.
        ctx.saveGState()
        ctx.translateBy(x: 560, y: 400)
        ctx.rotate(by: -0.3)
        ctx.translateBy(x: -290, y: -290)
        FruitArt.draw(.watermelon, in: ctx, size: 580)
        ctx.restoreGState()
    }
}
#endif

#Preview {
    StartViewNew()
}
