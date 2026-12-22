import SwiftUI

/// Trophy and best, the score (or the level's goals), and the gear.
struct GameHUD: View {
    @Environment(AppModel.self) private var model

    private var store: GameStore { model.store }

    var body: some View {
        ZStack {
            if store.endCard == nil {
                best
                if store.isJourney {
                    levelTitle
                    goals
                } else {
                    ScoreView(score: store.score) { model.resetToLaunch() }
                }
            }
            GearButton(
                tap: { model.sheet = .settings },
                longPress: { store.filmHighScore() }
            )
            .position(x: 362, y: Layout.hudY)
        }
    }

    private var best: some View {
        BestBadge(best: store.best)
            .fixedSize()
            .frame(width: 362, alignment: .leading)
            .position(x: 201, y: Layout.hudY)
            .allowsHitTesting(false)
    }

    private var levelTitle: some View {
        Text(levelName)
            .font(Theme.font(24))
            .foregroundStyle(Theme.white.color)
            .plumShadow()
            .position(x: 201, y: 138)
    }

    private var goals: some View {
        ForEach(Array(store.goals.enumerated()), id: \.element.id) { index, goal in
            GoalCounter(goal: goal)
                .position(Layout.goal(index, of: store.goals.count))
        }
    }

    private var levelName: String {
        guard case .journey(let id) = store.mode else { return "" }
        return Copy.level(id)
    }
}

/// The current score. Filming: long-press to reset everything to launch.
private struct ScoreView: View {
    let score: Int
    let longPress: () -> Void

    var body: some View {
        Text(score, format: .number)
            .font(Theme.font(58))
            .foregroundStyle(Theme.white.color)
            .contentTransition(.numericText(value: Double(score)))
            .animation(.snappy(duration: 0.34), value: score)
            .plumShadow(6)
            .frame(minWidth: 120)
            .contentShape(Rectangle())
            .onLongPressGesture(minimumDuration: 0.7) {
                Haptics.shared.tap()
                longPress()
            }
            .accessibilityLabel("\(Copy.score) \(score)")
            .position(x: 201, y: Layout.scoreY)
    }
}

/// Opens Settings. Filming: long-press to jump to a new high score.
private struct GearButton: View {
    let tap: () -> Void
    let longPress: () -> Void

    @State private var isPressed = false

    var body: some View {
        Image(systemName: "gearshape.fill")
            .font(.system(size: 28, weight: .black))
            .foregroundStyle(Theme.white.color.opacity(0.85))
            .plumShadow()
            .frame(width: 52, height: 52)
            .contentShape(Rectangle())
            .scaleEffect(isPressed ? 0.88 : 1)
            .animation(.snappy(duration: 0.15), value: isPressed)
            .onTapGesture {
                Haptics.shared.tap()
                tap()
            }
            .onLongPressGesture(minimumDuration: 0.7) {
                Haptics.shared.tap()
                longPress()
            } onPressingChanged: { isDown in
                isPressed = isDown
            }
            .accessibilityLabel(Copy.settings)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { tap() }
    }
}

/// An item and how many are left. Items fly to the icon when their line bursts.
private struct GoalCounter: View {
    let goal: Goal

    var body: some View {
        ZStack {
            Capsule()
                .fill(Theme.plum.color.opacity(0.4))
                .frame(width: 112, height: 54)
            Image(uiImage: ItemPainter.image(goal.item, side: 36))
                .offset(x: Layout.goalIconOffset)
            label
                .offset(x: 24)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(Copy.item(goal.item)) \(goal.left)")
    }

    @ViewBuilder
    private var label: some View {
        if goal.left == 0 {
            Image(systemName: "checkmark")
                .font(.system(size: 24, weight: .black))
                .foregroundStyle(Theme.white.color)
        } else {
            Text(goal.left, format: .number)
                .font(Theme.font(28))
                .foregroundStyle(Theme.white.color)
                .contentTransition(.numericText(value: Double(goal.left)))
                .animation(.snappy(duration: 0.25), value: goal.left)
        }
    }
}
