import SpriteKit

class GameOverScene: SKScene {

    override func didMove(to view: SKView) {
        backgroundColor = .blue
        run(SKAction.playSoundFileNamed("crash.caf", waitForCompletion: false))
        
        // label settings
        let label = SKLabelNode(fontNamed: "Courier")
        label.text = "You Lose!"
        label.fontSize = 60
        label.position = CGPoint(x: size.width / 2, y: size.height / 2 + 80)
        addChild(label)
        
        // returning to menu settings
        let info = SKLabelNode(fontNamed: "Courier")
        info.text = "Returning to menu..."
        info.fontSize = 32
        info.position = CGPoint(x: size.width / 2, y: size.height / 2 - 20)
        addChild(info)
        
        // after 3 seconds, return to menu
        let wait = SKAction.wait(forDuration: 3)
        let returnToMenu = SKAction.run() {
            let menu = MenuScene(size: self.size)
            let fadeTransition = SKTransition.fade(withDuration: 1)
            self.view?.presentScene(menu, transition: fadeTransition)
        }
        run(SKAction.sequence([wait, returnToMenu]))
    }
}
