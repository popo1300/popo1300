import CoreGraphics

/// Virtual key codes below match Carbon's HIToolbox kVK_* constants.
/// F18-F20 have no default system binding, making them the safest choice.
enum HotkeyOption: String, CaseIterable, Codable, Hashable {
    case f18, f19, f20, rightCommand, rightOption

    var keyCode: Int64 {
        switch self {
        case .f18: return 79
        case .f19: return 80
        case .f20: return 90
        case .rightCommand: return 54
        case .rightOption: return 61
        }
    }

    /// Right Command/Option only surface as flagsChanged events, not keyDown/keyUp.
    var isModifierFlag: Bool {
        switch self {
        case .rightCommand, .rightOption: return true
        case .f18, .f19, .f20: return false
        }
    }

    var requiredFlag: CGEventFlags? {
        switch self {
        case .rightCommand: return .maskCommand
        case .rightOption: return .maskAlternate
        case .f18, .f19, .f20: return nil
        }
    }

    var displayName: String {
        switch self {
        case .f18: return "F18"
        case .f19: return "F19 (推奨)"
        case .f20: return "F20"
        case .rightCommand: return "Right Command"
        case .rightOption: return "Right Option"
        }
    }
}
