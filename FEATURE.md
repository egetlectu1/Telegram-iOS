# Narrow a profile's gifts by model or backdrop

**Demo video:** `demo.mp4` in the release `gift-sort-1.0` of this repository. License: GPL-2.0, as Telegram-iOS.

**Status: works — built for the simulator (debug_sim_arm64, Xcode 27.1, iOS 27.0 simulator) and run against the production servers on a demo account with six collectible gifts. `demo.mp4` is a raw screen recording of the simulator (trimmed, no edits).**

## What it does
The sort menu of a profile's Gifts tab gets two rows, **Model ›** and **Backdrop ›** (shown only when there are collectibles). Each opens a page listing the models (with the model's picture — the first frame of its animation) or backdrops (with their colour circle) of the collectibles on the tab, most common first, with counts. Picking one leaves only the gifts that have it — the others shrink away and the rest close up; **All Gifts** on the page undoes it. Model and backdrop can be combined.

The server method for saved gifts has no attribute filter, so the filter is applied on the client to the loaded gifts; while it is on, the remaining pages are loaded. The same idea already exists in the gift store (resale) — this brings it to the profile, reusing its strings.

## Files
- `PeerInfoScreen/Sources/PeerInfoScreenDisplayGiftsContextMenu.swift` — the two rows and their pages.
- `PeerInfoVisualMediaPaneNode/Sources/GiftsListView.swift` — `GiftsAttributeFilter`, client-side filtering, option counts, loading the rest while filtering.
- `PeerInfoVisualMediaPaneNode/Sources/PeerInfoGiftsPaneNode.swift` — exposes the filter to the menu.

Size: 3 files, +269 / −1. Base: Telegram-iOS master 4334a025 (app 13.5). This branch is Telegram-iOS master 4334a025 plus this feature in one commit; `gift-sort.patch` in the release `gift-sort-1.0` is the same change as a patch.

## Demo
`demo.mp4` (40 s): own profile → Gifts → sort button → Model › → Chocolate → only the two Chocolate gifts stay → Model › → All Gifts → all six → Backdrop › → Ivory White → three → Backdrop › → All Gifts. White rings show the touches (a local recording aid, not part of the patch).

## How to check
Profile with several collectibles → Gifts → sort button → Model › → pick a model → only those gifts remain; Backdrop › → pick a colour → narrowed further; All Gifts → back.

## Limitations
- Counts reflect gifts loaded so far until all pages are loaded.
- Checked in the light theme.
