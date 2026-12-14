# ProstoGram theme foundation

This folder contains the Material 3 design-system contract for ProstoGram. The JSON file is the source of truth for semantic color roles. The Swift theme factory in `submodules/TelegramPresentationData/Sources/ProstoGramPresentationTheme.swift` maps the three approved accent presets into Telegram's existing `PresentationTheme` model.

## Appearance behavior

- Default appearance should follow the iOS system setting.
- Light and dark schemes use the same semantic roles, with separately tuned values.
- The default accent is olive. Lime and lemon are optional accent choices.
- User-selected accent changes should be applied through semantic roles rather than replacing every color independently.
- Respect Increase Contrast, Reduce Transparency, Dynamic Type, and VoiceOver. Never communicate message state by color alone.

## Adaptive behavior on iOS

"Adaptive" means following the system light/dark appearance and allowing a user-selected accent. iOS does not expose a public API for third-party apps to read the user's wallpaper and generate an Android Monet-style palette. Do not promise wallpaper-derived colors.

## Component direction

- Navigation and app bars: restrained surfaces, clear hierarchy, no oversized decoration.
- Chat list: readable title/preview hierarchy, subtle separators, compact status indicators.
- Message bubbles: preserve Telegram's recognizable conversation behavior; use semantic surface roles and accessible contrast.
- Settings: grouped sections, clear selected states, standard iOS interaction behavior with Material 3 color and shape language.
- Dialogs and sheets: semantic surface containers, consistent corner radius, clear primary action.

## Integration rules

Do not replace Telegram's existing theme engine in one pass. Map semantic roles to its existing theme model incrementally. The current Swift factory sets the accent and outgoing message-bubble colors while retaining Telegram's native theme construction and customization functions.

The factory is opt-in and is not yet connected to a persisted app preference or the app's presentation-data signal. Until that integration is completed, the factory does not change the visible app UI. Keep message rendering, media, accessibility, and chat behavior intact. Every visual change must be checked in both appearances and on an actual simulator/device before it is called complete.

## Status

- [x] Semantic light/dark color tokens.
- [x] Olive, lime, and lemon accent presets.
- [x] Swift theme factory using Telegram's existing theme model.
- [ ] Runtime preference and presentation-data integration.
- [ ] Settings screen entry and controls.
- [ ] Screenshot, build, and accessibility verification.
