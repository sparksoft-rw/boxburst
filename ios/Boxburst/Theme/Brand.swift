import SwiftUI
import UIKit

/// The name, the logo and every word. Start here to make the game yours.
enum Brand {
    static let name = "Boxburst"

    /// The logo's two lines, one block colour per letter.
    static let logoTop = LogoLine(text: "BOX", colors: [.blue, .orange, .red], size: 104)
    static let logoBottom = LogoLine(text: "BURST", colors: [.yellow, .green, .teal, .purple, .red], size: 88)

    struct LogoLine {
        let text: String
        let colors: [BlockColor]
        let size: CGFloat
    }
}

/// Every word the player can read.
enum Copy {
    // Home
    static let play = "Play"
    static let journey = "Journey"
    static func level(_ number: Int) -> String { "Level \(number)" }

    // Game
    static func combo(_ streak: Int) -> String { "COMBO x\(streak)" }
    static func points(_ points: Int) -> String { "+\(points)" }
    static func item(_ item: GoalItem) -> String {
        switch item {
        case .star: "Stars"
        case .diamond: "Diamonds"
        }
    }

    // End cards
    static let noMoves = "No moves left"
    static let newHighScore = "New High Score!"
    static let levelComplete = "Level Complete!"
    static let score = "Score"
    static let best = "Best"
    static let playAgain = "Play Again"
    static let home = "Home"
    static let next = "Next"
    static let retry = "Retry"

    // Journey
    static let journeySubtitle = "Burst the lines, collect the goals"

    // Skins
    static let skins = "Skins"
    static let skinsSubtitle = "Pick how your blocks look"

    // Settings
    static let settings = "Settings"
    static let haptics = "Haptics"
    static let reduceEffects = "Reduce Effects"
    static let howToPlay = "How to Play"
    static let resetBest = "Reset Best Score"
    static let resetBestDone = "Best score reset"
    static let backHome = "Back to Home"
    static let close = "Close"

    struct Tip: Identifiable {
        let icon: String
        let title: String
        let text: String
        var id: String { title }
    }

    static let tips = [
        Tip(icon: "hand.draw.fill", title: "Drag", text: "Move a piece from the tray onto the board. Pieces never rotate."),
        Tip(icon: "sparkles", title: "Burst", text: "Fill a whole row or column and it bursts."),
        Tip(icon: "flame.fill", title: "Combo", text: "Keep bursting to multiply your points.")
    ]
}

/// The word shown for a big clear.
enum PraiseWord: String, CaseIterable {
    case nice = "Nice!"
    case sweet = "Sweet!"
    case superb = "Superb!"
    case epic = "Epic!"
    case cleanSweep = "Clean Sweep!"

    init?(lines: Int, isSweep: Bool) {
        if isSweep {
            self = .cleanSweep
            return
        }
        switch lines {
        case ..<2: return nil
        case 2: self = .nice
        case 3: self = .sweet
        case 4: self = .superb
        default: self = .epic
        }
    }
}

/// The logo, drawn in code once and reused.
struct BrandLogo: View {
    var width: CGFloat = 300

    private static let artwork = LogoPainter.image()

    var body: some View {
        Image(uiImage: Self.artwork)
            .resizable()
            .scaledToFit()
            .frame(width: width)
            .shadow(color: Theme.plum.color.opacity(0.55), radius: 0, x: 0, y: 6)
            .shadow(color: Theme.plum.color.opacity(0.35), radius: 10, x: 0, y: 10)
            .accessibilityLabel(Brand.name)
    }
}

private enum LogoPainter {
    static let outline: CGFloat = 4
    static let width: CGFloat = 300

    static func image() -> UIImage {
        let top = lineImage(Brand.logoTop, fitWidth: 214)
        let bottom = lineImage(Brand.logoBottom, fitWidth: width)
        let overlap: CGFloat = 4
        let size = CGSize(width: width, height: top.size.height + bottom.size.height - overlap + 8)
        return UIGraphicsImageRenderer(size: size).image { context in
            let topX = (width - top.size.width) / 2
            bottom.draw(at: CGPoint(x: (width - bottom.size.width) / 2, y: top.size.height - overlap + 8))
            top.draw(at: CGPoint(x: topX, y: 8))
            let corner = CGPoint(x: topX + top.size.width - 14, y: 22)
            burstStar(at: corner, radius: 19, in: context.cgContext)
        }
    }

    private static func lineImage(_ line: Brand.LogoLine, fitWidth: CGFloat) -> UIImage {
        let style = TextPainter.Style(
            size: line.size,
            outline: Theme.white,
            outlineWidth: outline,
            fills: line.colors.map { Theme.block($0) },
            kerning: 5,
            fitWidth: fitWidth - 4
        )
        return TextPainter.image(line.text, style: style)
    }

    private static func burstStar(at center: CGPoint, radius: CGFloat, in cg: CGContext) {
        let path = StarPath.make(points: 8, center: center, outer: radius, inner: radius * 0.52)
        cg.saveGState()
        cg.setShadow(offset: CGSize(width: 0, height: 2), blur: 3, color: Theme.plum.uiColor.cgColor)
        cg.setFillColor(Theme.white.uiColor.cgColor)
        cg.addPath(path)
        cg.fillPath()
        cg.restoreGState()
    }
}

/// A star outline with any number of points.
enum StarPath {
    static func make(points: Int, center: CGPoint, outer: CGFloat, inner: CGFloat) -> CGPath {
        let path = CGMutablePath()
        for index in 0..<(points * 2) {
            let radius = index.isMultiple(of: 2) ? outer : inner
            let angle = CGFloat(index) * .pi / CGFloat(points) - .pi / 2
            let point = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}
