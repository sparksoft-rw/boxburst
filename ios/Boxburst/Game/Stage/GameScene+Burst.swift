import SpriteKit

extension GameScene {
    // MARK: Landing

    /// Breaks the held piece into board blocks and slides each one onto its cell.
    func snap(_ node: PieceNode, _ move: Move) {
        node.removeAllActions()
        for (cell, tile) in zip(node.piece.cells, node.tiles) {
            let target = Cell(move.placement.row + cell.row, move.placement.col + cell.col)
            let start = boardLayer.convert(tile.position, from: node)
            tile.removeFromParent()
            tile.position = start
            tile.setScale(node.xScale)
            tile.zPosition = Depth.held
            boardLayer.addChild(tile)
            blocks[target] = tile
            land(tile, on: target)
        }
        node.removeFromParent()
    }

    private func land(_ tile: SKSpriteNode, on cell: Cell) {
        let slide = SKAction.move(to: Layout.flip(Layout.center(of: cell)), duration: Timing.snap)
        slide.timingMode = .easeOut
        let squash = SKAction.scaleX(to: 1.07, y: 0.92, duration: Timing.snap)
        let recover = SKAction.scaleX(to: 1, y: 1, duration: 0.07)
        let lower = SKAction.run { [weak tile] in
            tile?.zPosition = Depth.block
        }
        tile.run(.sequence([.group([slide, squash]), lower, recover]), withKey: "land")
    }

    // MARK: Bursting

    func burst(_ move: Move) {
        let area = Layout.frame(of: move.piece, at: move.placement)
        let origin = CGPoint(x: area.midX, y: area.midY)
        for cell in move.lines.cells {
            guard let tile = blocks.removeValue(forKey: cell) else { continue }
            let center = Layout.center(of: cell)
            let distance = hypot(center.x - origin.x, center.y - origin.y) / Layout.cell
            let wait = Timing.burst + Double(distance) * Timing.wavePerCell
            let pop = SKAction.run { [weak self, weak tile] in
                guard let self, let tile else { return }
                self.pop(tile, cell: cell, color: move.piece.color)
            }
            tile.run(.sequence([.wait(forDuration: wait), pop]))
        }
        flashBars(move.lines)
        let feel = SKAction.run { Haptics.shared.burst(lines: move.lines.count) }
        effectLayer.run(.sequence([.wait(forDuration: Timing.burst), feel]))
        if move.lines.count >= 3 && !reduceEffects {
            shake()
        }
    }

    /// 1.15x, then out in small pieces.
    private func pop(_ tile: SKSpriteNode, cell: Cell, color: BlockColor) {
        tile.removeAction(forKey: "land")
        tile.position = Layout.flip(Layout.center(of: cell))
        tile.zPosition = Depth.burstingBlock
        if let badge = tile.children.first, let item = GoalItem(rawValue: badge.name ?? "") {
            badge.removeFromParent()
            flyItem(item, from: Layout.center(of: cell))
        }
        let swell = SKAction.scale(to: 1.15, duration: 0.06)
        swell.timingMode = .easeOut
        let scatter = SKAction.run { [weak self] in
            self?.scatterBits(from: cell, color: color)
        }
        let shrink = SKAction.group([.scale(to: 0.3, duration: 0.09), .fadeOut(withDuration: 0.09)])
        tile.run(.sequence([swell, scatter, shrink, .removeFromParent()]))
    }

    /// Rounded squares and stars in the block's colour, thrown out with gravity.
    private func scatterBits(from cell: Cell, color: BlockColor) {
        let count = reduceEffects ? 3 : 6 + Int(Motion.scatter(cell.row, cell.col, 9) * 3)
        let tone = art.skin.tone(color)
        let start = Layout.flip(Layout.center(of: cell))
        for index in 0..<count {
            let isStar = index % 3 == 2
            let side = 7 + Motion.scatter(cell.row, cell.col, index + 20) * 6
            let texture = isStar ? effects.star : effects.bit
            let bit = SKSpriteNode(texture: texture, size: CGSize(width: side, height: side))
            bit.color = (isStar ? tone.lighter(0.35) : tone).uiColor
            bit.colorBlendFactor = 1
            bit.position = start
            bit.zPosition = Depth.bits
            let turn = CGFloat(index) / CGFloat(count) + Motion.scatter(cell.row, cell.col, index) * 0.12
            let reach = 40 + Motion.scatter(cell.row, cell.col, index + 40) * 50
            effectLayer.addChild(bit)
            bit.run(flight(angle: turn * 2 * .pi, reach: reach))
        }
    }

