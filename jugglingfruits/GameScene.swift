//
//  GameScene.swift
//
//  Created by Diego Henrick on 19/03/24.
//  Redesigned in 3.0: vector art drawn in code, a jointed kicking leg,
//  aimed kicks, players you can unlock.
//

import SpriteKit
import SwiftUI
import UIKit

// MARK: - Palette

enum JFColor {
    static let skyTop = UIColor(hex: 0x6EC3FF)
    static let skyBottom = UIColor(hex: 0xD4F0FF)
    static let sun = UIColor(hex: 0xFFC93C)
    static let hill = UIColor(hex: 0x9EDC8C)
    static let hillFar = UIColor(hex: 0xBEE8B0)
    static let grass = UIColor(hex: 0x56BF68)
    static let grassStripe = UIColor(hex: 0x4BB15D)
    static let line = UIColor(white: 1, alpha: 0.85)
    static let ink = UIColor(hex: 0x1E1B2E)
    static let cream = UIColor(hex: 0xFFF7E8)
    static let brand = UIColor(hex: 0xFF7A2F)
    static let coin = UIColor(hex: 0xFFC21A)
    static let perfect = UIColor(hex: 0xFFE14D)
    static let crowd: [UIColor] = [0xFF6B6B, 0xFFD93D, 0x6BCB77, 0x4D96FF, 0xFFFFFF, 0xC77DFF, 0xFF9F45].map { UIColor(hex: $0) }
}

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(red: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: alpha)
    }
}

extension Color {
    init(jf ui: UIColor) { self.init(uiColor: ui) }
}

/// Draws an image in points with UIKit vector calls (UIKit coordinates: y grows down).
func drawImage(_ size: CGSize, _ draw: (CGContext) -> Void) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.opaque = false
    return UIGraphicsImageRenderer(size: size, format: format).image { draw($0.cgContext) }
}

// MARK: - Fruits

enum FruitKind: Int, CaseIterable {
    case orange, apple, lemon, peach, strawberry, pear, coconut, watermelon, pineapple

    var name: String {
        switch self {
        case .orange: return String(localized: "Orange")
        case .apple: return String(localized: "Apple")
        case .lemon: return String(localized: "Lemon")
        case .peach: return String(localized: "Peach")
        case .strawberry: return String(localized: "Strawberry")
        case .pear: return String(localized: "Pear")
        case .coconut: return String(localized: "Coconut")
        case .watermelon: return String(localized: "Watermelon")
        case .pineapple: return String(localized: "Pineapple")
        }
    }

    /// Width in points; heavy fruits are bigger and fall a little faster.
    var size: CGFloat {
        switch self {
        case .lemon, .strawberry: return 50
        case .orange, .apple, .peach, .pear: return 54
        case .coconut: return 58
        case .watermelon, .pineapple: return 64
        }
    }

    /// How each fruit feels against the leg: mass, bounce, grip, spin damping.
    struct Material { let mass: CGFloat; let bounce: CGFloat; let friction: CGFloat; let spinDamping: CGFloat }

    var material: Material {
        switch self {
        case .orange: return Material(mass: 0.12, bounce: 0.62, friction: 0.3, spinDamping: 0.3)
        case .apple: return Material(mass: 0.13, bounce: 0.5, friction: 0.4, spinDamping: 0.3)
        case .lemon: return Material(mass: 0.09, bounce: 0.68, friction: 0.2, spinDamping: 0.2)
        case .peach: return Material(mass: 0.12, bounce: 0.32, friction: 0.6, spinDamping: 0.5)
        case .strawberry: return Material(mass: 0.07, bounce: 0.42, friction: 0.5, spinDamping: 0.4)
        case .pear: return Material(mass: 0.14, bounce: 0.42, friction: 0.4, spinDamping: 0.3)
        case .coconut: return Material(mass: 0.26, bounce: 0.78, friction: 0.25, spinDamping: 0.15)
        case .watermelon: return Material(mass: 0.32, bounce: 0.3, friction: 0.5, spinDamping: 0.5)
        case .pineapple: return Material(mass: 0.22, bounce: 0.4, friction: 0.7, spinDamping: 0.4)
        }
    }

    /// The solid outline as circles (x, y, radius) in fractions of the picture, y up. Leaves are soft and don't count.
    /// Off-centre circles are what make a pear wobble and a pineapple tip over.
    var hull: [(x: CGFloat, y: CGFloat, r: CGFloat)] {
        switch self {
        case .orange: return [(0, -0.03, 0.435)]
        case .apple: return [(0, -0.07, 0.4)]
        case .lemon: return [(-0.24, -0.03, 0.17), (0, 0, 0.27), (0.24, 0.03, 0.17)]
        case .peach: return [(0, -0.04, 0.43)]
        case .strawberry: return [(0, 0.04, 0.37), (0, -0.25, 0.2)]
        case .pear: return [(0, -0.17, 0.29), (0, 0.2, 0.16)]
        case .coconut: return [(0, 0, 0.46)]
        case .watermelon: return [(0, 0, 0.455)]
        case .pineapple: return [(0, -0.13, 0.345), (0, 0.27, 0.13)]
        }
    }

    var juice: UIColor {
        switch self {
        case .orange: return UIColor(hex: 0xFF9A1F)
        case .apple, .strawberry, .watermelon: return UIColor(hex: 0xFF3B4E)
        case .lemon, .pineapple: return UIColor(hex: 0xFFE14D)
        case .peach: return UIColor(hex: 0xFFB27A)
        case .pear: return UIColor(hex: 0xC7E06A)
        case .coconut: return UIColor(hex: 0xFFFFFF)
        }
    }

    static func forScore(_ score: Int) -> FruitKind {
        allCases[(score / 10) % allCases.count]
    }

    func image(size override: CGFloat? = nil) -> UIImage {
        let s = override ?? size
        return drawImage(CGSize(width: s, height: s)) { ctx in FruitArt.draw(self, in: ctx, size: s) }
    }
}

enum FruitArt {
    static func draw(_ kind: FruitKind, in ctx: CGContext, size s: CGFloat) {
        func fill(_ path: UIBezierPath, _ color: UIColor) { color.setFill(); path.fill() }
        func highlight(_ rect: CGRect) {
            UIColor(white: 1, alpha: 0.45).setFill()
            UIBezierPath(ovalIn: rect).fill()
        }
        func leaf(at p: CGPoint, angle: CGFloat, length: CGFloat) {
            ctx.saveGState()
            ctx.translateBy(x: p.x, y: p.y)
            ctx.rotate(by: angle)
            let leaf = UIBezierPath()
            leaf.move(to: .zero)
            leaf.addQuadCurve(to: CGPoint(x: length, y: 0), controlPoint: CGPoint(x: length * 0.5, y: -length * 0.55))
            leaf.addQuadCurve(to: .zero, controlPoint: CGPoint(x: length * 0.5, y: length * 0.55))
            fill(leaf, UIColor(hex: 0x3DBB5A))
            ctx.restoreGState()
        }
        func stem(from p: CGPoint, height: CGFloat) {
            let stem = UIBezierPath(roundedRect: CGRect(x: p.x - s * 0.025, y: p.y - height, width: s * 0.05, height: height), cornerRadius: s * 0.025)
            fill(stem, UIColor(hex: 0x6B4423))
        }

        switch kind {
        case .orange:
            let body = CGRect(x: s * 0.06, y: s * 0.1, width: s * 0.88, height: s * 0.86)
            fill(UIBezierPath(ovalIn: body), UIColor(hex: 0xFF9A1F))
            UIColor(hex: 0xF08410).setFill()
            for (x, y) in [(0.3, 0.45), (0.62, 0.38), (0.5, 0.7), (0.72, 0.66), (0.28, 0.72)] {
                UIBezierPath(ovalIn: CGRect(x: s * x, y: s * y, width: s * 0.04, height: s * 0.04)).fill()
            }
            highlight(CGRect(x: s * 0.2, y: s * 0.2, width: s * 0.24, height: s * 0.16))
            leaf(at: CGPoint(x: s * 0.52, y: s * 0.13), angle: -0.5, length: s * 0.3)
        case .apple:
            let body = UIBezierPath()
            body.move(to: CGPoint(x: s * 0.5, y: s * 0.24))
            body.addCurve(to: CGPoint(x: s * 0.5, y: s * 0.95), controlPoint1: CGPoint(x: s * 1.08, y: s * 0.02), controlPoint2: CGPoint(x: s * 0.98, y: s * 1.02))
            body.addCurve(to: CGPoint(x: s * 0.5, y: s * 0.24), controlPoint1: CGPoint(x: s * 0.02, y: s * 1.02), controlPoint2: CGPoint(x: -s * 0.08, y: s * 0.02))
            fill(body, UIColor(hex: 0xFF3B4E))
            highlight(CGRect(x: s * 0.2, y: s * 0.32, width: s * 0.16, height: s * 0.22))
            stem(from: CGPoint(x: s * 0.5, y: s * 0.27), height: s * 0.2)
            leaf(at: CGPoint(x: s * 0.53, y: s * 0.17), angle: -0.35, length: s * 0.28)
        case .lemon:
            let body = UIBezierPath()
            body.move(to: CGPoint(x: s * 0.04, y: s * 0.55))
            body.addQuadCurve(to: CGPoint(x: s * 0.96, y: s * 0.45), controlPoint: CGPoint(x: s * 0.45, y: -s * 0.05))
            body.addQuadCurve(to: CGPoint(x: s * 0.04, y: s * 0.55), controlPoint: CGPoint(x: s * 0.55, y: s * 1.05))
            fill(body, UIColor(hex: 0xFFE14D))
            highlight(CGRect(x: s * 0.28, y: s * 0.28, width: s * 0.22, height: s * 0.12))
            leaf(at: CGPoint(x: s * 0.62, y: s * 0.22), angle: -0.7, length: s * 0.24)
        case .peach:
            let body = CGRect(x: s * 0.06, y: s * 0.12, width: s * 0.88, height: s * 0.84)
            fill(UIBezierPath(ovalIn: body), UIColor(hex: 0xFFB27A))
            UIColor(hex: 0xFF8A65, alpha: 0.7).setFill()
            UIBezierPath(ovalIn: CGRect(x: s * 0.45, y: s * 0.35, width: s * 0.45, height: s * 0.5)).fill()
            let crease = UIBezierPath()
            crease.move(to: CGPoint(x: s * 0.5, y: s * 0.18))
            crease.addQuadCurve(to: CGPoint(x: s * 0.46, y: s * 0.8), controlPoint: CGPoint(x: s * 0.34, y: s * 0.5))
            crease.lineWidth = s * 0.03
            UIColor(hex: 0xE5795A).setStroke()
            crease.stroke()
            highlight(CGRect(x: s * 0.2, y: s * 0.26, width: s * 0.16, height: s * 0.14))
            leaf(at: CGPoint(x: s * 0.52, y: s * 0.16), angle: -0.4, length: s * 0.28)
        case .strawberry:
            let body = UIBezierPath()
            body.move(to: CGPoint(x: s * 0.1, y: s * 0.3))
            body.addQuadCurve(to: CGPoint(x: s * 0.9, y: s * 0.3), controlPoint: CGPoint(x: s * 0.5, y: s * 0.12))
            body.addQuadCurve(to: CGPoint(x: s * 0.5, y: s * 0.97), controlPoint: CGPoint(x: s * 0.98, y: s * 0.7))
            body.addQuadCurve(to: CGPoint(x: s * 0.1, y: s * 0.3), controlPoint: CGPoint(x: s * 0.02, y: s * 0.7))
            fill(body, UIColor(hex: 0xFF3B4E))
            UIColor(hex: 0xFFE9A8).setFill()
            for (x, y) in [(0.3, 0.42), (0.5, 0.38), (0.7, 0.42), (0.4, 0.58), (0.6, 0.58), (0.5, 0.75), (0.25, 0.55), (0.75, 0.55)] {
                UIBezierPath(ovalIn: CGRect(x: s * x - s * 0.02, y: s * y, width: s * 0.04, height: s * 0.055)).fill()
            }
            for angle in stride(from: -1.2, through: 1.2, by: 0.6) {
                leaf(at: CGPoint(x: s * 0.5, y: s * 0.24), angle: CGFloat(angle) - .pi / 2 + .pi, length: s * 0.2)
            }
        case .pear:
            let body = UIBezierPath()
            body.move(to: CGPoint(x: s * 0.5, y: s * 0.12))
            body.addCurve(to: CGPoint(x: s * 0.5, y: s * 0.96), controlPoint1: CGPoint(x: s * 0.72, y: s * 0.12), controlPoint2: CGPoint(x: s * 1.05, y: s * 0.96))
            body.addCurve(to: CGPoint(x: s * 0.5, y: s * 0.12), controlPoint1: CGPoint(x: -s * 0.05, y: s * 0.96), controlPoint2: CGPoint(x: s * 0.28, y: s * 0.12))
            fill(body, UIColor(hex: 0xC7E06A))
            highlight(CGRect(x: s * 0.3, y: s * 0.5, width: s * 0.14, height: s * 0.2))
            stem(from: CGPoint(x: s * 0.5, y: s * 0.15), height: s * 0.14)
            leaf(at: CGPoint(x: s * 0.52, y: s * 0.08), angle: -0.3, length: s * 0.24)
        case .coconut:
            fill(UIBezierPath(ovalIn: CGRect(x: s * 0.04, y: s * 0.04, width: s * 0.92, height: s * 0.92)), UIColor(hex: 0x8B5A33))
            UIColor(hex: 0x6E4424).setFill()
            for (x, y) in [(0.36, 0.3), (0.56, 0.3), (0.46, 0.46)] {
                UIBezierPath(ovalIn: CGRect(x: s * x, y: s * y, width: s * 0.09, height: s * 0.09)).fill()
            }
            UIColor(hex: 0xA97449).setStroke()
            for i in 0..<5 {
                let line = UIBezierPath()
                let y = s * (0.6 + CGFloat(i) * 0.06)
                line.move(to: CGPoint(x: s * 0.2, y: y)); line.addLine(to: CGPoint(x: s * 0.3, y: y - s * 0.03))
                line.move(to: CGPoint(x: s * 0.65, y: y - s * 0.02)); line.addLine(to: CGPoint(x: s * 0.76, y: y))
                line.lineWidth = s * 0.02
                line.stroke()
            }
            highlight(CGRect(x: s * 0.2, y: s * 0.16, width: s * 0.16, height: s * 0.1))
        case .watermelon:
            let body = UIBezierPath(ovalIn: CGRect(x: s * 0.03, y: s * 0.06, width: s * 0.94, height: s * 0.88))
            fill(body, UIColor(hex: 0x3FAE4F))
            ctx.saveGState()
            body.addClip()
            UIColor(hex: 0x2A8A3A).setFill()
            for i in 0..<5 {
                let x = s * (0.1 + CGFloat(i) * 0.2)
                let stripe = UIBezierPath()
                stripe.move(to: CGPoint(x: x, y: 0))
                stripe.addQuadCurve(to: CGPoint(x: x, y: s), controlPoint: CGPoint(x: x + s * 0.12, y: s * 0.5))
                stripe.addLine(to: CGPoint(x: x + s * 0.08, y: s))
                stripe.addQuadCurve(to: CGPoint(x: x + s * 0.08, y: 0), controlPoint: CGPoint(x: x + s * 0.2, y: s * 0.5))
                stripe.fill()
            }
            ctx.restoreGState()
            highlight(CGRect(x: s * 0.2, y: s * 0.18, width: s * 0.2, height: s * 0.12))
        case .pineapple:
            for angle in stride(from: -0.9, through: 0.9, by: 0.45) {
                leaf(at: CGPoint(x: s * 0.5, y: s * 0.3), angle: CGFloat(angle) - .pi / 2, length: s * 0.3)
            }
            let body = UIBezierPath(ovalIn: CGRect(x: s * 0.16, y: s * 0.28, width: s * 0.68, height: s * 0.7))
            fill(body, UIColor(hex: 0xFFB830))
            ctx.saveGState()
            body.addClip()
            UIColor(hex: 0xE08E12).setStroke()
            for i in -4...4 {
                let a = UIBezierPath()
                let x = s * 0.5 + CGFloat(i) * s * 0.12
                a.move(to: CGPoint(x: x - s * 0.4, y: s * 0.2)); a.addLine(to: CGPoint(x: x + s * 0.4, y: s * 1.05))
                a.move(to: CGPoint(x: x + s * 0.4, y: s * 0.2)); a.addLine(to: CGPoint(x: x - s * 0.4, y: s * 1.05))
                a.lineWidth = s * 0.022
                a.stroke()
            }
            ctx.restoreGState()
            highlight(CGRect(x: s * 0.28, y: s * 0.42, width: s * 0.12, height: s * 0.16))
        }
    }
}

