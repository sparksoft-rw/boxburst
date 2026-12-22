import SwiftUI

/// The winding path of levels.
struct JourneyView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 0) {
            JourneyHeader { model.goHome() }
                .zIndex(1)
            ScrollView {
                JourneyPath(completed: model.store.completedLevels) { id in
                    model.play(level: id)
                }
                .padding(.bottom, 60)
            }
            .scrollIndicators(.hidden)
        }
        .ignoresSafeArea()
    }
}

/// A solid band the path scrolls under. The left corner stays free for HOOK MODE.
private struct JourneyHeader: View {
    let home: () -> Void

    var body: some View {
        VStack(spacing: 2) {
            Text(Copy.journey)
                .font(Theme.font(34))
            Text(Copy.journeySubtitle)
                .font(Theme.font(15, .bold))
                .opacity(0.9)
        }
        .foregroundStyle(Theme.white.color)
        .plumShadow()
        .frame(maxWidth: .infinity)
        .padding(.top, 70)
        .padding(.bottom, 14)
        .overlay(alignment: .topTrailing) {
            TapButton(action: home) {
                Image(systemName: "house.fill")
                    .font(.system(size: 20, weight: .black))
                    .foregroundStyle(Theme.white.color)
                    .frame(width: 44, height: 44)
                    .background(Theme.plum.color.opacity(0.3), in: Circle())
            }
            .accessibilityLabel(Copy.home)
            .padding(.top, 68)
            .padding(.trailing, 18)
        }
        .background(Theme.sunsetTop.color)
    }
}

private struct JourneyPath: View {
    let completed: Int
    let play: (Int) -> Void

    private let spacing: CGFloat = 112
    private let top: CGFloat = 74

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            ZStack {
                TrailShape(points: points(width))
                    .stroke(Theme.white.color.opacity(0.35), style: trail)
                ForEach(1...Levels.pathLength, id: \.self) { id in
                    LevelNode(id: id, state: state(of: id)) { play(id) }
                        .position(point(id, width))
                }
            }
        }
        .frame(height: top * 2 + spacing * CGFloat(Levels.pathLength - 1))
    }

    private var trail: StrokeStyle {
        StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round, dash: [2, 20])
    }

    private func points(_ width: CGFloat) -> [CGPoint] {
        (1...Levels.pathLength).map { point($0, width) }
    }

    private func point(_ id: Int, _ width: CGFloat) -> CGPoint {
        let step = CGFloat(id - 1)
        let swing = sin(step * 0.95) * width * 0.27
        return CGPoint(x: width / 2 + swing, y: top + step * spacing)
    }

    private func state(of id: Int) -> LevelNode.Status {
        if id <= completed { return .done }
        if id == completed + 1 && Levels.level(id) != nil { return .current }
        return .locked
    }
}

/// A smooth line through the level nodes.
private struct TrailShape: Shape {
    let points: [CGPoint]

    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)
        var last = first
        for point in points.dropFirst() {
            let middle = (last.y + point.y) / 2
            path.addCurve(
                to: point,
                control1: CGPoint(x: last.x, y: middle),
                control2: CGPoint(x: point.x, y: middle)
            )
            last = point
        }
        return path
    }
}

private struct LevelNode: View {
    enum Status {
        case done
        case current
        case locked
    }

    let id: Int
    let state: Status
    let play: () -> Void

    @State private var isPulsing = false

    var body: some View {
        TapButton(action: play) {
            ZStack {
                if state == .current { pulse }
                Circle()
                    .fill(fill)
                    .frame(width: 64, height: 64)
                    .shadow(color: Theme.plum.color.opacity(0.35), radius: 6, y: 4)
                face
                if state == .done { stars.offset(y: 40) }
            }
        }
        .disabled(state == .locked)
        .accessibilityLabel(Copy.level(id))
    }

    private var fill: Color {
        switch state {
        case .done: Theme.gold.color
        case .current: Theme.white.color
        case .locked: Theme.plum.color
        }
    }

    @ViewBuilder
    private var face: some View {
        if state == .locked {
            Image(systemName: "lock.fill")
                .font(.system(size: 22, weight: .black))
                .foregroundStyle(Theme.white.color.opacity(0.55))
        } else {
            Text("\(id)")
                .font(Theme.font(28))
                .foregroundStyle(Theme.plum.color)
        }
    }

    private var pulse: some View {
        Circle()
            .fill(Theme.white.color.opacity(0.35))
            .frame(width: 64, height: 64)
            .scaleEffect(isPulsing ? 1.5 : 1.05)
            .opacity(isPulsing ? 0.2 : 1)
            .onAppear {
                withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) { isPulsing = true }
            }
    }

    private var stars: some View {
        HStack(spacing: 1) {
            ForEach(0..<3, id: \.self) { index in
                Image(systemName: "star.fill")
                    .font(.system(size: 17, weight: .black))
                    .offset(y: index == 1 ? 3 : 0)
            }
        }
        .foregroundStyle(Theme.gold.color)
        .plumShadow(2)
    }
}
