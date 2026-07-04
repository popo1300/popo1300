import Foundation

/// The idle -> listening -> finalizing -> idle state machine: wires the
/// hotkey monitor, speech engine, transcript pipeline and text inserter
/// together. Everything here is protocol-typed so it stays OS-agnostic.
final class DictationController {
    private let hotkeyMonitor: HotkeyMonitoring
    private let speechEngine: SpeechRecognizing
    private let textInserter: TextInserting
    private let pipeline: TranscriptPipeline
    private let settings: Settings
    private let statusUpdate: (Bool) -> Void

    init(hotkeyMonitor: HotkeyMonitoring,
         speechEngine: SpeechRecognizing,
         textInserter: TextInserting,
         pipeline: TranscriptPipeline,
         settings: Settings,
         statusUpdate: @escaping (Bool) -> Void) {
        self.hotkeyMonitor = hotkeyMonitor
        self.speechEngine = speechEngine
        self.textInserter = textInserter
        self.pipeline = pipeline
        self.settings = settings
        self.statusUpdate = statusUpdate

        hotkeyMonitor.onHotkeyDown = { [weak self] in self?.startListening() }
        hotkeyMonitor.onHotkeyUp = { [weak self] in self?.stopListening() }

        NotificationCenter.default.addObserver(
            forName: .hotkeySettingChanged, object: nil, queue: .main
        ) { [weak self] _ in
            self?.applyCurrentHotkey()
        }
    }

    func start() {
        applyCurrentHotkey()
    }

    private func applyCurrentHotkey() {
        hotkeyMonitor.start(matching: settings.hotkey)
    }

    private func startListening() {
        statusUpdate(true)
        speechEngine.startSession(locale: Locale(identifier: "ja-JP")) { [weak self] result in
            guard let self else { return }
            DispatchQueue.main.async {
                self.statusUpdate(false)
                switch result {
                case .success(let transcript):
                    let finalText = self.pipeline.run(transcript)
                    self.textInserter.insert(text: finalText)
                case .failure(let error):
                    NSLog("PushToTalk: recognition failed: \(error)")
                }
            }
        }
    }

    private func stopListening() {
        speechEngine.stopSession()
    }
}
