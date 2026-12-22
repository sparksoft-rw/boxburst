import SwiftUI

/// The empty band under the tray (y 735-805), kept free for a remix.
///
/// Put buttons in the HStack. For example, a solve button:
///
///     TapButton {
///         guard let plan = Engine.solve(store.board, store.tray) else { return }
///         Task { await store.autoplay(plan) }
///     } label: { Text("💡 Solve").font(Theme.font(18)) }
struct PowerUpBar: View {
    let store: GameStore

    var body: some View {
        HStack(spacing: 12) {
        }
        .frame(width: Layout.powerUps.width, height: Layout.powerUps.height)
        .position(x: Layout.powerUps.midX, y: Layout.powerUps.midY)
    }
}
