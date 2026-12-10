# Select messages by dragging one finger

**Demo video:** `demo.mp4` in the release `multi-select-1.0` of this repository. License: GPL-2.0, as Telegram-iOS.

**Status: works — built for the simulator (debug_sim_arm64, Xcode 27.1, iOS 27.0 simulator) and run against the production servers on a fresh demo account. `demo.mp4` is a raw screen recording of the simulator (trimmed, no edits).**

## What it does
In a chat that is already in selection mode, press and hold on a message for a moment, then drag up or down: every message the finger passes is selected (or deselected, if the first one was already selected). When the finger reaches the top or bottom edge, the chat scrolls by itself and selection continues. A light haptic marks the start of the drag.

Telegram already has the same drag-selection with **two** fingers. This change reuses that code path (`selectionPanGesture`, `handlePanSelection`, edge auto-scroll) and only adds a one-finger entry: a long-press recognizer that is active only in selection mode, so it never competes with scrolling, message taps or the context menu outside selection mode.

## Files
- `submodules/TelegramUI/Sources/ChatHistoryListNode.swift` — `ChatHistoryListSingleTouchSelectionRecognizer` (UILongPressGestureRecognizer, 0.25 s, one touch), wired to the existing selection handler.

Size: 1 file, +45 lines. Base: Telegram-iOS master 4334a025 (app 13.5). This branch is Telegram-iOS master 4334a025 plus this feature in one commit; `multi-select.patch` in the release `multi-select-1.0` is the same change as a patch.

## How to check
1. Open any chat, long-press a message → **Select**.
2. Press and hold another message, then drag down without lifting the finger; keep the finger near the bottom edge — the chat scrolls and keeps selecting.
3. Release → tap **Forward**: the counter shows all dragged-over messages.

## Demo
`demo.mp4` (16 s): long-press a message → Select → press and hold the next message and drag down to the bottom edge; the chat scrolls by itself and 28 messages end up selected → Forward. White rings show the touches (a local recording aid, not part of the patch).

## Limitations
- Entry into selection mode stays as is (context menu → Select); outside selection mode a long press still opens the context menu.
- Checked in the light and the dark (Night Mode) theme.
