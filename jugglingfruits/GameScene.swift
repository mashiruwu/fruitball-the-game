//
//  GameScene.swift
//
//  Created by Diego Henrick on 19/03/24.
//

import SpriteKit
import SwiftUI
import GameKit

class GameScene: SKScene, SKPhysicsContactDelegate {
    private enum FruitBodyShape {
        case circle(radiusScale: CGFloat)
        case ellipse(widthScale: CGFloat, heightScale: CGFloat)
    }

    private struct FruitPhysicsProfile {
        let assetName: String
        let displaySize: CGSize
        let bodyShape: FruitBodyShape

        /// Bigger fruits feel heavier and fly a little less; small ones a little more.
        var kickMultiplier: CGFloat {
            let area = displaySize.width * displaySize.height
            return max(0.86, min(1.12, 1.27 - area / 7600))
        }
    }

    private static let contactCategoryBall: UInt32 = 0x1 << 0
    private static let contactCategoryLeg: UInt32 = 0x1 << 1
    private static let contactCategoryWall: UInt32 = 0x1 << 2

    /// Kick tuning: the fruit's launch speed grows with how fast the foot moves.
    private static let baseKickSpeed: CGFloat = 380
    private static let footSpeedBonus: CGFloat = 0.22
    private static let maxKickSpeed: CGFloat = 700
    /// Fruits get nudged back toward the zone the leg can reach.
    private static let kickZoneCenterX: CGFloat = 165
    private static let minTimeBetweenKicks: TimeInterval = 0.22

    private static let fruitProfiles: [FruitPhysicsProfile] = [
        tallFruit("Group-0", width: 49, height: 74),
        wideFruit("Group-1", width: 78, height: 53),
        tallFruit("Group-2", width: 55, height: 67),
        tallFruit("Group-3", width: 57, height: 67),
        wideFruit("Group-4", width: 70, height: 35),
        roundFruit("Group-5", width: 46, height: 45),
        roundFruit("Group-6", width: 39, height: 39),
        tallFruit("Group-7", width: 44, height: 51),
        tallFruit("Group-8", width: 46, height: 74),
        tallFruit("Group-9", width: 42, height: 64),
        roundFruit("Group-10", width: 49, height: 54),
        roundFruit("Group-11", width: 49, height: 54),
        wideFruit("Group-12", width: 81, height: 46),
        wideFruit("Group-13", width: 70, height: 35),
        wideFruit("Group-14", width: 67, height: 24),
        tallFruit("Group-15", width: 44, height: 52),
        tallFruit("Group-16", width: 26, height: 40),
        wideFruit("Group-17", width: 78, height: 47),
        roundFruit("Group-18", width: 44, height: 44),
        tallFruit("Group-19", width: 44, height: 89),
        tallFruit("Group-20", width: 42, height: 64),
        wideFruit("Group-21", width: 82, height: 54),
        tallFruit("Group-22", width: 49, height: 74),
        tallFruit("Group-23", width: 44, height: 52),
        roundFruit("Group-24", width: 32, height: 34),
        wideFruit("Group-25", width: 81, height: 53),
        tallFruit("Group-26", width: 56, height: 68),
        roundFruit("Group-27", width: 53, height: 44),
        wideFruit("Group-28", width: 70, height: 35),
        tallFruit("Group-29", width: 59, height: 65),
        tallFruit("Group-30", width: 41, height: 62),
        roundFruit("Group-31", width: 54, height: 47)
    ]

    var rotation: CGFloat = 0.0

    var initialPositionY: CGFloat = UIScreen.main.bounds.height - 300
    var initialPositionX: CGFloat = (UIScreen.main.bounds.width / 2) - 20
    
    @Binding var score: Int
    
    var touch = false
    var heightInTouch = 0.0
    
    var highscore = 0
    
    var fruits: [String] = []
    var currentFruit = 0
    
