import Speech
import AVFoundation

/// Wraps SFSpeechRecognizer with requiresOnDeviceRecognition = true so audio
/// never leaves the device. Audio buffers are streamed straight from the
/// AVAudioEngine tap into the recognition request; nothing is written to disk.
final class OnDeviceSpeechEngine: SpeechRecognizing {
    private let audioEngine = AVAudioEngine()
    private var recognizer: SFSpeechRecognizer?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var latestTranscript = ""

    func startSession(locale: Locale, onFinalResult: @escaping (Result<String, Error>) -> Void) {
        stopSession()

        guard let recognizer = SFSpeechRecognizer(locale: locale), recognizer.isAvailable else {
            onFinalResult(.failure(SpeechEngineError.recognizerUnavailable))
            return
        }
        self.recognizer = recognizer

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = true
        self.request = request
        latestTranscript = ""

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            self?.request?.append(buffer)
        }

        do {
            audioEngine.prepare()
            try audioEngine.start()
        } catch {
            inputNode.removeTap(onBus: 0)
            onFinalResult(.failure(error))
            return
        }

        task = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            if let result {
                self.latestTranscript = result.bestTranscription.formattedString
                if result.isFinal {
                    onFinalResult(.success(self.latestTranscript))
                }
            }
            if let error {
                onFinalResult(.failure(error))
            }
        }
    }

    func stopSession() {
        guard audioEngine.isRunning else { return }
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
    }
}
