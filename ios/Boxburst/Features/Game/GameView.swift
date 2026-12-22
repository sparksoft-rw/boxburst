import SwiftUI

/// The game screen. From back to front: HUD, SpriteKit board, touch area, end cards.
struct GameView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            DesignCanvas {
                GameHUD()
                PowerUpBar(store: model.store)
            }
            BoardView(scene: model.scene, isPaused: model.screen != .game)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            DesignCanvas { TrayTouchArea(store: model.store, scene: model.scene) }
            EndCardLayer()
        }
        .ignoresSafeArea()
    }
}