    var spriteBall = SKSpriteNode(imageNamed: "Group-0")
    private var legRig = LegRig()
    private let walls = SKNode()
    private var lastKickTime: TimeInterval = 0
    private var lastUpdateTime: TimeInterval = 0
    let backgroundImage = SKSpriteNode(imageNamed: "backgroundPark")
    let ground = SKSpriteNode(imageNamed: "chaoCampo")
    
    var started = false
    
    let playLabel = SKLabelNode(fontNamed: "SigmarOne-Regular")
    let highscoreLabelTextStart = SKLabelNode(fontNamed: "SigmarOne-Regular")
    let highscoreLabelStart = SKLabelNode(fontNamed: "SigmarOne-Regular")

    let juggleLabel = SKLabelNode(fontNamed: "SigmarOne-Regular")

    
    var startGameScene = true
    
    @Binding var showGameOver: Bool
    
    required init?(coder aDecoder: NSCoder) {
           fatalError("init(coder:) has not been implemented")
       }
       
    init(size: CGSize, showGameOver: Binding<Bool>, score: Binding<Int>) {
        self._showGameOver = showGameOver
        self._score = score
        super.init(size: size)
    }
    
    
    override func didMove(to view: SKView) {
        configureFruitList()
        
        self.view?.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        // Softer than Earth gravity so kicks read on screen and the leg has time to swing.
        self.physicsWorld.gravity = CGVector(dx: 0.0, dy: -6.2)
                    
        if startGameScene == false {
            backgroundImage.removeFromParent()
            ground.removeFromParent()
            spriteBall.removeFromParent()
            legRig.detach(from: self)
            spriteBall.physicsBody?.affectedByGravity = false
            showStartGame()
            self.backgroundColor = UIColor(named: "ColorYellow") ?? SKColor.yellow

        } else {
            juggleLabel.removeFromParent()
            highscoreLabelTextStart.removeFromParent()
            playLabel.removeFromParent()
            highscoreLabelStart.removeFromParent()
            playGame()
            
            started = true
            startGameScene = true
        }
    }
    func playGameNoAdd() {
        backgroundImage.position = CGPoint(x: size.width / 2, y: size.height / 2)
        backgroundImage.size = CGSize(width: 494*0.65, height: 844*0.65)
        backgroundImage.zPosition = -2
        
        ground.position = CGPoint(x: size.width / 2, y: 20)
        ground.size = CGSize(width: 423 * 0.7, height: 180 * 0.7)
        ground.zPosition = -1

        
        rotation = 1
        
        spriteBall.position = CGPoint(x: initialPositionX, y: initialPositionY )
        spriteBall.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        spriteBall.zPosition = 1
        spriteBall.name = "ballNode"
        spriteBall.alpha = 1
        spriteBall.blendMode = .alpha
        applyFruitProfile(at: currentFruit, preservingMotion: false, affectedByGravity: false)
        
        resetLeg()

        
        highscore = UserDefaults.standard.integer(forKey: "highscore")
        
        self.physicsWorld.contactDelegate = self
        setupCollision()
    }
    func playGame() {

        backgroundImage.position = CGPoint(x: size.width / 2, y: size.height / 2)
        backgroundImage.size = CGSize(width: 494*0.65, height: 844*0.65)
        backgroundImage.zPosition = -2
        backgroundImage.removeFromParent()
        addChild(backgroundImage)
        
        ground.position = CGPoint(x: size.width / 2, y: 20)
        ground.size = CGSize(width: 423 * 0.7, height: 180 * 0.7)
        ground.zPosition = -1
        addChild(ground)
        
        animateGround()
        
        
        rotation = 1

        spriteBall.position = CGPoint(x: initialPositionX, y: initialPositionY )
        spriteBall.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        spriteBall.zPosition = 1
        spriteBall.name = "ballNode"
        spriteBall.alpha = 1
        spriteBall.blendMode = .alpha
        applyFruitProfile(at: currentFruit, preservingMotion: false, affectedByGravity: false)
        addChild(spriteBall)
        
        resetLeg()
        addWalls()

        
        highscore = UserDefaults.standard.integer(forKey: "highscore")
        
        self.physicsWorld.contactDelegate = self
        setupCollision()
    }
    func showStartGame() {
        highscore = UserDefaults.standard.integer(forKey: "highscore")

        juggleLabel.text = "JUGGLE"
        juggleLabel.fontSize = 20
        juggleLabel.fontColor = UIColor(named: "ColorScore")
        juggleLabel.horizontalAlignmentMode = .center
        juggleLabel.position = CGPoint(x: (UIScreen.main.bounds.width / 2) - 55, y:  270)
        addChild(juggleLabel)
        
        highscoreLabelTextStart.text = "BEST"
        highscoreLabelTextStart.fontSize = 20
        highscoreLabelTextStart.fontColor = UIColor(.white)
        highscoreLabelTextStart.horizontalAlignmentMode = .left
        highscoreLabelTextStart.position = CGPoint(x: 35, y:  440)
        addChild(highscoreLabelTextStart)
        
        playLabel.text = "PLAY"
        playLabel.fontSize = 40
        playLabel.fontColor = UIColor(named: "ColorScore")
        playLabel.horizontalAlignmentMode = .center
        playLabel.position = CGPoint(x: (UIScreen.main.bounds.width / 2) - 55, y:  80)
        addChild(playLabel)
        
        highscoreLabelStart.text = String(format: "%02d", highscore)
        highscoreLabelStart.fontSize = 180
        highscoreLabelStart.fontColor = UIColor(named: "ColorScore")
        highscoreLabelStart.horizontalAlignmentMode = .center
        highscoreLabelStart.position = CGPoint(x: (UIScreen.main.bounds.width / 2) - 55, y: 300)
        addChild(highscoreLabelStart)
    }
    
