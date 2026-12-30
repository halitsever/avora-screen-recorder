---
title: "BlackHole Audio on Mac: Set Up, Fix, Uninstall or Skip It"
titleTemplate: false
description: "Pick what you need from BlackHole on Mac: set it up, fix silence or crackling, or uninstall it. Plus how to record system audio with no driver at all."
headline: "Capture your Mac's system audio, no BlackHole needed"
date: "2026-11-28"
updated: "2026-12-30"
keyword: "blackhole audio mac"
faq: [{"q": "Do I need BlackHole to record system audio on Mac?", "a": "Often not. On macOS 27 the Screenshot toolbar has Include System Audio. On macOS 13 or later, apps such as OBS record the Mac's sound directly. Avora does it from macOS 14."}, {"q": "Why can't I hear anything while using BlackHole?", "a": "The Mac is sending its sound only to BlackHole, which has no speaker. Create a Multi-Output Device in Audio MIDI Setup with your speakers first and BlackHole second, and use that as the output."}, {"q": "How do I uninstall BlackHole on Mac?", "a": "Run the uninstaller from BlackHole's GitHub page for the version you have, or delete BlackHole2ch.driver from /Library/Audio/Plug-Ins/HAL and restart Core Audio. If you installed it with Homebrew, run brew uninstall blackhole-2ch."}, {"q": "Where is BlackHole after I install it?", "a": "It is a driver, not an app, so it isn't in the Applications folder. It shows up in Audio MIDI Setup and in the Sound settings."}, {"q": "Which BlackHole should I install, 2ch or 16ch?", "a": "2ch is enough for recording the Mac's sound, which is stereo. 16ch and 64ch are for routing many channels between music apps."}]
---

<div class="post wrap">

# Capture your Mac's system audio, no BlackHole needed

<p class="post-meta">By <a href="https://halit.org">Halit Sever</a> · <time datetime="2026-11-28">28 November 2026</time> · Updated <time datetime="2026-12-30">30 December 2026</time></p>

<p class="lead">BlackHole is a free audio driver that lets a recorder hear the Mac's own sound. Newer Macs can often do that without it. Pick what you need below, or see how to <a href="#record-system-audio-without-blackhole">skip BlackHole</a>.</p>

<StepFinder guide="blackhole" />

The steps follow BlackHole's [README](https://github.com/ExistentialAudio/BlackHole) and [wiki](https://github.com/ExistentialAudio/BlackHole/wiki/Multi-Output-Device), read on 30 December 2026. The newest version that day was 0.7.1. We did not install it for this post.

## Record system audio without BlackHole

| Your macOS | What to use |
| --- | --- |
| 27 | The Screenshot toolbar |
| 14 to 26 | OBS or Avora |
| 13 | OBS |
| 12 or earlier | BlackHole |

### On macOS 27

1. Press <kbd>Shift</kbd> <kbd>Command</kbd> <kbd>5</kbd> and click **Options**.
2. Choose **Include System Audio**. Pick a microphone too if you want your voice.
3. Click **Record**.

[Apple's guide](https://support.apple.com/en-us/102618) has the rest. macOS 26 and earlier don't have this option.

### On macOS 13 to 26

Use an app that asks macOS for the sound directly, through Apple's ScreenCaptureKit:

- **OBS Studio** 30 or later has a **macOS Audio Capture** source. The [OBS guide](https://obsproject.com/kb/macos-desktop-audio-capture-guide) shows the setup.
- **[Avora](/)** is our free recorder for macOS 14 or later. Turn on **Record system audio** in **Settings…**. Your voice and the Mac's sound go on separate tracks.

If BlackHole is still installed, set the Mac's output back to your speakers first.

## Only the sound, without video

With BlackHole set up, open QuickTime Player and choose **File › New Audio Recording**. Click the arrow next to the record button and pick BlackHole as the microphone.

Without BlackHole, record the screen with sound, open the video in QuickTime Player and choose **File › Export As › Audio Only**.

## How to install BlackHole on Mac

Get it from [existential.audio](https://existential.audio/blackhole), or with Homebrew:

```sh
brew install blackhole-2ch
```

Close your audio apps first and restart the Mac afterwards. Take **2ch**: the Mac's sound is stereo, so more channels don't help. BlackHole won't appear in Applications. Look for it in **Audio MIDI Setup**.

## How to uninstall BlackHole on Mac

Set the Mac's sound output back to your speakers, then use the way that matches your install.

**With the uninstaller.** Download the one for your version from the [README](https://github.com/ExistentialAudio/BlackHole#uninstallation-instructions) and run it.

**With Homebrew**, if you installed it that way:

```sh
brew uninstall blackhole-2ch
```

**By hand.** See which version is there:

```sh
ls /Library/Audio/Plug-Ins/HAL
```

Delete that driver and restart the Mac's sound system. This is for 2ch. Change the name for 16ch or 64ch:

```sh
sudo rm -rf /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver
sudo killall -9 coreaudiod
```

Check the name before you press Return, because `rm` deletes without asking. The folder can also hold drivers from other apps.

Last, open **Audio MIDI Setup** and remove the Multi-Output or Aggregate Device you made, if it is still listed.

## When BlackHole is still the better choice

- You send sound from one app into another, such as a music app into a call.
- Your Mac runs macOS 12 or earlier. BlackHole works from macOS 10.10.
- Your recorder only accepts a microphone.

A few apps don't work with a Multi-Output Device at all. The README names Apple Podcasts, Apple Messages and HDHomeRun.

## FAQ

### Do I need BlackHole to record system audio on Mac?

Often not. On macOS 27 the Screenshot toolbar has Include System Audio. On macOS 13 or later, apps such as OBS record the Mac's sound directly. Avora does it from macOS 14.

### Why can't I hear anything while using BlackHole?

The Mac is sending its sound only to BlackHole, which has no speaker. Create a Multi-Output Device in Audio MIDI Setup with your speakers first and BlackHole second, and use that as the output.

### How do I uninstall BlackHole on Mac?

Run the uninstaller from BlackHole's GitHub page for the version you have, or delete BlackHole2ch.driver from /Library/Audio/Plug-Ins/HAL and restart Core Audio. If you installed it with Homebrew, run brew uninstall blackhole-2ch.

### Where is BlackHole after I install it?

It is a driver, not an app, so it isn't in the Applications folder. It shows up in Audio MIDI Setup and in the Sound settings.

### Which BlackHole should I install, 2ch or 16ch?

2ch is enough for recording the Mac's sound, which is stereo. 16ch and 64ch are for routing many channels between music apps.

## Related posts

- [How to record screen and audio on Mac](/blog/how-to-record-screen-and-audio-on-mac)
- [QuickTime screen recording with audio](/blog/quicktime-screen-recording)
- [OBS alternatives for Mac, compared](/blog/obs-alternatives-for-mac)
- [All posts](/blog/)

</div>
