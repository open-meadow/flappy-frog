import SpriteKit
import GameplayKit

class GameScene: SKScene, SKPhysicsContactDelegate {
    
    let frogSprite = SKSpriteNode(imageNamed: "frogSprite")
    let jumpButton = SKShapeNode(rectOf: CGSize(width: 200, height: 80), cornerRadius: 12)
    let scoreLabel = SKLabelNode(fontNamed: "Courier")
    var score = 0
    
    override func didMove(to view: SKView) {
        backgroundColor = .blue
        
        // set frog sprite settings
        // categoryBitMask assigns bit mask to sprite
        // contactTestBitMask makes contact with pipe, gap and ground
        // collisionBitMask causes bounce on collision with pipe and ground
        frogSprite.size = CGSize(width: 100, height: 100)
        frogSprite.position = CGPoint(x: size.width * 0.4, y: size.height * 0.6)
        frogSprite.physicsBody = SKPhysicsBody(rectangleOf: frogSprite.size)
        frogSprite.physicsBody?.isDynamic = true
        frogSprite.physicsBody?.categoryBitMask = PhysicsCategory.frogSprite
        frogSprite.physicsBody?.contactTestBitMask = PhysicsCategory.pipe | PhysicsCategory.gap | PhysicsCategory.ground
        frogSprite.physicsBody?.collisionBitMask = PhysicsCategory.pipe | PhysicsCategory.ground
        addChild(frogSprite)
        
        // set score label settings
        scoreLabel.fontSize = 40
        scoreLabel.position = CGPoint(x: size.width / 2, y: size.height - 100)
        scoreLabel.text = "Score: 0"
        addChild(scoreLabel)
        
        // set the physical world
        physicsWorld.gravity = CGVector(dx: 0, dy: -10)
        physicsWorld.contactDelegate = self
        
        // set ground settings
        let ground = SKSpriteNode(color: .darkGray, size: CGSize(width: size.width, height: 150))
        ground.anchorPoint = CGPoint(x: 0.5, y: 0)
        ground.position = CGPoint(x: size.width / 2, y: 0)
        ground.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: size.width, height: 5))
        ground.physicsBody?.isDynamic = false
        ground.physicsBody?.categoryBitMask = PhysicsCategory.ground
        ground.physicsBody?.contactTestBitMask = PhysicsCategory.frogSprite
        ground.physicsBody?.collisionBitMask = PhysicsCategory.frogSprite
        addChild(ground)
        
        // set ceiling settings
        let ceiling = SKSpriteNode(color: .darkGray,
                                   size: CGSize(width: size.width, height: 60))
        ceiling.anchorPoint = CGPoint(x: 0.5, y: 1)
        ceiling.position = CGPoint(x: size.width / 2, y: size.height)
        ceiling.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: size.width, height: 5))
        ceiling.physicsBody?.isDynamic = false
        ceiling.physicsBody?.categoryBitMask = PhysicsCategory.ceiling
        ceiling.physicsBody?.contactTestBitMask = PhysicsCategory.frogSprite
        ceiling.physicsBody?.collisionBitMask = PhysicsCategory.frogSprite
        addChild(ceiling)
        
        // set jump button settings
        // put after ground and ceiling
        jumpButton.fillColor = .gray
        jumpButton.name = "jumpButton"
        jumpButton.position = CGPoint(x: size.width / 2, y: 75)
        addChild(jumpButton)
        
        // generate piped
        let generate = SKAction.run {
            self.generatePipes()
        }
        let wait = SKAction.wait(forDuration: 2.5)
        run(SKAction.repeatForever(SKAction.sequence([generate, wait])))
    }
    
    // when jump button is touched
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch: AnyObject in touches {
            let location = touch.location(in: self)
            let theNode = self.atPoint(location)
            
            if theNode.name == "jumpButton" {
                // without setting velocity to zero, frogSprite keeps falling down
                // applyImpulse causes jump
                frogSprite.physicsBody?.velocity = .zero
                frogSprite.physicsBody?.applyImpulse(CGVector(dx: 0, dy: 200))
            }
        }
    }
    
    // handle collisions
    func didBegin(_ contact: SKPhysicsContact) {
        var firstBody: SKPhysicsBody
        var secondBody: SKPhysicsBody
        
        if contact.bodyA.categoryBitMask < contact.bodyB.categoryBitMask {
            firstBody = contact.bodyA
            secondBody = contact.bodyB
        } else {
            firstBody = contact.bodyB
            secondBody = contact.bodyA
        }
        
        // if sprite passes through gap, increase score
        if firstBody.categoryBitMask == PhysicsCategory.frogSprite &&
            secondBody.categoryBitMask == PhysicsCategory.gap {
            score += 1
            scoreLabel.text = "Score: \(score)"
            run(SKAction.playSoundFileNamed("score.caf", waitForCompletion: false))
            secondBody.node?.removeFromParent()
            return
        }
        
        // if sprite collides with pipe or ground, game over
        if firstBody.categoryBitMask == PhysicsCategory.frogSprite &&
            (secondBody.categoryBitMask == PhysicsCategory.pipe ||
             secondBody.categoryBitMask == PhysicsCategory.ground) {
            gameOver()
        }
    }
    
    func generatePipes() {
        // pipe width remains same
        // pipe height can be variable
        let pipeWidth: CGFloat = 60
        let minPipeHeight: CGFloat = 80
        // declaring variables as CGFloat, as it causes errors later without it

        // gap between pipes is 2.5x frogSprite
        let gapHeight = frogSprite.size.height * 2.5
        
        // used in calculation later so pipes will appear on top of ground
        let ceilingHeight: CGFloat = 60
        let groundHeight: CGFloat = 150
        
        // calculate minimum and maximum possible gap positions
        let minCenterGapPosition = groundHeight + gapHeight/2
        let maxCenterGapPosition = size.height - ceilingHeight - gapHeight/2
        
        // minCenterGapPosition must be lesset than maxCenterGapPosition
        guard minCenterGapPosition < maxCenterGapPosition else { return }
        let centerGapPosition = CGFloat.random(in: minCenterGapPosition...maxCenterGapPosition)
        
        // calculate bottom and top pipe height
        let bottomPipeHeight = centerGapPosition - minCenterGapPosition
        let topPipeHeight = maxCenterGapPosition - centerGapPosition
        
        // bottom pipe settings
        // for position, without size.width, bottomPipe spawns at random locations instead of below topPipe
        let bottomPipe = SKSpriteNode(color: .green,
                                      size: CGSize(width: pipeWidth,
                                                   height: max(bottomPipeHeight, minPipeHeight)))
        bottomPipe.anchorPoint = CGPoint(x: 0.5, y: 0)
        bottomPipe.position = CGPoint(x: size.width + pipeWidth, y: groundHeight)
        bottomPipe.physicsBody = SKPhysicsBody(rectangleOf: bottomPipe.size)
        bottomPipe.physicsBody?.isDynamic = false
        bottomPipe.physicsBody?.categoryBitMask = PhysicsCategory.pipe
        bottomPipe.physicsBody?.contactTestBitMask = PhysicsCategory.frogSprite
        bottomPipe.physicsBody?.collisionBitMask = PhysicsCategory.frogSprite
        addChild(bottomPipe)
        
        // top pipe settings
        let topPipe = SKSpriteNode(color: .green,
                                   size: CGSize(width: pipeWidth,
                                                height: max(topPipeHeight, minPipeHeight)))
        topPipe.anchorPoint = CGPoint(x: 0.5, y: 1)
        topPipe.position = CGPoint(x: size.width + pipeWidth, y: size.height - ceilingHeight)
        topPipe.physicsBody = SKPhysicsBody(rectangleOf: topPipe.size)
        topPipe.physicsBody?.isDynamic = false
        topPipe.physicsBody?.categoryBitMask = PhysicsCategory.pipe
        topPipe.physicsBody?.contactTestBitMask = PhysicsCategory.frogSprite
        topPipe.physicsBody?.collisionBitMask = PhysicsCategory.frogSprite
        addChild(topPipe)
        
        // create gap as separate node
        let gapNode = SKSpriteNode()
        gapNode.position = CGPoint(x: size.width + pipeWidth, y: centerGapPosition)
        gapNode.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: pipeWidth - 8, height: gapHeight))
        gapNode.physicsBody?.isDynamic = false
        gapNode.physicsBody?.categoryBitMask = PhysicsCategory.gap
        gapNode.physicsBody?.contactTestBitMask = PhysicsCategory.frogSprite
        gapNode.physicsBody?.collisionBitMask = PhysicsCategory.None
        addChild(gapNode)
        
        // move pipes and gap from right to left, then remove when offscreen
        let moveDuration: TimeInterval = 5.0
        let move = SKAction.moveBy(x: -(size.width + pipeWidth*2), y: 0, duration: moveDuration)
        let remove = SKAction.removeFromParent()
        let seq = SKAction.sequence([move, remove])
        
        bottomPipe.run(seq)
        topPipe.run(seq)
        gapNode.run(seq)
    }

    // if frogSprite collides with pipe or ground, go to game over scene
    func gameOver() {
        let fadeTransition = SKTransition.fade(withDuration: 1)
        let next = GameOverScene(size: size)
        view?.presentScene(next, transition: fadeTransition)
    }
}

