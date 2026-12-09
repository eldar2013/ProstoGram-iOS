# ProstoGram Settings entry

## Product decision

ProstoGram settings must be reachable from inside Telegram's existing Settings screen. Add one clearly named row:

- Title: **ProstoGram Settings**
- Subtitle (if the upstream row style supports it): **Customize your ProstoGram experience**
- Placement: in the existing Settings list, near the lower customization / app information area, without displacing account, privacy, notification, or data controls.
- Navigation: push a dedicated ProstoGram settings controller using the same navigation stack and presentation conventions as neighboring Telegram settings screens.

This is an in-app settings destination, not a separate app, tab, web page, or external settings bundle.

## Destination structure

The first destination should be a simple native screen with these groups:

1. **Appearance** — theme mode and accent controls once runtime theme integration exists.
2. **Chats** — chat appearance and layout controls when implemented.
3. **Privacy** — only privacy controls that are technically supported and accurately described.
4. **ProstoGram Lab** — clearly marked experimental features; hidden or disabled until a feature exists.
5. **About ProstoGram** — unofficial-client disclosure and version/build information.

Do not add decorative switches that do nothing. Unimplemented features should be omitted or shown as clearly unavailable roadmap items, never presented as working controls.

## Implementation constraints

- First inspect the current upstream Settings screen, row components, navigation factory, and localization patterns in the exact checked-out source revision.
- Reuse existing Telegram UI components and navigation patterns. Avoid introducing a parallel settings framework.
- Keep the new controller and supporting code in the app's existing build target and source organization.
- Add localization keys for all new visible strings, starting with Russian and English if both are supported by the project.
- Preserve VoiceOver behavior, Dynamic Type, right-to-left layout, and existing Settings navigation.
- Do not modify Telegram account, authentication, message, notification, or networking behavior as part of this change.
- Add focused validation for the new source files and localization keys. A repository-level documentation commit is not evidence that the runtime UI is implemented.

## Acceptance criteria

- The row is visible in Telegram's existing Settings screen.
- Tapping it opens the native ProstoGram settings destination.
- Back navigation returns to the original Settings screen.
- Existing Settings rows continue to work and remain in their original order except for the single inserted ProstoGram entry.
- No nonfunctional toggles or unsupported privacy promises are shown.
