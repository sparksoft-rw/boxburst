import SwiftUI

struct HomeView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        DesignCanvas {
            BrandLogo(width: 300)
                .position(x: 201, y: 240)
            BestBadge(best: model.store.best, size: 26)
                .position(x: 201, y: 372)
            PlayButton { model.playEndless() }
                .position(x: 201, y: 508)
            JourneyCapsule(level: currentLevel) { model.openJourney() }
                .position(x: 201, y: 654)
            RoundButton(icon: "paintpalette.fill", title: Copy.skins) { model.sheet = .skins }
                .position(x: 54, y: 796)
            RoundButton(icon: "gearshape.fill", title: Copy.settings) { model.sheet = .settings }
                .position(x: 348, y: 796)
        }
    }

    private var currentLevel: Int {
        min(model.store.completedLevels + 1, Levels.all.count)
    }
}

/// The big round button that starts Endless, with a soft pulse.
private struct PlayButton: View {
    let action: () -> Void

    @State private var isPulsing = false

    var body: some View {
        TapButton(action: action) {
            ZStack {
                Circle()
                    .fill(Theme.white.color.opacity(0.28))
                    .frame(width: 120, height: 120)
                    .scaleEffect(isPulsing ? 1.24 : 1.02)
                    .opacity(isPulsing ? 0.35 : 1)
                Circle()
                    .fill(Theme.white.color)
                    .frame(width: 120, height: 120)
                    .shadow(color: Theme.plum.color.opacity(0.35), radius: 14, y: 8)
                Image(systemName: "play.fill")
                    .font(.system(size: 50, weight: .black))
                    .foregroundStyle(Theme.plum.color)
                    .offset(x: 4)
            }
        }
        .accessibilityLabel(Copy.play)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
    }
}

private struct JourneyCapsule: View {
    let level: Int
    let action: () -> Void

    var body: some View {
        TapButton(action: action) {
            VStack(spacing: 1) {
                Text(Copy.journey)
                    .font(Theme.font(23))
                Text(Copy.level(level))
                    .font(Theme.font(14, .bold))
                    .opacity(0.8)
            }
            .foregroundStyle(Theme.white.color)
            .frame(width: 206, height: 68)
            .background(Theme.plum.color.opacity(0.4), in: Capsule())
        }
    }
}
