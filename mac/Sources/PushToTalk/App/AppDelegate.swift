import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var menuBarController: MenuBarController?
    private var dictationController: DictationController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        let menuBarController = MenuBarController()
        self.menuBarController = menuBarController

        let dictationController = DictationController(
            hotkeyMonitor: CGEventTapHotkeyMonitor(),
            speechEngine: OnDeviceSpeechEngine(),
            textInserter: CGEventTextInserter(),
            pipeline: TranscriptPipeline(),
            settings: Settings.shared,
            statusUpdate: { [weak menuBarController] isListening in
                menuBarController?.setListening(isListening)
            }
        )
        self.dictationController = dictationController

        requestPermissionsThenStart(dictationController: dictationController)
    }

    private func requestPermissionsThenStart(dictationController: DictationController) {
        PermissionsManager.requestMicrophoneAccess { _ in
            PermissionsManager.requestSpeechRecognitionAccess { _ in
                DispatchQueue.main.async {
                    if !PermissionsManager.isAccessibilityTrusted() {
                        PermissionsManager.promptAccessibilityIfNeeded()
                    }
                    // Input Monitoring has no public status-check API; CGEventTapHotkeyMonitor
                    // logs a hint and the hotkey silently won't fire if it's not granted yet.
                    dictationController.start()
                }
            }
        }
    }
}
