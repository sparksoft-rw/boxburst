import SpriteKit
import SwiftUI

/// Hosts the SpriteKit scene, see-through and at 60 fps. It never takes touches itself.
struct BoardView: UIViewRepresentable {
    let scene: GameScene
    let isPaused: Bool

    func makeUIView(context: Context) -> SKView {
        let view = SKView(frame: CGRect(origin: .zero, size: Layout.canvas))
        view.allowsTransparency = true
        view.backgroundColor = .clear
        view.preferredFramesPerSecond = 60
        view.ignoresSiblingOrder = true
        view.isUserInteractionEnabled = false
        view.presentScene(scene)
        view.isPaused = isPaused
        return view
    }

    func updateUIView(_ view: SKView, context: Context) {
        view.isPaused = isPaused
    }
}

/// Turns touches on the tray into drags.
struct TrayTouchArea: View {
    let store: GameStore
    let scene: GameScene

    /// Resets by itself when the system cancels the touch.
    @GestureState private var isTouching = false
    @State private var isDragging = false

    var body: some View {
        Color.clear
            .frame(width: Layout.trayTouch.width, height: Layout.trayTouch.height)
            .contentShape(Rectangle())
            .gesture(drag)
            .position(x: Layout.trayTouch.midX, y: Layout.trayTouch.midY)
            .onChange(of: isTouching) { _, isDown in
                if !isDown { cancelIfNeeded() }
            }
            .accessibilityHidden(true)
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named(DesignSpace.name))
            .updating($isTouching) { _, state, _ in state = true }
            .onChanged { value in
                guard !store.isInputLocked else { return }
                if isDragging {
                    scene.moveDrag(to: value.location)
                } else {
                    let slot = Layout.nearestSlot(to: value.startLocation)
                    isDragging = scene.beginDrag(slot: slot, at: value.location)
                }
            }
            .onEnded { value in
                guard isDragging else { return }
                isDragging = false
                guard !store.isInputLocked else { return }
                scene.moveDrag(to: value.location)
                scene.endDrag()
            }
    }

    private func cancelIfNeeded() {
        guard isDragging else { return }
        // onEnded runs in the same turn for a normal lift; wait for it before cancelling.
        Task { @MainActor in
            guard isDragging, !isTouching else { return }
            isDragging = false
            if !store.isInputLocked { scene.cancelDrag() }
        }
    }
}
