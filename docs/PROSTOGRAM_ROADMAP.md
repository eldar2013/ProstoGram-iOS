# ProstoGram iOS roadmap

ProstoGram is an unofficial, community-maintained Telegram iOS client based on the public Telegram iOS source tree. It is not a separate messaging service.

## Product direction

- Product name: ProstoGram.
- Platform: iPhone / iOS.
- Visual direction: Google Material 3 / Material You.
- Initial palette: olive, lime, and lemon yellow, based on the approved ProstoGram icon.
- Liquid Glass is explicitly out of scope for the first design milestone.
- Preserve Telegram's account, chats, messages, and network behavior; do not introduce a separate backend.

## Important upstream requirements

Before distributing builds:

1. Register and use a ProstoGram-specific Telegram API ID and API hash. Never commit either secret to the repository.
2. Clearly identify the app as unofficial and do not present it as the official Telegram app.
3. Use original ProstoGram branding. Do not use Telegram's standard paper-plane app icon.
4. Preserve required license notices and publish the source changes required by the applicable licenses.
5. Follow Telegram's MTProto security guidance. Do not log message contents, authentication data, or other private user data.

See the upstream [Telegram iOS repository](https://github.com/TelegramMessenger/Telegram-iOS), [API ID instructions](https://core.telegram.org/api/obtaining_api_id), and [MTProto security guidelines](https://core.telegram.org/mtproto/security_guidelines).

## Development milestones

### 0. Repository setup
- [x] Create the ProstoGram iOS fork.
- [x] Record product direction and upstream requirements.
- [ ] Verify fork synchronization and repository default branch.
- [x] Add a lightweight CI workflow with Material 3 token validation.

### 1. Build foundation
- [ ] Confirm the upstream source revision and submodule state.
- [ ] Add a reproducible macOS build workflow using the Xcode version required by upstream.
- [ ] Keep signing credentials out of Git; use GitHub Actions secrets only when signing is configured.
- [ ] Produce an unsigned/simulator validation build before attempting device distribution.

### 2. ProstoGram identity
- [ ] Add ProstoGram app display name and bundle identifier configuration.
- [ ] Add the original ProstoGram icon assets.
- [ ] Add an About screen identifying this as an unofficial Telegram-based client.
- [ ] Configure the app with its own Telegram API credentials through secure build configuration.

### 3. Material 3 interface
- [x] Define semantic color tokens for light and dark appearance in `prototypes/ProstoGramTheme/tokens.json`.
- [x] Document adaptive appearance behavior and component integration rules in `prototypes/ProstoGramTheme/README.md`.
- [x] Add a ProstoGram accent/theme factory to TelegramPresentationData, reusing Telegram's existing PresentationTheme engine.
- [ ] Connect the factory to the app's persisted appearance preference and presentation-data update pipeline.
- [ ] Audit navigation, chat list, chat screen, settings, and dialogs.
- [ ] Implement Material 3 components incrementally while preserving accessibility and iOS conventions.
- [ ] Add dynamic type, VoiceOver labels, and contrast checks.
- [ ] Build and visually verify light and dark themes on simulator and device.

### 4. ProstoGram settings entry
- [ ] Add a native `ProstoGram Settings` row inside Telegram's existing Settings screen, using the existing list-row style and navigation conventions.
- [ ] Open a dedicated ProstoGram settings screen from that row; do not create a separate app or a second Settings tab.
- [ ] Group future mod controls into Appearance, Chats, Privacy, and ProstoGram Lab sections; show only controls that are actually implemented.
- [ ] Add the entry to the appropriate localization resources and accessibility labels.
- [ ] Keep the upstream Telegram settings and all existing settings behavior unchanged.

### 5. Device testing and distribution
- [ ] Test on real iPhone hardware across supported iOS versions.
- [ ] Verify login, notifications, media, calls, and background behavior.
- [ ] Configure signing and a legitimate distribution route.
- [ ] Publish release notes and matching source.

### Current implementation status

The design foundation contains semantic light/dark color roles and olive/lime/lemon accent presets. A Swift theme factory now maps those accents into Telegram's existing `PresentationTheme` model without replacing its theme engine. The factory is not yet selected by the app's runtime presentation-data pipeline, so this commit alone does not change the visible app UI. The next implementation step is to persist the ProstoGram appearance choice and connect it to the existing presentation-data update flow. No simulator build or device test has been claimed.

## Working from an iPhone

The repository can be edited from GitHub's mobile website. GitHub Actions can run supported CI/build jobs on hosted macOS runners, so a personal Mac is not required for every development step. However, iOS signing, provisioning, Apple account permissions, and device installation still require valid Apple credentials and may require an Apple Developer membership. A successful CI job alone does not prove that an IPA is installable on a specific iPhone.

## Security rules

- Never commit Apple ID passwords, two-factor codes, certificates, private keys, provisioning profiles, API hashes, or user session data.
- Never put secrets in workflow logs or artifacts.
- Do not bypass Telegram account security, server authorization, or anti-abuse systems.
- Do not claim a build is device-tested until it has actually been installed and tested on hardware.