    func animateGround() {
        ground.position = CGPoint(x: size.width / 2, y: -ground.size.height)

        let moveUpAction = SKAction.moveTo(y: ground.size.height / 2, duration: 1.0)
        moveUpAction.timingMode = .easeInEaseOut

        let bounceAction = SKAction.sequence([
            SKAction.scale(to: 1.2, duration: 0.1),
            SKAction.scale(to: 1.0, duration: 0.1)
        ])

        let sequence = SKAction.sequence([moveUpAction, bounceAction])

        ground.run(sequence)
    }
    
    
    func didBegin(_ contact: SKPhysicsContact) {
        let categories = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask
        guard categories & Self.contactCategoryLeg != 0, categories & Self.contactCategoryBall != 0 else { return }
        guard lastUpdateTime - lastKickTime > Self.minTimeBetweenKicks else { return }
        lastKickTime = lastUpdateTime

        guard let ballBody = spriteBall.physicsBody else { return }
        let profile = Self.fruitProfiles[currentFruit % Self.fruitProfiles.count]
        let foot = legRig.ankleVelocity
        let footSpeed = max(0, hypot(foot.dx, foot.dy))

        // The fruit passes through the leg physically (no collision response), so this
        // velocity is exactly what the player gets. Faster foot = higher kick; heavy fruits fly a bit less, light ones more.
        let speed = min(Self.maxKickSpeed, (Self.baseKickSpeed + footSpeed * Self.footSpeedBonus) * profile.kickMultiplier)
        // Some sideways push from the foot, plus a pull back toward the reachable zone.
        let towardZone = (Self.kickZoneCenterX - spriteBall.position.x) * 1.1
        let fromFoot = max(-90, min(90, foot.dx * 0.08))
        let dx = max(-170, min(170, towardZone + fromFoot))
        ballBody.velocity = CGVector(dx: dx, dy: speed)
        ballBody.angularVelocity = -dx / 40 + CGFloat.random(in: -2...2)

        touch = true
        heightInTouch = spriteBall.position.y
        #if DEBUG
        print(String(format: "KICK ball=(%.0f,%.0f) footSpeed=%.0f launch=(%.0f,%.0f)",
                     spriteBall.position.x, spriteBall.position.y, footSpeed, dx, speed))
        #endif
        let generator = UIImpactFeedbackGenerator(style: footSpeed > 900 ? .medium : .light)
        generator.impactOccurred()
    }
    
