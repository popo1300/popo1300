/// Abstracts "press-and-hold key" detection so a future Windows port can
/// swap in a RegisterHotKey/keyboard-hook implementation behind this protocol.
protocol HotkeyMonitoring: AnyObject {
    var onHotkeyDown: (() -> Void)? { get set }
    var onHotkeyUp: (() -> Void)? { get set }

    func start(matching keyCode: HotkeyOption)
    func stop()
}
