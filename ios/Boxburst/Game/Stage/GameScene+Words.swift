import SpriteKit

extension GameScene {
    /// The praise word, "+300" and "COMBO xN" at the board centre. A new word replaces the old one.
    func showWords(for move: Move) {
        guard !move.lines.isEmpty else { return }
        let word = PraiseWord(lines: move.lines.count, isSweep: move.isSweep)
        let hasCombo = move.streak.count >= 2
        guard word != nil || hasCombo else { return }

        wordLayer.removeAllChildren()
        wordLayer.removeAllActions()
        wordFrame = nil
        let out = move.isSweep ? Timing.sweepOut : Timing.wordOut
        var y = Layout.boardCenter.y
        if let word {
            let texture = effects.praise(word)
            let size = texture.size()
            spring(texture, at: y, start: Timing.word, end: out)
            wordFrame = CGRect(
                x: Layout.boardCenter.x - size.width / 2,
                y: y - size.height / 2,
                width: size.width,
                height: size.height
            )
            y += size.height / 2 + 20
        }
        if move.isSweep {
            spring(effects.sweepBonus(), at: y, start: Timing.word + 0.05, end: out)
            y += 38
        }
        if hasCombo {
            spring(effects.combo(move.streak.count), at: y, start: Timing.combo, end: out)
            wordFrame = coverCombo(at: y)
        }
        let forget = SKAction.run { [weak self] in
            self?.wordFrame = nil
        }
        wordLayer.run(.sequence([.wait(forDuration: out + Timing.wordShrink), forget]))
    }

    private func coverCombo(at y: CGFloat) -> CGRect {
        let combo = CGRect(x: Layout.boardCenter.x - 70, y: y - 17, width: 140, height: 34)
        return wordFrame?.union(combo) ?? combo
    }

    /// 0.4 → 1.15 → 1.0, hold, shrink out.
    private func spring(_ texture: SKTexture, at y: CGFloat, start: Double, end: Double) {
        let sprite = SKSpriteNode(texture: texture)
        sprite.position = Layout.flip(CGPoint(x: Layout.boardCenter.x, y: y))
        sprite.zPosition = Depth.word
        sprite.setScale(0.4)
        sprite.alpha = 0
        wordLayer.addChild(sprite)

        let grow = SKAction.scale(to: 1.15, duration: Timing.wordIn * 0.6)
        grow.timingMode = .easeOut
        let settle = SKAction.scale(to: 1, duration: Timing.wordIn * 0.4)
        settle.timingMode = .easeInEaseOut
        let appear = SKAction.group([.fadeIn(withDuration: 0.05), .sequence([grow, settle])])
        let hold = SKAction.wait(forDuration: max(0, end - start - Timing.wordIn))
        let shrink = SKAction.scale(to: 0.2, duration: Timing.wordShrink)
        shrink.timingMode = .easeIn
        let leave = SKAction.group([shrink, .fadeOut(withDuration: Timing.wordShrink)])
        sprite.run(.sequence([.wait(forDuration: start), appear, hold, leave, .removeFromParent()]))
    }

    // MARK: Points

    /// "+126" rises from the piece, or beside it when a word is in the way.
    func showPoints(for move: Move) {
        let texture = effects.points(move.points)
        let sprite = SKSpriteNode(texture: texture)
        let area = Layout.frame(of: move.piece, at: move.placement)
        sprite.position = Layout.flip(pointsStart(size: texture.size(), area: area))
        sprite.zPosition = Depth.points
        effectLayer.addChild(sprite)
        let rise = SKAction.moveBy(x: 0, y: 30, duration: Timing.points)
        rise.timingMode = .easeOut
        let half = Timing.points / 2
        let fade = SKAction.sequence([.wait(forDuration: half), .fadeOut(withDuration: half)])
        sprite.run(.sequence([.group([rise, fade]), .removeFromParent()]))
    }

    private func pointsStart(size: CGSize, area: CGRect) -> CGPoint {
        let half = size.width / 2
        let edge = half + 3
        let farEdge = Layout.canvas.width - edge
        let side = half + 3
        let above = CGPoint(x: min(farEdge, max(edge, area.midX)), y: area.minY - 24)
        let choices = [
            above,
            CGPoint(x: area.maxX + side, y: area.midY + 15),
            CGPoint(x: area.minX - side, y: area.midY + 15),
            CGPoint(x: above.x, y: area.maxY + 46)
        ]
        for point in choices where point.x >= edge && point.x <= farEdge {
            if !hitsWord(point, size: size) { return point }
        }
        let clearY = (wordFrame?.minY ?? area.minY) - size.height / 2 - 6
        return CGPoint(x: above.x, y: clearY)
    }

    /// Checks the whole path: the points rise 30 pt from where they start.
    private func hitsWord(_ point: CGPoint, size: CGSize) -> Bool {
        guard let wordFrame else { return false }
        let path = CGRect(
            x: point.x - size.width / 2,
            y: point.y - size.height / 2 - 30,
            width: size.width,
            height: size.height + 30
        )
        return path.intersects(wordFrame)
    }
}
