/// Abstracts inserting text at the current cursor position (CGEvent on macOS,
/// SendInput on a future Windows port).
protocol TextInserting: AnyObject {
    func insert(text: String)
}
