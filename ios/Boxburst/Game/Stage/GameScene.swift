import SpriteKit

/// The board, tray, drag and effects. It draws what the store says and never changes the rules.
/// The work is split into extensions: Tray, Drag, Burst, Words, Hook.
@MainActor
final class GameScene: SKScene {
    unowned let store: GameStore
    var art: StageArt
    let effects = EffectArt()
    var reduceEffects = false

    /// Everything that shakes together.
    let boardLayer = SKNode()
    let trayLayer = SKNode()
    let effectLayer = SKNode()
    let wordLayer = SKNode()
    let heldLayer = SKNode()
    let panel = SKSpriteNode()

    var blocks: [Cell: SKSpriteNode] = [:]
    var trayNodes: [PieceNode?] = [nil, nil, nil]
    var drag: DragState?
    var preview = HoverPreview()
    /// The word on screen, so points can stay clear of it.
    var wordFrame: CGRect?
    var hook: HookPlayer?
    let dot = SKSpriteNode()

    /// The time of the current frame.
    private(set) var clock: TimeInterval = 0

    init(store: GameStore, skin: BlockSkin) {
        self.store = store
        art = StageArt(skin: skin)
        super.init(size: Layout.canvas)
        scaleMode = .aspectFit
        backgroundColor = .clear
        for layer in [boardLayer, trayLayer, effectLayer, wordLayer, heldLayer] {
            addChild(layer)
        }
        buildPanel()
        buildDot()
        warmUp()
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("GameScene is only made in code")
    }

    private func buildPanel() {
        let side = Layout.boardSide + Layout.boardMargin * 2
        panel.size = CGSize(width: side, height: side)
        panel.position = Layout.flip(Layout.boardCenter)
        panel.zPosition = Depth.panel
        panel.texture = art.panel
        boardLayer.addChild(panel)
    }

    private func buildDot() {
        dot.texture = effects.dot
        dot.size = CGSize(width: 64, height: 64)
        dot.zPosition = Depth.dot
        dot.alpha = 0
        addChild(dot)
    }

    /// Sends every texture to the GPU now, so the first burst doesn't stall.
    private func warmUp() {
        SKTexture.preload(art.all + effects.all) {}
    }

    override func update(_ currentTime: TimeInterval) {
        clock = currentTime
        hook?.tick(currentTime)
        moveHeldPiece()
    }

    // MARK: Blocks

    func makeTile(_ block: Block) -> SKSpriteNode {
        let size = CGSize(width: Layout.tile, height: Layout.tile)
        let tile = SKSpriteNode(texture: art.block(block.color), size: size)
        tile.zPosition = Depth.block
        if let item = block.item {
            let badge = SKSpriteNode(texture: effects.item(item), size: CGSize(width: 28, height: 28))
            badge.name = item.rawValue
            badge.zPosition = 1
            tile.addChild(badge)
        }
        return tile
    }

    private func rebuildBlocks() {
        for tile in blocks.values {
            tile.removeFromParent()
        }
        blocks = [:]
        for cell in store.board.filledCells {
            guard let block = store.board[cell] else { continue }
            let tile = makeTile(block)
            tile.position = Layout.flip(Layout.center(of: cell))
            boardLayer.addChild(tile)
            blocks[cell] = tile
        }
    }

    func apply(skin: BlockSkin) {
        guard skin != art.skin else { return }
        art = StageArt(skin: skin)
        warmUp()
        panel.texture = art.panel
        for (cell, tile) in blocks {
            guard let block = store.board[cell] else { continue }
            tile.texture = art.block(block.color)
        }
        for node in trayNodes {
            node?.restyle(art)
        }
    }
}

extension GameScene: GameStage {
    func reload() {
        drag = nil
        hook = nil
        preview = HoverPreview()
        wordFrame = nil
        dot.removeAllActions()
        dot.alpha = 0
        for layer in [trayLayer, effectLayer, wordLayer, heldLayer] {
            layer.removeAllActions()
            layer.removeAllChildren()
        }
        boardLayer.removeAllActions()
        boardLayer.position = .zero
        boardLayer.removeAllChildren()
        boardLayer.addChild(panel)
        rebuildBlocks()
        rebuildTray()
    }

    /// Shows one placement: snap, burst, words, points. Every drop in the app comes through here.
    func play(_ move: Move) {
        guard let node = trayNodes[move.placement.trayIndex] else {
            reload()
            return
        }
        trayNodes[move.placement.trayIndex] = nil
        drag = nil
        hideGhost()
        snap(node, move)
        Haptics.shared.drop()
        if move.lines.isEmpty {
            clearPreview()
        } else {
            burst(move)
            preview = HoverPreview()
        }
        showWords(for: move)
        showPoints(for: move)
    }

    /// Fades the blocks to grey, one row at a time from the bottom.
    func greyOut() {
        for (cell, tile) in blocks {
            let cover = SKSpriteNode(texture: art.spent, size: tile.size)
            cover.position = tile.position
            cover.zPosition = Depth.grey
            cover.alpha = 0
            boardLayer.addChild(cover)
            let wait = Double(Board.size - 1 - cell.row) * Timing.greyPerRow
            cover.run(.sequence([.wait(forDuration: wait), .fadeIn(withDuration: 0.18)]))
        }
    }
}
