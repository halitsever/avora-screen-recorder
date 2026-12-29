---
title: Avora Guide
titleTemplate: Recording, Editing and Exporting on Mac
description: "How to use Avora on a Mac: what to record, sound, camera, captions, the editor, backgrounds, export settings, building from source and re-rendering."
---

<div class="post wrap">

# Guide

<p class="lead">Everything Avora does and where to find it. New here? <a href="./#install">Install it</a> first.</p>

## Record {#record}

Choose **Record Screen**, do your thing, then **Stop Recording**, or press **⌃⌥⌘R** from any app to do both. **⌃⌥⌘P** pauses and resumes, and **⌃⌥⌘⌫** throws the take away and starts again. The video is saved to `~/Movies/Avora` and Finder opens on it, or it goes straight to the clipboard, ready to paste into a chat.

Pick what to record under **Capture** in the menu or in Avora's window. A window or area is chosen on a dimmed overlay: click a window, or drag out an area and press Return. A window is recorded on its own, so it stays in the video when you move it or other windows cover it.

**Open Avora…** in the menu opens it, as does opening the app again while it runs. Click anywhere in its preview to see the zoom at work, move over a backdrop to try it on, and pick what to record along with the microphone, the Mac's sound and the camera. Avora shows a Dock icon while a window is open and goes back to the menu bar when you close it.

## Sound {#sound}

Turn on your microphone and the Mac's own sound in **Settings…**. Each is kept on its own track while recording and mixed on export. Your voice is evened out, or cleaned of background noise with Apple's voice isolation, all on the Mac.

## Camera {#camera}

Pick a camera and you show up in a bubble in the corner of the video: square or wide, rounded or circular, in any corner, shrinking out of the way when the screen zooms in.

In the editor you can put yourself next to the screen, or stacked under it in a tall video, or fill the whole frame for a while. A small preview floats on screen while you record, and it never ends up in the video. When you stop, Avora watches your lips and lines the picture up with your voice.

## Captions {#captions}

Avora writes captions from what you say, on the Mac. Burn them into the video, save them as an .srt file, or both, and fix any word in the editor first.

## Keyboard {#keyboard}

Turn on **Show keyboard shortcuts** and the shortcuts you press appear as a badge near the bottom of the video. Turn on **Note when you type** and **Speed Up Typing** in the editor plays every stretch of steady typing at 3×. Avora keeps only when keys were pressed, never which ones.

## Editor {#editor}

The editor opens on its own once a recording is saved, and **Edit Last Recording…** brings it back. Turn that off under **After Recording** in **Settings…**.

Cut, split and speed up clips with voices keeping their pitch; move, resize and add zooms or pin their focus; blur or highlight part of the screen for a while; hide the cursor or the camera where they get in the way; crop the recording; edit captions.

**Auto Blur** reads the screen on the Mac and blurs email addresses, phone and card numbers, IBANs, API keys or faces wherever they show up. Everything can be undone, and **Export** saves a new video, copies it, or saves a single frame.

### On the timeline

The editor fills the screen. Click a block on the timeline to select it, press ⌫ to delete it, drag its body to move it or an edge to make it shorter or longer, and right-click it for more.

The inspector on the right takes an exact start, end or length, typed as `2.5`, `2,5` or `0:02.50`. Pinch, or scroll with ⌘ held, to zoom the timeline in on short zooms, and edges snap to the playhead and to other blocks.

The backdrop, frame, shape, cursor, camera bubble, captions and export settings sit in the inspector's tabs too, and the preview follows them as you change them. They are the same settings as in **Settings…**.

## Backgrounds {#backgrounds}

Videos have no backdrop by default: the recording fills the frame with no padding, corners or shadow. Pick a backdrop in the window or from the **Background** submenu in the menu bar, or use a solid color, a picture of your own or your desktop wallpaper from **Settings…**, blurred as much as you like. The choice applies to every video after it.

## Export {#export}

**Settings…** changes the export: MP4 (H.264 or HEVC), ProRes 422 HQ or GIF; 16:9, square, 4:5 or 9:16 shapes as well as the recording's own, where a zoom fills the whole frame; resolution, frame rate and quality; zoom level, motion blur, padding, corners and shadow; the cursor's size, smoothing, click effect and fading when idle. A look can be saved as a preset and used again.

## AI assistants {#assistants}

Claude, Cursor and others can record, export and read transcripts through Avora's MCP server, once you turn it on. [How to connect one](./#mcp).

Some assistants click without moving the Mac's mouse, as browser tools do. From version 0.6.3 they can tell Avora where they click with the `show_pointer` tool, and the video shows the pointer moving there and zooms in. Assistants learn this from Avora, so you don't have to ask for it. After updating Avora, restart your assistant so it sees the tool.

## Permissions {#permissions}

The first recording asks for Screen Recording access. The microphone, camera, captions and keyboard shortcuts each ask the first time you turn them on. What Avora keeps and where is on the [privacy page](./privacy).

## If Avora stops while recording {#recovery}

Recordings are saved as they go. If Avora stops in the middle of one, it offers to turn what was saved into a video the next time it opens.

## Render a recording again {#render}

Raw recordings stay in `~/Library/Application Support/Avora/Recordings` for 7 days, and **Clear Raw Recordings** in the menu removes them sooner. Each folder holds the screen video, `input.json` with cursor and click data, and the captured cursor images. Render one again with:

```sh
swift build -c release
.build/release/Avora render "<recording folder>" out.mp4 --background sky
```

`--format` takes `h264`, `hevc`, `prores` or `gif`, `--preset` the name of a saved look, and `--setting key=value` any single setting, such as `aspect=vertical` or `clickEffect=ripple`. Anything left out uses what is picked in the app, and edits made in the editor always apply.

`--background` takes `none`, `color:RRGGBB`, `image:<path>`, `wallpaper` or a built-in backdrop: `grove`, `studio`, `sand`, `aurora`, `iris`, `blossom`, `sky`, `mint`, `sunset`, `indigo`, `avora` or `ember`.

## Build from source {#build}

You need Xcode 16 or later. This is only for building Avora yourself; the [download](./#install) is ready to use.

```sh
git clone https://github.com/halitsever/avora-screen-recorder
cd avora-screen-recorder
./scripts/build-app.sh
open build/Avora.app
```

The build script signs the app ad hoc. macOS ties the permission to the signature, so after a rebuild you may have to switch Avora off and on again in System Settings. Set `SIGN_IDENTITY` to a certificate from your keychain to keep the permission across builds.

The zoom logic lives in `Sources/ZoomEngine` with no UI code, and `swift test` covers it. The app itself is in `Sources/Avora`.

`APP_STORE=1 ./scripts/build-app.sh` builds the sandboxed copy for the Mac App Store. It has no updater, because the store installs updates, and shows keyboard shortcuts with Input Monitoring access instead of Accessibility.

GitHub Actions builds each release from its tag, signs it with a Developer ID and has Apple notarize it. The signature stays the same between releases, so macOS keeps the Screen Recording permission when Avora updates.

</div>