// MARK: - Players (skins)

/// Parody players: names bent just enough to be funny while you can still tell who inspired them.
struct PlayerSkin: Identifiable, Equatable {
    enum Hair { case short, slick, mohawk, bald, bun, curlyLong, ponytail, spiky, curlyShort }
    enum Extra { case none, beard, crown, headband, stubble }

    let id: String
    let name: String
    let number: Int
    let price: Int
    let jersey: UIColor
    var stripes: UIColor? = nil
    let shorts: UIColor
    let socks: UIColor
    let boots: UIColor
    let skinTone: UIColor
    let hair: Hair
    let hairColor: UIColor
    var extra: Extra = .none
    var bigSmile = false

    static let roster: [PlayerSkin] = [
        PlayerSkin(id: "rookie", name: "Fruta FC", number: 1, price: 0,
                   jersey: UIColor(hex: 0xFF7A2F), shorts: UIColor(hex: 0x1E1B2E), socks: UIColor(hex: 0xFF7A2F), boots: UIColor(hex: 0x1E1B2E), skinTone: UIColor(hex: 0xE8B48A),
                   hair: .short, hairColor: UIColor(hex: 0x4A2E1A)),
        PlayerSkin(id: "messy", name: "Messy", number: 10, price: 60,
                   jersey: UIColor(hex: 0x8FCBF5), stripes: .white, shorts: UIColor(hex: 0x1E1B2E), socks: .white, boots: UIColor(hex: 0xFF5A5A), skinTone: UIColor(hex: 0xEBC09A),
                   hair: .short, hairColor: UIColor(hex: 0x5A3A22), extra: .beard),
        PlayerSkin(id: "rolando", name: "Cristiano Rolando", number: 7, price: 120,
                   jersey: UIColor(hex: 0xE3262E), shorts: UIColor(hex: 0x16823A), socks: UIColor(hex: 0xE3262E), boots: UIColor(hex: 0xFFD23D), skinTone: UIColor(hex: 0xD9A57A),
                   hair: .slick, hairColor: UIColor(hex: 0x1C1410)),
        PlayerSkin(id: "neymer", name: "Neymer Jr.", number: 10, price: 200,
                   jersey: UIColor(hex: 0xFFDC2E), shorts: UIColor(hex: 0x1F4FC9), socks: .white, boots: UIColor(hex: 0xFF6AD5), skinTone: UIColor(hex: 0xC98C5E),
                   hair: .mohawk, hairColor: UIColor(hex: 0xF5DC8A)),
        PlayerSkin(id: "dentinho", name: "Ronaldentinho", number: 10, price: 300,
                   jersey: UIColor(hex: 0xFFDC2E), shorts: UIColor(hex: 0x1F4FC9), socks: .white, boots: .white, skinTone: UIColor(hex: 0x8D5A3B),
                   hair: .curlyLong, hairColor: UIColor(hex: 0x1A1210), extra: .headband, bigSmile: true),
        PlayerSkin(id: "mbaguete", name: "Kylian Mbaguete", number: 10, price: 400,
                   jersey: UIColor(hex: 0x1F2E6B), shorts: .white, socks: UIColor(hex: 0xE3262E), boots: UIColor(hex: 0x4DE0C8), skinTone: UIColor(hex: 0x7A4B30),
                   hair: .bald, hairColor: UIColor(hex: 0x1A1210)),
        PlayerSkin(id: "haalao", name: "Erling Haalão", number: 9, price: 550,
                   jersey: UIColor(hex: 0x8FD0F2), shorts: .white, socks: UIColor(hex: 0x8FD0F2), boots: UIColor(hex: 0xFFD23D), skinTone: UIColor(hex: 0xF2CBA8),
                   hair: .bun, hairColor: UIColor(hex: 0xF1D58A)),
        PlayerSkin(id: "martinha", name: "Martinha", number: 10, price: 700,
                   jersey: UIColor(hex: 0xFFDC2E), shorts: UIColor(hex: 0x1F4FC9), socks: .white, boots: UIColor(hex: 0xFF5AA0), skinTone: UIColor(hex: 0xA86F48),
                   hair: .ponytail, hairColor: UIColor(hex: 0x2A1A12)),
        PlayerSkin(id: "zidone", name: "Zinedine Zidone", number: 5, price: 850,
                   jersey: .white, shorts: UIColor(hex: 0x1F2E6B), socks: .white, boots: UIColor(hex: 0x1E1B2E), skinTone: UIColor(hex: 0xD8A981),
                   hair: .bald, hairColor: UIColor(hex: 0x3A2A20), extra: .stubble),
        PlayerSkin(id: "peckham", name: "David Peckham", number: 23, price: 1000,
                   jersey: .white, shorts: .white, socks: .white, boots: UIColor(hex: 0x1E1B2E), skinTone: UIColor(hex: 0xF2CBA8),
                   hair: .spiky, hairColor: UIColor(hex: 0xE8C26A)),
        PlayerSkin(id: "vini", name: "Vini Jr. Jr.", number: 7, price: 1200,
                   jersey: .white, shorts: .white, socks: .white, boots: UIColor(hex: 0x4DE0C8), skinTone: UIColor(hex: 0x6E4329),
                   hair: .curlyShort, hairColor: UIColor(hex: 0x14100E)),
        PlayerSkin(id: "pele", name: "Pelê", number: 10, price: 1500,
                   jersey: UIColor(hex: 0xFFDC2E), shorts: UIColor(hex: 0x1F4FC9), socks: .white, boots: UIColor(hex: 0x1E1B2E), skinTone: UIColor(hex: 0x6E4329),
                   hair: .curlyShort, hairColor: UIColor(hex: 0x14100E), extra: .crown),
    ]

    static func == (a: PlayerSkin, b: PlayerSkin) -> Bool { a.id == b.id }
}

/// Coins, owned players and the selected one, kept in UserDefaults.
final class SkinStore: ObservableObject {
    static let shared = SkinStore()
    private let defaults = UserDefaults.standard

    @Published private(set) var coins: Int
    @Published private(set) var owned: Set<String>
    @Published private(set) var selectedID: String

    init() {
        coins = defaults.integer(forKey: "coins")
        owned = Set(defaults.stringArray(forKey: "ownedSkins") ?? ["rookie"]).union(["rookie"])
        selectedID = defaults.string(forKey: "selectedSkin") ?? "rookie"
    }

    var selected: PlayerSkin { PlayerSkin.roster.first { $0.id == selectedID } ?? PlayerSkin.roster[0] }

    func addCoins(_ amount: Int) {
        guard amount > 0 else { return }
        coins += amount
        defaults.set(coins, forKey: "coins")
    }

    /// Buys the player if there are enough coins; selects it if already owned.
    @discardableResult
    func buyOrSelect(_ skin: PlayerSkin) -> Bool {
        if owned.contains(skin.id) {
            select(skin)
            return true
        }
        guard coins >= skin.price else { return false }
        coins -= skin.price
        owned.insert(skin.id)
        defaults.set(coins, forKey: "coins")
        defaults.set(Array(owned), forKey: "ownedSkins")
        select(skin)
        return true
    }

    private func select(_ skin: PlayerSkin) {
        selectedID = skin.id
        defaults.set(skin.id, forKey: "selectedSkin")
    }
}

/// The player's body (head, torso, arms and standing leg) as one image.
/// Canvas 110 x 230 points; the kicking hip sits at `hip`, the feet on the bottom edge.
/// The player as one flat illustration: head with hair and a face looking up at the fruit,
/// a slightly leaning torso, arms out for balance, shorts, a standing leg, and (in the game)
/// the jointed kicking leg. One style everywhere: flat fills, round ends, the far side a shade darker.
enum PlayerArt {
    /// Upper-body lean, radians (UIKit: negative leans back, away from the fruit).
    static let lean: CGFloat = -0.32
    static let hipHeight: CGFloat = 128
    static let torsoLength: CGFloat = 96
    static let waistWidth: CGFloat = 56
    static let chestWidth: CGFloat = 68
    /// Drawing size of the head; the art is laid out at 23 and scaled, so the face stays in proportion.
    static let headRadius: CGFloat = 23
    static let headScale: CGFloat = 1.22

    /// Scene sprite: everything but the kicking leg. The kicking hip is at `figureHip`.
    static let figureCanvas = CGSize(width: 230, height: 350)
    static let figureHip = CGPoint(x: 115, y: 208)

    static func figure(_ skin: PlayerSkin) -> UIImage {
        drawImage(figureCanvas) { ctx in draw(skin, hip: figureHip, ctx: ctx, kickingLeg: false) }
    }

    /// Menus and shop: the whole player with the kicking leg at rest.
    static let previewCanvas = CGSize(width: 230, height: 350)
    static func preview(_ skin: PlayerSkin) -> UIImage {
        drawImage(previewCanvas) { ctx in draw(skin, hip: figureHip, ctx: ctx, kickingLeg: true) }
    }

    /// Head and shoulders, for small cards.
    static func portrait(_ skin: PlayerSkin, size: CGFloat = 88) -> UIImage {
        drawImage(CGSize(width: size, height: size)) { ctx in
            let head = headCenter(hip: figureHip)
            let scale = size / 92
            ctx.scaleBy(x: scale, y: scale)
            ctx.translateBy(x: 46 - head.x, y: 40 - head.y)
            draw(skin, hip: figureHip, ctx: ctx, kickingLeg: false)
        }
    }

    // MARK: Geometry (UIKit coordinates, y down)

    private static func along(_ p: CGPoint, _ distance: CGFloat) -> CGPoint {
        CGPoint(x: p.x + sin(-lean) * -distance, y: p.y - cos(lean) * distance)
    }
    private static func waist(hip: CGPoint) -> CGPoint { CGPoint(x: hip.x - 8, y: hip.y - 6) }
    private static func shoulder(hip: CGPoint) -> CGPoint { along(waist(hip: hip), torsoLength) }
    static func headCenter(hip: CGPoint) -> CGPoint { along(waist(hip: hip), torsoLength + 6 + headRadius * headScale) }

