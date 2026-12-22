// App Store artwork: the game's own vector fruits, coins and players around a photo of the game.
// Built by compose.sh for Mac Catalyst, together with the game's GameScene.swift drawing code.
import ImageIO
import SwiftUI
import UIKit

struct Content: Decodable {
    struct Chips: Decodable { let perfect: String; let newBest: String; let coins: String }
    let locale: String
    let headlines: [String: [String]]
    let chips: Chips
}

extension Color {
    static let ink = Color(uiColor: JFColor.ink)
    static let brand = Color(uiColor: JFColor.brand)
    static let coin = Color(uiColor: JFColor.coin)
    static let grass = Color(uiColor: JFColor.grass)
    static let sky = Color(uiColor: JFColor.skyTop)
    static let skyLight = Color(uiColor: JFColor.skyBottom)
    static let cream = Color(uiColor: JFColor.cream)
    static let perfect = Color(uiColor: JFColor.perfect)
    static func hex(_ v: UInt32) -> Color { Color(uiColor: UIColor(hex: v)) }
}

extension Font {
    static func jf(_ size: CGFloat, _ weight: Font.Weight = .black) -> Font { .system(size: size, weight: weight, design: .rounded) }
}

extension View {
    /// The game's lettering: white with a solid ink outline and a drop under it.
    func outlined(_ width: CGFloat = 2.2, drop: CGFloat = 4) -> some View {
        shadow(color: .ink, radius: 0, x: width, y: 0).shadow(color: .ink, radius: 0, x: -width, y: 0)
            .shadow(color: .ink, radius: 0, x: 0, y: width).shadow(color: .ink, radius: 0, x: 0, y: -width)
            .shadow(color: .ink.opacity(0.35), radius: 0, x: 0, y: drop)
    }
    func soft() -> some View { shadow(color: .ink.opacity(0.18), radius: 10, y: 6) }
}

