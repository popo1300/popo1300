import Cocoa

/// Detects press/release of the configured key via a global, listen-only
/// CGEventTap. Requires the "Input Monitoring" privacy permission; if that
/// permission is missing, `CGEvent.tapCreate` returns nil and the hotkey
/// silently never fires (there is no public API to check that permission's
/// status ahead of time).
final class CGEventTapHotkeyMonitor: HotkeyMonitoring {
    var onHotkeyDown: (() -> Void)?
    var onHotkeyUp: (() -> Void)?

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var targetKey: HotkeyOption = .f19
    private var isKeyDown = false

    func start(matching keyCode: HotkeyOption) {
        stop()
        targetKey = keyCode

        let mask: CGEventMask = (1 << CGEventType.keyDown.rawValue)
            | (1 << CGEventType.keyUp.rawValue)
            | (1 << CGEventType.flagsChanged.rawValue)

        let callback: CGEventTapCallBack = { _, type, event, refcon in
            guard let refcon else { return Unmanaged.passUnretained(event) }
            let monitor = Unmanaged<CGEventTapHotkeyMonitor>.fromOpaque(refcon).takeUnretainedValue()
            monitor.handle(type: type, event: event)
            return Unmanaged.passUnretained(event)
        }

        let selfPointer = Unmanaged.passUnretained(self).toOpaque()
        guard let tap = CGEvent.tapCreate(
            tap: .cghidEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: mask,
            callback: callback,
            userInfo: selfPointer
        ) else {
            NSLog("PushToTalk: failed to create event tap. Grant Input Monitoring permission in System Settings > Privacy & Security, then relaunch.")
            return
        }

        eventTap = tap
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        runLoopSource = source
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
    }

    func stop() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        eventTap = nil
        runLoopSource = nil
        isKeyDown = false
    }

    private func handle(type: CGEventType, event: CGEvent) {
        switch type {
        case .keyDown, .keyUp:
            guard !targetKey.isModifierFlag else { return }
            let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
            guard keyCode == targetKey.keyCode else { return }
            setKeyDown(type == .keyDown)

        case .flagsChanged:
            guard targetKey.isModifierFlag else { return }
            let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
            guard keyCode == targetKey.keyCode, let requiredFlag = targetKey.requiredFlag else { return }
            setKeyDown(event.flags.contains(requiredFlag))

        default:
            break
        }
    }

    private func setKeyDown(_ down: Bool) {
        guard down != isKeyDown else { return }
        isKeyDown = down
        if down {
            DispatchQueue.main.async { [weak self] in self?.onHotkeyDown?() }
        } else {
            DispatchQueue.main.async { [weak self] in self?.onHotkeyUp?() }
        }
    }
}
