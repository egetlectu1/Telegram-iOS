# Hide or show a gift with a double tap on its eye

**Demo video:** `demo.mp4` in the release `gift-eye-1.0` of this repository. License: GPL-2.0, as Telegram-iOS.

**Status: works — built for the simulator (debug_sim_arm64, Xcode 27.1, iOS 27.0 simulator) and run against the production servers on a demo account with six collectible gifts. `demo.mp4` is a raw screen recording of the simulator (trimmed, no edits).**

## What it does
On the Gifts tab of a profile the user manages (their own profile, or a channel they administer) every gift gets a small eye in its top-left corner: open while the gift is shown on the profile, crossed out while it is hidden. A **double tap** on the eye flips it and shows the same toast as the existing context-menu Hide/Show. A single tap on the eye opens the gift, as before. A hidden gift is no longer dimmed with a big eye in the middle — only the corner eye changes, so the grid stays calm. The sender's avatar (or the pin) moves right next to the eye.

No new API: uses the existing `ProfileGiftsContext.updateStarGiftAddedToProfile`.

## Files
- `GiftItemComponent/Sources/GiftItemComponent.swift` — `toggleVisibility` parameter, `GiftVisibilityEyeView` (blurred 20 pt badge, double-tap/tap recognizers, enlarged hit area, spring icon swap, VoiceOver label from existing strings).
- `PeerInfoVisualMediaPaneNode/Sources/GiftsListView.swift` — passes the action for each gift.
- `PeerInfoVisualMediaPaneNode/Sources/PeerInfoGiftsPaneNode.swift` — the hide/show + toast code moved from the context menu into `toggleGiftVisibility(gift:)`, shared by the menu and the eye.

Size: 3 files, +228 / −44. Base: Telegram-iOS master 4334a025 (app 13.5). This branch is Telegram-iOS master 4334a025 plus this feature in one commit; `gift-eye.patch` in the release `gift-eye-1.0` is the same change as a patch.

## Demo
`demo.mp4` (12 s): own profile → Gifts; double tap on the eye of the second gift → the eye is crossed out and the toast says the gift was removed from the profile (the gift itself looks the same); double tap again → shown. White rings show the touches (a local recording aid, not part of the patch).

## How to check
Own profile → Gifts → double-tap the eye on a gift → eye crosses out, toast ("Gift was removed from your profile." on the current server strings); double-tap again → shown.

## Limitations
- Strings reuse existing keys (`Gift.Hidden.NewText`, `Gift.Displayed.NewText`, `PeerInfo.Gifts.Hidden/Displayed`); no new localization.
- The toast is presented in the screen's own overlay (`.current`): presented in the window right after a tap, it waited for the next window layout to appear.
- Checked in the light theme.
