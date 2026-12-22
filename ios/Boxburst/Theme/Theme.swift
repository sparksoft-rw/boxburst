import SwiftUI
import UIKit

/// A colour that both SwiftUI and SpriteKit can use.
struct RGB: Hashable, Sendable {
    let red: Double
    let green: Double
    let blue: Double

    init(_ hex: UInt32) {
        red = Double((hex >> 16) & 0xFF) / 255
        green = Double((hex >> 8) & 0xFF) / 255
        blue = Double(hex & 0xFF) / 255
    }

    init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    func mixed(with other: RGB, _ amount: Double) -> RGB {
        RGB(
            red: red + (other.red - red) * amount,
            green: green + (other.green - green) * amount,
            blue: blue + (other.blue - blue) * amount
        )
    }

    func lighter(_ amount: Double) -> RGB { mixed(with: Theme.white, amount) }
    func darker(_ amount: Double) -> RGB { mixed(with: Theme.black, amount) }

    var color: Color { Color(.sRGB, red: red, green: green, blue: blue, opacity: 1) }
    var uiColor: UIColor { UIColor(red: red, green: green, blue: blue, alpha: 1) }
}

/// Every colour, gradient and font in the app.
enum Theme {
    static let white = RGB(0xFFFFFF)
    static let black = RGB(0x000000)

    // Background
    static let sunsetTop = RGB(0xFF9A62)
    static let sunsetMiddle = RGB(0xFF5F8F)
    static let sunsetBottom = RGB(0x7C4DFF)

    // Board
    static let plum = RGB(0x2B1740)
    static let boardGlow = RGB(0x4A2A66)
    static let emptyCell = RGB(0x3A2152)

    // Accents
    static let gold = RGB(0xFFD23F)
    static let deepGold = RGB(0xE09A00)
    static let diamond = RGB(0x5CF2E3)
    static let pink = RGB(0xFF5FA2)
    static let spentBlock = RGB(0x8A8494)

    static let sunset = LinearGradient(
        colors: [sunsetTop.color, sunsetMiddle.color, sunsetBottom.color],
        startPoint: .top,
        endPoint: .bottom
    )

    static let goldFill = LinearGradient(
        colors: [gold.lighter(0.45).color, gold.color, deepGold.color],
        startPoint: .top,
        endPoint: .bottom
    )

    static func block(_ color: BlockColor) -> RGB {
        switch color {
        case .red: RGB(0xFF4D6D)
        case .orange: RGB(0xFF9F1C)
        case .yellow: RGB(0xFFD23F)
        case .green: RGB(0x34D399)
        case .teal: RGB(0x2EC4B6)
        case .blue: RGB(0x4D96FF)
        case .purple: RGB(0xB266FF)
        }
    }

    static func item(_ item: GoalItem) -> RGB {
        switch item {
        case .star: gold
        case .diamond: diamond
        }
    }

    static func praise(_ word: PraiseWord) -> RGB {
        switch word {
        case .nice: block(.teal)
        case .sweet: pink
        case .superb: block(.purple)
        case .epic: block(.orange)
        case .cleanSweep: deepGold
        }
    }

    static func font(_ size: CGFloat, _ weight: Font.Weight = .black) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    static func uiFont(_ size: CGFloat) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: .black)
        guard let rounded = base.fontDescriptor.withDesign(.rounded) else { return base }
        return UIFont(descriptor: rounded, size: size)
    }
}

extension View {
    /// The soft plum shadow under white text.
    func plumShadow(_ radius: CGFloat = 4) -> some View {
        shadow(color: Theme.plum.color.opacity(0.45), radius: radius, x: 0, y: 2)
    }
}