    private static func draw(_ skin: PlayerSkin, hip: CGPoint, ctx: CGContext, kickingLeg: Bool) {
        let t = LegRig.Tuning()
        let w = waist(hip: hip), sh = shoulder(hip: hip), head = headCenter(hip: hip)

        // Far arm: swings back behind the body.
        let farShoulder = CGPoint(x: sh.x - 10, y: sh.y + 6)
        let farElbow = CGPoint(x: farShoulder.x - 26, y: farShoulder.y + 40)
        let farHand = CGPoint(x: farElbow.x - 22, y: farElbow.y + 30)
        limb(from: farShoulder, to: farElbow, width: 18, color: skin.skinTone.darker(0.1))
        limb(from: farElbow, to: farHand, width: 16, color: skin.skinTone.darker(0.1))
        limb(from: farShoulder, to: CGPoint(x: farShoulder.x - 10, y: farShoulder.y + 16), width: 26, color: skin.jersey.darker(0.12))

        // Standing leg (far side): from the back of the shorts to the grass.
        ctx.saveGState()
        ctx.translateBy(x: hip.x - 18, y: hip.y + 2)
        ctx.rotate(by: 0.08)
        let legLen = hipHeight - 2 - t.footHeight * 0.5
        rounded(CGRect(x: -t.thighWidth * 0.41, y: 0, width: t.thighWidth * 0.82, height: legLen * 0.6), t.thighWidth * 0.41, skin.skinTone.darker(0.1))
        rounded(CGRect(x: -t.shinWidth * 0.42, y: legLen * 0.5, width: t.shinWidth * 0.84, height: legLen * 0.5), t.shinWidth * 0.42, skin.socks.darker(0.08))
        boot(at: CGPoint(x: 0, y: legLen), color: skin.boots.darker(0.06), t: t)
        ctx.restoreGState()

        // Torso: rounded shirt, slight lean, hem over the shorts.
        ctx.saveGState()
        ctx.translateBy(x: w.x, y: w.y)
        ctx.rotate(by: lean)
        drawShirt(skin, ctx: ctx)
        ctx.restoreGState()

        // Shorts
        ctx.saveGState()
        ctx.translateBy(x: hip.x - 8, y: hip.y)
        ctx.rotate(by: lean * 0.5)
        rounded(CGRect(x: -34, y: -14, width: 66, height: 36), 13, skin.shorts)
        UIColor(white: 0, alpha: 0.12).setFill()
        UIBezierPath(roundedRect: CGRect(x: -34, y: -14, width: 66, height: 6), cornerRadius: 3).fill()
        ctx.restoreGState()

        // Neck and head
        let neckBase = CGPoint(x: sh.x + 1, y: sh.y + 2)
        limb(from: neckBase, to: CGPoint(x: head.x + 2, y: head.y + headRadius * 0.7), width: 17, color: skin.skinTone.darker(0.07))
        drawHead(skin, center: head)

        // Near arm: out in front for balance, hand open.
        let nearShoulder = CGPoint(x: sh.x + 10, y: sh.y + 10)
        let nearElbow = CGPoint(x: nearShoulder.x + 30, y: nearShoulder.y + 30)
        let nearHand = CGPoint(x: nearElbow.x + 30, y: nearElbow.y - 8)
        limb(from: nearShoulder, to: nearElbow, width: 18, color: skin.skinTone)
        limb(from: nearElbow, to: nearHand, width: 16, color: skin.skinTone)
        skin.skinTone.setFill()
        UIBezierPath(ovalIn: CGRect(x: nearHand.x - 9, y: nearHand.y - 9, width: 19, height: 17)).fill()
        limb(from: nearShoulder, to: CGPoint(x: nearShoulder.x + 12, y: nearShoulder.y + 13), width: 27, color: skin.jersey)

        guard kickingLeg else { return }
        // Kicking leg at rest, same parts and proportions as the jointed rig.
        let a = -t.restAngle
        ctx.saveGState()
        ctx.translateBy(x: hip.x, y: hip.y)
        ctx.rotate(by: a)
        rounded(CGRect(x: t.thighLength * 0.4, y: -t.thighWidth * 0.41, width: t.thighLength * 0.68, height: t.thighWidth * 0.82), t.thighWidth * 0.41, skin.skinTone)
        rounded(CGRect(x: -2, y: -t.thighWidth * 0.62, width: t.thighLength * 0.55, height: t.thighWidth * 1.25), t.thighWidth * 0.55, skin.shorts)
        ctx.translateBy(x: t.thighLength, y: 0)
        rounded(CGRect(x: -t.shinLength * 0.12, y: -t.shinWidth * 0.42, width: t.shinLength * 0.62, height: t.shinWidth * 0.84), t.shinWidth * 0.42, skin.skinTone)
        rounded(CGRect(x: t.shinLength * 0.42, y: -t.shinWidth * 0.42, width: t.shinLength * 0.64, height: t.shinWidth * 0.84), t.shinWidth * 0.42, skin.socks)
        ctx.translateBy(x: t.shinLength, y: 0)
        ctx.rotate(by: -a)
        boot(at: .zero, color: skin.boots, t: t)
        ctx.restoreGState()
    }

    /// The shirt, upright, with the waist at the context origin.
    private static func drawShirt(_ skin: PlayerSkin, ctx: CGContext) {
        let L = torsoLength
        let shirt = UIBezierPath()
        shirt.move(to: CGPoint(x: -waistWidth / 2 - 3, y: 8))
        shirt.addCurve(to: CGPoint(x: -chestWidth / 2 + 4, y: -L),
                       controlPoint1: CGPoint(x: -waistWidth / 2, y: -L * 0.35),
                       controlPoint2: CGPoint(x: -chestWidth / 2 - 2, y: -L * 0.75))
        shirt.addQuadCurve(to: CGPoint(x: chestWidth / 2 - 4, y: -L), controlPoint: CGPoint(x: 0, y: -L - 10))
        shirt.addCurve(to: CGPoint(x: waistWidth / 2 + 3, y: 8),
                       controlPoint1: CGPoint(x: chestWidth / 2 + 6, y: -L * 0.65),
                       controlPoint2: CGPoint(x: waistWidth / 2 + 2, y: -L * 0.25))
        shirt.addQuadCurve(to: CGPoint(x: -waistWidth / 2 - 3, y: 8), controlPoint: CGPoint(x: 0, y: 14))
        shirt.close()
        skin.jersey.setFill(); shirt.fill()
        ctx.saveGState(); shirt.addClip()
        if let stripes = skin.stripes {
            stripes.setFill()
            for x in stride(from: -chestWidth / 2, to: chestWidth / 2, by: 15) {
                UIBezierPath(rect: CGRect(x: x, y: -L - 12, width: 7.5, height: L + 30)).fill()
            }
        }
        UIColor(white: 0, alpha: 0.1).setFill()
        UIBezierPath(rect: CGRect(x: -chestWidth, y: -L - 12, width: chestWidth * 0.68, height: L + 30)).fill()
        ctx.restoreGState()
        // Collar
        let collar = UIBezierPath()
        collar.move(to: CGPoint(x: -9, y: -L - 3))
        collar.addQuadCurve(to: CGPoint(x: 9, y: -L - 3), controlPoint: CGPoint(x: 0, y: -L + 7))
        collar.lineWidth = 3.5
        collar.lineCapStyle = .round
        skin.jersey.darker(0.2).setStroke(); collar.stroke()
        // Number on the back (the back faces the viewer's left, so it sits on that side)
        let numberColor: UIColor = skin.jersey.isLight ? JFColor.ink : .white
        let text = NSAttributedString(string: "\(skin.number)", attributes: [
            .font: UIFont.systemFont(ofSize: 22, weight: .black).rounded, .foregroundColor: numberColor])
        let ts = text.size()
        text.draw(at: CGPoint(x: -ts.width / 2 - 6, y: -L * 0.62))
    }

    // MARK: Rig parts (used by the in-game body)

    /// Shirt with the waist at (50, 116).
    static let torsoCanvas = CGSize(width: 100, height: 130)
    static let torsoWaist = CGPoint(x: 50, y: 116)
    static func torsoImage(_ skin: PlayerSkin) -> UIImage {
        drawImage(torsoCanvas) { ctx in
            ctx.translateBy(x: torsoWaist.x, y: torsoWaist.y)
            drawShirt(skin, ctx: ctx)
        }
    }

    /// Head and hair with the head's center at (54, 52).
    static let headCanvas = CGSize(width: 110, height: 106)
    static let headCenterInCanvas = CGPoint(x: 54, y: 52)
    static func headImage(_ skin: PlayerSkin) -> UIImage {
        drawImage(headCanvas) { _ in drawHead(skin, center: headCenterInCanvas) }
    }

    // MARK: Head

