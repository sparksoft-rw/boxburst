import CoreGraphics
import Foundation

/// Every duration on the board, in seconds. The first group counts from the drop.
enum Timing {
    static let burst = 0.05
    static let word = 0.10
    static let combo = 0.20
    static let wordOut = 0.65
    static let sweepOut = 1.50

    static let lift = 0.10
    static let snap = 0.08
    static let flyBack = 0.18
    static let wavePerCell = 0.02
    static let barIn = 0.06
    static let barOut = 0.30
    static let bits = 0.50
    static let wordIn = 0.30
    static let wordShrink = 0.15
    static let points = 0.50
    static let traySpacing = 0.06
    static let greyPerRow = 0.05
    static let itemFlight = 0.45
}

/// What draws above what.
enum Depth {
    static let panel: CGFloat = 0
    static let block: CGFloat = 10
    static let ghost: CGFloat = 16
    static let grey: CGFloat = 18
    static let tray: CGFloat = 20
    static let bar: CGFloat = 26
    static let burstingBlock: CGFloat = 30
    static let bits: CGFloat = 34
    static let word: CGFloat = 40
    static let points: CGFloat = 44
    static let item: CGFloat = 50
    static let held: CGFloat = 100
    static let dot: CGFloat = 120
}

/// Small maths shared by the board effects.
enum Motion {
    static func easeInOut(_ t: Double) -> Double {
        if t < 0.5 { return 4 * t * t * t }
        let back = 2 - 2 * t
        return 1 - back * back * back / 2
    }

    static func easeOut(_ t: Double) -> Double {
        let back = 1 - t
        return 1 - back * back * back
    }

    static func between(_ from: CGPoint, _ to: CGPoint, _ t: Double) -> CGPoint {
        let amount = CGFloat(t)
        return CGPoint(x: from.x + (to.x - from.x) * amount, y: from.y + (to.y - from.y) * amount)
    }

    /// A fixed "random" number from 0 to 1: the same input always gives the same spark.
    static func scatter(_ a: Int, _ b: Int, _ c: Int) -> CGFloat {
        let mixed = Double(a) * 12.9898 + Double(b) * 78.233 + Double(c) * 37.719
        let wave = sin(mixed) * 43758.5453
        return CGFloat(wave - wave.rounded(.down))
    }
}