    func setupCollision() {
        spriteBall.physicsBody?.categoryBitMask = Self.contactCategoryBall
        
        spriteBall.physicsBody?.collisionBitMask = Self.contactCategoryWall
        
        spriteBall.physicsBody?.contactTestBitMask = Self.contactCategoryLeg
    }

    func touchDown(atPoint pos : CGPoint) {
        if showGameOver == false {
            if started == false {
                juggleLabel.removeFromParent()
                highscoreLabelTextStart.removeFromParent()
                playLabel.removeFromParent()
                highscoreLabelStart.removeFromParent()
                self.backgroundColor = UIColor(.white)
                if startGameScene == false {
                    playGame()
                }
                started = true
                startGameScene = true
            } else {
                legRig.isKicking = true
                spriteBall.physicsBody?.affectedByGravity = true
            }
        }
    }
    
    func touchUp(atPoint pos : CGPoint) {
        legRig.isKicking = false
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for t in touches { self.touchDown(atPoint: t.location(in: self)) }
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for t in touches { self.touchUp(atPoint: t.location(in: self)) }
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        for t in touches { self.touchUp(atPoint: t.location(in: self)) }
    }
    
    
    override func update(_ currentTime: TimeInterval) {
        lastUpdateTime = currentTime
        #if DEBUG
        runAutoplayIfRequested()
        #endif
        legRig.update(currentTime: currentTime)
        if showGameOver == false {
            if spriteBall.position.y < -scene!.size.height * 1.3 {
                if score > highscore {
                    highscore = score
                    UserDefaults.standard.setValue(highscore, forKey: "highscore")
                    if GKLocalPlayer.local.isAuthenticated {
                        let score = GKScore(leaderboardIdentifier: "leaderboard")
                        score.value =  Int64(highscore)
                        GKScore.report([score]) { error in
                            if let error = error {
                                print("Error reporting score: \(error.localizedDescription)")
                            } else {
                                print("Score reported successfully!")
                            }
                        }
                    }
                }
                
                started = false
                currentFruit = 0
                playGameNoAdd()
                showGameOver = true
            }
            
            if spriteBall.position.y > heightInTouch * 1.2 && touch == true {
                score += 1
                touch = false
                
                if score % 10 == 0 && score != 0 {
                    currentFruit = (currentFruit + 1) % fruits.count
                    applyFruitProfile(at: currentFruit, preservingMotion: true)
                }
            }

        }
    }

    func restartGame() {
        showGameOver = false
        score = 0
        touch = false
        heightInTouch = 0
        started = true
        startGameScene = true
        currentFruit = 0

        configureFruitList()

        spriteBall.position.y = initialPositionY
        spriteBall.position.x = initialPositionX
        applyFruitProfile(at: currentFruit, preservingMotion: false, affectedByGravity: false)
        resetLeg()
    }

    func continueAfterRewardedAd() {
        showGameOver = false
        touch = false
        heightInTouch = 0
        started = true
        startGameScene = true

        spriteBall.position.y = initialPositionY
        spriteBall.position.x = initialPositionX
        applyFruitProfile(at: currentFruit, preservingMotion: false, affectedByGravity: false)
        resetLeg()
    }

    private func configureFruitList() {
        fruits = Self.fruitProfiles.map { $0.assetName }
    }


    #if DEBUG
    /// Playtest helper: launch with `-autoplay` and the leg kicks by itself, logging each kick.
    private static let autoplay = ProcessInfo.processInfo.arguments.contains("-autoplay")
    private var autoplayLoggedScore = -1
    private var autoplayFrame = 0