    /// Three-quarter view facing right, eyes up toward the fruit.
    private static func drawHead(_ skin: PlayerSkin, center c: CGPoint) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        ctx.saveGState()
        ctx.translateBy(x: c.x, y: c.y)
        ctx.scaleBy(x: headScale, y: headScale)
        ctx.translateBy(x: -c.x, y: -c.y)
        defer { ctx.restoreGState() }
        let R = headRadius
        let ink = JFColor.ink
        let face = CGRect(x: c.x - R, y: c.y - R, width: R * 2, height: R * 2.06)
        hairBack(skin, c: c, R: R)
        skin.skinTone.setFill()
        UIBezierPath(ovalIn: face).fill()
        // Nose: a small bump past the outline on the facing side
        UIBezierPath(ovalIn: CGRect(x: c.x + R - 6, y: c.y + 1, width: 10, height: 9)).fill()
        // Ear on the back side
        skin.skinTone.darker(0.08).setFill()
        UIBezierPath(ovalIn: CGRect(x: c.x - 9, y: c.y - 1, width: 10, height: 13)).fill()
        skin.skinTone.darker(0.16).setFill()
        UIBezierPath(ovalIn: CGRect(x: c.x - 6.5, y: c.y + 2, width: 5, height: 7)).fill()
        // Blush
        UIColor(hex: 0xFF7A7A, alpha: 0.35).setFill()
        UIBezierPath(ovalIn: CGRect(x: c.x + 6, y: c.y + 7, width: 9, height: 5.5)).fill()
        // Eyes: white, iris looking up-right
        for (x, size) in [(c.x + 7, CGFloat(8.5)), (c.x + 17, CGFloat(7))] {
            let eye = CGRect(x: x - size / 2, y: c.y - 6, width: size, height: size * 1.12)
            UIColor.white.setFill(); UIBezierPath(ovalIn: eye).fill()
            ink.setFill()
            UIBezierPath(ovalIn: CGRect(x: eye.midX - size * 0.18, y: eye.minY + size * 0.08, width: size * 0.56, height: size * 0.62)).fill()
            UIColor.white.setFill()
            UIBezierPath(ovalIn: CGRect(x: eye.midX + size * 0.08, y: eye.minY + size * 0.14, width: size * 0.2, height: size * 0.2)).fill()
        }
        // Eyebrows
        let brows = UIBezierPath()
        brows.move(to: CGPoint(x: c.x + 3, y: c.y - 9.5)); brows.addLine(to: CGPoint(x: c.x + 11, y: c.y - 11))
        brows.move(to: CGPoint(x: c.x + 14.5, y: c.y - 11)); brows.addLine(to: CGPoint(x: c.x + 20, y: c.y - 10))
        brows.lineWidth = 2.6; brows.lineCapStyle = .round
        (skin.hair == .bald ? skin.skinTone.darker(0.3) : skin.hairColor).setStroke(); brows.stroke()
        // Mouth
        let mouth = UIBezierPath()
        if skin.bigSmile {
            mouth.move(to: CGPoint(x: c.x + 6, y: c.y + 10))
            mouth.addQuadCurve(to: CGPoint(x: c.x + 20, y: c.y + 9), controlPoint: CGPoint(x: c.x + 14, y: c.y + 21))
            mouth.close()
            UIColor.white.setFill(); mouth.fill()
            mouth.lineWidth = 1.8; ink.setStroke(); mouth.stroke()
        } else {
            mouth.move(to: CGPoint(x: c.x + 8, y: c.y + 12))
            mouth.addQuadCurve(to: CGPoint(x: c.x + 18, y: c.y + 11), controlPoint: CGPoint(x: c.x + 14, y: c.y + 17))
            mouth.lineWidth = 2.2; mouth.lineCapStyle = .round
            ink.setStroke(); mouth.stroke()
        }
        extra(skin, c: c, R: R)
        hairFront(skin, c: c, R: R)
        if skin.extra == .headband {
            UIColor.white.setFill()
            UIBezierPath(roundedRect: CGRect(x: c.x - R + 1, y: c.y - R * 0.62, width: R * 2 - 2, height: 6), cornerRadius: 3).fill()
        }
        if skin.extra == .crown {
            JFColor.coin.setFill()
            let crown = UIBezierPath()
            let base = c.y - R - 4
            crown.move(to: CGPoint(x: c.x - 11, y: base + 6))
            crown.addLine(to: CGPoint(x: c.x - 13, y: base - 8))
            crown.addLine(to: CGPoint(x: c.x - 5, y: base - 1))
            crown.addLine(to: CGPoint(x: c.x + 1, y: base - 11))
            crown.addLine(to: CGPoint(x: c.x + 7, y: base - 1))
            crown.addLine(to: CGPoint(x: c.x + 14, y: base - 8))
            crown.addLine(to: CGPoint(x: c.x + 12, y: base + 6))
            crown.close(); crown.fill()
        }
    }

    private static func hairBack(_ skin: PlayerSkin, c: CGPoint, R: CGFloat) {
        skin.hairColor.setFill()
        switch skin.hair {
        case .curlyLong:
            for (dx, dy, r) in [(-20.0, -4.0, 11.0), (-22, 9, 11), (-18, 21, 10), (-10, 27, 9)] {
                UIBezierPath(ovalIn: CGRect(x: c.x + dx - r, y: c.y + dy - r, width: r * 2, height: r * 2)).fill()
            }
        case .ponytail:
            let tail = UIBezierPath()
            tail.move(to: CGPoint(x: c.x - 16, y: c.y - 12))
            tail.addQuadCurve(to: CGPoint(x: c.x - 30, y: c.y + 26), controlPoint: CGPoint(x: c.x - 38, y: c.y - 8))
            tail.addQuadCurve(to: CGPoint(x: c.x - 12, y: c.y - 2), controlPoint: CGPoint(x: c.x - 20, y: c.y + 8))
            tail.close(); tail.fill()
        case .bun:
            UIBezierPath(ovalIn: CGRect(x: c.x - 22, y: c.y - R - 8, width: 18, height: 17)).fill()
        default: break
        }
    }

    /// Hair covers the crown and back of the head, leaving the face clear.
    private static func hairFront(_ skin: PlayerSkin, c: CGPoint, R: CGFloat) {
        skin.hairColor.setFill()
        let cap = UIBezierPath()
        switch skin.hair {
        case .bald:
            UIColor(white: 1, alpha: 0.3).setFill()
            UIBezierPath(ovalIn: CGRect(x: c.x - 6, y: c.y - R + 3, width: 13, height: 6)).fill()
            return
        case .short, .ponytail, .bun:
            cap.move(to: CGPoint(x: c.x - R - 1, y: c.y + 4))
            cap.addCurve(to: CGPoint(x: c.x + R, y: c.y - 8), controlPoint1: CGPoint(x: c.x - R - 4, y: c.y - R - 8), controlPoint2: CGPoint(x: c.x + R - 2, y: c.y - R - 6))
            cap.addQuadCurve(to: CGPoint(x: c.x + 2, y: c.y - 10), controlPoint: CGPoint(x: c.x + 12, y: c.y - 14))
            cap.addQuadCurve(to: CGPoint(x: c.x - 6, y: c.y + 3), controlPoint: CGPoint(x: c.x - 6, y: c.y - 8))
            cap.close()
        case .slick:
            cap.move(to: CGPoint(x: c.x - R - 1, y: c.y + 2))
            cap.addCurve(to: CGPoint(x: c.x + R + 3, y: c.y - 12), controlPoint1: CGPoint(x: c.x - R - 2, y: c.y - R - 10), controlPoint2: CGPoint(x: c.x + R, y: c.y - R - 10))
            cap.addQuadCurve(to: CGPoint(x: c.x - 4, y: c.y - 9), controlPoint: CGPoint(x: c.x + 10, y: c.y - 9))
            cap.addQuadCurve(to: CGPoint(x: c.x - 7, y: c.y + 2), controlPoint: CGPoint(x: c.x - 8, y: c.y - 6))
            cap.close()
            cap.fill()
            UIColor(white: 1, alpha: 0.35).setFill()
            UIBezierPath(roundedRect: CGRect(x: c.x - 6, y: c.y - R - 2, width: 16, height: 3.5), cornerRadius: 2).fill()
            return
        case .mohawk:
            skin.hairColor.withAlphaComponent(0.35).setFill()
            UIBezierPath(ovalIn: CGRect(x: c.x - R + 1, y: c.y - R + 1, width: R * 2 - 2, height: R * 1.1)).fill()
            skin.hairColor.setFill()
            cap.move(to: CGPoint(x: c.x - 14, y: c.y - R + 6))
            cap.addLine(to: CGPoint(x: c.x - 10, y: c.y - R - 9))
            cap.addLine(to: CGPoint(x: c.x - 2, y: c.y - R - 6))
            cap.addLine(to: CGPoint(x: c.x + 5, y: c.y - R - 12))
            cap.addLine(to: CGPoint(x: c.x + 12, y: c.y - R - 4))
            cap.addLine(to: CGPoint(x: c.x + 10, y: c.y - R + 6))
            cap.close()
        case .spiky:
            cap.move(to: CGPoint(x: c.x - R - 1, y: c.y + 2))
            cap.addLine(to: CGPoint(x: c.x - R, y: c.y - 12))
            for i in 0..<6 {
                let x = c.x - R + 4 + CGFloat(i) * 7.5
                cap.addLine(to: CGPoint(x: x + 2, y: c.y - R - 7 - CGFloat(i % 2) * 3))
                cap.addLine(to: CGPoint(x: x + 6, y: c.y - R + 3))
            }
            cap.addLine(to: CGPoint(x: c.x + R, y: c.y - 9))
            cap.addQuadCurve(to: CGPoint(x: c.x - 6, y: c.y + 2), controlPoint: CGPoint(x: c.x - 4, y: c.y - 10))
            cap.close()
        case .curlyShort, .curlyLong:
            for i in 0..<7 {
                let angle = CGFloat.pi * (1.05 + CGFloat(i) * 0.13)
                let px = c.x + cos(angle) * (R - 2), py = c.y + sin(angle) * (R - 2)
                UIBezierPath(ovalIn: CGRect(x: px - 8, y: py - 8, width: 16, height: 16)).fill()
            }
            UIBezierPath(ovalIn: CGRect(x: c.x - R - 4, y: c.y - 4, width: 15, height: 15)).fill()
            return
        }
        cap.fill()
    }

    private static func extra(_ skin: PlayerSkin, c: CGPoint, R: CGFloat) {
        switch skin.extra {
        case .beard, .stubble:
            skin.hairColor.withAlphaComponent(skin.extra == .beard ? 1 : 0.3).setFill()
            let beard = UIBezierPath()
            beard.move(to: CGPoint(x: c.x - 2, y: c.y + 3))
            beard.addQuadCurve(to: CGPoint(x: c.x + R + 1, y: c.y + 7), controlPoint: CGPoint(x: c.x + 6, y: c.y + R + 12))
            beard.addQuadCurve(to: CGPoint(x: c.x - 2, y: c.y + 3), controlPoint: CGPoint(x: c.x + 10, y: c.y + 14))
            beard.fill()
            if skin.extra == .beard {
                // keep the smile visible
                let mouth = UIBezierPath()
                mouth.move(to: CGPoint(x: c.x + 8, y: c.y + 12))
                mouth.addQuadCurve(to: CGPoint(x: c.x + 18, y: c.y + 11), controlPoint: CGPoint(x: c.x + 14, y: c.y + 16))
                mouth.lineWidth = 2.2; mouth.lineCapStyle = .round
                UIColor(hex: 0x8A3A3A).setStroke(); mouth.stroke()
            }
        default: break
        }
    }

    // MARK: Pieces

    /// A round-ended limb segment between two points.
    private static func limb(from a: CGPoint, to b: CGPoint, width: CGFloat, color: UIColor) {
        let path = UIBezierPath()
        path.move(to: a); path.addLine(to: b)
        path.lineWidth = width
        path.lineCapStyle = .round
        color.setStroke()
        path.stroke()
    }

    /// Boot with a white sole, toe pointing right; `at` is the ankle.
    private static func boot(at p: CGPoint, color: UIColor, t: LegRig.Tuning) {
        let h = t.footHeight
        rounded(CGRect(x: p.x - h * 0.6, y: p.y - h * 0.45, width: t.footLength + h * 0.7, height: h), h * 0.45, color)
        UIColor(white: 1, alpha: 0.9).setFill()
        UIBezierPath(roundedRect: CGRect(x: p.x - h * 0.6, y: p.y + h * 0.35, width: t.footLength + h * 0.7, height: h * 0.22), cornerRadius: 2).fill()
    }

    private static func rounded(_ rect: CGRect, _ r: CGFloat, _ color: UIColor) {
        color.setFill()
        UIBezierPath(roundedRect: rect, cornerRadius: r).fill()
    }
}

extension UIColor {
    func darker(_ amount: CGFloat) -> UIColor {
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        getHue(&h, saturation: &s, brightness: &b, alpha: &a)
        return UIColor(hue: h, saturation: s, brightness: max(0, b - amount), alpha: a)
    }

    var isLight: Bool {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return 0.299 * r + 0.587 * g + 0.114 * b > 0.7
    }
}

extension UIFont {
    var rounded: UIFont {
        guard let descriptor = fontDescriptor.withDesign(.rounded) else { return self }
        return UIFont(descriptor: descriptor, size: pointSize)
    }
}

// MARK: - Game state shared with SwiftUI

final class GameModel: ObservableObject {
    enum Phase { case ready, playing, over }

    @Published var phase: Phase = .ready
    @Published var score = 0
    @Published var best = UserDefaults.standard.integer(forKey: "highscore")
    @Published var coinsThisRun = 0
    @Published var isNewBest = false
    @Published var isPaused = false
    /// 3, 2, 1 after Resume, so the fruit never drops the instant the pause closes.
    @Published var countdown: Int?
    @Published var fruit: FruitKind = .orange
    @Published var usedContinue = false
    /// Coins of this run already added to the wallet (a rewarded continue ends the run twice).
    private var coinsBanked = 0
    private var comboMultiplier = 1

    /// Consecutive perfect kicks score double, triple, and up to five times the normal point.
    /// Each kick still awards one coin. A normal kick or a dropped fruit breaks the combo.
    func recordKick(perfect: Bool) -> Int {
        comboMultiplier = perfect ? min(comboMultiplier + 1, 5) : 1
        score += comboMultiplier
        coinsThisRun += 1
        return comboMultiplier
    }

    func finishRun() {
        comboMultiplier = 1
        if score > best {
            best = score
            isNewBest = true
            if !ScreenshotMode.isOn {
                UserDefaults.standard.set(best, forKey: "highscore")
                GameService.shared.submitScore(best, ids: ["leaderboard"]) {}
            }
        }
        if !ScreenshotMode.isOn {
            SkinStore.shared.addCoins(coinsThisRun - coinsBanked)
        }
        coinsBanked = coinsThisRun
        phase = .over
    }

    func resetRun() {
        comboMultiplier = 1
        score = 0
        coinsThisRun = 0
        coinsBanked = 0
        isNewBest = false
        usedContinue = false
        fruit = .orange
        countdown = nil
        phase = .ready
    }
}

// MARK: - Scene

final class GameScene: SKScene {
    private enum Category {
        static let fruit: UInt32 = 1 << 0
        static let wall: UInt32 = 1 << 2
    }

    let model: GameModel
    private var skin: PlayerSkin

    private var groundY: CGFloat = 0
    private var hip: CGPoint = .zero
    /// Where kicks aim to bring the fruit back down: just in front of the resting foot.
    /// Where the fruit should fall to be kicked: over the raised thigh. Follows the player.
    private var zoneX: CGFloat { hip.x + 44 }
    private var homeX: CGFloat = 0
    private var stepSpeed: CGFloat = 0
    private var ceilingY: CGFloat = 0

    private let world = SKNode()
    private let fruitNode = SKSpriteNode()
    private let shadow = SKShapeNode(ellipseOf: CGSize(width: 46, height: 10))
    private var body: BodyRig?
    /// The fruit's picture, on a squash node so impacts can squash it along the hit direction.
    private let fruitSquash = SKNode()
    private let fruitArt = SKSpriteNode()
    private var lastBodyTime: TimeInterval = 0
    private var leg: LegRig?
    private let walls = SKNode()
    private var clouds: [SKSpriteNode] = []
    /// Follows the player so the torso always leaves the screen on the left.
    private let cam = SKCameraNode()
    /// How far the player can shuffle from the start, either way.
    private var roam: CGFloat { size.width * 5 }

    private var lastTapTime: TimeInterval = -10
    private var lastKickTime: TimeInterval = -10
    private var now: TimeInterval = 0
    private var gravityScale: CGFloat = 1

