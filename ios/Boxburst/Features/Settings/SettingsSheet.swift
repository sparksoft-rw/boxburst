import SwiftUI

struct SettingsSheet: View {
    @Environment(AppModel.self) private var model
    @State private var hasReset = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingToggle(title: Copy.haptics, icon: "hand.tap.fill", isOn: haptics)
            SettingToggle(title: Copy.reduceEffects, icon: "sparkles", isOn: reduceEffects)
            Text(Copy.howToPlay)
                .font(Theme.font(18))
                .foregroundStyle(Theme.white.color)
                .padding(.top, 4)
            HStack(alignment: .top, spacing: 10) {
                ForEach(Copy.tips) { TipCard(tip: $0) }
            }
            .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                if model.screen == .game {
                    SettingButton(title: Copy.backHome, icon: "house.fill") { model.goHome() }
                }
                SettingButton(title: resetTitle, icon: "trophy.fill") {
                    model.store.resetBest()
                    hasReset = true
                }
                .disabled(hasReset)
            }
            .padding(.top, 4)
        }
    }

    private var resetTitle: String {
        hasReset ? Copy.resetBestDone : Copy.resetBest
    }

    private var haptics: Binding<Bool> {
        Binding(get: { model.isHapticsOn }, set: { model.setHaptics($0) })
    }

    private var reduceEffects: Binding<Bool> {
        Binding(get: { model.reduceEffects }, set: { model.setReduceEffects($0) })
    }
}

private struct SettingToggle: View {
    let title: String
    let icon: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            Label(title, systemImage: icon)
                .font(Theme.font(18))
                .foregroundStyle(Theme.white.color)
        }
        .tint(Theme.pink.color)
        .padding(.horizontal, 16)
        .frame(height: 58)
        .background(Theme.white.color.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
        .onChange(of: isOn) { Haptics.shared.tap() }
    }
}

private struct TipCard: View {
    let tip: Copy.Tip

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: tip.icon)
                .font(.system(size: 24, weight: .black))
                .foregroundStyle(Theme.gold.color)
                .frame(height: 30)
            Text(tip.title)
                .font(Theme.font(16))
            Text(tip.text)
                .font(Theme.font(12, .semibold))
                .opacity(0.75)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Theme.white.color)
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Theme.white.color.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct SettingButton: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        TapButton(action: action) {
            Label(title, systemImage: icon)
                .font(Theme.font(15))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(Theme.white.color)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Theme.white.color.opacity(0.14), in: Capsule())
        }
    }
}
