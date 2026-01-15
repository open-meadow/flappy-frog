import SpriteKit

class MenuScene: SKScene {
    var playButton: SKSpriteNode?
    var musicButton: SKLabelNode?
    var musicOffButton: SKLabelNode?
    
    override init(size: CGSize) {
        super.init(size: size)
        backgroundColor = SKColor.blue
        
        let title = SKLabelNode(fontNamed: "Courier")
        title.fontColor = SKColor.white
        title.fontSize = 30
        title.text = "Froggy Mario Bird"
        title.position = CGPoint(x: self.frame.midX, y: self.frame.midY + 100)
        self.addChild(title)
        
        playButton = SKSpriteNode(imageNamed: "frogSprite")
        playButton?.name = "play"
        playButton?.size = CGSize(width: 100, height: 100)
        playButton?.position = CGPoint(x: self.frame.midX, y: self.frame.midY)
        self.addChild(playButton!)
        
        musicButton = SKLabelNode(fontNamed: "Courier")
        musicButton?.name = "music"
        musicButton?.fontColor = SKColor.white
        musicButton?.text = "Start Music"
        musicButton?.position = CGPoint(x: self.frame.midX, y: self.frame.midY - 100)
        self.addChild(musicButton!)
        
        musicOffButton = SKLabelNode(fontNamed: "Courier")
        musicOffButton?.name = "musicOff"
        musicOffButton?.fontColor = SKColor.white
        musicOffButton?.text = "Stop Music"
        musicOffButton?.position = CGPoint(x: self.frame.midX, y: self.frame.midY - 150)
        self.addChild(musicOffButton!)
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch: AnyObject in touches {
            let location = touch.location(in: self)
            let theNode = self.atPoint(location)
            
            // if play button is pressed
            if theNode.name == playButton!.name {
                print("The \(playButton!.name!) is touched ")
                let transition = SKTransition.moveIn(with: SKTransitionDirection.left, duration: 2)
                let gameScene = GameScene(size: self.size)
                self.view?.presentScene(gameScene, transition: transition)
            }
            // if music button is pressed
            if theNode.name == musicButton!.name {
                print("The \(musicButton!.name!) is touched.")
                run(SKAction.playSoundFileNamed("background-music-aac.caf", waitForCompletion: false))
            }
            // if music off button is pressed
            if theNode.name == musicOffButton!.name {
                print("The \(musicOffButton!.name!) is touched.")
                // unable to figure out music switch off functionality
            }
        }
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}