    private func runAutoplayIfRequested() {
        guard Self.autoplay, started, !showGameOver, let body = spriteBall.physicsBody else { return }
        body.affectedByGravity = true
        let ball = spriteBall.position
        legRig.isKicking = body.velocity.dy < 0 && ball.y < 250 && ball.y > 30
        autoplayFrame += 1
        if score != autoplayLoggedScore || autoplayFrame % 6 == 0 {
            autoplayLoggedScore = score
            print(String(format: "FOOT kick=%d foot=(%.0f,%.0f) shinRot=%.2f thighRot=%.2f",
                         legRig.isKicking ? 1 : 0, legRig.foot.position.x, legRig.foot.position.y,
                         legRig.shin.zRotation, legRig.thigh.zRotation))
            print(String(format: "AUTOPLAY score=%d ball=(%.0f,%.0f) v=(%.0f,%.0f) ankleSpeed=%.0f",
                         score, ball.x, ball.y, body.velocity.dx, body.velocity.dy,
                         hypot(legRig.ankleVelocity.dx, legRig.ankleVelocity.dy)))
        }
    }
    #endif

    private func resetLeg() {
        legRig.detach(from: self)
        legRig = LegRig()
        legRig.attach(to: self, category: Self.contactCategoryLeg)
    }

    /// Invisible side walls keep fruits on screen so a sideways kick is not an instant loss.
    private func addWalls() {
        walls.removeFromParent()
        // A tall loop: its floor sits far below the game-over line, so only the sides matter.
        walls.physicsBody = SKPhysicsBody(edgeLoopFrom: CGRect(x: 0, y: -2000, width: size.width, height: 5000))
        walls.physicsBody?.categoryBitMask = Self.contactCategoryWall
        walls.physicsBody?.collisionBitMask = 0
        walls.physicsBody?.restitution = 0.6
        walls.physicsBody?.friction = 0
        addChild(walls)
    }

    private func applyFruitProfile(
        at index: Int,
        preservingMotion: Bool,
        affectedByGravity: Bool? = nil
    ) {
        guard Self.fruitProfiles.indices.contains(index) else { return }

        let profile = Self.fruitProfiles[index]
        let previousVelocity = spriteBall.physicsBody?.velocity ?? .zero
        let previousAngularVelocity = spriteBall.physicsBody?.angularVelocity ?? 0
        let previousAffectedByGravity = spriteBall.physicsBody?.affectedByGravity ?? false

        spriteBall.texture = SKTexture(imageNamed: profile.assetName)
        spriteBall.size = profile.displaySize
        spriteBall.physicsBody = makeFruitPhysicsBody(for: profile)
        spriteBall.physicsBody?.allowsRotation = true
        // Fast fruit vs thin leg segments: avoid passing through between frames.
        spriteBall.physicsBody?.usesPreciseCollisionDetection = true
        spriteBall.physicsBody?.affectedByGravity = affectedByGravity ?? previousAffectedByGravity
        spriteBall.physicsBody?.categoryBitMask = Self.contactCategoryBall
        spriteBall.physicsBody?.collisionBitMask = Self.contactCategoryWall
        spriteBall.physicsBody?.contactTestBitMask = Self.contactCategoryLeg

        if preservingMotion {
            spriteBall.physicsBody?.velocity = previousVelocity
            spriteBall.physicsBody?.angularVelocity = previousAngularVelocity
        } else {
            spriteBall.physicsBody?.velocity = .zero
            spriteBall.physicsBody?.angularVelocity = 0
        }
    }

    private func makeFruitPhysicsBody(for profile: FruitPhysicsProfile) -> SKPhysicsBody {
        switch profile.bodyShape {
        case .circle(let radiusScale):
            let radius = min(profile.displaySize.width, profile.displaySize.height) * radiusScale / 2
            return SKPhysicsBody(circleOfRadius: radius)
        case .ellipse(let widthScale, let heightScale):
            return SKPhysicsBody(polygonFrom: ellipsePath(
                width: profile.displaySize.width * widthScale,
                height: profile.displaySize.height * heightScale
            ))
        }
    }

    private func ellipsePath(width: CGFloat, height: CGFloat) -> CGPath {
        let path = CGMutablePath()
        let pointCount = 12
        let radiusX = width / 2
        let radiusY = height / 2

        for index in 0..<pointCount {
            let angle = CGFloat(index) / CGFloat(pointCount) * CGFloat.pi * 2
            let point = CGPoint(x: cos(angle) * radiusX, y: sin(angle) * radiusY)
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }

        path.closeSubpath()
        return path
    }

