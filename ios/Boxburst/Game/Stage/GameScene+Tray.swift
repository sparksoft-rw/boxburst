import SpriteKit

extension GameScene {
    func rebuildTray() {
        trayLayer.removeAllChildren()
        for index in store.tray.indices {
            guard let piece = store.tray[index] else {
                trayNodes[index] = nil
                continue
            }
            let node = PieceNode(piece: piece, art: art)
            node.position = Layout.flip(Layout.slot(index))
            node.setScale(Layout.trayScale)
            node.zPosition = Depth.tray
            trayLayer.addChild(node)
            trayNodes[index] = node
        }
    }

    /// New pieces pop in one after the other: 0 → 1.1 → 1.0.
    func popInTray() {
        rebuildTray()
        for index in trayNodes.indices {
            guard let node = trayNodes[index] else { continue }
            node.setScale(0)
            let grow = SKAction.scale(to: Layout.trayScale * 1.1, duration: 0.14)
            grow.timingMode = .easeOut
            let settle = SKAction.scale(to: Layout.trayScale, duration: 0.08)
            settle.timingMode = .easeInEaseOut
            let wait = SKAction.wait(forDuration: Double(index) * Timing.traySpacing)
            node.run(.sequence([wait, grow, settle]))
        }
    }

    /// Autoplay: a tray piece flies onto its cells without a finger. The store then places it.
    func fly(_ placement: Placement, duration: Double) {
        guard let node = trayNodes[placement.trayIndex] else { return }
        hold(node)
        let area = Layout.frame(of: node.piece, at: placement)
        let target = Layout.flip(CGPoint(x: area.midX, y: area.midY))
        let move = SKAction.move(to: target, duration: duration)
        let grow = SKAction.scale(to: 1, duration: duration)
        move.timingMode = .easeInEaseOut
        grow.timingMode = .easeInEaseOut
        node.run(.group([move, grow]))
        let showLines = SKAction.run { [weak self] in
            self?.show(preview: placement, for: node.piece)
        }
        node.run(.sequence([.wait(forDuration: duration * 0.6), showLines]))
    }

    /// Moves a node above everything else without a jump.
    func hold(_ node: PieceNode) {
        node.removeAllActions()
        if node.parent !== heldLayer {
            node.removeFromParent()
            heldLayer.addChild(node)
        }
        node.zPosition = Depth.held
    }
}
