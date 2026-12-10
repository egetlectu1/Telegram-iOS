# Forward with a comment, in one message

**Demo video:** `demo.mp4` in the release `forward-comment-1.0` of this repository. License: GPL-2.0, as Telegram-iOS.

**Status: the client part works — built for the simulator (debug_sim_arm64, Xcode 27.1, iOS 27.0 simulator) and run on a demo account. The server has no method for it yet, so sending goes through a client-side server stub behind a Debug menu switch (see Server side). `demo.mp4` is a raw screen recording of the simulator (start trimmed, no edits).**

## What it does
Share a message → pick a chat in **Share with** → write a comment in **Add a caption…** → **Send**. Today Telegram sends the comment as a separate message before the forward. With this change the comment travels with the forward: the chat shows **one bubble** — "Forwarded from …", the forwarded content, and the comment below it, a paragraph apart.

It applies when one message is forwarded and it is drawn as a bubble (text, photo, video, file, link preview). Albums, stickers and round videos keep the old behaviour (comment as a separate message).

## Server side
`messages.forwardMessages` has no field for a comment (checked), so a forward and its comment cannot be one server message today. What the server needs: an optional `message` + `entities` on a forward (e.g. on `forwardMessages` for a single id), stored and returned with the forwarded message. On the client the comment is already modelled for that: `ForwardCommentMessageAttribute` (text + entities) on the forwarded message.

Until then, the **Forward comment: server stub** switch in the Debug menu (tap the Settings tab ten times quickly) stands in for the server:
- a forward with a comment is **not sent** — it stays on this device and is marked as sent;
- with the switch off nothing changes: the comment goes as a separate message, exactly as before.

So in the demo, recipients get nothing; the channel shown is the sender's own view.

## Files
- `TelegramCore/Sources/SyncCore/SyncCore_ForwardCommentMessageAttribute.swift` (new) — the comment attribute and the stub switch.
- `TelegramUIPreferences/…/ExperimentalUISettings.swift`, `DebugSettingsUI/…/DebugController.swift`, `TelegramUI/Sources/SharedAccountContext.swift` — the Debug menu switch, handed to TelegramCore like the app's other debug settings.
- `TelegramCore/Sources/Account/AccountManager.swift` — registers the attribute for storage.
- `TelegramCore/Sources/PendingMessages/EnqueueMessage.swift` — the attribute is kept on the forwarded message.
- `TelegramCore/Sources/State/PendingMessageManager.swift` — the server stub; a forward with a comment is not batched with other forwards.
- `TelegramUI/Components/ShareScreen/Sources/ShareScreenSendCoordinator.swift` — the share sheet puts the comment on the forward instead of sending it first.
- `ChatMessageBubbleItemNode.swift`, `ChatMessageTextBubbleContentNode.swift` — the bubble shows the comment below the forwarded text (or alone, if the forwarded message has none).

Size: 10 files, +122 / −2. Base: Telegram-iOS master 4334a025 (app 13.5). This branch is Telegram-iOS master 4334a025 plus this feature in one commit; `forward-comment.patch` in the release `forward-comment-1.0` is the same change as a patch.

## Demo
`demo.mp4` (24 s): channel Indie Nights → share "See you at the front row" → Trail Diaries → comment "Who's coming with me? Meet at the bar at 7" → Send → Trail Diaries shows one bubble: forwarded post + comment. Both channels belong to the demo account. White rings show the touches (a local recording aid, not part of the patch).

## How to check
Debug menu → turn on **Forward comment: server stub** → open any message's share sheet → pick one chat → type a comment → Send → open that chat.

## Limitations
- Server part is not there: with the stub the forward never leaves the device; recipients would need the server to store the comment.
- Only the share sheet path; forwarding through Forward → chat → input field still sends the comment separately.
- The chat list preview of such a forward shows the forwarded text, not the comment.
- Checked in the light theme.
