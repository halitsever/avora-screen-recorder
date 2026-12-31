---
title: "QuickTime Screen Recording with Audio: Start, Stop, Save"
titleTemplate: false
description: "Record your Mac screen in QuickTime Player with your voice, the Mac's sound or both. Pick your macOS to get the steps, then stop, trim and save the file."
headline: "Record your screen with QuickTime Player"
date: "2026-11-28"
updated: "2026-12-30"
keyword: "quicktime screen recording"
faq: [{"q": "Does QuickTime screen recording record audio?", "a": "It records the microphone you choose under Options. For the Mac's own sound, choose Include System Audio on macOS 27 Golden Gate. Earlier versions need a virtual audio driver or another recorder."}, {"q": "How do I stop a QuickTime screen recording?", "a": "Press Command-Control-Esc or click the Stop button in the menu bar."}, {"q": "Can I pause a QuickTime screen recording?", "a": "No. Apple describes a pause only for movie recordings. For the screen, stop and start again, then join the clips in QuickTime Player."}, {"q": "Where are QuickTime screen recordings saved?", "a": "In the location chosen under Options in the Screenshot toolbar. The default is the desktop, as a .mov file."}, {"q": "Does QuickTime record the screen on Windows?", "a": "No. The Windows version was QuickTime 7, which Apple no longer supports. On Windows 11, the Snipping Tool records the screen."}]
---

<div class="post wrap">

# Record your screen with QuickTime Player

<p class="post-meta">By <a href="https://halit.org">Halit Sever</a> · <time datetime="2026-11-28">28 November 2026</time> · Updated <time datetime="2026-12-30">30 December 2026</time></p>

<p class="lead">In QuickTime Player, choose <b>File › New Screen Recording</b>, click <b>Record</b>, and press <kbd>Command</kbd> <kbd>Control</kbd> <kbd>Esc</kbd> to stop. The sound is the tricky part, because it depends on your macOS. Pick yours to see what to set.</p>

<StepFinder guide="audio" />

## Start a recording

1. Open **QuickTime Player** from Applications.
2. Choose **File › New Screen Recording** (<kbd>Control</kbd> <kbd>Command</kbd> <kbd>N</kbd>). The Screenshot toolbar appears at the bottom of the screen.
3. Choose **Record Entire Screen**, **Record Selected Portion** or, on macOS 26 and later, **Record Selected Window**.
4. Open **Options** to choose a microphone, the save location, a timer and whether to show mouse clicks.
5. Click **Record**.

These steps follow Apple's [QuickTime Player's screen recording guide](https://support.apple.com/guide/quicktime-player/record-your-screen-qtp97b08e666/mac) for macOS 27 Golden Gate, checked in November 2026.

## Recording with audio

QuickTime records sound only from what you pick under **Options**:

- **Your voice.** Choose a microphone, such as the MacBook's built-in mic or a USB mic.
- **The Mac's own sound.** On macOS 27 Golden Gate the Options menu has **Include System Audio**. On macOS 26 and earlier this option is missing, which is why many guides suggest a virtual driver such as BlackHole. [Record Mac system audio without BlackHole](/blog/record-mac-system-audio-without-blackhole) covers both cases.

### The recording has no sound

- **Microphone was set to None.** The choice sits under **Options**.
- **You expected the Mac's sound on macOS 26 or earlier.** The Options menu there has no such entry. We looked through the recorder's own menu texts on macOS 26.7 and found only **Microphone**.

Record five seconds and play them back before a long take.

## Stop the recording

Click the **Stop** button in the menu bar, or press <kbd>Command</kbd> <kbd>Control</kbd> <kbd>Esc</kbd>. When the menu bar is hidden, for example in a full screen app, the keyboard shortcut is the reliable way. More on that in [how to stop a screen recording on Mac](/blog/how-to-stop-screen-recording-on-mac).

If it does not react, see [the recording is stuck](/blog/how-to-stop-screen-recording-on-mac#the-recording-is-stuck).

### Can you pause it?

Not for the screen. Apple's guide describes a pause only for [movie recordings](https://support.apple.com/guide/quicktime-player/record-a-movie-qtp356b55534/mac), where you Option-click the record button. Stop, start a second recording and join the two clips afterwards.

## Trim and save

1. Open the recording in QuickTime Player and choose **Edit › Trim**.
2. Drag the yellow handles in the trimming bar. Everything outside them is cut.
3. Click **Trim**, then save with **File › Save**.

QuickTime can also split a movie into clips and rearrange them, as described in Apple's [trim guide](https://support.apple.com/guide/quicktime-player/trim-a-movie-or-clip-qtpf2115f6fd/mac) and the pages next to it.

## Export a smaller file

**File › Export As** offers 4K, 1080p, 720p and 480p. Each one writes a .mov file with H.264 or HEVC. QuickTime Player does not export MP4; if you need one, see [convert MOV to MP4 on a Mac](/blog/mov-to-mp4-mac).

To keep the original small, choose **SDR (Most Compatible)** under **Capture Format** in **Options**. It records H.264, while HDR records HEVC. The menu is there on supported Macs with macOS 26 or later.

## Record an iPhone or iPad screen

QuickTime can also record a phone, through a different menu entry:

1. Connect the iPhone or iPad to the Mac.
2. Choose **File › New Movie Recording**, not Screen Recording.
3. Open the menu next to the record button and pick your device under **Camera**. Pick it under **Microphone** too if you want its sound.
4. Click record, click again to stop, and save with **File › Save**.

## When you need more than a raw clip

QuickTime records exactly what was on the screen. [Avora](/) is a free, open source recorder for Mac that adds what a tutorial or demo usually needs, without a separate editor: zoom on every click, a larger and smoother cursor, your microphone and the Mac's audio on separate tracks, a camera bubble, captions, and export to MP4, ProRes or GIF. Start and stop it with <kbd>Control</kbd> <kbd>Option</kbd> <kbd>Command</kbd> <kbd>R</kbd> from any app. [Download Avora](https://github.com/halitsever/avora-screen-recorder/releases/latest).

## FAQ

### Does QuickTime screen recording record audio?

It records the microphone you choose under Options. For the Mac's own sound, choose Include System Audio on macOS 27 Golden Gate. Earlier versions need a virtual audio driver or another recorder.

### How do I stop a QuickTime screen recording?

Press Command-Control-Esc or click the Stop button in the menu bar.

### Can I pause a QuickTime screen recording?

No. Apple describes a pause only for movie recordings. For the screen, stop and start again, then join the clips in QuickTime Player.

### Where are QuickTime screen recordings saved?

In the location chosen under Options in the Screenshot toolbar. The default is the desktop, as a .mov file.

### Does QuickTime record the screen on Windows?

No. The Windows version was QuickTime 7, which Apple no longer supports. On Windows 11, the Snipping Tool records the screen.

## Related posts

- [How to stop a screen recording on Mac](/blog/how-to-stop-screen-recording-on-mac)
- [How to record screen and audio on Mac](/blog/how-to-record-screen-and-audio-on-mac)
- [Convert MOV to MP4 on a Mac or in any browser](/blog/mov-to-mp4-mac)
- [All posts](/blog/)

</div>
