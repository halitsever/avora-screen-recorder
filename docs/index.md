---
title: Avora
titleTemplate: Open Source Screen Recorder for Mac with Auto Zoom
ogTitle: 'Avora: a Mac screen recorder your AI assistant can run'
---

<HeroSection>

# A Mac screen recorder your AI assistant can run

Ask Claude or Cursor to record your screen. Avora records while you work, zooms in where you click and saves the finished video. You can also press record yourself.

<div class="ctas"><a class="btn primary" href="https://github.com/halitsever/avora-screen-recorder/releases/latest">Download</a><a href="#mcp">Connect your assistant</a></div>

<p class="meta">Free and open source. Needs macOS 14 or later.</p>

</HeroSection>

<DocSection id="mcp" class="split">

## Connect your assistant

Avora has a built-in [MCP](https://modelcontextprotocol.io) server. In **Settings…**, open **MCP** and turn on **Let AI assistants use Avora**. Then add it to Claude Code:

```sh
claude mcp add --scope user avora -- /Applications/Avora.app/Contents/MacOS/Avora mcp
```

For Claude Desktop, Cursor and others, the same settings page has a config to copy.

Your assistant can record a screen, a window or an area, export the video as a GIF, vertical or in 4K, and read the transcript. Avora does the recording, not the clicking. When your assistant does the clicking, the video can show its pointer and zoom in there too.

The server is off until you turn it on and runs only on your Mac. While it is on, any app you run can connect to it. The menu bar shows every recording, and you can stop it there.

</DocSection>

<DocSection id="using" class="split">

## What it does

<dl class="features">
<div><dt>Screen, window or area</dt><dd>A window stays in the video when you move it or cover it.</dd></div>
<div><dt>Sound</dt><dd>Your microphone and the Mac's own sound, on separate tracks.</dd></div>
<div><dt>Camera</dt><dd>A bubble in the corner, next to the screen, or full frame.</dd></div>
<div><dt>Captions</dt><dd>Written on your Mac. Burn them in or save an .srt file.</dd></div>
<div><dt>Editor</dt><dd>Cut, change speed, adjust zooms and blur private details.</dd></div>
<div><dt>Export</dt><dd>MP4, ProRes or GIF, from 16:9 to 9:16, up to 4K.</dd></div>
</dl>

Start and stop from the menu bar or with <kbd>⌃⌥⌘R</kbd>. The [guide](./guide) covers every setting.

</DocSection>

<DocSection id="zoom" class="split">

## How the zoom works

Avora records the screen without the pointer and logs where it moves and clicks. Each click becomes a zoom that starts 0.3 seconds before it, so the view is already moving when you click. Clicks close together share one zoom.

While zoomed in, the view follows the area you work in and ignores small movements. The pointer is drawn back in at the end, larger and smoother. You can move, resize or remove any zoom in the editor.

[Read how it decides where to zoom](./blog/auto-zoom-screen-recording).

</DocSection>

<DocSection id="backgrounds" class="split">

## Backgrounds

A recording fills the frame unless you pick a backdrop. There are twelve built in, or use a color, a picture or your wallpaper.

<BackgroundPicker />

</DocSection>

<DocSection id="install" class="split">

## Install

Download `Avora.zip`, unzip it and move Avora to Applications. Releases are signed and notarized by Apple. Avora checks for a new version once a day and installs it when you say so.

<div class="ctas"><a class="btn primary" href="https://github.com/halitsever/avora-screen-recorder/releases/latest">Download</a><a href="./guide#build">Build from source</a></div>

Coming from Screen Studio? See [how Avora compares](./screen-studio-alternative), including what it can't do yet.

</DocSection>
