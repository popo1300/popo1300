import Foundation
import Combine

extension Notification.Name {
    static let hotkeySettingChanged = Notification.Name("PushToTalk.hotkeySettingChanged")
}

final class Settings: ObservableObject {
    static let shared = Settings()

    @Published var hotkey: HotkeyOption {
        didSet {
            UserDefaults.standard.set(hotkey.rawValue, forKey: Keys.hotkey)
            NotificationCenter.default.post(name: .hotkeySettingChanged, object: nil)
        }
    }
    @Published var microphoneUniqueID: String? {
        didSet { UserDefaults.standard.set(microphoneUniqueID, forKey: Keys.microphone) }
    }
    @Published var launchAtLogin: Bool {
        didSet { UserDefaults.standard.set(launchAtLogin, forKey: Keys.launchAtLogin) }
    }

    private enum Keys {
        static let hotkey = "hotkey"
        static let microphone = "microphoneUniqueID"
        static let launchAtLogin = "launchAtLogin"
    }

    private init() {
        let defaults = UserDefaults.standard
        hotkey = HotkeyOption(rawValue: defaults.string(forKey: Keys.hotkey) ?? "") ?? .f19
        microphoneUniqueID = defaults.string(forKey: Keys.microphone)
        launchAtLogin = defaults.bool(forKey: Keys.launchAtLogin)
    }
}