    init(size: CGSize, model: GameModel) {
        self.model = model
        self.skin = SkinStore.shared.selected
        super.init(size: size)
        scaleMode = .aspectFill
        backgroundColor = JFColor.skyBottom
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func didMove(to view: SKView) {
        guard world.parent == nil else { return }
        groundY = (size.height * 0.2).rounded()
        hip = CGPoint(x: (size.width * 0.34).rounded(), y: groundY + PlayerArt.hipHeight)
        homeX = hip.x
        ceilingY = size.height - 200
        addChild(world)
        buildBackground()
        buildPlayer()
        buildFruit()
        addWalls()
        resetForReady(keepScore: false)
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-slowmo") { speed = 0.15; physicsWorld.speed = 0.15 }
        switch ScreenshotMode.scene {
        case "gameplay": stageGameplayShot(score: 74, perfect: true)
        case "fruit": stageGameplayShot(score: 80, perfect: false)
        case "pause": stageGameplayShot(score: 74, perfect: false); setPaused(true)
        case "gameover": stageGameOverShot()
        default: break
        }
        #endif
    }

    // MARK: Building

    private func buildBackground() {
        camera = cam
        cam.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(cam)
        // Sky and sun stay put with the camera; the stadium scrolls as the player moves.
        let sky = SKSpriteNode(texture: SKTexture(image: BackgroundArt.sky(size: size)))
        sky.zPosition = -20
        cam.addChild(sky)
        let stadium = SKTexture(image: BackgroundArt.image(size: size, groundY: groundY))
        for i in -7...8 {
            let tile = SKSpriteNode(texture: stadium)
            tile.anchorPoint = .zero
            tile.position = CGPoint(x: CGFloat(i) * size.width, y: 0)
            tile.zPosition = -10
            world.addChild(tile)
        }

        for i in 0..<24 {
            let cloud = SKSpriteNode(texture: SKTexture(image: BackgroundArt.cloud()))
            // Kept below the score and at a modest size, so the white digits never sit on white.
            cloud.position = CGPoint(x: -roam + CGFloat(i) * size.width * 0.5, y: size.height * (0.44 + CGFloat(i % 2) * 0.07))
            cloud.zPosition = -9
            cloud.alpha = 0.95
            cloud.setScale(0.8 + CGFloat(i % 4) * 0.2)
            world.addChild(cloud)
            clouds.append(cloud)
        }

        shadow.fillColor = UIColor(white: 0, alpha: 0.18)
        shadow.strokeColor = .clear
        shadow.zPosition = -1
        world.addChild(shadow)
    }

    private func buildPlayer() {
        body?.detach()
        let newBody = BodyRig(skin: skin, hip: hip, groundY: groundY)
        newBody.attach(to: world)
        body = newBody

        leg?.detach()
        let rig = LegRig(skin: skin, hip: hip)
        rig.attach(to: world)
        leg = rig
    }

    private func buildFruit() {
        fruitNode.zPosition = 3
        fruitNode.color = .clear
        fruitSquash.addChild(fruitArt)
        fruitNode.addChild(fruitSquash)
        world.addChild(fruitNode)
        applyFruit(.orange, keepMotion: false)
    }

    private func applyFruit(_ kind: FruitKind, keepMotion: Bool) {
        let velocity = fruitNode.physicsBody?.velocity ?? .zero
        let spin = fruitNode.physicsBody?.angularVelocity ?? 0
        let gravity = fruitNode.physicsBody?.affectedByGravity ?? false
        let texture = SKTexture(image: kind.image())
        let fruitSize = CGSize(width: kind.size, height: kind.size)
        fruitArt.texture = texture
        fruitArt.size = fruitSize
        // SpriteKit moves the fruit and keeps it inside the walls; `didSimulatePhysics` handles the player.
        let body = SKPhysicsBody(circleOfRadius: kind.size * 0.45)
        let m = kind.material
        body.mass = m.mass
        body.restitution = m.bounce
        body.friction = m.friction
        body.angularDamping = m.spinDamping
        body.linearDamping = 0.02
        body.categoryBitMask = Category.fruit
        body.collisionBitMask = Category.wall
        body.affectedByGravity = gravity
        if keepMotion { body.velocity = velocity; body.angularVelocity = spin }
        fruitNode.physicsBody = body
        model.fruit = kind
    }

    private func addWalls() {
        walls.physicsBody = SKPhysicsBody(edgeLoopFrom: CGRect(x: -roam - size.width * 0.4, y: -2000, width: size.width * 1.8 + roam * 2, height: 5000))
        walls.physicsBody?.categoryBitMask = Category.wall
        walls.physicsBody?.collisionBitMask = 0
        walls.physicsBody?.restitution = 0.5
        walls.physicsBody?.friction = 0
        world.addChild(walls)
    }

    // MARK: Flow

    /// Fruit floats above the foot until the first tap.
    private func resetForReady(keepScore: Bool) {
        if !keepScore { model.resetRun() } else { model.phase = .ready }
        // Reset scale before sizing: `size` is the scaled size, so a squashed fruit would stay squashed.
        fruitNode.removeAllActions()
        fruitNode.setScale(1)
        fruitNode.zRotation = 0
        fruitNode.alpha = 1
        movePlayer(to: homeX)
        cam.position.x = size.width / 2
        stepSpeed = 0
        body?.plantFoot()
        bodyBefore = []
        isBehind = false
        fruitNode.zPosition = 3
        fruitSquash.removeAllActions()
        fruitSquash.setScale(1)
        let kind = FruitKind.forScore(model.score)
        applyFruit(kind, keepMotion: false)
        fruitNode.physicsBody?.affectedByGravity = false
        fruitNode.physicsBody?.velocity = .zero
        fruitNode.position = CGPoint(x: zoneX, y: groundY + 300)
        fruitNode.removeAllActions()
        let bob = SKAction.sequence([.moveBy(x: 0, y: 10, duration: 0.6), .moveBy(x: 0, y: -10, duration: 0.6)])
        bob.timingMode = .easeInEaseOut
        fruitNode.run(.repeatForever(bob), withKey: "bob")
        physicsWorld.gravity = CGVector(dx: 0, dy: -5.0)
    }

    func restart() {
        setPaused(false)
        if skin != SkinStore.shared.selected {
            skin = SkinStore.shared.selected
            buildPlayer()
        }
        resetForReady(keepScore: false)
    }

    /// After a rewarded ad: same score, fruit back above the foot.
    func continueRun() {
        model.usedContinue = true
        resetForReady(keepScore: true)
    }

    /// The game is stopped: paused or counting down. SpriteKit clears `isPaused` by itself when the
    /// app comes back to the front, so the rules look at the model and never at that flag alone.
    private var isHalted: Bool { isPaused || model.isPaused || model.countdown != nil }

    func setPaused(_ paused: Bool) {
        countdown?.cancel()
        model.countdown = nil
        model.isPaused = paused
        setHalted(paused)
    }

    private var countdown: Task<Void, Never>?

    /// Closes the pause and gives a 3, 2, 1 before the fruit moves again.
    func resume() {
        guard model.phase == .playing else { return setPaused(false) }
        countdown?.cancel()
        model.countdown = 3
        model.isPaused = false
        countdown = Task { @MainActor [weak self] in
            for n in [3, 2, 1] {
                guard !Task.isCancelled else { return }
                self?.model.countdown = n
                SFX.shared.play(.tap)
                try? await Task.sleep(nanoseconds: 600_000_000)
                if Task.isCancelled { return }
            }
            self?.setPaused(false)
        }
    }

    private func setHalted(_ halted: Bool) {
        isPaused = halted
        physicsWorld.speed = halted ? 0 : 1
    }

    // MARK: Input

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        tap()
    }

    private func tap() {
        guard !isHalted else { return }
        switch model.phase {
        case .ready:
            fruitNode.removeAction(forKey: "bob")
            fruitNode.physicsBody?.affectedByGravity = true
            model.phase = .playing
            kick()
        case .playing:
            kick()
        case .over:
            break
        }
    }

    private func kick() {
        lastTapTime = now
        #if DEBUG
        guard !frozen else { return }
        #endif
        body?.react()
        leg?.kick(at: now)
    }

    // MARK: Contact

    private var lastHitTime: TimeInterval = -10
    /// Where the fruit was before this frame's physics, to sweep it along its path.
    private var fruitBefore: CGPoint = .zero
    private var bodyBefore: [Limb] = []
    /// The fruit went past the player's back: it is drawn behind them and can come out the other side.
    private var isBehind = false
    /// Deepest overlap left on screen, for the debug log.
    private var worstOverlap: CGFloat = 0

    private struct Contact {
        let limb: Limb
        let isKickingLeg: Bool
        /// Position along the limb, 0 at its start and 1 at its end.
        let u: CGFloat
        let normal: CGVector
        let point: CGPoint
        let depth: CGFloat
    }

    /// SpriteKit has just moved the fruit. Walk it along that path in small steps, together with the
    /// limbs, so it never passes through or sinks into the player however fast the kick is.
    override func didSimulatePhysics() {
        guard model.phase == .playing, !isHalted, let leg, let rig = body, let physics = fruitNode.physicsBody else { return }
        #if DEBUG
        guard !frozen else { return }
        #endif
        let legNow = leg.limbs, legOld = leg.previousLimbs
        let bodyNow = rig.limbs(in: world), bodyOld = bodyBefore.count == bodyNow.count ? bodyBefore : bodyNow
        bodyBefore = bodyNow
        updateDepth(bodyNow)
        guard !isBehind else { return }

        let steps = 6
        let dt = leg.frameTime
        var center = fruitBefore
        var move = CGVector(dx: (fruitNode.position.x - center.x) / CGFloat(steps), dy: (fruitNode.position.y - center.y) / CGFloat(steps))
        var touched = false
        for step in 1...steps {
            let k = CGFloat(step) / CGFloat(steps)
            center.x += move.dx
            center.y += move.dy
            // Two passes: the fruit can be wedged between the thigh and the chest.
            for _ in 0..<2 {
                guard let hit = deepestContact(at: center, legNow, legOld, bodyNow, bodyOld, k) else { break }
                touched = true
                center.x += hit.normal.dx * hit.depth
                center.y += hit.normal.dy * hit.depth
                if resolve(hit, center: center, dt: dt, body: physics) {
                    let rest = dt / CGFloat(steps)
                    move = CGVector(dx: physics.velocity.dx * rest, dy: physics.velocity.dy * rest)
                }
            }
        }
        if touched { fruitNode.position = center }
        #if DEBUG
        if Self.logKicks, let left = deepestContact(at: fruitNode.position, legNow, legOld, bodyNow, bodyOld, 1), left.depth > worstOverlap {
            worstOverlap = left.depth
            print(String(format: "OVERLAP %.1f", worstOverlap))
        }
        #endif
    }

    /// Passing the player's back is decided while the fruit is clear of the body, never in the middle of a touch.
    private func updateDepth(_ limbs: [Limb]) {
        let p = fruitNode.position
        let reach = model.fruit.size * 0.45
        let clear = limbs.allSatisfy { limb in
            let q = closestPoint(p, limb.a, limb.b)
            return hypot(p.x - q.x, p.y - q.y) > limb.radius + reach
        }
        guard clear, let head = limbs.last else { return }
        let above = p.y > head.a.y + head.radius
        let q = limbs.map { closestPoint(p, $0.a, $0.b) }.min { abs($0.y - p.y) < abs($1.y - p.y) } ?? head.a
        isBehind = !above && p.x < q.x
        fruitNode.zPosition = isBehind ? -0.5 : 3
    }

    private func deepestContact(at center: CGPoint, _ legNow: [Limb], _ legOld: [Limb], _ bodyNow: [Limb], _ bodyOld: [Limb], _ k: CGFloat) -> Contact? {
        let angle = fruitNode.zRotation, size = model.fruit.size
        var best: Contact?
        func test(_ old: Limb, _ new: Limb, kicking: Bool) {
            let limb = Limb.between(old, new, k)
            for circle in model.fruit.hull {
                let ox = circle.x * size, oy = circle.y * size
                let c = CGPoint(x: center.x + ox * cos(angle) - oy * sin(angle), y: center.y + ox * sin(angle) + oy * cos(angle))
                let q = closestPoint(c, limb.a, limb.b)
                let gap = hypot(c.x - q.x, c.y - q.y)
                let depth = limb.radius + circle.r * size - gap
                guard depth > 0, depth > best?.depth ?? 0 else { continue }
                let n = gap < 0.01 ? CGVector(dx: 0, dy: 1) : CGVector(dx: (c.x - q.x) / gap, dy: (c.y - q.y) / gap)
                let length = hypot(limb.b.x - limb.a.x, limb.b.y - limb.a.y)
                best = Contact(limb: limb, isKickingLeg: kicking, u: length < 0.01 ? 0.5 : hypot(q.x - limb.a.x, q.y - limb.a.y) / length,
                               normal: n, point: CGPoint(x: q.x + n.dx * limb.radius, y: q.y + n.dy * limb.radius), depth: depth)
            }
        }
        for (old, new) in zip(legOld, legNow) { test(old, new, kicking: true) }
        for (old, new) in zip(bodyOld, bodyNow) { test(old, new, kicking: false) }
        return best
    }

    /// Real impact: the fruit's mass, bounce and outline against the limb's velocity where they touch.
    /// Off-centre hits (a crown, a pear's neck) turn part of the kick into spin. Returns whether the velocity changed.
    private func resolve(_ hit: Contact, center: CGPoint, dt: CGFloat, body: SKPhysicsBody) -> Bool {
        // The leg is still rising under a fruit it just kicked: carry it, don't kick it twice.
        if hit.isKickingLeg && now - lastKickTime < 0.14 { return false }
        // Only the kick hits. The chest and head give way as the player shuffles, or walking would bat the fruit off.
        let limbPoint = hit.isKickingLeg ? hit.limb.velocity(at: hit.u, dt: dt) : .zero
        let p = hit.point
        let r = CGVector(dx: p.x - center.x, dy: p.y - center.y)
        let w = body.angularVelocity
        let relative = CGVector(dx: body.velocity.dx - w * r.dy - limbPoint.dx, dy: body.velocity.dy + w * r.dx - limbPoint.dy)
        var n = hit.normal
        var vn = relative.dx * n.dx + relative.dy * n.dy
        guard vn < 0 else { return false }
        // The thigh is rounded like a muscle, not a plank: near the hip the surface faces back,
        // near the knee it faces forward. Where the fruit lands on it steers the kick.
        if hit.limb.part == .thigh, hit.isKickingLeg, hit.u > 0, hit.u < 1 {
            let ax = hit.limb.b.x - hit.limb.a.x, ay = hit.limb.b.y - hit.limb.a.y
            let length = max(hypot(ax, ay), 0.001), tilt = (hit.u - 0.66) * 1.4
            let m = CGVector(dx: n.dx + ax / length * tilt, dy: n.dy + ay / length * tilt)
            let size = max(hypot(m.dx, m.dy), 0.001)
            let rounded = CGVector(dx: m.dx / size, dy: m.dy / size)
            let along = relative.dx * rounded.dx + relative.dy * rounded.dy
            if along < 0 { n = rounded; vn = along }
        }

        let kind = model.fruit
        let m = kind.material.mass
        let radius = kind.size * 0.45
        let inertia = 0.5 * m * radius * radius
        let rn = r.dx * n.dy - r.dy * n.dx
        let limbMass: CGFloat = hit.isKickingLeg ? 1.2 : 4
        // Slow touches roll off instead of buzzing; the chest and head absorb part of the bounce.
        let bounce = vn > -70 ? 0 : kind.material.bounce * (hit.isKickingLeg ? 1 : 0.7)
        let j = -(1 + bounce) * vn / (1 / m + rn * rn / inertia + 1 / limbMass)
        var v = CGVector(dx: body.velocity.dx + j / m * n.dx, dy: body.velocity.dy + j / m * n.dy)
        // Grip: sliding across the skin makes the fruit roll.
        let t = CGVector(dx: -n.dy, dy: n.dx)
        let slide = relative.dx * t.dx + relative.dy * t.dy
        let rt = r.dx * t.dy - r.dy * t.dx
        let grip = max(-kind.material.friction * j, min(kind.material.friction * j, -slide * m / 3))
        body.angularVelocity = max(-25, min(25, w + (j * rn + grip * rt) / inertia))
        if now - lastHitTime > 0.06 { squashFruit(along: n, strength: min(1, j / 40)) }
        let isFresh = now - lastHitTime > 0.12
        lastHitTime = now

        let swinging = hit.isKickingLeg && leg?.isSwinging == true && now - lastTapTime < 0.3
        #if DEBUG
        if Self.logKicks, j > 8 { print(String(format: "HIT part=%@ kickingLeg=%d swing=%d limbV=(%.0f,%.0f) n=(%.2f,%.2f) v=(%.0f,%.0f) h=%.0f", "\(hit.limb.part)", hit.isKickingLeg ? 1 : 0, swinging ? 1 : 0, limbPoint.dx, limbPoint.dy, n.dx, n.dy, v.dx, v.dy, center.y - groundY)) }
        #endif

        guard swinging, now - lastKickTime > 0.2 else {
            // A chest or header trap kills most of the sideways speed, so the fruit drops in front of the leg.
            if !hit.isKickingLeg { v.dx = max(-90, min(90, v.dx)) }
            body.velocity = v
            if j > 8, isFresh {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.5)
                SFX.shared.play(.kick, volume: 0.35)
            }
            return true
        }
        lastKickTime = now

