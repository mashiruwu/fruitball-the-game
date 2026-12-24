//
//  GameScene.swift
//
//  Created by Diego Henrick on 19/03/24.
//  3.0 art drawn in code on top of the 2.1 game: same leg, same physics,
//  players you can unlock as skins.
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

/// Made-up fruit heroes. The ids are older than the names and stay, because unlocked players are saved by id.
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
        PlayerSkin(id: "rookie", name: String(localized: "Captain Pulp"), number: 1, price: 0,
                   jersey: UIColor(hex: 0xFF7A2F), shorts: UIColor(hex: 0x1E1B2E), socks: UIColor(hex: 0xFF7A2F), boots: UIColor(hex: 0x1E1B2E), skinTone: UIColor(hex: 0xE8B48A),
                   hair: .short, hairColor: UIColor(hex: 0x4A2E1A)),
        PlayerSkin(id: "messy", name: String(localized: "Coconut Beard"), number: 10, price: 60,
                   jersey: UIColor(hex: 0x8FCBF5), stripes: .white, shorts: UIColor(hex: 0x1E1B2E), socks: .white, boots: UIColor(hex: 0xFF5A5A), skinTone: UIColor(hex: 0xEBC09A),
                   hair: .short, hairColor: UIColor(hex: 0x5A3A22), extra: .beard),
        PlayerSkin(id: "rolando", name: String(localized: "Count Watermelon"), number: 7, price: 120,
                   jersey: UIColor(hex: 0xE3262E), shorts: UIColor(hex: 0x16823A), socks: UIColor(hex: 0xE3262E), boots: UIColor(hex: 0xFFD23D), skinTone: UIColor(hex: 0xD9A57A),
                   hair: .slick, hairColor: UIColor(hex: 0x1C1410)),
        PlayerSkin(id: "neymer", name: String(localized: "Punk Pineapple"), number: 10, price: 200,
                   jersey: UIColor(hex: 0xFFDC2E), shorts: UIColor(hex: 0x1F4FC9), socks: .white, boots: UIColor(hex: 0xFF6AD5), skinTone: UIColor(hex: 0xC98C5E),
                   hair: .mohawk, hairColor: UIColor(hex: 0xF5DC8A)),
        PlayerSkin(id: "dentinho", name: String(localized: "Comet Starfruit"), number: 10, price: 300,
                   jersey: UIColor(hex: 0xFFDC2E), shorts: UIColor(hex: 0x1F4FC9), socks: .white, boots: .white, skinTone: UIColor(hex: 0x8D5A3B),
                   hair: .curlyLong, hairColor: UIColor(hex: 0x1A1210), extra: .headband, bigSmile: true),
        PlayerSkin(id: "mbaguete", name: String(localized: "Dragonfruit Wizard"), number: 10, price: 400,
                   jersey: UIColor(hex: 0x1F2E6B), shorts: .white, socks: UIColor(hex: 0xE3262E), boots: UIColor(hex: 0x4DE0C8), skinTone: UIColor(hex: 0x7A4B30),
                   hair: .bald, hairColor: UIColor(hex: 0x1A1210)),
        PlayerSkin(id: "haalao", name: String(localized: "Giant Lychee"), number: 9, price: 550,
                   jersey: UIColor(hex: 0x8FD0F2), shorts: .white, socks: UIColor(hex: 0x8FD0F2), boots: UIColor(hex: 0xFFD23D), skinTone: UIColor(hex: 0xF2CBA8),
                   hair: .bun, hairColor: UIColor(hex: 0xF1D58A)),
        PlayerSkin(id: "martinha", name: String(localized: "Hurricane Mango"), number: 10, price: 700,
                   jersey: UIColor(hex: 0xFFDC2E), shorts: UIColor(hex: 0x1F4FC9), socks: .white, boots: UIColor(hex: 0xFF5AA0), skinTone: UIColor(hex: 0xA86F48),
                   hair: .ponytail, hairColor: UIColor(hex: 0x2A1A12)),
        PlayerSkin(id: "zidone", name: String(localized: "Blueberry Monk"), number: 5, price: 850,
                   jersey: .white, shorts: UIColor(hex: 0x1F2E6B), socks: .white, boots: UIColor(hex: 0x1E1B2E), skinTone: UIColor(hex: 0xD8A981),
                   hair: .bald, hairColor: UIColor(hex: 0x3A2A20), extra: .stubble),
        PlayerSkin(id: "peckham", name: String(localized: "Baron Pear"), number: 23, price: 1000,
                   jersey: .white, shorts: .white, socks: .white, boots: UIColor(hex: 0x1E1B2E), skinTone: UIColor(hex: 0xF2CBA8),
                   hair: .spiky, hairColor: UIColor(hex: 0xE8C26A)),
        PlayerSkin(id: "vini", name: String(localized: "Lemon Ninja"), number: 7, price: 1200,
                   jersey: .white, shorts: .white, socks: .white, boots: UIColor(hex: 0x4DE0C8), skinTone: UIColor(hex: 0x6E4329),
                   hair: .curlyShort, hairColor: UIColor(hex: 0x14100E)),
        PlayerSkin(id: "pele", name: String(localized: "Sultan Passionfruit"), number: 10, price: 1500,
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
    /// Set before `score` changes, so whoever watches the score knows how the kick was.
    private(set) var lastKickWasPerfect = false

    /// Every kick is worth one point and one coin. PERFECT is praise, and counts for the daily mission.
    func recordKick(perfect: Bool) {
        lastKickWasPerfect = perfect
        score += 1
        coinsThisRun += 1
    }

    func finishRun() {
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
        lastKickWasPerfect = false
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

/// The 2.1 game, unchanged in how it plays: one big leg pinned at the hip on the left edge,
/// a tap swings it up at 5 rad/s between 0.5 and 2 rad, and any touch sends the fruit up at 400.
/// Gravity is SpriteKit's -9.8. Only the art (drawn in code, tinted by the player you pick),
/// the sounds and the SwiftUI HUD are from 3.0.
final class GameScene: SKScene, SKPhysicsContactDelegate {
    private enum Category {
        static let fruit: UInt32 = 1 << 0
        static let leg: UInt32 = 1 << 1
    }

    /// The 2.1 layout, in its 288-point-wide scene. Only the width is fixed; taller phones see more sky.
    private enum Classic {
        static let legSize = CGSize(width: 105.6, height: 456)
        static let legPosition = CGPoint(x: 0, y: 200)
        static let restRotation: CGFloat = 1
        static let swingSpeed: CGFloat = 5
        static let minRotation: CGFloat = 0.5
        static let maxRotation: CGFloat = 2
        static let kickSpeed: CGFloat = 400
        /// Where the fruit waits for the first tap (2.1 on a 390 x 844 iPhone).
        static let fruitStart = CGPoint(x: 175, y: 544)
        /// 2.1 ended the run once the fruit fell 1.3 scene heights below the bottom.
        static let lostBelow: CGFloat = -1.3 * 512
        /// The fruit must climb 20 % above the height of the touch to score.
        static let scoreClimb: CGFloat = 1.2
        /// Fruits are drawn with their longest side 56 points.
        static let fruitMaxSide: CGFloat = 56
    }

    let model: GameModel
    private var skin: PlayerSkin

    private let leg = SKSpriteNode()
    private let fruitNode = SKSpriteNode()
    private var clouds: [SKSpriteNode] = []

    private var touch = false
    private var heightInTouch: CGFloat = 0
    /// The last touch was with the boot: that kick counts as PERFECT when it scores.
    private var bootTouch = false
    private var now: TimeInterval = 0
    private var lastTouchFeedback: TimeInterval = -10

    init(size: CGSize, model: GameModel) {
        self.model = model
        self.skin = SkinStore.shared.selected
        super.init(size: size)
        scaleMode = .aspectFill
        backgroundColor = JFColor.skyBottom
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func didMove(to view: SKView) {
        guard leg.parent == nil else { return }
        physicsWorld.gravity = CGVector(dx: 0, dy: -9.8)
        physicsWorld.contactDelegate = self
        buildBackground()
        buildLeg()
        fruitNode.zPosition = 1
        addChild(fruitNode)
        resetForReady(keepScore: false)
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-slowmo") { speed = 0.15; physicsWorld.speed = 0.15 }
        switch ScreenshotMode.scene {
        case "kick": stageGameplayShot(score: 13, perfect: false, climb: 150, announcesFruit: false)
        case "gameplay": stageGameplayShot(score: 74, perfect: true)
        case "fruit": stageGameplayShot(score: 80, perfect: false)
        case "pause": stageGameplayShot(score: 74, perfect: false); setPaused(true)
        case "gameover": stageGameOverShot()
        default: break
        }
        #endif
    }

    // MARK: Building

    private var groundY: CGFloat { 64 }

    private func buildBackground() {
        let sky = SKSpriteNode(texture: SKTexture(image: BackgroundArt.sky(size: size)))
        sky.anchorPoint = .zero
        sky.zPosition = -20
        addChild(sky)
        let stadium = SKSpriteNode(texture: SKTexture(image: BackgroundArt.image(size: size, groundY: groundY)))
        stadium.anchorPoint = .zero
        stadium.zPosition = -10
        addChild(stadium)
        for i in 0..<4 {
            let cloud = SKSpriteNode(texture: SKTexture(image: BackgroundArt.cloud()))
            cloud.position = CGPoint(x: CGFloat(i) * size.width * 0.4, y: size.height * (0.5 + CGFloat(i % 2) * 0.08))
            cloud.zPosition = -9
            cloud.alpha = 0.95
            cloud.setScale(0.55 + CGFloat(i % 3) * 0.12)
            addChild(cloud)
            clouds.append(cloud)
        }
    }

    /// The 2.1 leg: a sprite pinned at its centre (inside the shorts), with a body traced from its outline.
    private func buildLeg() {
        let texture = SKTexture(image: LegArt.image(skin))
        leg.texture = texture
        leg.size = Classic.legSize
        leg.position = Classic.legPosition
        // The physics outline is the 2.1 leg picture itself ("legShape", never drawn), so the leg
        // swings, blocks and throws the fruit exactly as before; the art on top only follows its shape.
        let body = SKPhysicsBody(texture: SKTexture(imageNamed: "legShape"), size: Classic.legSize)
        body.affectedByGravity = false
        body.pinned = true
        body.allowsRotation = true
        body.isDynamic = true
        body.mass = 5
        body.friction = 0.2
        body.restitution = 0.2
        body.linearDamping = 0.1
        body.angularDamping = 0.1
        body.categoryBitMask = Category.leg
        leg.physicsBody = body
        leg.zRotation = Classic.restRotation
        if leg.parent == nil { addChild(leg) }
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-showLegShape"), leg.childNode(withName: "shape") == nil {
            let shape = SKSpriteNode(imageNamed: "legShape")
            shape.name = "shape"
            shape.size = Classic.legSize
            shape.color = .magenta
            shape.colorBlendFactor = 1
            shape.alpha = 0.45
            shape.zPosition = 0.1
            leg.addChild(shape)
        }
        #endif
    }

    private func applyFruit(_ kind: FruitKind, keepMotion: Bool) {
        let old = fruitNode.physicsBody
        let shape = FruitShape.of(kind, maxSide: Classic.fruitMaxSide)
        fruitNode.texture = SKTexture(image: kind.image())
        fruitNode.size = CGSize(width: shape.side, height: shape.side)
        let body = shape.body()
        body.allowsRotation = true
        body.affectedByGravity = old?.affectedByGravity ?? false
        body.categoryBitMask = Category.fruit
        body.collisionBitMask = Category.leg
        body.contactTestBitMask = Category.leg
        if keepMotion, let old {
            body.velocity = old.velocity
            body.angularVelocity = old.angularVelocity
        }
        fruitNode.physicsBody = body
        model.fruit = kind
    }

    // MARK: Flow

    /// The fruit hangs where 2.1 put it until the first tap.
    private func resetForReady(keepScore: Bool) {
        if !keepScore { model.resetRun() } else { model.phase = .ready }
        touch = false
        heightInTouch = 0
        bootTouch = false
        fruitNode.removeAllActions()
        fruitNode.setScale(1)
        fruitNode.alpha = 1
        fruitNode.zRotation = 0
        fruitNode.position = Classic.fruitStart
        applyFruit(FruitKind.forScore(model.score), keepMotion: false)
        fruitNode.physicsBody?.affectedByGravity = false
        relaxLeg()
    }

    private func relaxLeg() {
        leg.physicsBody?.angularVelocity = 0
        leg.physicsBody?.velocity = .zero
        leg.zRotation = Classic.restRotation
    }

    func restart() {
        setPaused(false)
        if skin != SkinStore.shared.selected {
            skin = SkinStore.shared.selected
            buildLeg()
        }
        resetForReady(keepScore: false)
    }

    /// After a rewarded ad: same score, fruit back at the start.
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
        if halted { relaxLeg() }
    }

    // MARK: Input

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { press() }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { release() }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { release() }

    /// Finger down: the leg swings up and, on the first tap, the fruit starts to fall.
    private func press() {
        guard !isHalted, model.phase != .over else { return }
        #if DEBUG
        guard !frozen else { return }
        #endif
        if model.phase == .ready { model.phase = .playing }
        leg.physicsBody?.angularVelocity = Classic.swingSpeed
        fruitNode.physicsBody?.affectedByGravity = true
    }

    /// Finger up: the leg snaps back to rest.
    private func release() {
        #if DEBUG
        guard !frozen else { return }
        #endif
        relaxLeg()
    }

    // MARK: Contact

    func didBegin(_ contact: SKPhysicsContact) {
        guard model.phase == .playing, let body = fruitNode.physicsBody else { return }
        body.velocity.dy = Classic.kickSpeed
        touch = true
        heightInTouch = fruitNode.position.y
        bootTouch = LegArt.isBoot(leg.convert(contact.contactPoint, from: self))
        #if DEBUG
        if Self.logKicks { print(String(format: "TOUCH t=%.2f fruit=(%.0f,%.0f) v=(%.0f,%.0f) boot=%d legRot=%.2f", now, fruitNode.position.x, fruitNode.position.y, body.velocity.dx, body.velocity.dy, bootTouch ? 1 : 0, leg.zRotation)) }
        #endif
        guard now - lastTouchFeedback > 0.12 else { return }
        lastTouchFeedback = now
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        SFX.shared.play(.kick, volume: 0.8)
        juice(at: contact.contactPoint, color: model.fruit.juice, count: 4)
    }

    // MARK: Frame


    private var lastRealTime: TimeInterval?

    override func update(_ currentTime: TimeInterval) {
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
        runAutoplay()
        #endif
        for cloud in clouds {
            cloud.position.x += 0.1
            if cloud.position.x > size.width + 60 { cloud.position.x = -60 }
        }
        guard model.phase == .playing else { return }

        if fruitNode.position.y < Classic.lostBelow {
            lose()
            return
        }

        if touch && fruitNode.position.y > heightInTouch * Classic.scoreClimb {
            touch = false
            scoreKick()
        }

        if leg.zRotation >= Classic.maxRotation || leg.zRotation <= Classic.minRotation {
            leg.physicsBody?.angularVelocity = 0
            leg.physicsBody?.velocity = .zero
        }
    }

    private func scoreKick() {
        let perfect = bootTouch
        model.recordKick(perfect: perfect)
        if perfect {
            popText(String(localized: "PERFECT!"), color: JFColor.perfect, at: fruitNode.position)
            SFX.shared.play(.perfect)
        }
        let next = FruitKind.forScore(model.score)
        if next != model.fruit {
            applyFruit(next, keepMotion: true)
            popText(next.name, color: .white, at: CGPoint(x: size.width / 2, y: size.height * 0.55), big: true)
            SFX.shared.play(.fruitChange)
        }
        #if DEBUG
        if Self.logKicks { print("KICK score=\(model.score) perfect=\(perfect ? 1 : 0)") }
        #endif
    }

    private func lose() {
        #if DEBUG
        if Self.logKicks { print(String(format: "LOST t=%.2f vx=%.0f", now, fruitNode.physicsBody?.velocity.dx ?? 0)) }
        #endif
        fruitNode.physicsBody?.affectedByGravity = false
        fruitNode.physicsBody?.velocity = .zero
        relaxLeg()
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        SFX.shared.play(.splat)
        model.finishRun()
    }

    // MARK: Effects

    private func juice(at point: CGPoint, color: UIColor, count: Int) {
        for _ in 0..<count {
            let drop = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...4))
            drop.fillColor = color
            drop.strokeColor = .clear
            drop.position = point
            drop.zPosition = 4
            addChild(drop)
            let angle = CGFloat.random(in: 0.15...(.pi - 0.15))
            let dist = CGFloat.random(in: 20...55)
            let move = SKAction.moveBy(x: cos(angle) * dist, y: sin(angle) * dist * 0.8, duration: 0.35)
            move.timingMode = .easeOut
            let fall = SKAction.moveBy(x: 0, y: -30, duration: 0.3)
            fall.timingMode = .easeIn
            drop.run(.sequence([.group([move, .scale(to: 0.8, duration: 0.35)]), .group([fall, .fadeOut(withDuration: 0.3)]), .removeFromParent()]))
        }
    }

    private func popText(_ text: String, color: UIColor, at point: CGPoint, big: Bool = false) {
        let font = UIFont.systemFont(ofSize: big ? 26 : 18, weight: .black).rounded
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color,
                                                         .strokeColor: JFColor.ink, .strokeWidth: -5]
        let string = NSAttributedString(string: text, attributes: attributes)
        let sz = string.size()
        let image = drawImage(CGSize(width: sz.width + 8, height: sz.height + 4)) { _ in string.draw(at: CGPoint(x: 4, y: 2)) }
        let node = SKSpriteNode(texture: SKTexture(image: image))
        node.zPosition = 10
        node.setScale(0.6)
        let x = big ? size.width / 2 : min(max(point.x, sz.width / 2 + 6), size.width - sz.width / 2 - 6)
        node.position = CGPoint(x: x, y: point.y + 30)
        addChild(node)
        let up = SKAction.moveBy(x: 0, y: 30, duration: 0.7)
        up.timingMode = .easeOut
        node.run(.sequence([.group([.scale(to: 1, duration: 0.15), up, .sequence([.wait(forDuration: 0.4), .fadeOut(withDuration: 0.3)])]), .removeFromParent()]))
    }

    // MARK: Debug autoplay

    #if DEBUG
    private static let autoplay = ProcessInfo.processInfo.arguments.contains("-autoplay")
    private static let logKicks = ProcessInfo.processInfo.arguments.contains("-logKicks") || autoplay

    /// Screenshot mode: the frame stops changing once a scene is staged.
    private var frozen = false
    private var autoRelease: TimeInterval = -1
    private var autoLead: CGFloat = 0.08

    /// Mid-kick at a high score: the boot just struck the fruit, juice flies, and either
    /// PERFECT! pops or the new fruit's name is announced.
    private func stageGameplayShot(score: Int, perfect: Bool, climb: CGFloat = 30, announcesFruit: Bool = true) {
        model.score = score
        model.coinsThisRun = score
        applyFruit(FruitKind.forScore(model.score), keepMotion: false)
        model.phase = .playing
        physicsWorld.speed = 0
        leg.zRotation = 1.45
        let boot = convert(LegArt.bootTop, from: leg)
        fruitNode.position = CGPoint(x: boot.x + 4, y: boot.y + fruitNode.size.height * 0.5 + climb)
        fruitNode.zRotation = -0.25
        frozen = true
        if perfect {
            popText(String(localized: "PERFECT!"), color: JFColor.perfect, at: fruitNode.position)
        } else if announcesFruit {
            popText(model.fruit.name, color: .white, at: CGPoint(x: size.width / 2, y: size.height * 0.55), big: true)
        }
        juice(at: boot, color: model.fruit.juice, count: 10)
        run(.wait(forDuration: 0.22)) { [weak self] in self?.speed = 0 }
    }

    /// The run just ended on a new best score.
    private func stageGameOverShot() {
        model.score = 128
        model.coinsThisRun = model.score
        applyFruit(FruitKind.forScore(model.score), keepMotion: false)
        model.phase = .playing
        fruitNode.isHidden = true
        frozen = true
        model.finishRun()
    }

    /// Taps as the fruit drops onto the resting boot, lets go a moment later.
    private func runAutoplay() {
        guard Self.autoplay else { return }
        if autoRelease > 0, now > autoRelease { autoRelease = -1; release() }
        switch model.phase {
        case .ready:
            if now > 0.8 { press(); autoRelease = now + 0.25 }
        case .over:
            guard action(forKey: "autoRestart") == nil else { return }
            print("AUTOPLAY over score=\(model.score)")
            run(.sequence([.wait(forDuration: 1.5), .run { [weak self] in self?.restart() }]), withKey: "autoRestart")
        case .playing:
            guard let body = fruitNode.physicsBody, autoRelease < 0 else { return }
            let boot = convert(LegArt.bootTop, from: leg)
            let gap = fruitNode.position.y - fruitNode.size.height / 2 - boot.y
            // Swing a moment before the fruit reaches the boot, with human jitter.
            if body.velocity.dy < 0, gap / -body.velocity.dy < autoLead, abs(fruitNode.position.x - boot.x) < 80 {
                autoLead = .random(in: 0.03...0.12)
                press()
                autoRelease = now + 0.25
            }
        }
    }
    #endif
}

