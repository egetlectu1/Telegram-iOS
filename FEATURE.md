# Paid round video messages

**Demo video:** `demo.mp4` in the release `paid-rounds-1.0` of this repository. License: GPL-2.0, as Telegram-iOS.

**Status: the client part is built for the simulator (debug_sim_arm64, Xcode 27.1, iOS 27.0 simulator) and the viewer side is run on a demo account. The server does not accept a paid round video yet, so sending and paying go through a client-side server stub behind Debug menu switches (see Server side). `demo.mp4` is a raw screen recording of the simulator (trimmed, no edits).**

## What it does
**Author.** After recording a round video (locked mode, preview), a new **⭐ price button** sits in the recorder's right column, above the view-once button. It opens Telegram's existing **Paid Content** screen ("Stars to Unlock"); once a price is set the star turns gold and the round is sent with that price. Available in channels where the user can post and in private chats.

**Viewer** (channel subscriber or the other person in a private chat). The round shows blurred under moving dust with an **Unlock for ⭐ 50** button; it does not autoplay. A tap → **Unlock Video Message** — "*Indie Nights* charges *50 Stars* to watch this video message." → **Unlock for ⭐ 50** / Cancel. After paying, the dust fades, a toast says **Video message unlocked — You unlocked media for 50 Stars**, and the round starts playing with sound. The sender always sees their own round unlocked.

## Server side
The server rejects a round video as paid media: `messages.sendMedia` with `inputMediaPaidMedia` holding a round video answers `400 EXTENDED_MEDIA_TYPE_INVALID` (checked, both by reference and by fresh upload); the same video without the round flag is accepted. What the server needs: accept round videos in `inputMediaPaidMedia` and deliver them to viewers as an extended-media preview until paid, with the existing Stars payment for paid media. On the client the price is modelled as `PaidInstantVideoMessageAttribute` (amount + unlocked) on the round message.

Until then, two switches in the Debug menu (tap the Settings tab ten times quickly) stand in for the server:
- **Paid round video: server stub** — a round with a price is **not sent**: it stays on this device and is marked as sent; **Unlock** marks it paid locally, no Stars are charged. The ⭐ button is shown only with this switch on, so with it off nothing changes.
- **Paid round video: viewer preview** (with the stub) — shows the sender's own paid rounds the way a viewer sees them, so the viewer side can be tried on one account.

## Files
- `TelegramCore/Sources/SyncCore/SyncCore_PaidInstantVideoMessageAttribute.swift` (new) — the price attribute, the stub switches, `Message.isLockedPaidInstantVideo`.
- `TelegramUIPreferences/…/ExperimentalUISettings.swift`, `DebugSettingsUI/…/DebugController.swift`, `TelegramUI/Sources/SharedAccountContext.swift` — the two Debug menu switches, handed to TelegramCore like the app's other debug settings.
- `TelegramCore/Sources/Account/AccountManager.swift`, `PendingMessages/EnqueueMessage.swift` — the attribute is stored and kept on outgoing messages.
- `TelegramCore/Sources/State/PendingMessageManager.swift` — the server stub.
- `TelegramCore/Sources/TelegramEngine/Messages/TelegramEngineMessages.swift` — `unlockPaidInstantVideo(messageId:)` (stub payment).
- `VideoMessageCameraScreen/Sources/VideoMessageCameraScreen.swift` — the ⭐ price button and the price on the sent round.
- `TelegramUI/Sources/Chat/ChatControllerMediaRecording.swift` — where a price can be set (channels, private chats).
- `ChatMessageInteractiveInstantVideoNode` (+ BUILD) — locked round: blur, dust, Unlock button, confirmation, toast, playback after paying.
- `Localizable.strings` — 3 new strings (`Chat.PaidInstantVideo.*`).

Size: 13 files, +354 / −7. Base: Telegram-iOS master 4334a025 (app 13.5). This branch is Telegram-iOS master 4334a025 plus this feature in one commit; `paid-rounds.patch` in the release `paid-rounds-1.0` is the same change as a patch. (Applied together with `forward-comment.patch`, both add a stub at the same spot in `PendingMessageManager.swift` and a line in `AccountManager.swift` — keep both.)

## Demo
`demo.mp4` (17 s), viewer side in channel Indie Nights: the paid round under dust with **Unlock for ⭐ 50** → tap → **Unlock Video Message** → **Unlock for ⭐ 50** → toast → the round plays. Filmed with the server stub and the viewer preview on. White rings show the touches (a local recording aid, not part of the patch).

**Not in the video: the author's ⭐ button.** The iOS simulator has no camera (and the recorder needs one), so a round can't be recorded there. The paid round in the demo is an existing round of the channel, resent with a price of 50 by a local debug action that is not part of the patch. The private-chat variant uses the same code and was not filmed.

## How to check
On a device (camera): Debug menu → turn on **Paid round video: server stub** → a channel you post in → record a round in locked mode → stop → ⭐ → set a price → send. Turn on **Paid round video: viewer preview** → the round is locked → Unlock.

## Limitations
- Server part is not there: with the stub nothing is sent and no Stars are charged.
- The author's price button is checked only by build and code, not on screen (no camera in the simulator).
- No price label on the author's own round, and the chat list preview does not mention the price.
- Checked in the light theme.
