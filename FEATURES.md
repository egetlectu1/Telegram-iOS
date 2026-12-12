# Seven features for Telegram for iOS

This branch is Telegram-iOS master 4334a025 (app 13.5) with all seven features together. Each feature also has its own branch `release/<name>` with the feature's commits and a `FEATURE.md` (what it does, how to try it, server side, files, limitations), and a release `<name>-1.0` with `demo.mp4` and `<name>.patch`.

| Feature | Branch | Server |
|---|---|---|
| Select messages by dragging one finger | `release/multi-select` | no changes needed |
| Double-tap the eye to hide or show a profile gift | `release/gift-eye` | no changes needed |
| Filter profile gifts by model and backdrop | `release/gift-sort` | no changes needed |
| Share a channel's round video to a story as a live round | `release/round-to-story` | no changes needed |
| Pick several GIFs in the GIF panel and send them with the text | `release/text-gifs` | works today as silent videos; real GIF albums need the server |
| A forward and its comment in one bubble | `release/forward-comment` | needs a server field; client stub: Debug menu switch |
| Paid round video messages | `release/paid-rounds` | needs the server to accept round videos as paid media; client stub: Debug menu switches |

Built and run in the iOS 27.0 simulator (Xcode 27.1, `debug_sim_arm64`) against the production servers on a demo account. License: GPL-2.0, as Telegram-iOS.
