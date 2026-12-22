import CoreText
import UIKit

/// Draws chunky outlined lettering as an image: the logo, praise words, capsules and pops.
enum TextPainter {
    struct Style {
        var size: CGFloat
        var outline: RGB
        var outlineWidth: CGFloat
        /// One colour per letter, repeating. Used by the logo.
        var fills: [RGB] = [Theme.white]
        var kerning: CGFloat = 0
        /// Shrinks or grows the finished word to exactly this width.
        var fitWidth: CGFloat?
    }

    struct Lettering {
        let glyphs: [CGPath]
        let bounds: CGRect
    }

    static func lettering(_ text: String, size: CGFloat, kerning: CGFloat) -> Lettering {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: Theme.uiFont(size),
            .kern: kerning
        ]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes))
        let runs = CTLineGetGlyphRuns(line) as? [CTRun] ?? []
        var paths: [CGPath] = []
        var bounds = CGRect.null
        for run in runs {
            for path in glyphPaths(in: run) {
                paths.append(path)
                bounds = bounds.union(path.boundingBoxOfPath)
            }
        }
        return Lettering(glyphs: paths, bounds: bounds.isNull ? .zero : bounds)
    }

    private static func glyphPaths(in run: CTRun) -> [CGPath] {
        let count = CTRunGetGlyphCount(run)
        guard count > 0 else { return [] }
        var glyphs = [CGGlyph](repeating: 0, count: count)
        var positions = [CGPoint](repeating: .zero, count: count)
        let everything = CFRange(location: 0, length: 0)
        CTRunGetGlyphs(run, everything, &glyphs)
        CTRunGetPositions(run, everything, &positions)
        let attributes = CTRunGetAttributes(run) as NSDictionary
        guard let font = attributes[NSAttributedString.Key.font] as? UIFont else { return [] }
        var paths: [CGPath] = []
        for index in 0..<count {
            // Text is y-up, images are y-down: flip each glyph.
            var flip = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: positions[index].x, ty: 0)
            let path = CTFontCreatePathForGlyph(font as CTFont, glyphs[index], &flip)
            if let path, !path.isEmpty { paths.append(path) }
        }
        return paths
    }

    static func image(_ text: String, style: Style) -> UIImage {
        var size = style.size
        var letters = lettering(text, size: size, kerning: style.kerning)
        if let width = style.fitWidth, letters.bounds.width > 0 {
            size *= (width - style.outlineWidth * 2) / letters.bounds.width
            letters = lettering(text, size: size, kerning: style.kerning)
        }
        let margin = style.outlineWidth + 2
        let canvas = letters.bounds.insetBy(dx: -margin, dy: -margin)
        return UIGraphicsImageRenderer(size: canvas.size).image { context in
            let cg = context.cgContext
            cg.translateBy(x: -canvas.minX, y: -canvas.minY)
            draw(letters, style: style, in: cg)
        }
    }

    /// Outlines first, then fills, so no letter's outline covers its neighbour.
    static func draw(_ letters: Lettering, style: Style, in cg: CGContext) {
        cg.setLineJoin(.round)
        cg.setLineWidth(style.outlineWidth * 2)
        cg.setStrokeColor(style.outline.uiColor.cgColor)
        for glyph in letters.glyphs {
            cg.addPath(glyph)
            cg.strokePath()
        }
        for (index, glyph) in letters.glyphs.enumerated() {
            let fill = style.fills[index % style.fills.count]
            cg.setFillColor(fill.uiColor.cgColor)
            cg.addPath(glyph)
            cg.fillPath()
        }
    }

    /// White lettering on a coloured capsule ("COMBO x2", "+300").
    static func capsule(_ text: String, size: CGFloat, fill: RGB, ink: RGB) -> UIImage {
        let letters = lettering(text, size: size, kerning: 0.5)
        let height = size * 1.55
        let width = letters.bounds.width + size * 1.4
        let rect = CGRect(x: 0, y: 0, width: width, height: height)
        return UIGraphicsImageRenderer(size: rect.size).image { context in
            let cg = context.cgContext
            fill.uiColor.setFill()
            UIBezierPath(roundedRect: rect, cornerRadius: height / 2).fill()
            cg.translateBy(x: rect.midX - letters.bounds.midX, y: rect.midY - letters.bounds.midY)
            cg.setFillColor(ink.uiColor.cgColor)
            for glyph in letters.glyphs {
                cg.addPath(glyph)
                cg.fillPath()
            }
        }
    }
}