        // Light assist only: a kick always lifts a little, never leaves the top, and drifts slightly back toward the foot.
        let g = abs(physicsWorld.gravity.dy) * 150
        // Too hard: scale the whole kick down (same direction, as if struck softer).
        let cap = sqrt(2 * g * max(60, min(400, size.height - 90 - center.y)))
        if v.dy > cap { let k = cap / v.dy; v.dx *= k; v.dy = cap }
        v.dy = max(v.dy, 300)
        v.dx = max(-150, min(150, v.dx))
        body.velocity = v
        scoreKick(at: p, center: center, normal: n, limbSpeed: hypot(limbPoint.dx, limbPoint.dy), velocity: v)
        return true
    }

    private func scoreKick(at p: CGPoint, center: CGPoint, normal n: CGVector, limbSpeed: CGFloat, velocity v: CGVector) {
        let kind = model.fruit
        // Perfect: a clean, square upward strike.
        let perfect = n.dy > 0.9 && limbSpeed > 400
        let multiplier = model.recordKick(perfect: perfect)
        if perfect {
            let label = "\(String(localized: "PERFECT!")) ×\(multiplier)"
            popText(label, color: JFColor.perfect, at: center)
        }
        SFX.shared.play(perfect ? .perfect : .kick, volume: perfect ? 1 : Float(0.6 + min(0.4, limbSpeed / 2000)))
        juice(at: p, color: kind.juice, count: perfect ? 10 : 5)
        UIImpactFeedbackGenerator(style: perfect ? .medium : .light).impactOccurred()

        // Heavier gravity as the score climbs: faster, harder.
        gravityScale = 1 + min(CGFloat(model.score), 90) * 0.0075
        physicsWorld.gravity = CGVector(dx: 0, dy: -5.0 * gravityScale)

        let next = FruitKind.forScore(model.score)
        if next != kind {
            applyFruit(next, keepMotion: true)
            popText(next.name, color: .white, at: CGPoint(x: size.width / 2, y: size.height * 0.55), big: true)
            SFX.shared.play(.fruitChange)
        }
        #if DEBUG
        if Self.logKicks { print(String(format: "KICK score=%d perfect=%d v=(%.0f,%.0f)", model.score, perfect ? 1 : 0, v.dx, v.dy)) }
        #endif
    }

    /// Squash and stretch along the hit direction, keeping the picture's own rotation.
    private func squashFruit(along n: CGVector, strength: CGFloat) {
        guard strength > 0.1 else { return }
        let angle = atan2(n.dy, n.dx) - fruitNode.zRotation
        fruitSquash.zRotation = angle
        fruitArt.zRotation = -angle
        let amount = 0.22 * strength
        let squash = SKAction.group([.scaleX(to: 1 - amount, duration: 0.05), .scaleY(to: 1 + amount * 0.6, duration: 0.05)])
        let back = SKAction.group([.scaleX(to: 1, duration: 0.16), .scaleY(to: 1, duration: 0.16)])
        back.timingMode = .easeOut
        fruitSquash.removeAllActions()
        fruitSquash.run(.sequence([squash, back]))
    }

    private func closestPoint(_ p: CGPoint, _ a: CGPoint, _ b: CGPoint) -> CGPoint {
        let ab = CGPoint(x: b.x - a.x, y: b.y - a.y)
        let len2 = ab.x * ab.x + ab.y * ab.y
        let t = len2 == 0 ? 0 : max(0, min(1, ((p.x - a.x) * ab.x + (p.y - a.y) * ab.y) / len2))
        return CGPoint(x: a.x + ab.x * t, y: a.y + ab.y * t)
    }

    // MARK: Frame

    private var lastRealTime: TimeInterval?

    override func update(_ currentTime: TimeInterval) {
        // Game clock follows the scene speed, so slow motion slows every timer too.
        var step: Double = 0
        if let last = lastRealTime, !isHalted { step = min(currentTime - last, 0.1) * Double(speed) }
        now += step
        lastRealTime = currentTime
        guard !isHalted else {
            if !isPaused { setHalted(true) } // SpriteKit resumed the scene behind the pause card.
            return
        }
        #if DEBUG
        guard !frozen else { return }
        #endif
        if let leg {
            stepUnderFruit(dt: CGFloat(min(step, 1.0 / 20)))
            leg.update(time: now)
            followWithCamera()
            body?.update(dt: CGFloat(max(0, min(now - lastBodyTime, 1.0 / 30))), fruit: fruitNode.position, stepSpeed: stepSpeed)
            lastBodyTime = now
        }
        fruitBefore = fruitNode.position
        for cloud in clouds {
            cloud.position.x += 0.15
            if cloud.position.x > size.width + roam * 1.5 { cloud.position.x = -roam - size.width * 0.5 }
        }
        let fy = fruitNode.position.y
        let height = max(0, fy - groundY)
        let s = max(0.35, 1 - height / 600)
        shadow.position = CGPoint(x: fruitNode.position.x, y: groundY + 6)
        shadow.setScale(s)
        shadow.alpha = model.phase == .over ? 0 : s

        #if DEBUG
        runAutoplay()
        #endif

        if model.phase == .playing && fy < groundY + fruitNode.size.height * 0.3 {
            splat()
        }
    }

    /// The player shuffles toward where the fruit will come down. The fruit's flight stays
    /// untouched; this is the only help, and it has a top speed, so wild kicks still get away.
    private func stepUnderFruit(dt: CGFloat) {
        guard let body = fruitNode.physicsBody else { return }
        var target = homeX
        if model.phase == .playing && body.velocity.dy < 200 || model.phase == .playing && fruitNode.position.y > groundY + 200 {
            let g = abs(physicsWorld.gravity.dy) * 150
            let vy = body.velocity.dy
            let drop = max(0, fruitNode.position.y - (groundY + 160))
            let t = (vy + sqrt(max(0, vy * vy + 2 * g * drop))) / g
            // Read the drift: let a fruit heading away land nearer the hip so the rounded thigh sends it back,
            // and drift home a little when there is nothing to fix.
            let correction = max(-22, min(22, -body.velocity.dx * 0.1 - (hip.x - homeX) * 0.04))
            target = fruitNode.position.x + body.velocity.dx * t - (44 + correction)
        }
        target = max(homeX - roam, min(homeX + roam, target))
        let desired = max(-300, min(300, (target - hip.x) * 6))
        stepSpeed += (desired - stepSpeed) * min(1, 12 * dt)
        if abs(target - hip.x) < 1 && abs(stepSpeed) < 5 { stepSpeed = 0; return }
        movePlayer(to: hip.x + stepSpeed * dt)
    }

    /// Keeps the player in place on screen, but slides over when the fruit flies behind them.
    private func followWithCamera() {
        let base = size.width / 2 + (hip.x - homeX)
        let left = fruitNode.position.x - 60 + size.width / 2
        let right = fruitNode.position.x + 60 - size.width / 2
        let target = min(max(base, right), left)
        cam.position.x += (target - cam.position.x) * 0.15
    }

    private func movePlayer(to x: CGFloat) {
        leg?.shift(by: x - hip.x)
        hip.x = x
        leg?.hip = hip
        body?.hip = hip
    }

    private func splat() {
        model.phase = .over
        #if DEBUG
        if Self.logKicks { print(String(format: "SPLAT fruitX=%.0f zone=%.0f vx=%.0f vy=%.0f stepSpeed=%.0f sinceTap=%.2f", fruitNode.position.x, zoneX, fruitNode.physicsBody?.velocity.dx ?? 0, fruitNode.physicsBody?.velocity.dy ?? 0, stepSpeed, now - lastTapTime)) }
        #endif
        guard let body = fruitNode.physicsBody else { return }
        body.affectedByGravity = false
        body.velocity = .zero
        body.angularVelocity = 0
        fruitNode.position.y = groundY + fruitNode.size.height * 0.22
        fruitNode.run(.group([.scaleX(to: 1.35, duration: 0.12), .scaleY(to: 0.55, duration: 0.12)]))
        juice(at: fruitNode.position, color: model.fruit.juice, count: 16)
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        SFX.shared.play(.splat)
        run(.wait(forDuration: 0.7)) { [weak self] in self?.model.finishRun() }
    }

    // MARK: Effects

    private func juice(at point: CGPoint, color: UIColor, count: Int) {
        for _ in 0..<count {
            let drop = SKShapeNode(circleOfRadius: CGFloat.random(in: 2.5...5.5))
            drop.fillColor = color
            drop.strokeColor = .clear
            drop.position = point
            drop.zPosition = 4
            world.addChild(drop)
            let angle = CGFloat.random(in: 0.15...(.pi - 0.15))
            let dist = CGFloat.random(in: 30...80)
            let move = SKAction.moveBy(x: cos(angle) * dist, y: sin(angle) * dist * 0.8, duration: 0.35)
            move.timingMode = .easeOut
            let fall = SKAction.moveBy(x: 0, y: -40, duration: 0.3)
            fall.timingMode = .easeIn
            drop.run(.sequence([.group([move, .scale(to: 0.8, duration: 0.35)]), .group([fall, .fadeOut(withDuration: 0.3)]), .removeFromParent()]))
        }
    }

    private func popText(_ text: String, color: UIColor, at point: CGPoint, big: Bool = false) {
        let font = UIFont.systemFont(ofSize: big ? 34 : 24, weight: .black).rounded
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color,
                                                         .strokeColor: JFColor.ink, .strokeWidth: -5]
        let string = NSAttributedString(string: text, attributes: attributes)
        let sz = string.size()
        let image = drawImage(CGSize(width: sz.width + 8, height: sz.height + 4)) { _ in string.draw(at: CGPoint(x: 4, y: 2)) }
        let node = SKSpriteNode(texture: SKTexture(image: image))
        node.zPosition = 10
        node.setScale(0.6)
        if big {
            node.position = CGPoint(x: 0, y: point.y + 40 - size.height / 2)
            cam.addChild(node)
        } else {
            node.position = CGPoint(x: point.x, y: point.y + 40)
            world.addChild(node)
        }
        let up = SKAction.moveBy(x: 0, y: 40, duration: 0.7)
        up.timingMode = .easeOut
        node.run(.sequence([.group([.scale(to: 1, duration: 0.15), up, .sequence([.wait(forDuration: 0.4), .fadeOut(withDuration: 0.3)])]), .removeFromParent()]))
    }

    // MARK: Debug autoplay

    #if DEBUG
    private static let autoplay = ProcessInfo.processInfo.arguments.contains("-autoplay")
    private static let logKicks = ProcessInfo.processInfo.arguments.contains("-logKicks") || autoplay

    private var autoLead: Double = 0.08

    /// Screenshot mode: the frame stops changing once a scene is staged.
    private var frozen = false

    /// Mid-kick at a high score: the boot just struck the fruit square, juice flies, and either
    /// PERFECT! pops or the new fruit's name is announced.
    private func stageGameplayShot(score: Int, perfect: Bool) {
        guard let leg, let body else { return }
        model.score = score
        model.coinsThisRun = score - 4
        applyFruit(FruitKind.forScore(model.score), keepMotion: false)
        fruitNode.removeAllActions()
        fruitNode.physicsBody?.affectedByGravity = false
        fruitNode.physicsBody?.velocity = .zero
        physicsWorld.speed = 0
        model.phase = .playing
        leg.kick(at: now)
        body.react()
        for i in 1...7 {
            let t = now + Double(i) / 60
            leg.update(time: t)
            body.update(dt: 1.0 / 60, fruit: fruitNode.position, stepSpeed: 0)
        }
        let boot = leg.limbs[2], heel = boot.a, toe = boot.b
        let strike = CGPoint(x: (heel.x + toe.x) / 2, y: max(heel.y, toe.y) + 8)
        fruitNode.position = CGPoint(x: strike.x + 4, y: strike.y + model.fruit.size * 0.5 + 44)
        fruitNode.zRotation = -0.25
        for _ in 0..<6 { body.update(dt: 1.0 / 60, fruit: fruitNode.position, stepSpeed: 0) }
        frozen = true
        if perfect {
            popText("\(String(localized: "PERFECT!")) ×3", color: JFColor.perfect, at: CGPoint(x: fruitNode.position.x, y: fruitNode.position.y + 30))
        } else {
            popText(model.fruit.name, color: .white, at: CGPoint(x: size.width / 2, y: size.height * 0.55), big: true)
        }
        juice(at: strike, color: model.fruit.juice, count: 12)
        // Let the pop scale up and the juice fly a moment, then stop every action.
        run(.wait(forDuration: 0.22)) { [weak self] in self?.speed = 0 }
    }

    /// The fruit just splatted on a new best score.
    private func stageGameOverShot() {
        model.score = 128
        model.coinsThisRun = 120
        applyFruit(FruitKind.forScore(model.score), keepMotion: false)
        fruitNode.removeAllActions()
        fruitNode.position = CGPoint(x: zoneX + 40, y: groundY + 10)
        model.phase = .playing
        splat()
        frozen = true
    }

    private func runAutoplay() {
        guard Self.autoplay else { return }
        if model.phase == .ready && now > 0.6 { tap(); return }
        if model.phase == .over {
            guard action(forKey: "autoRestart") == nil else { return }
            print("AUTOPLAY over score=\(model.score)")
            run(.sequence([.wait(forDuration: 1.5), .run { [weak self] in self?.restart() }]), withKey: "autoRestart")
            return
        }
        guard model.phase == .playing, let body = fruitNode.physicsBody else { return }
        let y = fruitNode.position.y
        // Tap as the fruit drops into the foot's arc.
        if Int(now * 10) % 5 == 0, action(forKey: "dbg") == nil {
            run(.wait(forDuration: 0.05), withKey: "dbg")
            print(String(format: "STATE fruit=(%.0f,%.0f) vy=%.0f foot=(%.0f,%.0f) thigh=%.2f", fruitNode.position.x, y - groundY, body.velocity.dy, leg?.foot.position.x ?? 0, (leg?.foot.position.y ?? 0) - groundY, leg?.thigh.zRotation ?? 0))
        }
        // Tap at a random height each fall, like a person with uneven timing.
        // A decent player: aims to meet the fruit at knee height, with human timing jitter.
        if body.velocity.dy > 0 { autoLead = Double.random(in: 0.0...0.17) }
        let g = abs(physicsWorld.gravity.dy) * 150
        let predicted = y + body.velocity.dy * CGFloat(autoLead) - 0.5 * g * CGFloat(autoLead * autoLead)
        if body.velocity.dy < 0 && predicted < groundY + 160 && now - lastTapTime > 0.3 {
            tap()
        }
    }
    #endif
}

