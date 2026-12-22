import SpriteKit
import UIKit

/// Every texture the board uses, drawn in code once per skin and kept warm.
@MainActor
final class StageArt {
    let skin: BlockSkin
    let panel: SKTexture
    let ghost: SKTexture
    let spent: SKTexture
    private let blocks: [BlockColor: SKTexture]

    init(skin: BlockSkin) {
        self.skin = skin
        panel = StageArt.panelTexture(skin)
        ghost = StageArt.ghostTexture()
        spent = SKTexture(image: skin.blockImage(Theme.spentBlock, side: Layout.tile))
        var blocks: [BlockColor: SKTexture] = [:]
        for color in BlockColor.allCases {
            let image = skin.blockImage(skin.tone(color), side: Layout.tile)
            blocks[color] = SKTexture(image: image)
        }
        self.blocks = blocks
    }

    func block(_ color: BlockColor) -> SKTexture {
        blocks[color] ?? ghost
    }

    var all: [SKTexture] {
        [panel, ghost, spent] + Array(blocks.values)
    }

    private static func panelTexture(_ skin: BlockSkin) -> SKTexture {
        let side = Layout.boardSide + Layout.boardMargin * 2
        let rect = CGRect(x: 0, y: 0, width: side, height: side)
        let image = UIGraphicsImageRenderer(size: rect.size).image { context in
            let cg = context.cgContext
            let shape = SkinPainter.rounded(rect, radius: 16)
            cg.addPath(shape)
            cg.setFillColor(skin.panel.uiColor.cgColor)
            cg.fillPath()
            let edge = SkinPainter.rounded(rect.insetBy(dx: 1, dy: 1), radius: 15)
            SkinPainter.stroke(edge, skin.panelGlow, width: 2, cg: cg)
            cg.setFillColor(skin.emptyCell.uiColor.cgColor)
            for row in 0..<Board.size {
                for col in 0..<Board.size {
                    let x = Layout.boardMargin + CGFloat(col) * Layout.cell + Layout.gap / 2
                    let y = Layout.boardMargin + CGFloat(row) * Layout.cell + Layout.gap / 2
                    let cell = CGRect(x: x, y: y, width: Layout.tile, height: Layout.tile)
                    cg.addPath(SkinPainter.rounded(cell, radius: 8))
                    cg.fillPath()
                }
            }
        }
        return SKTexture(image: image)
    }

    private static func ghostTexture() -> SKTexture {
        let rect = CGRect(x: 0, y: 0, width: Layout.tile, height: Layout.tile)
        let image = UIGraphicsImageRenderer(size: rect.size).image { context in
            let cg = context.cgContext
            let shape = SkinPainter.rounded(rect.insetBy(dx: 1, dy: 1), radius: 8)
            cg.addPath(shape)
            cg.setFillColor(Theme.white.uiColor.withAlphaComponent(0.28).cgColor)
            cg.fillPath()
            SkinPainter.stroke(shape, Theme.white, width: 2, cg: cg)
        }
        return SKTexture(image: image)
    }
}

/// Textures that don't depend on the skin: sparks, bars, items, words, the touch dot.
@MainActor
final class EffectArt {
    let bit: SKTexture
    let star: SKTexture
    let bar: SKTexture
    let dot: SKTexture
    private let items: [GoalItem: SKTexture]
    private var words: [String: SKTexture] = [:]

    init() {
        bit = EffectArt.draw(12, 12) { cg, rect in
            cg.addPath(SkinPainter.rounded(rect, radius: 3.5))
            cg.fillPath()
        }
        star = EffectArt.draw(14, 14) { cg, rect in
            let center = CGPoint(x: rect.midX, y: rect.midY)
            cg.addPath(StarPath.make(points: 5, center: center, outer: 7, inner: 3.4))
            cg.fillPath()
        }
        bar = EffectArt.barTexture()
        dot = EffectArt.dotTexture()
        var items: [GoalItem: SKTexture] = [:]
        for item in GoalItem.allCases {
            items[item] = SKTexture(image: ItemPainter.image(item, side: 28))
        }
        self.items = items
        warmWords()
    }

    var all: [SKTexture] {
        [bit, star, bar, dot] + Array(items.values) + Array(words.values)
    }

    func item(_ item: GoalItem) -> SKTexture {
        items[item] ?? star
    }

    private func warmWords() {
        for word in PraiseWord.allCases {
            _ = praise(word)
        }
        for streak in 2...6 {
            _ = combo(streak)
        }
        _ = sweepBonus()
    }

    func praise(_ word: PraiseWord) -> SKTexture {
        cached(word.rawValue) {
            var style = TextPainter.Style(size: 66, outline: Theme.praise(word), outlineWidth: 7)
            style.kerning = 4
            if word == .cleanSweep {
                style.fitWidth = Layout.boardSide * 0.8
            }
            return TextPainter.image(word.rawValue, style: style)
        }
    }

