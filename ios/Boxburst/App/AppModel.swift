import SwiftUI

/// Which screen is up, plus the settings every screen shares.
@MainActor
@Observable
final class AppModel {
    enum Screen {
        case home
        case game
        case journey
    }

    enum Sheet {
        case skins
        case settings
    }

    private(set) var screen: Screen = .home
    var sheet: Sheet?
    private(set) var skin: BlockSkin
    private(set) var reduceEffects = false
    private(set) var isHapticsOn = true

    let store: GameStore
    @ObservationIgnored let scene: GameScene
    @ObservationIgnored private let skinKey = "boxburst.skin"

    init() {
        let saved = UserDefaults.standard.string(forKey: "boxburst.skin") ?? ""
        let skin = BlockSkin(rawValue: saved) ?? .jelly
        let store = GameStore()
        self.skin = skin
        self.store = store
        scene = GameScene(store: store, skin: skin)
        store.stage = scene
        Haptics.shared.warmUp()
    }

    // MARK: Moving around

    func goHome() {
        sheet = nil
        screen = .home
    }

    func openJourney() {
        sheet = nil
        screen = .journey
    }

    func playEndless() {
        store.startEndless()
        screen = .game
    }

    func play(level id: Int) {
        store.startLevel(id)
        screen = .game
    }

    /// The level after this one, or the path when there are no more.
    func playNextLevel() {
        guard case .journey(let id) = store.mode, Levels.level(id + 1) != nil else {
            openJourney()
            return
        }
        play(level: id + 1)
    }

    /// HOOK MODE: closes everything and plays the filmed run from the start.
    func runHook() {
        var instantly = Transaction()
        instantly.disablesAnimations = true
        withTransaction(instantly) {
            sheet = nil
            screen = .game
            store.load(HookScript.demo)
        }
        scene.hook = HookPlayer(scene: scene, steps: HookScript.steps)
    }

    // MARK: Settings

    func choose(_ newSkin: BlockSkin) {
        skin = newSkin
        UserDefaults.standard.set(newSkin.rawValue, forKey: skinKey)
        scene.apply(skin: newSkin)
    }

    func setHaptics(_ isOn: Bool) {
        isHapticsOn = isOn
        Haptics.shared.isOn = isOn
    }

    func setReduceEffects(_ isOn: Bool) {
        reduceEffects = isOn
        scene.reduceEffects = isOn
    }

    // MARK: Filming

    /// Long-press the score.
    func resetToLaunch() {
        choose(.jelly)
        store.resetToLaunch()
    }
}