// MARK: - Background

enum BackgroundArt {
    /// Sky gradient and sun, fixed to the camera (centered anchor).
    static func sky(size: CGSize) -> UIImage {
        drawImage(size) { ctx in
            let colors = [JFColor.skyTop.cgColor, JFColor.skyBottom.cgColor] as CFArray
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1])!
            ctx.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: size.height * 0.8), options: [])
            let sun = CGPoint(x: size.width - 64, y: size.height * 0.4)
            JFColor.sun.withAlphaComponent(0.3).setFill()
            UIBezierPath(ovalIn: CGRect(x: sun.x - 55, y: sun.y - 55, width: 110, height: 110)).fill()
            JFColor.sun.setFill()
            UIBezierPath(ovalIn: CGRect(x: sun.x - 38, y: sun.y - 38, width: 76, height: 76)).fill()
        }
    }

    static func image(size: CGSize, groundY: CGFloat) -> UIImage {
        drawImage(size) { ctx in
            let h = size.height, w = size.width
            let horizon = h - groundY
            // Stadium stand with a crowd
            let standTop = horizon - 150
            UIColor(hex: 0x3B3F6B).setFill()
            UIBezierPath(roundedRect: CGRect(x: -30, y: standTop, width: w + 60, height: 110), cornerRadius: 24).fill()
            var seed: UInt64 = 7
            func rand() -> CGFloat { seed = seed &* 6364136223846793005 &+ 1442695040888963407; return CGFloat(seed >> 33) / CGFloat(UInt32.max) }
            // Everything here repeats side by side, so rows wrap from the right edge to the left one.
            let seat = w / 28
            for row in 0..<5 {
                let y = standTop + 14 + CGFloat(row) * 18
                for column in 0..<28 {
                    let x = 3 + (CGFloat(column) + CGFloat(row % 2) / 2) * seat
                    JFColor.crowd[Int(rand() * CGFloat(JFColor.crowd.count)) % JFColor.crowd.count].setFill()
                    let dot = CGRect(x: x, y: y + rand() * 3, width: 10, height: 10)
                    UIBezierPath(ovalIn: dot).fill()
                    if dot.maxX > w { UIBezierPath(ovalIn: dot.offsetBy(dx: -w, dy: 0)).fill() }
                }
            }
            // Ad boards
            let boards: [UIColor] = [JFColor.brand, UIColor(hex: 0x4D96FF), UIColor(hex: 0x6BCB77), UIColor(hex: 0xFFD93D)]
            for i in 0..<5 {
                boards[i % boards.count].setFill()
                UIBezierPath(rect: CGRect(x: CGFloat(i) * w / 4 - 10, y: horizon - 46, width: w / 4 + 1, height: 24)).fill()
            }
            // Hills behind the boards
            JFColor.hillFar.setFill()
            let far = UIBezierPath()
            far.move(to: CGPoint(x: 0, y: horizon - 20))
            far.addQuadCurve(to: CGPoint(x: w, y: horizon - 20), controlPoint: CGPoint(x: w * 0.5, y: horizon - 40))
            far.addLine(to: CGPoint(x: w, y: horizon)); far.addLine(to: CGPoint(x: 0, y: horizon)); far.close()
            far.fill()
            // Grass with mowing stripes
            JFColor.grass.setFill()
            UIBezierPath(rect: CGRect(x: 0, y: horizon - 22, width: w, height: groundY + 22)).fill()
            JFColor.grassStripe.setFill()
            let step = w / 6
            for i in 0...6 {
                let x = CGFloat(i) * step
                let p = UIBezierPath()
                p.move(to: CGPoint(x: x, y: horizon - 22))
                p.addLine(to: CGPoint(x: x + step / 2, y: horizon - 22))
                p.addLine(to: CGPoint(x: x + step / 2, y: h))
                p.addLine(to: CGPoint(x: x, y: h))
                p.close(); p.fill()
            }
            // Touch line where the player stands
            JFColor.line.setFill()
            UIBezierPath(rect: CGRect(x: 0, y: horizon + 2, width: w, height: 4)).fill()
        }
    }

    static func cloud() -> UIImage {
        drawImage(CGSize(width: 120, height: 54)) { _ in
            UIColor.white.setFill()
            UIBezierPath(roundedRect: CGRect(x: 8, y: 26, width: 104, height: 26), cornerRadius: 13).fill()
            UIBezierPath(ovalIn: CGRect(x: 24, y: 8, width: 40, height: 40)).fill()
            UIBezierPath(ovalIn: CGRect(x: 52, y: 2, width: 46, height: 46)).fill()
        }
    }
}

// MARK: - Limbs

/// A solid part of the player: a line with round ends. `velocityA/B` are how far its ends moved this frame.
struct Limb {
    enum Part { case thigh, shin, foot, torso, head }
    let part: Part
    var a: CGPoint
    var b: CGPoint
    let radius: CGFloat
    var movedA = CGVector.zero
    var movedB = CGVector.zero

    /// The limb part of the way (`k`) from its last pose to its current one.
    static func between(_ old: Limb, _ new: Limb, _ k: CGFloat) -> Limb {
        func mix(_ p: CGPoint, _ q: CGPoint) -> CGPoint { CGPoint(x: p.x + (q.x - p.x) * k, y: p.y + (q.y - p.y) * k) }
        return Limb(part: new.part, a: mix(old.a, new.a), b: mix(old.b, new.b), radius: new.radius,
                    movedA: CGVector(dx: new.a.x - old.a.x, dy: new.a.y - old.a.y), movedB: CGVector(dx: new.b.x - old.b.x, dy: new.b.y - old.b.y))
    }

    func velocity(at u: CGFloat, dt: CGFloat) -> CGVector {
        CGVector(dx: (movedA.dx + (movedB.dx - movedA.dx) * u) / dt, dy: (movedA.dy + (movedB.dy - movedA.dy) * u) / dt)
    }
}

// MARK: - Jointed leg

/// Thigh, shin and boot joined at the knee and ankle. The hip swing is a crisp curve;
/// the knee and ankle are damped springs, so the leg bends, lags and whips like a real one.
/// The scene resolves fruit impacts itself from the limbs' real velocity,
/// so hits feel physical and stay predictable.
final class LegRig {
    struct Tuning {
        var thighLength: CGFloat = 62
        var shinLength: CGFloat = 60
        var footLength: CGFloat = 26
        var thighWidth: CGFloat = 22
        var shinWidth: CGFloat = 17
        var footHeight: CGFloat = 15
        /// Hip angle at rest and at the top of a kick (scene radians, 0 = forward).
        var restAngle: CGFloat = -1.4
        var kickAngle: CGFloat = 0.15
        /// Knee bend (shin relative to thigh) at rest and during a kick: a high-knee juggle,
        /// so the laces rise almost straight up under the fruit.
        var restKnee: CGFloat = 0
        var kickKnee: CGFloat = -1.35
        var riseTime: Double = 0.12
        var holdTime: Double = 0.06
        var returnTime: Double = 0.3
        var kneeStiffness: CGFloat = 30
        var kneeDamping: CGFloat = 0.5
        var ankleStiffness: CGFloat = 26
        var ankleDamping: CGFloat = 0.32
    }

    let tuning = Tuning()
    var hip: CGPoint
    let thigh: SKShapeNode
    let shin: SKShapeNode
    let foot: SKShapeNode

    private var kickStart: Double = -10
    private var time: Double = 0
    private(set) var hipAngle: CGFloat
    private var knee: CGFloat
    private var kneeSpeed: CGFloat = 0
    private var ankle: CGFloat = 0
    private var ankleSpeed: CGFloat = 0
    /// Last frame's pose, for sweeping the fruit and for limb speed.
    private(set) var previousLimbs: [Limb] = []
    private(set) var frameTime: CGFloat = 1.0 / 60

    init(skin: PlayerSkin, hip: CGPoint) {
        self.hip = hip
        let t = tuning
        hipAngle = t.restAngle
        knee = t.restKnee
        thigh = LegRig.limb(length: t.thighLength, width: t.thighWidth,
                            parts: [(0.4, 1.08, skin.skinTone, 0.82), (-0.08, 0.55, skin.shorts, 1.25)])
        shin = LegRig.limb(length: t.shinLength, width: t.shinWidth,
                           parts: [(-0.12, 0.5, skin.skinTone, 0.84), (0.42, 1.06, skin.socks, 0.84)])
        foot = LegRig.boot(t, color: skin.boots)
    }

    var isSwinging: Bool { time - kickStart < tuning.riseTime + tuning.holdTime + 0.06 }

    func attach(to parent: SKNode) {
        for node in [thigh, shin, foot] {
            node.zPosition = 2
            parent.addChild(node)
        }
        thigh.zPosition = 2.2
        pose()
        previousLimbs = limbs
    }

    func detach() { [thigh, shin, foot].forEach { $0.removeFromParent() } }

    func kick(at time: Double) {
        kickStart = time
        ankleSpeed -= 9 // the boot flicks as the knee comes up
    }

    func update(time newTime: Double) {
        let dt = CGFloat(max(1.0 / 240, min(newTime - time, 1.0 / 30)))
        time = newTime
        frameTime = dt
        previousLimbs = limbs
        let t = tuning
        let since = time - kickStart
        // Hip: ease up, hold, ease back down.
        if since < t.riseTime {
            let k = CGFloat(since / t.riseTime)
            hipAngle = t.restAngle + (t.kickAngle - t.restAngle) * (1 - (1 - k) * (1 - k))
        } else if since < t.riseTime + t.holdTime {
            hipAngle = t.kickAngle
        } else if since < t.riseTime + t.holdTime + t.returnTime {
            let k = CGFloat((since - t.riseTime - t.holdTime) / t.returnTime)
            hipAngle = t.kickAngle + (t.restAngle - t.kickAngle) * (k * k * (3 - 2 * k))
        } else {
            hipAngle = t.restAngle
        }
        // Knee and ankle: damped springs toward their targets (this is the floppy part).
        let kneeTarget = since < t.riseTime + t.holdTime ? t.kickKnee : t.restKnee
        kneeSpeed += (-(knee - kneeTarget) * t.kneeStiffness * t.kneeStiffness - 2 * t.kneeDamping * t.kneeStiffness * kneeSpeed) * dt
        knee += kneeSpeed * dt
        knee = max(-2.2, min(0.05, knee))
        ankleSpeed += (-ankle * t.ankleStiffness * t.ankleStiffness - 2 * t.ankleDamping * t.ankleStiffness * ankleSpeed) * dt
        ankle += ankleSpeed * dt
        ankle = max(-0.6, min(0.6, ankle))
        pose()
    }

    private func pose() {
        let t = tuning
        let shinAngle = hipAngle + knee
        let kneePoint = CGPoint(x: hip.x + cos(hipAngle) * t.thighLength, y: hip.y + sin(hipAngle) * t.thighLength)
        let anklePoint = CGPoint(x: kneePoint.x + cos(shinAngle) * t.shinLength, y: kneePoint.y + sin(shinAngle) * t.shinLength)
        thigh.position = hip; thigh.zRotation = hipAngle
        shin.position = kneePoint; shin.zRotation = shinAngle
        foot.position = anklePoint; foot.zRotation = shinAngle + ankle
    }

    /// The body shuffled by `dx`: carry the remembered pose along, so walking never adds to a kick.
    func shift(by dx: CGFloat) {
        for i in previousLimbs.indices { previousLimbs[i].a.x += dx; previousLimbs[i].b.x += dx }
    }

    /// The kicking leg as the fruit feels it, from the same joints that are drawn.
    var limbs: [Limb] {
        func end(_ node: SKNode, _ length: CGFloat, turn: CGFloat = 0) -> CGPoint {
            let angle = node.zRotation + turn
            return CGPoint(x: node.position.x + cos(angle) * length, y: node.position.y + sin(angle) * length)
        }
        return [Limb(part: .thigh, a: thigh.position, b: end(thigh, tuning.thighLength), radius: tuning.thighWidth * 0.46),
                Limb(part: .shin, a: shin.position, b: end(shin, tuning.shinLength), radius: tuning.shinWidth * 0.42),
                // The boot runs heel to toe, across the shin.
                Limb(part: .foot, a: foot.position, b: end(foot, tuning.footLength - 5, turn: .pi / 2), radius: tuning.footHeight * 0.52)]
    }