    private static func roundFruit(_ assetName: String, width: CGFloat, height: CGFloat) -> FruitPhysicsProfile {
        FruitPhysicsProfile(
            assetName: assetName,
            displaySize: normalizedSize(width: width, height: height),
            bodyShape: .circle(radiusScale: 0.9)
        )
    }

    private static func tallFruit(_ assetName: String, width: CGFloat, height: CGFloat) -> FruitPhysicsProfile {
        FruitPhysicsProfile(
            assetName: assetName,
            displaySize: normalizedSize(width: width, height: height),
            bodyShape: .ellipse(widthScale: 0.82, heightScale: 0.94)
        )
    }

    private static func wideFruit(_ assetName: String, width: CGFloat, height: CGFloat) -> FruitPhysicsProfile {
        FruitPhysicsProfile(
            assetName: assetName,
            displaySize: normalizedSize(width: width, height: height),
            bodyShape: .ellipse(widthScale: 0.95, heightScale: 0.76)
        )
    }

    private static func normalizedSize(width: CGFloat, height: CGFloat) -> CGSize {
        let maxDimension: CGFloat = 56
        let scale = maxDimension / max(width, height)
        return CGSize(width: width * scale, height: height * scale)
    }
}

// MARK: - Jointed leg

/// A leg made of thigh, shin and foot joined by pin joints.
/// The thigh is driven toward a target angle (rest or kick); the shin and foot are
/// passive, so they lag, swing and whip forward like a floppy kick.
final class LegRig {
    struct Tuning {
        var hip = CGPoint(x: 34, y: 124)
        var thighLength: CGFloat = 98
        var shinLength: CGFloat = 92
        var footLength: CGFloat = 34
        var thighWidth: CGFloat = 30
        var shinWidth: CGFloat = 22
        var footHeight: CGFloat = 17
        var restAngle: CGFloat = -0.38
        var kickAngle: CGFloat = 0.62
        /// How hard the thigh chases its target (rad/s per rad of error) and its top speed.
        var thighGain: CGFloat = 14
        var thighMaxSpeed: CGFloat = 15
        /// Knee: 0 is a straight leg, negative folds the shin backward.
        var kneeLowerLimit: CGFloat = -2.1
        var kneeUpperLimit: CGFloat = 0
        var ankleLimit: CGFloat = 0.45
    }

    let tuning: Tuning
    let thigh: SKShapeNode
    let shin: SKShapeNode
    let foot: SKShapeNode
    private let hipAnchor = SKNode()
    private var joints: [SKPhysicsJoint] = []

    var isKicking = false
    /// Ankle velocity in points per second, measured from frame to frame.
    private(set) var ankleVelocity: CGVector = .zero
    private var lastAnklePosition: CGPoint?
    private var lastUpdateTime: TimeInterval?

    static let skin = UIColor(red: 0xF3 / 255, green: 0xBE / 255, blue: 0x26 / 255, alpha: 1)
    static let brown = UIColor(red: 0x5A / 255, green: 0x36 / 255, blue: 0x0B / 255, alpha: 1)
    static let sock = UIColor(red: 0xFF / 255, green: 0xF8 / 255, blue: 0xE7 / 255, alpha: 1)

    init(tuning: Tuning = Tuning()) {
        self.tuning = tuning
        thigh = LegRig.makeThigh(tuning)
        shin = LegRig.makeShin(tuning)
        foot = LegRig.makeFoot(tuning)
    }

    var segments: [SKShapeNode] { [thigh, shin, foot] }

