import SwiftUI

/// The sunset gradient with a few soft circles drifting slowly.
struct SunsetBackground: View {
    var isStill = false

    var body: some View {
        ZStack {
            Theme.sunset
            Drifter(size: 260, start: CGPoint(x: 0.1, y: 0.16), drift: CGSize(width: 46, height: 30), seconds: 13, isStill: isStill)
            Drifter(size: 180, start: CGPoint(x: 0.92, y: 0.34), drift: CGSize(width: -40, height: 44), seconds: 11, isStill: isStill)
            Drifter(size: 320, start: CGPoint(x: 0.82, y: 0.8), drift: CGSize(width: -52, height: -36), seconds: 16, isStill: isStill)
            Drifter(size: 150, start: CGPoint(x: 0.14, y: 0.72), drift: CGSize(width: 34, height: -42), seconds: 9, isStill: isStill)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

private struct Drifter: View {
    let size: CGFloat
    let start: CGPoint
    let drift: CGSize
    let seconds: Double
    let isStill: Bool

    @State private var isAway = false

    var body: some View {
        GeometryReader { proxy in
            Circle()
                .fill(fill)
                .frame(width: size, height: size)
                .offset(isAway && !isStill ? drift : .zero)
                .animation(isStill ? nil : loop, value: isAway)
                .position(x: proxy.size.width * start.x, y: proxy.size.height * start.y)
        }
        .onAppear { isAway = true }
    }

    private var loop: Animation {
        .easeInOut(duration: seconds).repeatForever(autoreverses: true)
    }

    private var fill: RadialGradient {
        let white = Theme.white.color
        return RadialGradient(
            colors: [white.opacity(0.08), white.opacity(0.08), white.opacity(0)],
            center: .center,
            startRadius: 0,
            endRadius: size / 2
        )
    }
}
