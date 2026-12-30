---
title: "How to Stop Screen Recording on Mac, Even If It Is Stuck"
titleTemplate: false
description: "Press Command-Control-Esc or click Stop in the menu bar. If the button is hidden, the shortcut fails or the recording is frozen, find the fix for your case."
headline: "Two ways to stop a screen recording on your Mac"
date: "2026-11-28"
updated: "2026-12-30"
keyword: "how to stop screen recording on mac"
faq: [{"q": "What is the shortcut to stop screen recording on a Mac?", "a": "Command-Control-Esc stops a recording made with the Screenshot toolbar or QuickTime Player."}, {"q": "Why can't I stop my screen recording on Mac?", "a": "Usually the Stop button is hidden, because the menu bar disappears when an app is in full screen. Move the pointer to the top of the screen or press Command-Control-Esc. If the recorder is frozen, quit screencaptureui in Activity Monitor."}, {"q": "Does stopping a recording save it automatically?", "a": "Yes. The built-in recorder saves the file after you stop, to the desktop unless you chose another place under Options."}, {"q": "Can a Mac screen recording stop by itself after a set time?", "a": "The Screenshot toolbar's timer only delays the start. In Terminal, screencapture -V 60 demo.mov records for 60 seconds and then stops."}]
---

<div class="post wrap">

# Two ways to stop a screen recording on your Mac

<p class="post-meta">By <a href="https://halit.org">Halit Sever</a> · <time datetime="2026-11-28">28 November 2026</time> · Updated <time datetime="2026-12-30">30 December 2026</time></p>

<p class="lead">Press <kbd>Command</kbd> <kbd>Control</kbd> <kbd>Esc</kbd>, or click the Stop button in the menu bar. Both work whether you started from the Screenshot toolbar or from QuickTime Player. If neither does, pick what you see and get the steps for it.</p>

<StepFinder guide="stop" />

## Stop the built-in recorder

- **Click the Stop button in the menu bar.** While recording, a small stop button (a square in a circle) sits near the right end of the menu bar. Click it once.
- **Or press <kbd>Command</kbd> <kbd>Control</kbd> <kbd>Esc</kbd>.** This stops the recording from the keyboard, which is handy when the menu bar is hidden.

The recording is saved as soon as it stops. By default it goes to the desktop as a .mov file named "Screen Recording" plus the date and time, and a thumbnail appears in the corner for a few seconds. To cancel before recording starts, press <kbd>Esc</kbd>.

