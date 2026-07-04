import Foundation

/// Abstracts the speech engine so a future Windows port (Windows.Media.SpeechRecognition
/// or a local Whisper model) can implement the same contract.
protocol SpeechRecognizing: AnyObject {
    /// Starts capturing audio and recognizing speech. `onFinalResult` fires exactly
    /// once per session, after `stopSession()` finalizes the transcript.
    func startSession(locale: Locale, onFinalResult: @escaping (Result<String, Error>) -> Void)

    /// Stops audio capture and finalizes recognition for the current session.
    func stopSession()
}

enum SpeechEngineError: Error {
    case recognizerUnavailable
}
