import SpriteKit

final class WingItScene: SKScene, SKPhysicsContactDelegate {
    private let bird = SKShapeNode(circleOfRadius: 19)
    private let obstacleCategory: UInt32 = 1
    private let birdCategory: UInt32 = 2
    private var started = false
    private var ended = false
    private var score = 0
    private let scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
    private let messageLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private var lastSpawn: TimeInterval = 0

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.40, green: 0.78, blue: 0.98, alpha: 1)
        physicsWorld.gravity = CGVector(dx: 0, dy: -5.2)
        physicsWorld.contactDelegate = self

        let ground = SKNode()
        ground.position = CGPoint(x: size.width / 2, y: 35)
        ground.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: size.width, height: 70))
        ground.physicsBody?.isDynamic = false
        ground.physicsBody?.categoryBitMask = obstacleCategory
        addChild(ground)

        bird.fillColor = .systemYellow
        bird.strokeColor = .orange
        bird.lineWidth = 3
        bird.position = CGPoint(x: size.width * 0.28, y: size.height * 0.55)
        bird.physicsBody = SKPhysicsBody(circleOfRadius: 17)
        bird.physicsBody?.allowsRotation = false
        bird.physicsBody?.categoryBitMask = birdCategory
        bird.physicsBody?.contactTestBitMask = obstacleCategory
        bird.physicsBody?.collisionBitMask = obstacleCategory
        addChild(bird)

        scoreLabel.fontSize = 38
        scoreLabel.fontColor = .white
        scoreLabel.position = CGPoint(x: size.width / 2, y: size.height - 90)
        scoreLabel.text = "0"
        addChild(scoreLabel)

        messageLabel.fontSize = 24
        messageLabel.fontColor = .white
        messageLabel.numberOfLines = 2
        messageLabel.preferredMaxLayoutWidth = size.width - 40
        messageLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.70)
        messageLabel.text = "WING IT!\nTap to fly"
        addChild(messageLabel)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if ended {
            let fresh = WingItScene(size: size)
            fresh.scaleMode = scaleMode
            view?.presentScene(fresh, transition: .fade(withDuration: 0.25))
            return
        }
        started = true
        messageLabel.isHidden = true
        bird.physicsBody?.velocity = .zero
        bird.physicsBody?.applyImpulse(CGVector(dx: 0, dy: 7.5))
    }

    override func update(_ currentTime: TimeInterval) {
        guard started, !ended else { return }
        if currentTime - lastSpawn > 1.65 {
            spawnGate()
            lastSpawn = currentTime
        }
        if bird.position.y < 0 || bird.position.y > size.height + 30 {
            finish()
        }
    }

    private func spawnGate() {
        let gap: CGFloat = 190
        let centre = CGFloat.random(in: size.height * 0.35 ... size.height * 0.72)
        let width: CGFloat = 58
        let x = size.width + width

        let bottomHeight = max(60, centre - gap / 2)
        let topHeight = max(60, size.height - (centre + gap / 2))

        addPipe(at: CGPoint(x: x, y: bottomHeight / 2), size: CGSize(width: width, height: bottomHeight))
        addPipe(at: CGPoint(x: x, y: centre + gap / 2 + topHeight / 2), size: CGSize(width: width, height: topHeight))

        let move = SKAction.moveBy(x: -(size.width + 140), y: 0, duration: 4.0)
        let remove = SKAction.removeFromParent()
        children.filter { $0.name == "pipe" }.suffix(2).forEach {
            $0.run(.sequence([move, remove]))
        }
        score += 1
        scoreLabel.text = "\(score)"
    }

    private func addPipe(at point: CGPoint, size pipeSize: CGSize) {
        let pipe = SKShapeNode(rectOf: pipeSize, cornerRadius: 9)
        pipe.name = "pipe"
        pipe.fillColor = SKColor(red: 0.18, green: 0.72, blue: 0.35, alpha: 1)
        pipe.strokeColor = .white
        pipe.lineWidth = 3
        pipe.position = point
        pipe.physicsBody = SKPhysicsBody(rectangleOf: pipeSize)
        pipe.physicsBody?.isDynamic = false
        pipe.physicsBody?.categoryBitMask = obstacleCategory
        pipe.physicsBody?.contactTestBitMask = birdCategory
        pipe.physicsBody?.collisionBitMask = birdCategory
        addChild(pipe)
    }

    func didBegin(_ contact: SKPhysicsContact) {
        finish()
    }

    private func finish() {
        guard !ended else { return }
        ended = true
        physicsWorld.speed = 0
        messageLabel.isHidden = false
        messageLabel.text = "FLIGHT OVER\nScore: \(score) — tap to retry"
    }
}
