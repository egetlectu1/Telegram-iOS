# Text and several GIFs in one message

**Demo video:** `demo.mp4` in the release `text-gifs-1.0` of this repository. License: GPL-2.0, as Telegram-iOS.

**Status: works — built for the simulator (debug_sim_arm64, Xcode 27.1, iOS 27.0 simulator) and run against the production servers on a demo account. `demo.mp4` is a raw screen recording of the simulator (trimmed, no edits).**

## What it does
In the keyboard's GIF panel, long-press a GIF → **Select** (new first item of the existing preview menu) puts a check on it. While any GIF is picked, every GIF shows a check circle and a tap picks or unpicks it instead of sending it. **Send** then sends the text from the input field together with the picked GIFs as **one message**: an album with the text as its caption. Long-press → **Deselect** or tapping a picked GIF again removes it. GIFs sent through the attachment menu (paperclip) are not affected.

## Server side
The server takes no albums of GIF documents: `messages.sendMultiMedia` with two animated documents answers `400 MEDIA_EMPTY` (checked), while the same files as videos are accepted. So the client sends each picked GIF as a **silent looping video** (its own file, uploaded without the animated attribute and without the GIF's cloud thumbnails) — recipients get one album of videos with the caption. Albums of real GIF documents would need the server to accept them; nothing else in the client changes for that.

## Files
- `EntityKeyboard/Sources/GifPagerContentComponent.swift` — `GifPagerSelection` (picked GIFs, in order, with listeners) and the check circles over the GIFs.
- `ChatEntityKeyboardInputNode/Sources/ChatEntityKeyboardInputNode.swift` — **Select / Deselect** in the GIF menu, tap toggles while picking, the selection is passed to the panel.
- `TelegramUI/Sources/ChatTextWithGifs.swift` — builds the album: text as the caption, each GIF as a silent video (up to 10).
- `TelegramUI/Sources/ChatControllerNode.swift` — on Send, if GIFs are picked, the text goes with them as one album; the pick is cleared.

Size: 4 files, +276 / −3. Base: Telegram-iOS master 4334a025 (app 13.5). This branch is Telegram-iOS master 4334a025 plus this feature; `text-gifs.patch` in the release `text-gifs-1.0` is the same change as a patch.

## Demo
`demo.mp4` (37 s): type "Best night of the tour" → emoji panel → GIFs → 🎉 → long-press a GIF → Select → tap two more → scroll the panel (the check circles stay on their GIFs) → Send → one message with three GIFs and the caption. White rings show the touches (a local recording aid, not part of the patch).

## How to check
Any chat → type a text → GIF panel → long-press a GIF → Select → tap more GIFs → Send.

## Limitations
- Sent GIFs arrive as videos (see Server side); recipients see video tiles, not GIFs.
- Only GIFs already downloaded in the panel are sent (they are, once shown); with no text the send button is not shown, as before.
- Not available in secret chats and scheduled messages.
- Checked in the light theme.
