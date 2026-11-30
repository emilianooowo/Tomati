import AppKit
import KeyboardShortcuts

enum TomatiShortcuts {
    static let openPopover = KeyboardShortcuts.Name("openPopover")
    static let presets = (1...4).map { KeyboardShortcuts.Name("startPreset\($0)") }

    static func register(model: TomatiModel, showPopover: @escaping () -> Void) {
        KeyboardShortcuts.onKeyUp(for: openPopover, action: showPopover)
        updatePresetAvailability(count: model.presets.count)
        for (index, name) in presets.enumerated() {
            KeyboardShortcuts.onKeyUp(for: name) {
                model.startPreset(at: index)
            }
        }
    }

    static func updatePresetAvailability(count: Int) {
        KeyboardShortcuts.disable(Array(presets.dropFirst(count)))
        KeyboardShortcuts.enable(Array(presets.prefix(count)))
    }

    static func validate(
        _ shortcut: KeyboardShortcuts.Shortcut,
        for name: KeyboardShortcuts.Name
    ) -> KeyboardShortcuts.ValidationResult {
        if ([openPopover] + presets).contains(where: { $0 != name && $0.shortcut == shortcut }) {
            return .disallow(reason: "Another Tomati action already uses this shortcut.")
        }

        let finderViewKeys: [KeyboardShortcuts.Key] = [.one, .two, .three, .four]
        if shortcut.modifiers == .command, let key = shortcut.key, finderViewKeys.contains(key) {
            return .disallow(reason: "Finder uses this shortcut to switch views.")
        }
        return .allow
    }
}
