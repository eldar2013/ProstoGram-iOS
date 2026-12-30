# ProstoGram iOS mod

## Base commit

`86bfc05` (`master`, "Add files via upload") of `https://github.com/eldar2013/ProstoGram-iOS.git`.

## What changed

- Added a native **ProstoGram** row to Telegram's Settings screen (both the legacy `PeerInfo` Settings tab and the
  new Settings v2 screen). It opens a native item-list screen with:
  - **General** → **Show Deleted Messages**
  - **Ghost Mode** → **Hide Online**, **Always Show Online**, **Hide Read Receipts**, **Hide All Activity Indicators**
  - **Visual** → **Snow** setting, **Fall Speed** picker, **Blizzard**
- Settings are stored per account in `UserDefaults` and survive an app restart.
- **Show Deleted Messages**: before a remote deletion removes a stored regular cloud message, the local Postbox copy is
  re-stored with a local `ProstoGramDeleted` tag. Secret chats, copy-protected content, auto-delete/ephemeral messages,
  service actions and media view-timer messages are skipped. Copies stay local in the account's own Postbox; nothing
  is sent to the server. Kept messages show a "Deleted" / "Удалено" label in the chat timestamp/status row. Turning the
  option off removes the kept local copies.
- **Hide Online / Always Show Online**: both are mutually exclusive and enforced in the settings store and UI.
  `Always Show Online` sends the online status every 30 seconds only while the app process is running and the network
  connection is active. It does not promise anything while iOS has suspended or terminated the app.
- **Hide Read Receipts**: read-state pushes, read-state validation, thread reads, read-message-contents requests and
  secret-chat read receipts are suppressed from this client, while local chat opening/read state keeps working.
- **Hide All Activity Indicators**: suppresses `messages.setTyping` / encrypted typing requests (typing, voice
  recording, video notes, upload activity, games, etc.) without affecting actual message sending.
- **Snow**: a non-interactive `CAEmitterLayer` overlay attached to the active chat node. It does not receive touches;
  fall speed is adjustable from 0.5× to 3×; **Blizzard** increases both snowflake count and speed.

## Files in the archive

The ZIP contains only changed or new files at their repository-relative paths. Extract it at the repository root:

```sh
git checkout 86bfc05
unzip ProstoGram-iOS-mod.zip -d .
```

New source files are picked up automatically by the existing Bazel `glob(...)` source lists in
`submodules/TelegramCore/BUILD`, `submodules/SettingsUI/BUILD`, and `submodules/TelegramUI/BUILD`; no BUILD file edits
were required. New English fallback localization keys were appended to `Telegram/Telegram-iOS/en.lproj/Localizable.strings`.
Russian labels are provided by the in-app `ProstoGramText` helper when the current language code is Russian.

## How to check

1. Extract the ZIP over a clean checkout of `86bfc05`.
2. Generate the Xcode project / build using the repository's normal Bazel/Xcode instructions.
3. In Telegram: **Settings → ProstoGram**. Verify all switches persist after force-quitting and reopening the app.
4. Enable **Show Deleted Messages**, send/receive a regular message from another account, delete it from the other
   account, and confirm the local copy remains marked "Deleted". Check that a secret chat and a self-destructing message
   are not kept.
5. Enable **Hide Online** and confirm the other account does not see you online; switch to **Always Show Online** and
   confirm the other account sees you online while the app is open and connected; verify both switches cannot be on
   together.
6. Enable **Hide Read Receipts**, open a chat from another account, and confirm the sender does not get read ticks while
   the chat opens normally locally.
7. Enable **Hide All Activity Indicators**, type/record in a chat, and confirm the other account sees no typing/recording
   status while messages still send.
8. Enable **Snow**, change **Fall Speed**, toggle **Blizzard**, and confirm scrolling/tapping the chat still works.

## Limitations / notes

- The iOS build was **not** run in this environment (no macOS/Xcode/Bazel toolchain available here). Only static
  inspection and repository-level checks were possible.
- The existing GitHub Actions workflow `prostogram-checks.yml` validates repository metadata and theme tokens only; it
  does not compile Swift.
- "Always Show Online" runs only while the app process keeps running and the connection is active; iOS can suspend the
  app at any time, after which no further presence updates are sent.
- Kept deleted copies exist only for deletions that happen after the option is enabled; messages deleted before turning
  it on cannot be recovered because they were already removed from the local Postbox.
- Deleting a message from this same client still removes it normally; the local-copy preservation is wired to received
  remote deletions (including offline/history-confirmation deletions).