    /// A limb along local +x from its joint, painted in bands (start, end as fractions of length).
    static func limb(length: CGFloat, width: CGFloat, parts: [(CGFloat, CGFloat, UIColor, CGFloat)]) -> SKShapeNode {
        let node = SKShapeNode()
        for (start, end, color, widthScale) in parts {
            let w = width * widthScale
            let part = SKShapeNode(rect: CGRect(x: length * start, y: -w / 2, width: length * (end - start), height: w), cornerRadius: w * 0.45)
            part.fillColor = color
            part.strokeColor = .clear
            node.addChild(part)
        }
        return node
    }

    /// Boot along local +y so the toe faces forward when the shin points down.
    static func boot(_ t: Tuning, color: UIColor) -> SKShapeNode {
        let node = SKShapeNode()
        let h = t.footHeight
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -h * 0.55, y: -h * 0.5))
        path.addLine(to: CGPoint(x: -h * 0.55, y: t.footLength * 0.75))
        path.addQuadCurve(to: CGPoint(x: h * 0.5, y: t.footLength + 2), control: CGPoint(x: -h * 0.5, y: t.footLength + 6))
        path.addLine(to: CGPoint(x: h * 0.5, y: -h * 0.5))
        path.closeSubpath()
        let shape = SKShapeNode(path: path)
        shape.fillColor = color
        shape.strokeColor = .clear
        node.addChild(shape)
        let sole = SKShapeNode(rect: CGRect(x: h * 0.38, y: -h * 0.55, width: h * 0.22, height: t.footLength + h * 0.5), cornerRadius: 3)
        sole.fillColor = UIColor(white: 1, alpha: 0.9)
        sole.strokeColor = .clear
        node.addChild(sole)
        return node
    }
}

// MARK: - Body

/// The rest of the player, as a procedural rig: the torso leans and breathes and throws itself
/// back to balance each kick, the arms are loose springs, the head follows the fruit, and the
/// standing leg stays planted (two-bone IK) and takes little steps as the player shuffles.
final class BodyRig {
    let root = SKNode()
    var hip: CGPoint { didSet { root.position = hip } }

    private let torso: SKSpriteNode
    private let head: SKSpriteNode
    private let nearUpper = SKNode(), nearFore = SKNode()
    private let farUpper = SKNode(), farFore = SKNode()
    private let shorts: SKShapeNode
    private let thigh: SKShapeNode, shin: SKShapeNode, boot: SKShapeNode
    private let groundY: CGFloat
    private let t = LegRig.Tuning()

    // Spring state: (value, velocity)
    private var lean = (x: CGFloat(0.32), v: CGFloat(0))
    private var nearArm = (x: CGFloat(-1.45), v: CGFloat(0))
    private var nearElbow = (x: CGFloat(0.9), v: CGFloat(0))
    private var farArm = (x: CGFloat(-2.0), v: CGFloat(0))
    private var farElbow = (x: CGFloat(0.5), v: CGFloat(0))
    private var look = (x: CGFloat(0), v: CGFloat(0))
    private var bob = (x: CGFloat(0), v: CGFloat(0))
    private var time: CGFloat = 0
    private var walkPhase: CGFloat = 0

    // Standing foot
    private var footX: CGFloat
    private var step: (from: CGFloat, to: CGFloat, t: CGFloat)?

    init(skin: PlayerSkin, hip: CGPoint, groundY: CGFloat) {
        self.hip = hip
        self.groundY = groundY
        root.position = hip
        footX = hip.x - 18

        torso = SKSpriteNode(texture: SKTexture(image: PlayerArt.torsoImage(skin)))
        torso.size = PlayerArt.torsoCanvas
        torso.anchorPoint = CGPoint(x: PlayerArt.torsoWaist.x / PlayerArt.torsoCanvas.width,
                                    y: 1 - PlayerArt.torsoWaist.y / PlayerArt.torsoCanvas.height)
        torso.position = CGPoint(x: -8, y: 6)
        torso.zPosition = 1
        root.addChild(torso)

        let L = PlayerArt.torsoLength
        let neck = SKShapeNode(rect: CGRect(x: -8.5, y: L - 8, width: 17, height: 22), cornerRadius: 8.5)
        neck.fillColor = skin.skinTone.darker(0.07); neck.strokeColor = .clear
        neck.zPosition = -0.05
        torso.addChild(neck)

        head = SKSpriteNode(texture: SKTexture(image: PlayerArt.headImage(skin)))
        head.size = PlayerArt.headCanvas
        head.anchorPoint = CGPoint(x: PlayerArt.headCenterInCanvas.x / PlayerArt.headCanvas.width,
                                   y: 1 - PlayerArt.headCenterInCanvas.y / PlayerArt.headCanvas.height)
        head.position = CGPoint(x: 2, y: L + 6 + PlayerArt.headRadius * PlayerArt.headScale)
        head.zPosition = 0.1
        torso.addChild(head)

        BodyRig.buildArm(upper: nearUpper, fore: nearFore, skin: skin, far: false)
        nearUpper.position = CGPoint(x: 14, y: L - 10)
        nearUpper.zPosition = 0.12
        torso.addChild(nearUpper)
        BodyRig.buildArm(upper: farUpper, fore: farFore, skin: skin, far: true)
        farUpper.position = CGPoint(x: -10, y: L - 8)
        farUpper.zPosition = -0.1
        torso.addChild(farUpper)

        shorts = SKShapeNode(rect: CGRect(x: -34, y: -22, width: 66, height: 36), cornerRadius: 13)
        shorts.fillColor = skin.shorts; shorts.strokeColor = .clear
        shorts.position = CGPoint(x: -8, y: 0)
        shorts.zRotation = 0.1
        shorts.zPosition = 2.4
        let band = SKShapeNode(rect: CGRect(x: -34, y: 8, width: 66, height: 6), cornerRadius: 3)
        band.fillColor = UIColor(white: 0, alpha: 0.12); band.strokeColor = .clear
        shorts.addChild(band)
        root.addChild(shorts)

        let far = skin.skinTone.darker(0.1)
        thigh = LegRig.limb(length: t.thighLength, width: t.thighWidth, parts: [(0, 1.08, far, 0.82)])
        shin = LegRig.limb(length: t.shinLength, width: t.shinWidth, parts: [(-0.12, 0.5, far, 0.84), (0.42, 1.06, skin.socks.darker(0.08), 0.84)])
        boot = LegRig.boot(t, color: skin.boots.darker(0.06))
        for (node, z) in [(thigh, 0.8), (shin, 0.8), (boot, 0.85)] as [(SKShapeNode, CGFloat)] {
            node.zPosition = z
        }
    }

    /// Standing leg lives in the world (its foot is planted there), the rest moves with the hip.
    func attach(to world: SKNode) {
        world.addChild(root)
        [thigh, shin, boot].forEach { world.addChild($0) }
        solveLeg()
    }

    func detach() {
        root.removeFromParent()
        [thigh, shin, boot].forEach { $0.removeFromParent() }
    }

    /// Standing leg, torso and head (last) as the fruit feels them. Arms are loose and let it through.
    func limbs(in world: SKNode) -> [Limb] {
        func end(_ node: SKNode, _ length: CGFloat) -> CGPoint {
            CGPoint(x: node.position.x + cos(node.zRotation) * length, y: node.position.y + sin(node.zRotation) * length)
        }
        let neck = PlayerArt.torsoLength
        let headCenter = torso.convert(head.position, to: world)
        return [Limb(part: .thigh, a: thigh.position, b: end(thigh, t.thighLength), radius: t.thighWidth * 0.42),
                Limb(part: .shin, a: shin.position, b: end(shin, t.shinLength), radius: t.shinWidth * 0.42),
                Limb(part: .torso, a: torso.convert(CGPoint(x: 0, y: 26), to: world), b: torso.convert(CGPoint(x: 0, y: neck - 22), to: world), radius: 20),
                Limb(part: .head, a: headCenter, b: headCenter, radius: PlayerArt.headRadius * PlayerArt.headScale)]
    }

    func plantFoot() { footX = hip.x - 18; step = nil; solveLeg() }

    /// Counterbalance a kick: lean back, arms fly out, a little dip on the standing leg.
    func react() {
        lean.v += 2.4
        nearArm.v += 9
        nearElbow.v -= 7
        farArm.v -= 8
        farElbow.v += 6
        bob.v -= 60
    }

    func update(dt: CGFloat, fruit: CGPoint, stepSpeed: CGFloat) {
        time += dt
        let walking = min(1, abs(stepSpeed) / 140)
        walkPhase += dt * abs(stepSpeed) / 18
        let swing = sin(walkPhase) * 0.45 * walking

        spring(&lean, target: 0.32 - stepSpeed / 1500 + sin(time * 2.4) * 0.012, omega: 9, zeta: 0.55, dt: dt)
        spring(&nearArm, target: -1.45 + swing, omega: 11, zeta: 0.35, dt: dt)
        spring(&nearElbow, target: 0.6 + walking * 0.3, omega: 14, zeta: 0.3, dt: dt)
        spring(&farArm, target: -2.0 - swing, omega: 11, zeta: 0.35, dt: dt)
        spring(&farElbow, target: 0.5, omega: 14, zeta: 0.3, dt: dt)
        spring(&bob, target: abs(sin(walkPhase)) * 3 * walking + sin(time * 2.4) * 0.8, omega: 18, zeta: 0.5, dt: dt)

        // Head follows the fruit, gently and within a natural range.
        let headWorld = torso.convert(head.position, to: root.parent ?? root)
        let aim = atan2(fruit.y - headWorld.y, fruit.x - headWorld.x) - lean.x
        spring(&look, target: max(-0.35, min(0.6, aim * 0.55)), omega: 10, zeta: 0.8, dt: dt)

        torso.zRotation = lean.x
        torso.position.y = 6 + bob.x
        head.zRotation = look.x
        nearUpper.zRotation = nearArm.x
        nearFore.zRotation = nearElbow.x
        farUpper.zRotation = farArm.x
        farFore.zRotation = farElbow.x

        updateSteps(dt: dt, stepSpeed: stepSpeed)
        solveLeg()
    }

    private func updateSteps(dt: CGFloat, stepSpeed: CGFloat) {
        if var current = step {
            current.t += dt / 0.15
            if current.t >= 1 { footX = current.to; step = nil } else { step = current }
            return
        }
        let desired = hip.x - 18 + stepSpeed * 0.1
        if abs(desired - footX) > 22 {
            step = (footX, desired + stepSpeed * 0.06, 0)
        }
    }

    /// Two-bone IK from the back of the hip to the planted (or stepping) ankle.
    private func solveLeg() {
        var ankle = CGPoint(x: footX, y: groundY + 10)
        var toeTilt: CGFloat = 0
        if let s = step {
            let k = s.t * s.t * (3 - 2 * s.t)
            ankle.x = s.from + (s.to - s.from) * k
            ankle.y += sin(.pi * s.t) * 16
            toeTilt = sin(.pi * s.t) * 0.35
        }
        let h = CGPoint(x: hip.x - 18, y: hip.y + bob.x * 0.5 - 2)
        let l1 = t.thighLength, l2 = t.shinLength
        let dx = ankle.x - h.x, dy = ankle.y - h.y
        let d = max(abs(l1 - l2) + 1, min(l1 + l2 - 0.5, hypot(dx, dy)))
        let toTarget = atan2(dy, dx)
        let cosKnee = max(-1, min(1, (l1 * l1 + d * d - l2 * l2) / (2 * l1 * d)))
        let thighAngle = toTarget + acos(cosKnee)
        let knee = CGPoint(x: h.x + cos(thighAngle) * l1, y: h.y + sin(thighAngle) * l1)
        let shinAngle = atan2(ankle.y - knee.y, ankle.x - knee.x)
        thigh.position = h; thigh.zRotation = thighAngle
        shin.position = knee; shin.zRotation = shinAngle
        boot.position = CGPoint(x: knee.x + cos(shinAngle) * l2, y: knee.y + sin(shinAngle) * l2)
        boot.zRotation = -.pi / 2 + toeTilt
    }

    private func spring(_ s: inout (x: CGFloat, v: CGFloat), target: CGFloat, omega: CGFloat, zeta: CGFloat, dt: CGFloat) {
        s.v += (-(s.x - target) * omega * omega - 2 * zeta * omega * s.v) * dt
        s.x += s.v * dt
    }

    /// An arm along local +x from the shoulder: sleeve and upper arm, then forearm and hand.
    private static func buildArm(upper: SKNode, fore: SKNode, skin: PlayerSkin, far: Bool) {
        let skinColor = far ? skin.skinTone.darker(0.1) : skin.skinTone
        let shirt = far ? skin.jersey.darker(0.12) : skin.jersey
        let upperLimb = SKShapeNode(rect: CGRect(x: -9, y: -9, width: 44, height: 18), cornerRadius: 9)
        upperLimb.fillColor = skinColor; upperLimb.strokeColor = .clear
        upper.addChild(upperLimb)
        let sleeve = SKShapeNode(rect: CGRect(x: -13, y: -13, width: 30, height: 26), cornerRadius: 12)
        sleeve.fillColor = shirt; sleeve.strokeColor = .clear
        sleeve.zPosition = 0.01
        upper.addChild(sleeve)
        fore.position = CGPoint(x: 34, y: 0)
        let foreLimb = SKShapeNode(rect: CGRect(x: -8, y: -8, width: 40, height: 16), cornerRadius: 8)
        foreLimb.fillColor = skinColor; foreLimb.strokeColor = .clear
        fore.addChild(foreLimb)
        let hand = SKShapeNode(ellipseOf: CGSize(width: 19, height: 17))
        hand.position = CGPoint(x: 33, y: 0)
        hand.fillColor = skinColor; hand.strokeColor = .clear
        fore.addChild(hand)
        upper.addChild(fore)
    }
}
