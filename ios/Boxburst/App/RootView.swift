import SwiftUI

/// Background, the current screen, sheets, and the HOOK MODE button on top of it all.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            SunsetBackground(isStill: model.reduceEffects)
            // Always mounted, so the board is warm before the first drop.
            GameView()
                .opacity(model.screen == .game ? 1 : 0)
                .allowsHitTesting(model.screen == .game)
                .accessibilityHidden(model.screen != .game)
            screen
            sheet
            HookButton()
        }
        .ignoresSafeArea()
    }

    @ViewBuilder
    private var screen: some View {
        switch model.screen {
        case .home: HomeView()
        case .journey: JourneyView()
        case .game: EmptyView()
        }
    }

    private var sheet: some View {
        ZStack {
            if model.sheet != nil {
                Dimmer(action: close)
            }
            switch model.sheet {
            case .skins:
                SheetPanel(title: Copy.skins, close: close) { SkinsSheet() }
            case .settings:
                SheetPanel(title: Copy.settings, close: close) { SettingsSheet() }
            case nil:
                EmptyView()
            }
        }
        .animation(.snappy(duration: 0.28), value: model.sheet)
    }

    private func close() {
        model.sheet = nil
    }
}

/// The invisible 44x44 pt button over the trophy, above every sheet and card.
private struct HookButton: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        DesignCanvas {
            Color.clear
                .frame(width: Layout.hookButton.width, height: Layout.hookButton.height)
                .contentShape(Rectangle())
                .onTapGesture { model.runHook() }
                .position(x: Layout.hookButton.midX, y: Layout.hookButton.midY)
                .accessibilityHidden(true)
        }
    }
}
