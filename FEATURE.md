# Share a channel's round video to a story — and it keeps playing

**Demo video:** `demo.mp4` in the release `round-to-story-1.0` of this repository. License: GPL-2.0, as Telegram-iOS.

**Status: works — built for the simulator (debug_sim_arm64, Xcode 27.1, iOS 27.0 simulator) and run against the production servers on a fresh demo account; the story was published and plays back with the round. `demo.mp4` is a raw screen recording of the simulator (two takes joined: share → publish, then viewing the published story).**

## What it does
Channel posts can already be reposted to a story (Share → Your Story), but a round video message arrives there as a still picture. With this change the round plays in the story editor inside its circle, and the published story is a video of the round's length with the round kept round. Other video messages are unchanged (still reposted as a still).

The client already has most of the plumbing for video in reposted messages (the message renderer finds the round's frame, the editor entity can play a video in it, the exporter composes video sub-entities) but it is switched off. This change switches it on for round videos only and fixes the two things a round needs: a circular mask in the exported video (it was a rounded rectangle) and the story length (it was a fixed 5 s).

## Files
- `MediaEditorScreen/Sources/MediaEditorScreen.swift` — keep the message's video file when it is a round.
- `MediaEditor/Sources/MediaEditor.swift` — reference player for a round message.
- `MediaEditor/Sources/MediaEditorComposerEntity.swift` — circular alpha mask for round videos in export.
- `MediaEditorScreen/Sources/MediaEditorStoryCompletion.swift` — story duration follows the round (capped at the story maximum).

Size: 4 files, +26 / −7. Base: Telegram-iOS master 4334a025 (app 13.5). This branch is Telegram-iOS master 4334a025 plus this feature in one commit; `round-to-story.patch` in the release `round-to-story-1.0` is the same change as a patch.

## How to check
Channel with a round video (already downloaded) → Share → Your Story → the round plays in the editor → Post → open the story: the round plays, round.

## Demo
`demo.mp4` (30 s): a round video in a channel → Share → Repost to Story → the round plays inside its circle in the story editor (video timeline at the bottom) → Next → Post Story → the published story plays the round, kept round. White rings show the touches (a local recording aid, not part of the patch).

## Limitations
- Works when the round's file is already downloaded (as for the existing video plumbing).
- The round's sound is not carried into the story yet (the viewer shows the story as silent).
- Checked in the light and the dark (Night Mode) theme.
