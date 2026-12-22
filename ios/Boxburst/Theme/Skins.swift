import SwiftUI
import UIKit

/// The four block skins. To add one: add a case, its title, and a branch in `drawBlock`.
enum BlockSkin: String, CaseIterable, Identifiable {
    case jelly
    case bevel
    case wood
    case neon

    var id: String { rawValue }

    var title: String {
        switch self {
        case .jelly: "Jelly"
        case .bevel: "Bevel"
        case .wood: "Wood"
        case .neon: "Neon"
        }
    }

    var panel: RGB {
        switch self {
        case .jelly, .bevel: Theme.plum
        case .wood: RGB(0x3A2417)
        case .neon: RGB(0x0D0818)
        }
    }

    var panelGlow: RGB {
        switch self {
        case .jelly, .bevel: Theme.boardGlow
        case .wood: RGB(0x6B4630)
        case .neon: RGB(0x3B2A78)
        }
    }

    var emptyCell: RGB {
        switch self {
        case .jelly, .bevel: Theme.emptyCell
        case .wood: RGB(0x4B3021)
        case .neon: RGB(0x191029)
        }
    }

    /// The colour a block (and its burst) shows in this skin.
    func tone(_ color: BlockColor) -> RGB {
        let base = Theme.block(color)
        return self == .wood ? base.mixed(with: RGB(0xB07A48), 0.5) : base
    }

    func drawBlock(_ base: RGB, in rect: CGRect, cg: CGContext) {
        switch self {
        case .jelly: SkinPainter.jelly(base, in: rect, cg: cg)
        case .bevel: SkinPainter.bevel(base, in: rect, cg: cg)
        case .wood: SkinPainter.wood(base, in: rect, cg: cg)
        case .neon: SkinPainter.neon(base, in: rect, cg: cg)
        }
    }

    func blockImage(_ base: RGB, side: CGFloat) -> UIImage {
        let rect = CGRect(x: 0, y: 0, width: side, height: side)
        return UIGraphicsImageRenderer(size: rect.size).image { context in
            drawBlock(base, in: rect, cg: context.cgContext)
        }
    }
}

enum SkinPainter {
    static func jelly(_ base: RGB, in rect: CGRect, cg: CGContext) {
        let shape = rounded(rect.insetBy(dx: 0.75, dy: 0.75), radius: rect.width * 0.22)
        cg.saveGState()
        cg.addPath(shape)
        cg.clip()
        gradient(from: base.lighter(0.12), to: base.darker(0.12), in: rect, cg: cg)
        gloss(in: rect, cg: cg)
        cg.restoreGState()
        stroke(shape, base.darker(0.25), width: 1.5, cg: cg)
    }

    static func bevel(_ base: RGB, in rect: CGRect, cg: CGContext) {
        let depth = rect.width * 0.17
        let face = rect.insetBy(dx: depth, dy: depth)
        cg.saveGState()
        cg.addPath(rounded(rect, radius: 4))
        cg.clip()
        let topLeft = CGPoint(x: rect.minX, y: rect.minY)
        let topRight = CGPoint(x: rect.maxX, y: rect.minY)
        let bottomLeft = CGPoint(x: rect.minX, y: rect.maxY)
        let bottomRight = CGPoint(x: rect.maxX, y: rect.maxY)
        let faceTL = CGPoint(x: face.minX, y: face.minY)
        let faceTR = CGPoint(x: face.maxX, y: face.minY)
        let faceBL = CGPoint(x: face.minX, y: face.maxY)
        let faceBR = CGPoint(x: face.maxX, y: face.maxY)
        polygon([topLeft, topRight, faceTR, faceTL], base.lighter(0.42), cg: cg)
        polygon([topLeft, faceTL, faceBL, bottomLeft], base.lighter(0.18), cg: cg)
        polygon([topRight, bottomRight, faceBR, faceTR], base.darker(0.18), cg: cg)
        polygon([bottomLeft, faceBL, faceBR, bottomRight], base.darker(0.36), cg: cg)
        cg.setFillColor(base.uiColor.cgColor)
        cg.fill(face)
        cg.restoreGState()
    }

