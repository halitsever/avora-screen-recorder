---
title: "SRT File: What It Is, How to Open, Check and Fix One"
titleTemplate: false
description: "An SRT file is a plain text subtitle file. Open yours in the browser, find what is broken, shift the timing and save it as .srt, .vtt or text."
headline: "SRT files: what they are and how they work"
date: "2026-11-28"
updated: "2026-12-30"
keyword: "what is a .srt file"
faq: [{"q": "What is an SRT file used for?", "a": "For subtitles or captions that sit next to a video instead of inside it. Players and video sites show the text at the times written in the file."}, {"q": "How do I open an SRT file?", "a": "With the viewer on this page, or any text editor such as TextEdit or Notepad. To watch it with the video, give both files the same name and open the video in a player such as VLC."}, {"q": "How do I fix subtitles that are out of sync?", "a": "If they are late or early by the same amount all the way through, move every time by that many seconds. If the gap grows during the video, the times have to be stretched to match its frame rate."}, {"q": "Why does my SRT file show strange letters?", "a": "The file was saved in an older encoding than UTF-8. Open it in the encoding it was written in, then save it as UTF-8."}, {"q": "Can I make an SRT file automatically?", "a": "Yes. Avora writes one from the speech in a screen recording when Save captions as an .srt file is on in its Captions settings."}]
---

<div class="post wrap">

# SRT files: what they are and how they work

<p class="post-meta">By <a href="https://halit.org">Halit Sever</a> · <time datetime="2026-11-28">28 November 2026</time></p>

<p class="lead">An .srt file holds subtitles as plain text, separate from the video. Open yours below to read it, see what is wrong with it and move its timing.</p>

<SrtTool />

It starts with a small example that has four mistakes in it: dots instead of commas, a missing blank line, a skipped number and two subtitles that overlap. **Save fixed .srt** writes the file again with clean numbers, commas and blank lines, in UTF-8. Times that overlap are reported but left alone, because only you know which one is right.

## SRT file format, with an example

The name comes from SubRip, a program that extracted subtitles and their timings from DVDs into text files. An SRT file is a list of cues. Each cue has a number, a time range and one or more lines of text, followed by a blank line:

```text
1
00:00:01,200 --> 00:00:04,000
This is the new export panel.

2
00:00:04,500 --> 00:00:07,850
Pick a shape, then click Export.
```

- **The number** counts up from 1.
- **The times** are `hours:minutes:seconds,milliseconds`, with a comma before the milliseconds, and `-->` between start and end.
- **The text** is shown from the start time to the end time. A cue can have two lines.

Some files carry simple tags such as `<i>` for italics, and whether they show depends on the player. There is no fixed text encoding either, which is where broken letters come from. The US Library of Congress describes it in its [format description for SubRip](https://www.loc.gov/preservation/digital/formats/fdd/fdd000569.shtml).

## SRT, burned-in captions and closed captions

- **Burned-in (open) captions** are drawn into the video frames. Everyone sees them and they cannot be turned off.
- **An .srt file** is a separate track. Players show it when the viewer turns captions on, it can be translated, and the text can be indexed. YouTube, for example, accepts .srt uploads for a video's captions.

## How to open an SRT file

- **In the browser:** use the viewer at the top of this page.
- **On a Mac:** open it with TextEdit. Choose **Format › Make Plain Text** before saving.
- **On Windows:** right-click it, choose **Open with** and pick Notepad.
- **With the video:** give both files the same name, such as `demo.mp4` and `demo.srt`, in the same folder. VLC then loads the subtitles by itself. For a file with another name, use **Subtitle › Add Subtitle File** in VLC.

## Fix the timing

First find out which of two faults you have. Compare a line near the start of the video with one near the end.

- **The gap is the same at both ends.** Type it in **Move by seconds**. Use a minus sign when the subtitles come too late.
- **The gap grows.** The subtitles were made for another frame rate. A file timed for 25 fps runs about 2.5 minutes short over an hour of 23.976 fps video. Pick the matching line under **Drifts apart over time?**, then move the whole file if a fixed gap is left.

## Fix broken letters

If `ş` or `é` shows up as a wrong sign, the file is in an older encoding. The viewer tries UTF-8 and UTF-16 first. When neither fits, it asks which script the file was written in. Pick it, check a line you know, and save. The new file is UTF-8, which current players and video sites expect.

## SRT, VTT and plain text

Web pages use a sister format, WebVTT. It begins with the line `WEBVTT`, writes milliseconds after a dot and does not need numbers. The HTML `<track>` element reads .vtt and not .srt, so convert the file when the video plays on your own site. **Save text only** drops the times and leaves the words, for a transcript or a translation.

## Make an SRT file

Typing timestamps by hand is slow. [Avora](/), a free and open source screen recorder for Mac, writes the file for you from what you said in the recording:

1. In Avora's **Settings…**, under **Captions**, turn on **Save captions as an .srt file**. Pick the language or keep **Same as this Mac**.
2. Record, then export. Avora transcribes the microphone track (or the Mac's sound, when no microphone was recorded) with Apple's speech recognition, on the Mac whenever the language supports it.
3. The .srt file is saved next to the video with the same name. Its times match the edited video, so cuts and speed changes are already taken into account.

To fix a misheard word first, open the take with **Edit Last Recording…** and edit the caption text. **Burn captions into the video** in the same section draws them into the frames instead, or as well. The step-by-step is in [add captions to a video on Mac](/blog/add-captions-to-video-mac). [Download Avora](https://github.com/halitsever/avora-screen-recorder/releases/latest).

## FAQ

### What is an SRT file used for?

For subtitles or captions that sit next to a video instead of inside it. Players and video sites show the text at the times written in the file.

### How do I open an SRT file?

With the viewer on this page, or any text editor such as TextEdit or Notepad. To watch it with the video, give both files the same name and open the video in a player such as VLC.

### How do I fix subtitles that are out of sync?

If they are late or early by the same amount all the way through, move every time by that many seconds. If the gap grows during the video, the times have to be stretched to match its frame rate.

### Why does my SRT file show strange letters?

The file was saved in an older encoding than UTF-8. Open it in the encoding it was written in, then save it as UTF-8.

### Can I make an SRT file automatically?

Yes. Avora writes one from the speech in a screen recording when Save captions as an .srt file is on in its Captions settings.

## Related posts

- [Convert MOV to MP4 on a Mac or in any browser](/blog/mov-to-mp4-mac)
- [Editing a screen recording on a Mac](/blog/edit-screen-recording-mac)
- [Add captions to a video on your Mac](/blog/add-captions-to-video-mac)
- [All posts](/blog/)

</div>
