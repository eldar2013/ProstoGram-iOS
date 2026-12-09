# ProstoGram theme foundation

This folder contains the first design-system contract for ProstoGram. The JSON file is the source of truth for semantic Material 3 color roles; it is not yet wired into Telegram's runtime theme engine.

## Appearance behavior

- Default appearance follows the iOS system setting.
- Light and dark schemes use the same semantic roles, with separately tuned values.
- The default accent is olive. Lime and lemon are supporting accent choices, not colors for long text or large backgrounds.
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

## Integration rule

Do not replace Telegram's existing theme engine in one pass. Map these semantic roles to its existing theme model incrementally, beginning with settings and navigation surfaces. Keep message rendering, media, accessibility, and chat behavior intact. Every visual change must be checked in both appearances and on an actual simulator/device before it is called complete.

## Status

Design tokens and integration rules are established. Runtime integration, screenshot review, and accessibility verification remain pending.