    static func wood(_ base: RGB, in rect: CGRect, cg: CGContext) {
        let shape = rounded(rect.insetBy(dx: 0.75, dy: 0.75), radius: rect.width * 0.14)
        cg.saveGState()
        cg.addPath(shape)
        cg.clip()
        gradient(from: base.lighter(0.16), to: base.darker(0.14), in: rect, cg: cg)
        cg.setStrokeColor(base.darker(0.3).uiColor.withAlphaComponent(0.55).cgColor)
        cg.setLineWidth(max(1, rect.width * 0.03))
        for step in 0..<5 {
            let y = rect.minY + rect.height * (0.14 + CGFloat(step) * 0.18)
            let bend = rect.height * (step.isMultiple(of: 2) ? 0.09 : -0.07)
            cg.move(to: CGPoint(x: rect.minX, y: y))
            cg.addCurve(
                to: CGPoint(x: rect.maxX, y: y + bend * 0.4),
                control1: CGPoint(x: rect.minX + rect.width * 0.3, y: y + bend),
                control2: CGPoint(x: rect.minX + rect.width * 0.65, y: y - bend)
            )
            cg.strokePath()
        }
        cg.restoreGState()
        stroke(shape, base.darker(0.4), width: 1.5, cg: cg)
    }

    static func neon(_ base: RGB, in rect: CGRect, cg: CGContext) {
        let inset = rect.width * 0.13
        let shape = rounded(rect.insetBy(dx: inset, dy: inset), radius: rect.width * 0.18)
        cg.addPath(shape)
        cg.setFillColor(base.darker(0.72).uiColor.cgColor)
        cg.fillPath()
        cg.saveGState()
        cg.setShadow(offset: .zero, blur: rect.width * 0.2, color: base.uiColor.cgColor)
        stroke(shape, base, width: rect.width * 0.09, cg: cg)
        stroke(shape, base, width: rect.width * 0.09, cg: cg)
        cg.restoreGState()
        stroke(shape, base.lighter(0.6), width: rect.width * 0.035, cg: cg)
    }

    // MARK: Helpers

    static func rounded(_ rect: CGRect, radius: CGFloat) -> CGPath {
        UIBezierPath(roundedRect: rect, cornerRadius: radius).cgPath
    }

    static func stroke(_ path: CGPath, _ color: RGB, width: CGFloat, cg: CGContext) {
        cg.setStrokeColor(color.uiColor.cgColor)
        cg.setLineWidth(width)
        cg.addPath(path)
        cg.strokePath()
    }

    static func gradient(from top: RGB, to bottom: RGB, in rect: CGRect, cg: CGContext) {
        let colors = [top.uiColor.cgColor, bottom.uiColor.cgColor] as CFArray
        let space = CGColorSpaceCreateDeviceRGB()
        guard let gradient = CGGradient(colorsSpace: space, colors: colors, locations: [0, 1]) else { return }
        let start = CGPoint(x: rect.midX, y: rect.minY)
        let end = CGPoint(x: rect.midX, y: rect.maxY)
        cg.drawLinearGradient(gradient, start: start, end: end, options: [])
    }

    /// The soft white ellipse at the top-left of a jelly block.
    private static func gloss(in rect: CGRect, cg: CGContext) {
        let white = Theme.white.uiColor
        let colors = [white.withAlphaComponent(0.38).cgColor, white.withAlphaComponent(0).cgColor] as CFArray
        let space = CGColorSpaceCreateDeviceRGB()
        guard let gradient = CGGradient(colorsSpace: space, colors: colors, locations: [0.35, 1]) else { return }
        cg.saveGState()
        cg.translateBy(x: rect.minX + rect.width * 0.34, y: rect.minY + rect.height * 0.24)
        cg.scaleBy(x: 1, y: 0.58)
        let radius = rect.width * 0.32
        cg.drawRadialGradient(
            gradient,
            startCenter: .zero,
            startRadius: 0,
            endCenter: .zero,
            endRadius: radius,
            options: []
        )
        cg.restoreGState()
    }

    private static func polygon(_ points: [CGPoint], _ color: RGB, cg: CGContext) {
        cg.addLines(between: points)
        cg.closePath()
        cg.setFillColor(color.uiColor.cgColor)
        cg.fillPath()
    }
}