    private func flight(angle: CGFloat, reach: CGFloat) -> SKAction {
        let time = Timing.bits
        let across = SKAction.moveBy(x: cos(angle) * reach, y: 0, duration: time)
        across.timingMode = .easeOut
        let climb = sin(angle) * reach
        let rise = SKAction.moveBy(x: 0, y: climb, duration: time)
        rise.timingMode = .easeOut
        let fall = SKAction.moveBy(x: 0, y: -46, duration: time)
        fall.timingMode = .easeIn
        let spin = SKAction.rotate(byAngle: angle - .pi, duration: time)
        let fade = SKAction.sequence([.wait(forDuration: time * 0.45), .fadeOut(withDuration: time * 0.55)])
        return .sequence([.group([across, rise, fall, spin, fade]), .removeFromParent()])
    }

    /// A soft white bar on each cleared line.
    private func flashBars(_ lines: ClearedLines) {
        let middle = Layout.boardCenter
        for row in lines.rows {
            let y = Layout.center(of: Cell(row, 0)).y
            addBar(at: CGPoint(x: middle.x, y: y), isVertical: false)
        }
        for col in lines.cols {
            let x = Layout.center(of: Cell(0, col)).x
            addBar(at: CGPoint(x: x, y: middle.y), isVertical: true)
        }
    }

    private func addBar(at point: CGPoint, isVertical: Bool) {
        let bar = SKSpriteNode(texture: effects.bar, size: CGSize(width: Layout.boardSide, height: Layout.cell))
        bar.position = Layout.flip(point)
        bar.zRotation = isVertical ? .pi / 2 : 0
        bar.zPosition = Depth.bar
        bar.alpha = 0
        effectLayer.addChild(bar)
        let show = SKAction.fadeAlpha(to: 0.35, duration: Timing.barIn)
        let hide = SKAction.fadeOut(withDuration: Timing.barOut)
        hide.timingMode = .easeOut
        bar.run(.sequence([.wait(forDuration: Timing.burst), show, hide, .removeFromParent()]))
    }

    private func shake() {
        let step = 0.03
        let offsets: [CGPoint] = [
            CGPoint(x: 2, y: 1), CGPoint(x: -2, y: -1), CGPoint(x: 1, y: -2), CGPoint(x: -1, y: 2), .zero
        ]
        var moves: [SKAction] = [SKAction.wait(forDuration: Timing.burst)]
        for offset in offsets {
            moves.append(SKAction.move(to: offset, duration: step))
        }
        boardLayer.run(SKAction.sequence(moves), withKey: "shake")
    }

    // MARK: Journey items

    /// Flies a star or diamond up to its counter, which then counts down.
    private func flyItem(_ item: GoalItem, from point: CGPoint) {
        guard let index = store.goals.firstIndex(where: { $0.item == item }) else { return }
        let goal = Layout.goal(index, of: store.goals.count)
        let target = Layout.flip(CGPoint(x: goal.x + Layout.goalIconOffset, y: goal.y))
        let sprite = SKSpriteNode(texture: effects.item(item), size: CGSize(width: 30, height: 30))
        sprite.position = Layout.flip(point)
        sprite.zPosition = Depth.item
        effectLayer.addChild(sprite)
        let lift = SKAction.scale(to: 1.35, duration: 0.12)
        let move = SKAction.move(to: target, duration: Timing.itemFlight)
        move.timingMode = .easeInEaseOut
        let arrive = SKAction.run { [weak self] in
            self?.store.collect(item)
            Haptics.shared.tap()
        }
        sprite.run(.sequence([lift, move, arrive, .removeFromParent()]))
    }
}