The macOS steps were checked against Apple's [macOS User Guide](https://support.apple.com/guide/mac-help/take-screenshots-or-screen-recordings-mh26782/mac) for macOS 27 Golden Gate and [Apple's screen recording guide](https://support.apple.com/en-us/102618) in November 2026.

## QuickTime Player recordings

In QuickTime Player, **File › New Screen Recording** (<kbd>Control</kbd> <kbd>Command</kbd> <kbd>N</kbd>) opens the same Screenshot toolbar, so the recording is stopped the same way: the Stop button in the menu bar or <kbd>Command</kbd> <kbd>Control</kbd> <kbd>Esc</kbd>.

## The Stop button is not there

- **An app is in full screen.** The menu bar hides. Move the pointer to the top edge of the screen to show it, or press <kbd>Command</kbd> <kbd>Control</kbd> <kbd>Esc</kbd>.
- **The menu bar is set to hide automatically.** Move the pointer to the top edge of the screen to bring it back.
- **Too many menu bar icons.** On a small screen, icons can be pushed under the camera notch. The keyboard shortcut still works.
- **You recorded with another app.** Third-party recorders have their own stop control. Check that app's icon in the menu bar or its window.

## The recording is stuck

A long recording takes a moment to save, so give it time first. If nothing happens:

1. Click the Stop button in the menu bar, even if the shortcut did nothing. Some Mac owners reported that the shortcut stopped working in macOS 15.0 and came back in 15.2, so an update can be the fix.
2. Open **Activity Monitor** and search for **screencaptureui**. That is the Screenshot recorder, and it runs the recording for QuickTime Player too, which is why force quitting QuickTime may change nothing.
3. Select it, click the Stop button in the toolbar and choose **Quit**. Use **Force Quit** only if that fails. Apple describes both on its [force quit page](https://support.apple.com/en-us/102586).

Quitting the recorder this way can cost you the recording.

## Stop after a set time

The timer under **Options** only delays the start. To record for a fixed time, use the `screencapture` command that comes with macOS. This one records the screen for 60 seconds and stops:

```bash
screencapture -V 60 ~/Desktop/demo.mov
```

Add `-g` for the default microphone and `-k` to show clicks. These options come from the command's own manual on macOS 26.7 (`man screencapture`). Terminal needs permission to record the screen the first time.

## The recording stops by itself

macOS rarely says why. Check these in order:

- **Free space.** Look in **System Settings › General › Storage**. A full disk leaves no room for the file.
- **Sleep.** Keep the lid open and the display awake. `caffeinate -d` in Terminal does that until you press <kbd>Control</kbd> <kbd>C</kbd>.
- **The save location.** Pick a folder on the Mac itself under **Options**, not a network or external drive.
- **An update.** Install the latest version of macOS and try a short recording.

## Something is recording and you do not know what

A purple dot in the menu bar means the system audio is being recorded, an orange dot means the microphone is on, and only one dot is shown at a time. Open **Control Center** to see more. To stop an app for good, open **System Settings › Privacy & Security › Screen & System Audio Recording** and switch it off there. Apple explains the list in [its privacy guide](https://support.apple.com/guide/mac-help/control-access-screen-system-audio-recording-mchld6aa7d23/mac).

## Stop, pause or restart in Avora

[Avora](/) is a free, open source screen recorder for Mac (macOS 14 or later). It lives in the menu bar and can be stopped three ways:

- Choose **Stop Recording** from Avora's menu bar menu.
- Press <kbd>Control</kbd> <kbd>Option</kbd> <kbd>Command</kbd> <kbd>R</kbd> in any app. The same shortcut starts a recording.
- Click **Stop** in Avora's own window, if it is open. The button shows how long you have been recording.

While recording, <kbd>Control</kbd> <kbd>Option</kbd> <kbd>Command</kbd> <kbd>P</kbd> pauses and resumes, and the video, the sound and the clicks all skip the paused time together. <kbd>Control</kbd> <kbd>Option</kbd> <kbd>Command</kbd> <kbd>Delete</kbd> throws the take away and starts again, and **Discard Recording…** in the menu drops it without saving.

When Avora stops, it renders the video with the automatic zoom and your chosen look, then saves it to `~/Movies/Avora` and opens Finder on it, or copies it to the clipboard, depending on **After Recording** in **Settings…**. More on that in [where screen recordings go on Mac](/blog/where-do-screen-recordings-go-on-mac).

## FAQ

### What is the shortcut to stop screen recording on a Mac?

Command-Control-Esc stops a recording made with the Screenshot toolbar or QuickTime Player.

### Why can't I stop my screen recording on Mac?

Usually the Stop button is hidden, because the menu bar disappears when an app is in full screen. Move the pointer to the top of the screen or press Command-Control-Esc. If the recorder is frozen, quit screencaptureui in Activity Monitor.

### Does stopping a recording save it automatically?

Yes. The built-in recorder saves the file after you stop, to the desktop unless you chose another place under Options.

### Can a Mac screen recording stop by itself after a set time?

The Screenshot toolbar's timer only delays the start. In Terminal, screencapture -V 60 demo.mov records for 60 seconds and then stops.

## Related posts

- [How to screen record on Mac](/blog/how-to-screen-record-on-mac)
- [How to record screen and audio on Mac](/blog/how-to-record-screen-and-audio-on-mac)
- [Where do screen recordings go on Mac?](/blog/where-do-screen-recordings-go-on-mac)
- [All posts](/blog/)

</div>
