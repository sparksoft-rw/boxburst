import SpriteKit

/// The piece under the finger (or under the touch dot).
struct DragState {
    let slot: Int
    let node: PieceNode
    let startCenter: CGPoint
    let startScale: CGFloat
    let startTime: TimeInterval
    var finger: CGPoint
    var target: Placement?
}

/// What the board shows while a piece hovers over a valid spot.
struct HoverPreview {
    var placement: Placement?
    var ghosts: [SKNode] = []
    var sparkles: [SKNode] = []
    /// Cells repainted in the dragged piece's colour.
    var painted: [Cell] = []
}

/// Points here are Layout points (y down), the same for the finger and HOOK MODE.
extension GameScene {
    @discardableResult
    func beginDrag(slot: Int, at point: CGPoint) -> Bool {
        guard drag == nil, let node = trayNodes[slot] else { return false }
        hold(node)
        drag = DragState(
            slot: slot,
            node: node,
            startCenter: Layout.flip(node.position),
            startScale: node.xScale,
            startTime: clock,
            finger: point
        )
        Haptics.shared.lift()
        return true
    }

    func moveDrag(to point: CGPoint) {
        guard drag != nil else { return }
        drag?.finger = point
        moveHeldPiece()
    }

    /// Lets go: lands on the board through the store, or flies back to its slot.
    func endDrag() {
        guard let current = drag else { return }
        drag = nil
        if let target = current.target, store.place(target) { return }
        clearPreview()
        flyBack(current)
    }

    func cancelDrag() {
        guard let current = drag else { return }
        drag = nil
        clearPreview()
        flyBack(current)
    }

    private func flyBack(_ state: DragState) {
        let home = SKAction.move(to: Layout.flip(Layout.slot(state.slot)), duration: Timing.flyBack)
        let shrink = SKAction.scale(to: Layout.trayScale, duration: Timing.flyBack)
        home.timingMode = .easeOut
        shrink.timingMode = .easeOut
        let lower = SKAction.run { [weak node = state.node] in
            node?.zPosition = Depth.tray
        }
        state.node.run(.sequence([.group([home, shrink]), lower]))
    }

    /// Runs every frame: grows the piece, floats it above the finger, updates the ghost.
    func moveHeldPiece() {
        guard let state = drag else { return }
        let piece = state.node.piece
        let progress = min(1, max(0, (clock - state.startTime) / Timing.lift))
        let amount = Motion.easeOut(progress)
        let held = Layout.heldCenter(of: piece, finger: state.finger)
        let center = Motion.between(state.startCenter, held, amount)
        state.node.position = Layout.flip(center)
        state.node.setScale(state.startScale + (1 - state.startScale) * CGFloat(amount))

        let target = spot(for: piece, slot: state.slot, center: held)
        guard target != state.target else { return }
        drag?.target = target
        if let target {
            show(preview: target, for: piece)
        } else {
            clearPreview()
        }
    }

    /// The cells a piece lines up with, if they are all free.
    private func spot(for piece: Piece, slot: Int, center: CGPoint) -> Placement? {
        let left = center.x - CGFloat(piece.cols) * Layout.cell / 2
        let top = center.y - CGFloat(piece.rows) * Layout.cell / 2
        let col = Int(((left - Layout.boardLeft) / Layout.cell).rounded())
        let row = Int(((top - Layout.boardTop) / Layout.cell).rounded())
        guard Engine.canPlace(piece, on: store.board, row: row, col: col) else { return nil }
        return Placement(trayIndex: slot, row: row, col: col)
    }

    // MARK: Preview

    func show(preview placement: Placement, for piece: Piece) {
        clearPreview()
        preview.placement = placement
        for cell in piece.cells {
            let ghost = SKSpriteNode(texture: art.ghost, size: CGSize(width: Layout.tile, height: Layout.tile))
            let target = Cell(placement.row + cell.row, placement.col + cell.col)
            ghost.position = Layout.flip(Layout.center(of: target))
            ghost.zPosition = Depth.ghost
            boardLayer.addChild(ghost)
            preview.ghosts.append(ghost)
        }
        let lines = Engine.lines(placing: piece, on: store.board, row: placement.row, col: placement.col)
        for cell in lines.cells {
            if let tile = blocks[cell] {
                tile.texture = art.block(piece.color)
                preview.painted.append(cell)
            }
            if !reduceEffects && (cell.row + cell.col).isMultiple(of: 2) {
                addSparkle(on: cell)
            }
        }
    }

    private func addSparkle(on cell: Cell) {
        let sparkle = SKSpriteNode(texture: effects.star, size: CGSize(width: 10, height: 10))
        let center = Layout.center(of: cell)
        let shiftX = (Motion.scatter(cell.row, cell.col, 1) - 0.5) * 30
        let shiftY = (Motion.scatter(cell.row, cell.col, 2) - 0.5) * 30
        sparkle.position = Layout.flip(CGPoint(x: center.x + shiftX, y: center.y + shiftY))
        sparkle.zPosition = Depth.ghost + 1
        sparkle.setScale(0.2)
        sparkle.alpha = 0
        let grow = SKAction.group([.fadeAlpha(to: 0.9, duration: 0.14), .scale(to: 1, duration: 0.14)])
        let fade = SKAction.group([.fadeOut(withDuration: 0.2), .scale(to: 0.2, duration: 0.2)])
        let wait = SKAction.wait(forDuration: Double(Motion.scatter(cell.row, cell.col, 3)) * 0.15)
        sparkle.run(.sequence([wait, .repeatForever(.sequence([grow, fade]))]))
        boardLayer.addChild(sparkle)
        preview.sparkles.append(sparkle)
    }

    func hideGhost() {
        for node in preview.ghosts + preview.sparkles {
            node.removeFromParent()
        }
        preview.ghosts = []
        preview.sparkles = []
    }

    func clearPreview() {
        hideGhost()
        for cell in preview.painted {
            guard let block = store.board[cell], let tile = blocks[cell] else { continue }
            tile.texture = art.block(block.color)
        }
        preview = HoverPreview()
    }
}