/// A fruit's outline as 2.1 measured it: round fruits are circles, long ones ellipses,
/// sized so the longest side is `maxSide`.
private struct FruitShape {
    enum Kind { case round, tall, wide }
    let side: CGFloat
    let kind: Kind
    let width: CGFloat
    let height: CGFloat
    let center: CGPoint

    private static var cache: [FruitKind: FruitShape] = [:]

    static func of(_ fruit: FruitKind, maxSide: CGFloat) -> FruitShape {
        if let shape = cache[fruit] { return shape }
        let bounds = visibleBounds(fruit.image(size: 100))
        let side = maxSide / max(bounds.width, bounds.height)
        let w = bounds.width * side, h = bounds.height * side
        let kind: Kind = h > w * 1.15 ? .tall : (w > h * 1.15 ? .wide : .round)
        let center = CGPoint(x: (bounds.midX - 0.5) * side, y: (0.5 - bounds.midY) * side)
        let shape = FruitShape(side: side, kind: kind, width: w, height: h, center: center)
        cache[fruit] = shape
        return shape
    }

    func body() -> SKPhysicsBody {
        switch kind {
        case .round: return SKPhysicsBody(circleOfRadius: min(width, height) * 0.9 / 2, center: center)
        case .tall: return SKPhysicsBody(polygonFrom: ellipse(width * 0.82, height * 0.94))
        case .wide: return SKPhysicsBody(polygonFrom: ellipse(width * 0.95, height * 0.76))
        }
    }

