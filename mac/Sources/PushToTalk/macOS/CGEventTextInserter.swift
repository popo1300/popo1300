import Cocoa

/// Types text at the current cursor position by synthesizing a keyboard event
/// carrying a raw Unicode string, so Japanese text lands correctly without
/// going through an IME. CGEvent's Unicode string field has an undocumented
/// per-call length limit, hence the chunking.
final class CGEventTextInserter: TextInserting {
    private let chunkSize = 20

    func insert(text: String) {
        guard !text.isEmpty else { return }
        let source = CGEventSource(stateID: .hidSystemState)
        let utf16Chars = Array(text.utf16)

        for start in stride(from: 0, to: utf16Chars.count, by: chunkSize) {
            let chunk = Array(utf16Chars[start..<min(start + chunkSize, utf16Chars.count)])
            guard let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: true),
                  let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: false) else { continue }
            keyDown.keyboardSetUnicodeString(stringLength: chunk.count, unicodeString: chunk)
            keyUp.keyboardSetUnicodeString(stringLength: chunk.count, unicodeString: chunk)
            keyDown.post(tap: .cghidEventTap)
            keyUp.post(tap: .cghidEventTap)
        }
    }
}