    /// Adds the leg to the scene in its rest pose. Bodies must be in the scene
    /// before the joints are created.
    func attach(to scene: SKScene, category: UInt32) {
        let t = tuning
        let a = t.restAngle
        let knee = CGPoint(x: t.hip.x + cos(a) * t.thighLength, y: t.hip.y + sin(a) * t.thighLength)
        let ankle = CGPoint(x: knee.x + cos(a) * t.shinLength, y: knee.y + sin(a) * t.shinLength)

        hipAnchor.position = t.hip
        hipAnchor.physicsBody = SKPhysicsBody(circleOfRadius: 2)
        hipAnchor.physicsBody?.isDynamic = false
        hipAnchor.physicsBody?.categoryBitMask = 0
        hipAnchor.physicsBody?.collisionBitMask = 0
        hipAnchor.physicsBody?.contactTestBitMask = 0
        scene.addChild(hipAnchor)

        // All segments start in a straight line (relative angle 0), so joint limits
        // read the same whatever reference SpriteKit uses. The shin then drops under
        // gravity into a natural bend.
        for (node, origin) in [(thigh, t.hip), (shin, knee), (foot, ankle)] {
            node.position = origin
            node.zRotation = a
            node.zPosition = 0.5
            scene.addChild(node)
            node.physicsBody?.categoryBitMask = category
            node.physicsBody?.collisionBitMask = 0
            node.physicsBody?.contactTestBitMask = 0
        }
        foot.zPosition = 0.6

        let hipJoint = SKPhysicsJointPin.joint(withBodyA: hipAnchor.physicsBody!, bodyB: thigh.physicsBody!, anchor: t.hip)
        let kneeJoint = SKPhysicsJointPin.joint(withBodyA: thigh.physicsBody!, bodyB: shin.physicsBody!, anchor: knee)
        kneeJoint.shouldEnableLimits = true
        kneeJoint.lowerAngleLimit = t.kneeLowerLimit
        kneeJoint.upperAngleLimit = t.kneeUpperLimit
        kneeJoint.frictionTorque = 0.02
        let ankleJoint = SKPhysicsJointPin.joint(withBodyA: shin.physicsBody!, bodyB: foot.physicsBody!, anchor: ankle)
        ankleJoint.shouldEnableLimits = true
        ankleJoint.lowerAngleLimit = -t.ankleLimit
        ankleJoint.upperAngleLimit = t.ankleLimit

        joints = [hipJoint, kneeJoint, ankleJoint]
        joints.forEach { scene.physicsWorld.add($0) }
    }

    func detach(from scene: SKScene) {
        joints.forEach { scene.physicsWorld.remove($0) }
        joints = []
        segments.forEach { $0.removeFromParent() }
        hipAnchor.removeFromParent()
        isKicking = false
    }

    /// Call every frame: drives the thigh toward the kick or rest angle and
    /// measures how fast the ankle is moving.
    func update(currentTime: TimeInterval) {
        if let last = lastAnklePosition, let lastTime = lastUpdateTime, currentTime > lastTime {
            let dt = CGFloat(currentTime - lastTime)
            ankleVelocity = CGVector(dx: (foot.position.x - last.x) / dt, dy: (foot.position.y - last.y) / dt)
        }
        lastAnklePosition = foot.position
        lastUpdateTime = currentTime

        guard let body = thigh.physicsBody else { return }
        let target = isKicking ? tuning.kickAngle : tuning.restAngle
        let error = target - thigh.zRotation
        body.angularVelocity = max(-tuning.thighMaxSpeed, min(tuning.thighMaxSpeed, error * tuning.thighGain))
    }

    // MARK: Drawing (vector, local +x runs along the limb from its joint)

    private static func makeThigh(_ t: Tuning) -> SKShapeNode {
        let node = SKShapeNode()
        let skinPart = SKShapeNode(rect: CGRect(x: 0, y: -t.thighWidth * 0.42, width: t.thighLength + 8, height: t.thighWidth * 0.84),
                                   cornerRadius: t.thighWidth * 0.4)
        skinPart.fillColor = skin
        skinPart.strokeColor = .clear
        node.addChild(skinPart)
        let shorts = SKShapeNode(rect: CGRect(x: -40, y: -t.thighWidth * 0.62, width: t.thighLength * 0.5 + 40, height: t.thighWidth * 1.24),
                                 cornerRadius: 10)
        shorts.fillColor = brown
        shorts.strokeColor = .clear
        node.addChild(shorts)
        node.physicsBody = limbBody(length: t.thighLength, width: t.thighWidth * 0.8, mass: 1.0)
        node.physicsBody?.affectedByGravity = false
        return node
    }

