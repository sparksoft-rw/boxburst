import SpriteKit

/// A tray piece: block sprites laid out at board size around the piece's centre.
/// The same node is dragged, flown and finally broken up into board blocks.
@MainActor
final class PieceNode: SKNode {
    let piece: Piece
    /// In the same order as `piece.cells`.
    let tiles: [SKSpriteNode]

    init(piece: Piece, art: StageArt) {
        self.piece = piece
        let size = CGSize(width: Layout.tile, height: Layout.tile)
        var tiles: [SKSpriteNode] = []
        for cell in piece.cells {
            let tile = SKSpriteNode(texture: art.block(piece.color), size: size)
            let x = (CGFloat(cell.col) + 0.5 - CGFloat(piece.cols) / 2) * Layout.cell
            let y = (CGFloat(cell.row) + 0.5 - CGFloat(piece.rows) / 2) * Layout.cell
            tile.position = CGPoint(x: x, y: -y)
            tiles.append(tile)
        }
        self.tiles = tiles
        super.init()
        for tile in tiles {
            addChild(tile)
        }
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("PieceNode is only made in code")
    }

    func restyle(_ art: StageArt) {
        for tile in tiles {
            tile.texture = art.block(piece.color)
        }
    }
}
