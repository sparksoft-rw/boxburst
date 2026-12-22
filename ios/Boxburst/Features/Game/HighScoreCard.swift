import SwiftUI

/// "New High Score!": the trophy bounces in over light rays, huge gold numerals, confetti.
struct HighScoreCard: View {
    let score: Int
    let isCalm: Bool
    let playAgain: () -> Void
    let home: () -> Void

    @State private var hasTrophy = false

    var body: some View {
        ZStack {
            DesignCanvas {
                if !isCalm {
                    LightRays()
                        .frame(width: 760, height: 760)
                        .position(x: 201, y: 270)
                        .allowsHitTesting(false)
                }
                trophy
                title
                numerals
                buttons
            }
            if !isCalm {
                ConfettiView()
                    .allowsHitTesting(false)
            }
        }
        .onAppear {
            withAnimation(.spring(duration: 0.34, bounce: 0.55).delay(0.08)) { hasTrophy = true }
            Haptics.shared.burst(lines: 3)
        }
    }

    private var trophy: some View {
        Image(systemName: "trophy.fill")
            .font(.system(size: 132, weight: .black))
            .foregroundStyle(Theme.goldFill)
            .shadow(color: Theme.plum.color.opacity(0.5), radius: 12, y: 8)
            .scaleEffect(hasTrophy ? 1 : 0.1)
            .offset(y: hasTrophy ? 0 : -120)
            .position(x: 201, y: 270)
            .accessibilityHidden(true)
    }

    private var title: some View {
        Text(Copy.newHighScore)
            .font(Theme.font(36))
            .foregroundStyle(Theme.white.color)
            .plumShadow(6)
            .position(x: 201, y: 404)
    }

    private var numerals: some View {
        Text(score, format: .number)
            .font(Theme.font(96))
            .minimumScaleFactor(0.5)
            .lineLimit(1)
            .foregroundStyle(Theme.goldFill)
            .shadow(color: Theme.plum.color.opacity(0.6), radius: 0, y: 4)
            .frame(width: 370)
            .position(x: 201, y: 490)
    }

    private var buttons: some View {
        VStack(spacing: 8) {
            WhiteCapsule(title: Copy.playAgain, action: playAgain)
            QuietButton(title: Copy.home, action: home)
        }
        .position(x: 201, y: 640)
    }
}

/// Slowly turning white rays that fade toward their tips.
private struct LightRays: View {
    @State private var isTurned = false

    var body: some View {
        RayShape()
            .fill(fade)
            .rotationEffect(.degrees(isTurned ? 360 : 0))
            .onAppear {
                withAnimation(.linear(duration: 40).repeatForever(autoreverses: false)) { isTurned = true }
            }
    }

    private var fade: RadialGradient {
        let white = Theme.white.color
        return RadialGradient(
            colors: [white.opacity(0.42), white.opacity(0)],
            center: .center,
            startRadius: 30,
            endRadius: 370
        )
    }
}

private struct RayShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = rect.width / 2
        let count = 14
        let width = Double.pi / Double(count)
        for index in 0..<count {
            let angle = Double(index) * 2 * width
            path.move(to: center)
            path.addLine(to: tip(center, radius, angle - width / 2))
            path.addLine(to: tip(center, radius, angle + width / 2))
            path.closeSubpath()
        }
        return path
    }

    nonisolated private func tip(_ center: CGPoint, _ radius: CGFloat, _ angle: Double) -> CGPoint {
        CGPoint(x: center.x + radius * CGFloat(cos(angle)), y: center.y + radius * CGFloat(sin(angle)))
    }
}

/// Three seconds of falling paper. The same every time.
private struct ConfettiView: View {
    private static let count = 70
    @State private var start = Date()

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSince(start)
                for index in 0..<Self.count {
                    draw(index, at: time, in: context, size: size)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func draw(_ index: Int, at time: Double, in context: GraphicsContext, size: CGSize) {
        let delay = Double(Motion.scatter(index, 1, 1)) * 0.9
        let age = time - delay
        guard age > 0, age < 3.4 else { return }
        let speed = 260 + Motion.scatter(index, 2, 1) * 220
        let sway = CGFloat(sin(age * 3 + Double(index))) * 18
        let x = Motion.scatter(index, 3, 1) * size.width + sway
        let y = -20 + CGFloat(age) * speed
        let colors = BlockColor.allCases
        let tone = Theme.block(colors[index % colors.count])
        var piece = context
        piece.translateBy(x: x, y: y)
        piece.rotate(by: .radians(age * 4 + Double(index)))
        let flutter = 0.35 + 0.65 * abs(CGFloat(cos(age * 6 + Double(index))))
        let rect = CGRect(x: -5, y: -7 * flutter, width: 10, height: 14 * flutter)
        piece.fill(Path(roundedRect: rect, cornerRadius: 2.5), with: .color(tone.color))
    }
}