    func combo(_ streak: Int) -> SKTexture {
        let text = Copy.combo(streak)
        return cached(text) {
            TextPainter.capsule(text, size: 21, fill: Theme.block(.purple), ink: Theme.white)
        }
    }

    func sweepBonus() -> SKTexture {
        let text = Copy.points(Engine.sweepBonus)
        return cached("bonus " + text) {
            TextPainter.capsule(text, size: 19, fill: Theme.gold, ink: Theme.plum)
        }
    }

    func points(_ points: Int) -> SKTexture {
        let text = Copy.points(points)
        return cached("points " + text) {
            let style = TextPainter.Style(size: 25, outline: Theme.plum, outlineWidth: 3, kerning: 1)
            return TextPainter.image(text, style: style)
        }
    }

    private func cached(_ key: String, _ make: () -> UIImage) -> SKTexture {
        if let texture = words[key] { return texture }
        let texture = SKTexture(image: make())
        words[key] = texture
        return texture
    }

    // MARK: Drawing

    /// Draws in white, so sprites can tint it to any colour.
    private static func draw(_ width: CGFloat, _ height: CGFloat, _ body: (CGContext, CGRect) -> Void) -> SKTexture {
        let rect = CGRect(x: 0, y: 0, width: width, height: height)
        let image = UIGraphicsImageRenderer(size: rect.size).image { context in
            context.cgContext.setFillColor(Theme.white.uiColor.cgColor)
            body(context.cgContext, rect)
        }
        return SKTexture(image: image)
    }

    /// A white bar with soft long edges.
    private static func barTexture() -> SKTexture {
        draw(Layout.boardSide, Layout.cell) { cg, rect in
            let white = Theme.white.uiColor
            let clear = white.withAlphaComponent(0).cgColor
            let colors = [clear, white.cgColor, white.cgColor, clear] as CFArray
            let space = CGColorSpaceCreateDeviceRGB()
            let stops: [CGFloat] = [0, 0.3, 0.7, 1]
            guard let gradient = CGGradient(colorsSpace: space, colors: colors, locations: stops) else { return }
            cg.addPath(SkinPainter.rounded(rect, radius: 10))
            cg.clip()
            let start = CGPoint(x: rect.midX, y: rect.minY)
            let end = CGPoint(x: rect.midX, y: rect.maxY)
            cg.drawLinearGradient(gradient, start: start, end: end, options: [])
        }
    }

    /// 44 pt: black at 35%, a 3 pt white ring, a soft shadow (the texture has room for it).
    private static func dotTexture() -> SKTexture {
        draw(64, 64) { cg, rect in
            let circle = CGRect(x: 10, y: 10, width: 44, height: 44)
            cg.setFillColor(Theme.black.uiColor.withAlphaComponent(0.35).cgColor)
            cg.fillEllipse(in: circle)
            let shadow = Theme.black.uiColor.withAlphaComponent(0.4).cgColor
            cg.setShadow(offset: CGSize(width: 0, height: 2), blur: 5, color: shadow)
            cg.setStrokeColor(Theme.white.uiColor.cgColor)
            cg.setLineWidth(3)
            cg.strokeEllipse(in: circle.insetBy(dx: 1.5, dy: 1.5))
        }
    }
}

/// The star and diamond that blocks carry in Journey, also used by the HUD counters.
enum ItemPainter {
    static func image(_ item: GoalItem, side: CGFloat) -> UIImage {
        let size = CGSize(width: side, height: side)
        return UIGraphicsImageRenderer(size: size).image { context in
            let cg = context.cgContext
            let path = outline(item, side: side)
            cg.setLineJoin(.round)
            SkinPainter.stroke(path, Theme.plum, width: side * 0.14, cg: cg)
            cg.setFillColor(Theme.item(item).uiColor.cgColor)
            cg.addPath(path)
            cg.fillPath()
            SkinPainter.stroke(path, Theme.white, width: side * 0.05, cg: cg)
        }
    }

    private static func outline(_ item: GoalItem, side: CGFloat) -> CGPath {
        let center = CGPoint(x: side / 2, y: side / 2)
        switch item {
        case .star:
            return StarPath.make(points: 5, center: center, outer: side * 0.42, inner: side * 0.21)
        case .diamond:
            let path = CGMutablePath()
            path.addLines(between: [
                CGPoint(x: side * 0.5, y: side * 0.1),
                CGPoint(x: side * 0.86, y: side * 0.5),
                CGPoint(x: side * 0.5, y: side * 0.9),
                CGPoint(x: side * 0.14, y: side * 0.5)
            ])
            path.closeSubpath()
            return path
        }
    }
}