    private func ellipse(_ w: CGFloat, _ h: CGFloat) -> CGPath {
        let path = CGMutablePath()
        for i in 0..<12 {
            let a = CGFloat(i) / 12 * .pi * 2
            let p = CGPoint(x: center.x + cos(a) * w / 2, y: center.y + sin(a) * h / 2)
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        return path
    }

    /// The drawn part of a square image, as fractions of its side (UIKit: y grows down).
    private static func visibleBounds(_ image: UIImage) -> CGRect {
        guard let cg = image.cgImage else { return CGRect(x: 0, y: 0, width: 1, height: 1) }
        let w = cg.width, h = cg.height
        var pixels = [UInt8](repeating: 0, count: w * h * 4)
        guard let ctx = CGContext(data: &pixels, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                                  space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return CGRect(x: 0, y: 0, width: 1, height: 1) }
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
        var minX = w, minY = h, maxX = 0, maxY = 0
        for y in 0..<h {
            for x in 0..<w where pixels[(y * w + x) * 4 + 3] > 24 {
                minX = min(minX, x); maxX = max(maxX, x); minY = min(minY, y); maxY = max(maxY, y)
            }
        }
        guard maxX > minX, maxY > minY else { return CGRect(x: 0, y: 0, width: 1, height: 1) }
        return CGRect(x: CGFloat(minX) / CGFloat(w), y: CGFloat(minY) / CGFloat(h),
                      width: CGFloat(maxX - minX + 1) / CGFloat(w), height: CGFloat(maxY - minY + 1) / CGFloat(h))
    }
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

// MARK: - Leg

/// Proportions of the player's legs in the menu and shop art.
enum LegRig {
    struct Tuning {
        var thighLength: CGFloat = 62
        var shinLength: CGFloat = 60
        var footLength: CGFloat = 26
        var thighWidth: CGFloat = 22
        var shinWidth: CGFloat = 17
        var footHeight: CGFloat = 15
        /// Hip angle of the kicking leg at rest (scene radians, 0 = forward).
        var restAngle: CGFloat = -1.4
    }
}

/// The 2.1 leg ("legTorto") redrawn in code on the same 174 x 749 canvas, so the sprite,
/// its pivot (the canvas centre, inside the shorts) and its traced physics outline stay where
/// they were. Shorts, skin, sock band, sock and boot take the selected player's colours.
enum LegArt {
    static let canvas = CGSize(width: 174, height: 749)
    /// Canvas points to scene points (the sprite is 105.6 points wide).
    private static let k: CGFloat = 105.6 / 174

    /// A canvas point in the leg node's own coordinates (centre origin, y up).
    private static func local(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: (x - canvas.width / 2) * k, y: (canvas.height / 2 - y) * k)
    }

    /// Top of the boot's laces, in leg coordinates.
    static var bootTop: CGPoint { local(112, 668) }

    /// The boot starts where the sock ends.
    static func isBoot(_ p: CGPoint) -> Bool { p.y < local(0, 648).y }

    static func image(_ skin: PlayerSkin) -> UIImage {
        drawImage(canvas) { ctx in
            func fill(_ path: UIBezierPath, _ color: UIColor) { color.setFill(); path.fill() }

            // Calf and knee, from under the shorts down to the sock band.
            let calf = UIBezierPath()
            calf.move(to: CGPoint(x: 76, y: 440))
            calf.addCurve(to: CGPoint(x: 73, y: 566), controlPoint1: CGPoint(x: 86, y: 492), controlPoint2: CGPoint(x: 77, y: 530))
            calf.addLine(to: CGPoint(x: 119, y: 578))
            calf.addCurve(to: CGPoint(x: 139, y: 490), controlPoint1: CGPoint(x: 126, y: 548), controlPoint2: CGPoint(x: 147, y: 516))
            calf.addLine(to: CGPoint(x: 130, y: 430))
            calf.close()
            fill(calf, skin.skinTone)
            // Shade on the back of the calf.
            let back = UIBezierPath()
            back.move(to: CGPoint(x: 76, y: 440))
            back.addCurve(to: CGPoint(x: 73, y: 566), controlPoint1: CGPoint(x: 86, y: 492), controlPoint2: CGPoint(x: 77, y: 530))
            back.addLine(to: CGPoint(x: 84, y: 569))
            back.addCurve(to: CGPoint(x: 88, y: 440), controlPoint1: CGPoint(x: 88, y: 530), controlPoint2: CGPoint(x: 97, y: 492))
            back.close()
            fill(back, skin.skinTone.darker(0.08))

            // Sock: a band in the shirt colour, then the sock down to the ankle.
            let sock = UIBezierPath()
            sock.move(to: CGPoint(x: 71, y: 580))
            sock.addLine(to: CGPoint(x: 117, y: 590))
            sock.addCurve(to: CGPoint(x: 97, y: 668), controlPoint1: CGPoint(x: 106, y: 620), controlPoint2: CGPoint(x: 98, y: 645))
            sock.addLine(to: CGPoint(x: 66, y: 664))
            sock.addCurve(to: CGPoint(x: 71, y: 580), controlPoint1: CGPoint(x: 64, y: 630), controlPoint2: CGPoint(x: 66, y: 600))
            sock.close()
            fill(sock, skin.socks)
            let band = UIBezierPath()
            band.move(to: CGPoint(x: 73, y: 560)); band.addLine(to: CGPoint(x: 120, y: 572))
            band.addLine(to: CGPoint(x: 117, y: 592)); band.addLine(to: CGPoint(x: 70, y: 582))
            band.close()
            fill(band, skin.jersey)
            let stripe = UIBezierPath()
            stripe.move(to: CGPoint(x: 72, y: 569)); stripe.addLine(to: CGPoint(x: 119, y: 581))
            stripe.lineWidth = 5
            (skin.stripes ?? skin.jersey.darker(0.25)).setStroke()
            stripe.stroke()

            // Boot, toe to the right, white sole and studs.
            let boot = UIBezierPath()
            boot.move(to: CGPoint(x: 61, y: 648))
            boot.addCurve(to: CGPoint(x: 99, y: 662), controlPoint1: CGPoint(x: 74, y: 668), controlPoint2: CGPoint(x: 88, y: 668))
            boot.addLine(to: CGPoint(x: 113, y: 675))
            boot.addCurve(to: CGPoint(x: 146, y: 706), controlPoint1: CGPoint(x: 128, y: 688), controlPoint2: CGPoint(x: 141, y: 696))
            boot.addCurve(to: CGPoint(x: 139, y: 723), controlPoint1: CGPoint(x: 152, y: 715), controlPoint2: CGPoint(x: 147, y: 723))
            boot.addLine(to: CGPoint(x: 62, y: 712))
            boot.addCurve(to: CGPoint(x: 42, y: 690), controlPoint1: CGPoint(x: 49, y: 710), controlPoint2: CGPoint(x: 40, y: 701))
            boot.addCurve(to: CGPoint(x: 61, y: 648), controlPoint1: CGPoint(x: 45, y: 674), controlPoint2: CGPoint(x: 54, y: 656))
            boot.close()
            fill(boot, skin.boots)
            let sole = UIBezierPath()
            sole.move(to: CGPoint(x: 45, y: 698))
            sole.addCurve(to: CGPoint(x: 145, y: 717), controlPoint1: CGPoint(x: 70, y: 708), controlPoint2: CGPoint(x: 110, y: 714))
            sole.lineWidth = 6
            sole.lineCapStyle = .round
            UIColor(white: 1, alpha: 0.92).setStroke()
            sole.stroke()
            for (x, y) in [(50.0, 709.0), (66.0, 714.0), (87.0, 718.0), (109.0, 721.0), (125.0, 723.0)] {
                fill(UIBezierPath(roundedRect: CGRect(x: x - 4.5, y: y, width: 9, height: 9), cornerRadius: 3), skin.boots.darker(0.15))
            }
            UIColor(white: 1, alpha: 0.9).setStroke()
            for i in 0..<3 {
                let x = 100 + CGFloat(i) * 10, y = 668 + CGFloat(i) * 8
                let lace = UIBezierPath()
                lace.move(to: CGPoint(x: x - 4, y: y + 5)); lace.addLine(to: CGPoint(x: x + 6, y: y - 3))
                lace.lineWidth = 3
                lace.lineCapStyle = .round
                lace.stroke()
            }

            // Shorts on top, leaning back, cut off by the left edge like the original.
            ctx.saveGState()
            ctx.translateBy(x: 66, y: 378)
            ctx.rotate(by: -0.36)
            let shorts = CGRect(x: -42, y: -90, width: 84, height: 180)
            fill(UIBezierPath(roundedRect: shorts, cornerRadius: 10), skin.shorts)
            fill(UIBezierPath(roundedRect: CGRect(x: shorts.minX, y: shorts.maxY - 12, width: shorts.width, height: 12), cornerRadius: 6), skin.shorts.darker(0.1))
            // Side stripe in the shirt colour.
            fill(UIBezierPath(rect: CGRect(x: shorts.maxX - 12, y: shorts.minY + 8, width: 6, height: shorts.height - 24)), skin.jersey.withAlphaComponent(0.9))
            ctx.restoreGState()
        }
    }
}
