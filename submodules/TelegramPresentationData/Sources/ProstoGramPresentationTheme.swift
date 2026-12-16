import Foundation
import UIKit
import Postbox
import TelegramUIPreferences
import TelegramCore

/// ProstoGram's supported accent presets. Colors are mapped to Telegram's existing
/// PresentationTheme model so the upstream theme engine remains the source of truth.
public enum ProstoGramAccent: Equatable {
    case olive
    case lime
    case lemon

    fileprivate var lightAccent: UInt32 {
        switch self {
        case .olive: return 0x526832
        case .lime: return 0x58721E
        case .lemon: return 0x806000
        }
    }

    fileprivate var darkAccent: UInt32 {
        switch self {
        case .olive: return 0xC0D69A
        case .lime: return 0xC4E58A
        case .lemon: return 0xE7C95D
        }
    }

    fileprivate var lightOutgoingBubble: UInt32 {
        switch self {
        case .olive: return 0xDCE8B8
        case .lime: return 0xE1EDC2
        case .lemon: return 0xF5E3A5
        }
    }

    fileprivate var darkOutgoingBubble: UInt32 {
        switch self {
        case .olive: return 0x3D5226
        case .lime: return 0x3F5427
        case .lemon: return 0x554600
        }
    }
}

/// Builds a ProstoGram-flavoured Telegram theme without replacing Telegram's
/// theme model, wallpaper handling, or chat presentation pipeline.
///
/// This factory is intentionally opt-in. The app-level preference and presentation
/// data subscription must select it before the theme becomes active in the UI.
public func makeProstoGramPresentationTheme(
    dark: Bool,
    accent: ProstoGramAccent = .olive,
    serviceBackgroundColor: UIColor? = nil
) -> PresentationTheme {
    let baseReference = PresentationBuiltinThemeReference(baseTheme: dark ? .night : .day)
    let baseTheme = makeDefaultPresentationTheme(
        reference: baseReference,
        extendingThemeReference: nil,
        serviceBackgroundColor: serviceBackgroundColor,
        preview: false
    )

    let accentColor = dark ? accent.darkAccent : accent.lightAccent
    let outgoingBubbleColor = dark ? accent.darkOutgoingBubble : accent.lightOutgoingBubble

    return customizePresentationTheme(
        baseTheme,
        editing: true,
        title: "ProstoGram",
        accentColor: UIColor(rgb: accentColor),
        outgoingAccentColor: UIColor(rgb: accentColor),
        backgroundColors: [],
        bubbleColors: [outgoingBubbleColor],
        animateBubbleColors: false
    )
}