    private static func makeShin(_ t: Tuning) -> SKShapeNode {
        let node = SKShapeNode()
        let w = t.shinWidth
        let skinPart = SKShapeNode(rect: CGRect(x: -w * 0.45, y: -w * 0.42, width: t.shinLength * 0.5 + w * 0.45, height: w * 0.84),
                                   cornerRadius: w * 0.42)
        skinPart.fillColor = skin
        skinPart.strokeColor = .clear
        node.addChild(skinPart)
        let sockPart = SKShapeNode(rect: CGRect(x: t.shinLength * 0.42, y: -w * 0.4, width: t.shinLength * 0.58 + 4, height: w * 0.8),
                                   cornerRadius: w * 0.3)
        sockPart.fillColor = sock
        sockPart.strokeColor = .clear
        node.addChild(sockPart)
        let stripe = SKShapeNode(rect: CGRect(x: t.shinLength * 0.42, y: -w * 0.4, width: 9, height: w * 0.8))
        stripe.fillColor = brown
        stripe.strokeColor = .clear
        node.addChild(stripe)
        node.physicsBody = limbBody(length: t.shinLength, width: w * 0.8, mass: 0.55)
        node.physicsBody?.angularDamping = 0.6
        return node
    }

    /// The boot points along local +y so that, with zero relative angle to a shin
    /// pointing down, the toe faces forward (+x in the scene).
    private static func makeFoot(_ t: Tuning) -> SKShapeNode {
        let node = SKShapeNode()
        let h = t.footHeight
        let boot = CGMutablePath()
        boot.move(to: CGPoint(x: -h * 0.55, y: -h * 0.5))
        boot.addLine(to: CGPoint(x: -h * 0.55, y: t.footLength * 0.75))
        boot.addQuadCurve(to: CGPoint(x: h * 0.5, y: t.footLength), control: CGPoint(x: -h * 0.5, y: t.footLength + 4))
        boot.addLine(to: CGPoint(x: h * 0.5, y: -h * 0.5))
        boot.closeSubpath()
        let bootNode = SKShapeNode(path: boot)
        bootNode.fillColor = brown
        bootNode.strokeColor = .clear
        node.addChild(bootNode)
        let sole = SKShapeNode(rect: CGRect(x: h * 0.32, y: -h * 0.55, width: h * 0.3, height: t.footLength + h * 0.5), cornerRadius: 4)
        sole.fillColor = skin
        sole.strokeColor = .clear
        node.addChild(sole)
        for i in 0..<3 {
            let stud = SKShapeNode(rect: CGRect(x: h * 0.6, y: CGFloat(i) * t.footLength * 0.38 - 2, width: 5, height: 5), cornerRadius: 1.5)
            stud.fillColor = brown
            stud.strokeColor = .clear
            node.addChild(stud)
        }
        let body = SKPhysicsBody(rectangleOf: CGSize(width: h * 1.1, height: t.footLength + h * 0.5),
                                 center: CGPoint(x: 0, y: t.footLength / 2 - h * 0.25))
        body.mass = 0.3
        body.angularDamping = 0.8
        body.friction = 0.2
        body.restitution = 0.2
        node.physicsBody = body
        return node
    }

    private static func limbBody(length: CGFloat, width: CGFloat, mass: CGFloat) -> SKPhysicsBody {
        let body = SKPhysicsBody(rectangleOf: CGSize(width: length, height: width), center: CGPoint(x: length / 2, y: 0))
        body.mass = mass
        body.friction = 0.2
        body.restitution = 0.2
        body.linearDamping = 0.1
        body.angularDamping = 0.3
        return body
    }
}