struct Phone: View {
    let screen: UIImage
    let width: CGFloat
    var body: some View {
        let bezel = width * 0.026
        let radius = width * 0.155
        Image(uiImage: screen).resizable().interpolation(.high).aspectRatio(contentMode: .fit)
            .frame(width: width - bezel * 2)
            .clipShape(RoundedRectangle(cornerRadius: radius - bezel, style: .continuous))
            .overlay(alignment: .top) { Capsule().fill(.black).frame(width: width * 0.29, height: width * 0.085).padding(.top, width * 0.032) }
            .padding(bezel)
            .background(Color.ink, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .shadow(color: .ink.opacity(0.25), radius: 26, y: 14)
    }
}

struct BackCard: View {
    let color: Color
    let size: CGSize
    let angle: Double
    var body: some View {
        RoundedRectangle(cornerRadius: 44, style: .continuous).fill(color)
            .frame(width: size.width, height: size.height).rotationEffect(.degrees(angle))
    }
}

/// One of the game's fruits, drawn by the game's own FruitArt.
struct Fruit: View {
    let kind: FruitKind
    var size: CGFloat = 60
    var angle: Double = 0
    var body: some View {
        Image(uiImage: kind.image(size: size)).rotationEffect(.degrees(angle)).soft()
    }
}

/// The game's coin.
struct Coin: View {
    var size: CGFloat = 40
    var body: some View {
        ZStack {
            Circle().fill(Color.coin)
            Circle().stroke(Color.hex(0xE0A100), lineWidth: size * 0.12).padding(size * 0.12)
            Text(verbatim: "$").font(.jf(size * 0.55)).foregroundStyle(Color.hex(0xB07A00))
        }
        .frame(width: size, height: size).soft()
    }
}

/// Colored pill like the game's badges.
struct Badge: View {
    let text: String
    var color: Color = .coin
    var textColor: Color = .ink
    var size: CGFloat = 20
    var body: some View {
        Text(verbatim: text).font(.jf(size)).foregroundStyle(textColor).lineLimit(1).fixedSize()
            .padding(.horizontal, size * 0.75).padding(.vertical, size * 0.4)
            .background(color, in: Capsule()).soft()
    }
}

/// A player's head and shoulders in a round white sticker.
struct PlayerSticker: View {
    let skin: PlayerSkin
    var size: CGFloat = 78
    var body: some View {
        Image(uiImage: PlayerArt.portrait(skin, size: size))
            .frame(width: size, height: size)
            .background(Color.sky.opacity(0.35), in: Circle())
            .clipShape(Circle())
            .padding(5).background(.white, in: Circle()).soft()
    }
}

struct Lock: View {
    var body: some View {
        Image(systemName: "lock.fill").font(.system(size: 18, weight: .black)).foregroundStyle(.white)
            .frame(width: 40, height: 40).background(Color.ink.opacity(0.8), in: Circle()).soft()
    }
}

/// A simple trophy: cup, handles and base in coin gold.
struct Trophy: View {
    var body: some View {
        ZStack {
            Circle().stroke(Color.hex(0xE0A100), lineWidth: 7).frame(width: 30, height: 30).offset(x: -22, y: -10)
            Circle().stroke(Color.hex(0xE0A100), lineWidth: 7).frame(width: 30, height: 30).offset(x: 22, y: -10)
            UnevenRoundedRectangle(topLeadingRadius: 6, bottomLeadingRadius: 26, bottomTrailingRadius: 26, topTrailingRadius: 6, style: .continuous)
                .fill(Color.coin).frame(width: 50, height: 46).offset(y: -8)
            Rectangle().fill(Color.hex(0xE0A100)).frame(width: 12, height: 14).offset(y: 20)
            RoundedRectangle(cornerRadius: 5, style: .continuous).fill(Color.ink).frame(width: 40, height: 12).offset(y: 31)
            Circle().fill(.white.opacity(0.55)).frame(width: 10, height: 10).offset(x: -11, y: -18)
        }
        .frame(width: 84, height: 84).soft()
    }
}

struct Drops: View {
    let color: UIColor
    var body: some View {
        ZStack {
            ForEach(Array([(-26.0, -8.0, 9.0), (-8, -26, 7), (14, -20, 10), (28, -2, 6), (-20, 12, 6)].enumerated()), id: \.offset) { _, d in
                Circle().fill(Color(uiColor: color)).frame(width: d.2, height: d.2).offset(x: d.0, y: d.1)
            }
        }
    }
}

struct Theme {
    let top: Color, bottom: Color, left: Color, right: Color
    var title = Color.white
    static let shots: [(name: String, theme: Theme)] = [
        ("start", Theme(top: .sky, bottom: .skyLight, left: .hex(0xBEE8B0), right: .hex(0xFFE08A))),
        ("gameplay", Theme(top: .brand, bottom: .hex(0xFFA866), left: .hex(0xFFD93D), right: .hex(0xFFC4A0))),
        ("players", Theme(top: .hex(0x4D96FF), bottom: .hex(0x9CC6FF), left: .hex(0xC77DFF), right: .hex(0xFFE08A))),
        ("fruit", Theme(top: .grass, bottom: .hex(0x9EDC8C), left: .hex(0xFFE14D), right: .hex(0xFF9F8A))),
        ("gameover", Theme(top: .hex(0x3B3F6B), bottom: .hex(0x5B5F9B), left: .brand, right: .hex(0x6BCB77))),
    ]
}

struct Artwork: View {
    let shot: String
    let theme: Theme
    let content: Content
    let screen: UIImage

    private var headline: [String] { content.headlines[shot] ?? [] }

    /// One size for every line: the largest at which the longest line fits.
    private var headlineSize: CGFloat {
        let system = UIFont.systemFont(ofSize: 100, weight: .black)
        let font = system.fontDescriptor.withDesign(.rounded).map { UIFont(descriptor: $0, size: 100) } ?? system
        let longest = headline.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 1
        return min(46, 380 / longest * 100)
    }

    private func skin(_ id: String) -> PlayerSkin { PlayerSkin.roster.first { $0.id == id } ?? PlayerSkin.roster[0] }

