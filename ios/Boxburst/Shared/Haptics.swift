import UIKit

/// One warm set of haptic generators, prepared at launch.
@MainActor
final class Haptics {
    static let shared = Haptics()

    var isOn = true

    private let light = UIImpactFeedbackGenerator(style: .light)
    private let soft = UIImpactFeedbackGenerator(style: .soft)
    private let medium = UIImpactFeedbackGenerator(style: .medium)
    private let heavy = UIImpactFeedbackGenerator(style: .heavy)

    func warmUp() {
        light.prepare()
        soft.prepare()
        medium.prepare()
        heavy.prepare()
    }

    func tap() { fire(light) }
    func lift() { fire(soft) }
    func drop() { fire(medium) }

    func burst(lines: Int) {
        fire(lines >= 3 ? heavy : medium)
    }

    private func fire(_ generator: UIImpactFeedbackGenerator) {
        guard isOn else { return }
        generator.impactOccurred()
        generator.prepare()
    }
}
