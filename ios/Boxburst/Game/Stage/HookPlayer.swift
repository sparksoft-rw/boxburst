import SpriteKit

/// Plays a `HookScript` on the frame clock through the real drag and drop code.
/// Each step starts at a fixed time from the tap, so a run is the same every time.
@MainActor
final class HookPlayer {
    private struct Beat {
        let step: HookStep
        let start: Double
    }

    private unowned let scene: GameScene
    private let beats: [Beat]
    private var index = 0
    private var hasBegun = false
    private var startTime: TimeInterval?
    private var from = CGPoint.zero
    private var point = CGPoint.zero
    private var slot = 0
    private var isDotVisible = false

    init(scene: GameScene, steps: [HookStep]) {
        self.scene = scene
        var time = 0.0
        var beats: [Beat] = []
        for step in steps {
            beats.append(Beat(step: step, start: time))
            time += step.seconds
        }
        self.beats = beats
    }

    func tick(_ now: TimeInterval) {
        let start = startTime ?? now
        startTime = start
        let elapsed = now - start
        while index < beats.count {
            let beat = beats[index]
            // A hair of tolerance, so rounding never costs a frame.
            guard elapsed >= beat.start - 0.0005 else { return }
            if !hasBegun {
                begin(beat.step)
                hasBegun = true
            }
            let length = beat.step.seconds
            let progress = length > 0 ? min(1, max(0, (elapsed - beat.start) / length)) : 1
            advance(beat.step, progress)
            guard progress >= 1 else { return }
            index += 1
            hasBegun = false
        }
        let store = scene.store
        store.finishScript()
        scene.hook = nil
    }

    private func begin(_ step: HookStep) {
        from = point
        switch step {
        case .pickUp:
            scene.beginDrag(slot: slot, at: point)
        case .drop:
            scene.endDrag()
        case .hideDot:
            hideDot()
        case .deal(let pieces):
            scene.store.deal(pieces)
        case .dotTo(let newSlot, let seconds):
            slot = newSlot
            if !isDotVisible { landDot(on: newSlot, seconds: seconds) }
        case .dragTo, .wait:
            break
        }
    }

    private func advance(_ step: HookStep, _ progress: Double) {
        let amount = Motion.easeInOut(progress)
        switch step {
        case .dotTo(let slot, _):
            moveDot(to: Motion.between(from, Layout.slot(slot), amount))
        case .dragTo(let placement, _):
            guard let piece = scene.drag?.node.piece else { return }
            moveDot(to: Motion.between(from, Layout.finger(for: piece, at: placement), amount))
            scene.moveDrag(to: point)
        case .pickUp, .drop, .hideDot, .wait, .deal:
            break
        }
    }

    // MARK: The touch dot

    private func landDot(on slot: Int, seconds: Double) {
        isDotVisible = true
        point = Layout.slot(slot)
        from = point
        scene.dot.removeAllActions()
        scene.dot.setScale(1.6)
        scene.dot.alpha = 0
        let land = SKAction.scale(to: 1, duration: seconds)
        land.timingMode = .easeOut
        scene.dot.run(.group([land, .fadeIn(withDuration: seconds)]))
    }

    private func moveDot(to newPoint: CGPoint) {
        point = newPoint
        scene.dot.position = Layout.flip(newPoint)
    }

    private func hideDot() {
        isDotVisible = false
        let leave = SKAction.group([.fadeOut(withDuration: 0.2), .scale(to: 1.3, duration: 0.2)])
        scene.dot.run(leave)
    }
}
