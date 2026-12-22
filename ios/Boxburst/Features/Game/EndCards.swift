import SwiftUI

/// Shows the card for the way the game ended.
struct EndCardLayer: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            if let card = model.store.endCard {
                Dimmer()
                content(card)
                    .transition(.scale(scale: 0.8).combined(with: .opacity))
            }
        }
        .animation(.snappy(duration: 0.3), value: model.store.endCard)
    }

    @ViewBuilder
    private func content(_ card: GameStore.EndCard) -> some View {
        switch card {
        case .gameOver:
            GameOverCard(score: model.store.score, best: model.store.best, playAgain: again, home: model.goHome)
        case .newHighScore:
            HighScoreCard(score: model.store.score, isCalm: model.reduceEffects, playAgain: again, home: model.goHome)
        case .levelComplete:
            LevelCompleteCard(next: model.playNextLevel, journey: model.openJourney)
        case .levelFailed:
            LevelFailedCard(retry: again, journey: model.openJourney)
        }
    }

    private func again() {
        model.store.playAgain()
    }
}

/// The plum panel every card sits on.
private struct CardPanel<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 20) { content }
            .padding(.vertical, 32)
            .frame(width: 312)
            .background(Theme.plum.color, in: RoundedRectangle(cornerRadius: 32))
            .overlay {
                RoundedRectangle(cornerRadius: 32)
                    .strokeBorder(Theme.boardGlow.color, lineWidth: 2)
            }
            .shadow(color: Theme.black.color.opacity(0.35), radius: 24, y: 12)
    }
}

private struct CardTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.font(30))
            .foregroundStyle(Theme.white.color)
            .multilineTextAlignment(.center)
    }
}

private struct GameOverCard: View {
    let score: Int
    let best: Int
    let playAgain: () -> Void
    let home: () -> Void

    var body: some View {
        CardPanel {
            CardTitle(text: Copy.noMoves)
            VStack(spacing: 2) {
                Text(Copy.score)
                    .font(Theme.font(17, .bold))
                    .opacity(0.7)
                Text(score, format: .number)
                    .font(Theme.font(56))
            }
            .foregroundStyle(Theme.white.color)
            HStack(spacing: 8) {
                Text(Copy.best)
                    .font(Theme.font(20, .bold))
                    .foregroundStyle(Theme.white.color.opacity(0.7))
                BestBadge(best: best)
            }
            VStack(spacing: 6) {
                WhiteCapsule(title: Copy.playAgain, action: playAgain)
                QuietButton(title: Copy.home, action: home)
            }
        }
    }
}

private struct LevelCompleteCard: View {
    let next: () -> Void
    let journey: () -> Void

    @State private var shown = 0

    var body: some View {
        CardPanel {
            CardTitle(text: Copy.levelComplete)
            HStack(spacing: 10) {
                ForEach(0..<3, id: \.self) { index in
                    Image(systemName: "star.fill")
                        .font(.system(size: index == 1 ? 64 : 50, weight: .black))
                        .foregroundStyle(Theme.goldFill)
                        .offset(y: index == 1 ? -8 : 4)
                        .scaleEffect(index < shown ? 1 : 0.01)
                }
            }
            .frame(height: 90)
            VStack(spacing: 6) {
                WhiteCapsule(title: Copy.next, action: next)
                QuietButton(title: Copy.journey, action: journey)
            }
        }
        .task { await popStars() }
    }

    private func popStars() async {
        for index in 1...3 {
            try? await Task.sleep(for: .seconds(0.18))
            withAnimation(.spring(duration: 0.32, bounce: 0.5)) { shown = index }
            Haptics.shared.tap()
        }
    }
}

private struct LevelFailedCard: View {
    let retry: () -> Void
    let journey: () -> Void

    var body: some View {
        CardPanel {
            CardTitle(text: Copy.noMoves)
            VStack(spacing: 6) {
                WhiteCapsule(title: Copy.retry, action: retry)
                QuietButton(title: Copy.journey, action: journey)
            }
        }
    }
}
