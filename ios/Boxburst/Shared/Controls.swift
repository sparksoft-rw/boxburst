import SwiftUI

/// Shrinks a little while pressed.
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

/// A button with a haptic tap and a pressed state.
struct TapButton<Label: View>: View {
    let action: () -> Void
    @ViewBuilder var label: Label

    var body: some View {
        Button {
            Haptics.shared.tap()
            action()
        } label: {
            label
        }
        .buttonStyle(PressableStyle())
    }
}

/// The big white capsule with plum text.
struct WhiteCapsule: View {
    let title: String
    let action: () -> Void

    var body: some View {
        TapButton(action: action) {
            Text(title)
                .font(Theme.font(24))
                .foregroundStyle(Theme.plum.color)
                .frame(width: 236, height: 62)
                .background(Theme.white.color, in: Capsule())
                .shadow(color: Theme.plum.color.opacity(0.35), radius: 10, y: 5)
        }
    }
}

/// White text on see-through plum, for quieter actions.
struct QuietButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        TapButton(action: action) {
            Text(title)
                .font(Theme.font(19))
                .foregroundStyle(Theme.white.color)
                .frame(width: 150, height: 48)
                .contentShape(Rectangle())
        }
    }
}

struct RoundButton: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        TapButton(action: action) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .black))
                .foregroundStyle(Theme.white.color)
                .frame(width: 58, height: 58)
                .background(Theme.plum.color.opacity(0.4), in: Circle())
        }
        .accessibilityLabel(title)
    }
}

/// The gold trophy and the best score.
struct BestBadge: View {
    let best: Int
    var size: CGFloat = 22

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: "trophy.fill")
                .foregroundStyle(Theme.gold.color)
            Text(best, format: .number)
                .foregroundStyle(Theme.white.color)
                .contentTransition(.numericText(value: Double(best)))
        }
        .font(Theme.font(size))
        .plumShadow()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(Copy.best) \(best)")
    }
}