    @ViewBuilder private var stickers: some View {
        let c = content.chips
        switch shot {
        case "gameplay":
            Badge(text: c.perfect, color: .perfect, size: 22).rotationEffect(.degrees(-8)).offset(x: -112, y: 196)
            Fruit(kind: .lemon, size: 56, angle: 18).offset(x: 168, y: 178)
            Drops(color: FruitKind.lemon.juice).offset(x: 150, y: 220)
            Fruit(kind: .watermelon, size: 66, angle: -12).offset(x: -176, y: 262)
            Coin(size: 36).offset(x: 172, y: 262)
        case "players":
            PlayerSticker(skin: skin("rookie")).rotationEffect(.degrees(-8)).offset(x: -150, y: 200)
            Lock().offset(x: -108, y: 172)
            Coin(size: 44).offset(x: 150, y: 186)
            Coin(size: 36).offset(x: 180, y: 226)
            Coin(size: 30).offset(x: 132, y: 240)
            Fruit(kind: .orange, size: 50, angle: 10).offset(x: -184, y: 280)
        case "fruit":
            Fruit(kind: .pineapple, size: 74, angle: -14).offset(x: -160, y: 196)
            Fruit(kind: .strawberry, size: 54, angle: 12).offset(x: 162, y: 178)
            Fruit(kind: .coconut, size: 56, angle: 0).offset(x: 176, y: 250)
            Fruit(kind: .pear, size: 52, angle: -10).offset(x: -184, y: 280)
        case "gameover":
            Trophy().rotationEffect(.degrees(-8)).offset(x: -156, y: 200)
            Badge(text: c.newBest, size: 17).rotationEffect(.degrees(8)).offset(x: 112, y: 190)
            Coin(size: 40).offset(x: 170, y: 250)
            Fruit(kind: .peach, size: 52, angle: 14).offset(x: -182, y: 286)
        default:
            Fruit(kind: .apple, size: 62, angle: -14).offset(x: -168, y: 194)
            Fruit(kind: .orange, size: 58, angle: 8).offset(x: 166, y: 176)
            Fruit(kind: .watermelon, size: 68, angle: 14).offset(x: 176, y: 262)
            Coin(size: 38).offset(x: -180, y: 268)
        }
    }

    private var header: some View {
        ZStack(alignment: .top) {
            VStack(spacing: -2) {
                ForEach(headline, id: \.self) { Text(verbatim: $0).font(.jf(headlineSize)).lineLimit(1).fixedSize() }
            }
            .foregroundStyle(theme.title).outlined()
            .frame(width: 440).padding(.top, 62)
            stickers
        }
        .frame(width: 440, height: 336, alignment: .top)
    }

    var body: some View {
        let size = CGSize(width: 440, height: 956)
        ZStack(alignment: .top) {
            LinearGradient(colors: [theme.top, theme.bottom], startPoint: .top, endPoint: .bottom)
            BackCard(color: theme.left, size: CGSize(width: 330, height: 430), angle: -16).offset(x: -size.width * 0.43, y: 323)
            BackCard(color: theme.right, size: CGSize(width: 320, height: 420), angle: 17).offset(x: size.width * 0.44, y: 450)
            Phone(screen: screen, width: 348).offset(y: 336)
            header
        }
        .frame(width: size.width, height: size.height).clipped()
        .environment(\.locale, Locale(identifier: content.locale))
        .environment(\.colorScheme, .light)
    }
}

@main
struct Compose {
    @MainActor static func write(_ view: some View, scale: CGFloat, to path: String) throws {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        renderer.isOpaque = true // App Store rejects transparency.
        guard let image = renderer.cgImage else { throw CocoaError(.fileWriteUnknown) }
        // Redraw into an RGB bitmap with no alpha, so the PNG has no alpha channel at all.
        let width = image.width, height = image.height
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
        else { throw CocoaError(.fileWriteUnknown) }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        let url = URL(fileURLWithPath: path)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        guard let flat = context.makeImage(),
              let destination = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)
        else { throw CocoaError(.fileWriteUnknown) }
        CGImageDestinationAddImage(destination, flat, nil)
        guard CGImageDestinationFinalize(destination) else { throw CocoaError(.fileWriteUnknown) }
        print("\(path) \(image.width)x\(image.height)")
    }

    @MainActor static func main() throws {
        let arguments = CommandLine.arguments // content.json, screens dir, out dir
        guard arguments.count == 4 else { print("usage: compose <content.json> <screens-dir> <out-dir>"); exit(2) }
        let all = try JSONDecoder().decode([String: Content].self, from: Data(contentsOf: URL(fileURLWithPath: arguments[1])))
        for (language, content) in all.sorted(by: { $0.key < $1.key }) {
            for (index, item) in Theme.shots.enumerated() {
                let photo = "\(arguments[2])/\(language)-\(item.name).png"
                guard let screen = UIImage(contentsOfFile: photo) else { print("missing \(photo)"); continue }
                try write(Artwork(shot: item.name, theme: item.theme, content: content, screen: screen), scale: 3,
                          to: "\(arguments[3])/\(language)/\(index + 1)-\(item.name).png")
            }
        }
    }
}
