---
title: "MOV to GIF on Mac: Convert a Screen Recording"
titleTemplate: false
description: "Turn a .mov screen recording into a GIF in your browser, without uploading it. Plus the ffmpeg command, recording straight to GIF, and smaller files."
headline: "Convert a Mac screen recording from MOV to GIF"
date: "2026-11-28"
updated: "2026-12-31"
keyword: "mov to gif"
faq: [{"q": "Can Mac record the screen as a GIF?", "a": "Not with the built-in tools; they save .mov files. Convert the .mov with the tool on this page or with ffmpeg, or record with an app that exports GIF, such as Avora."}, {"q": "Why is my screen recording GIF so large?", "a": "GIFs store up to 256 colors per frame and compress poorly. Record a smaller area, shorten it, and lower the frame rate and width."}, {"q": "Is my video uploaded when I convert it here?", "a": "No. The browser opens the file from your disk, reads its frames and writes the GIF in the same tab. The video is not sent anywhere."}]
---

<div class="post wrap">

# Convert a Mac screen recording from MOV to GIF

<p class="post-meta">By <a href="https://halit.org">Halit Sever</a> · <time datetime="2026-11-28">28 November 2026</time></p>

<p class="lead">A Mac saves screen recordings as .mov files, and a README, a support ticket or a chat often needs a GIF. Choose the recording below, pick the part you want and save it as a GIF. The file is not uploaded.</p>

<GifTool />

The converter opens anything your browser can play: .mov, .mp4 and .webm. It starts with the first 15 seconds, 800 pixels wide and 10 frames a second, which suits a short demo of an app. GIFs have no sound, so the audio is dropped. Large recordings take longer: a 15 second clip at 2880 × 1800 needed about half a minute in Chrome on a Mac.

## Why the Mac gives you a .mov

The Screenshot toolbar (<kbd>Shift</kbd> <kbd>Command</kbd> <kbd>5</kbd>) and QuickTime Player save screen recordings as .mov files. Apple's [macOS User Guide](https://support.apple.com/guide/mac-help/take-screenshots-or-screen-recordings-mh26782/mac) for macOS 27 Golden Gate describes no other format, and renaming the file to .gif does not change what is inside. You need a converter, or a recorder that exports GIF itself.

## Convert MOV to GIF with ffmpeg

For long recordings or many files, use ffmpeg in Terminal (`brew install ffmpeg` with Homebrew). This command builds the palette from the video itself:

```bash
ffmpeg -i "Screen Recording.mov" \
  -vf "fps=15,scale=960:-1:flags=lanczos,split[a][b];[a]palettegen[p];[b][p]paletteuse" \
  -loop 0 out.gif
```

`fps=15` and `scale=960:-1` set the frame rate and width; `palettegen` and `paletteuse` pick the best 256 colors for this clip, which looks much better than a fixed palette. `-loop 0` makes it loop.

## Record the screen straight to a GIF with Avora

[Avora](/), a free and open source recorder for macOS 14 or later, exports GIF directly.

1. Open **Settings…** (<kbd>Command</kbd> <kbd>,</kbd>) from Avora's menu bar menu.
2. In the export settings, set **Format** to **GIF**.
3. Pick a **Shape**: the recording's own, 16:9, 4:3, 1:1 square, 4:5, 3:4 or 9:16.
4. Record with <kbd>Control</kbd> <kbd>Option</kbd> <kbd>Command</kbd> <kbd>R</kbd> and stop with the same keys.

The GIF keeps Avora's look: zooms on your clicks, the smoothed cursor and the backdrop if you chose one. Avora's GIFs run at 15 frames per second and are at most 960 pixels wide, which keeps the files a reasonable size, and they loop forever. The file lands in `~/Movies/Avora` with a `.gif` extension, or on the clipboard if **After Recording** is set to copy. Save the settings as a preset to switch between GIF and MP4 quickly.

Already recorded the take as MP4? Open it with **Edit Last Recording…** (<kbd>Command</kbd> <kbd>E</kbd>) within 7 days, change the format to GIF and export again. The [zoom explainer](/blog/auto-zoom-screen-recording) shows what the zoom does in each frame.

## Keep GIFs small

- **Record a smaller area.** A window or a dragged area instead of the whole screen.
- **Keep it short.** GIF has no inter-frame compression as good as video, so size grows quickly with length.
- **Lower the frame rate and width.** 10-15 fps and 640-960 px wide are plenty for UI demos.
- **Avoid gradients and video.** GIF has 256 colors per frame; flat interfaces compress far better than photos or blurred backdrops.
- **Consider MP4.** GitHub, Slack and most sites play short MP4s inline, at a fraction of a GIF's size.

## FAQ

### Can Mac record the screen as a GIF?

Not with the built-in tools; they save .mov files. Convert the .mov with the tool on this page or with ffmpeg, or record with an app that exports GIF, such as Avora.

### Why is my screen recording GIF so large?

GIFs store up to 256 colors per frame and compress poorly. Record a smaller area, shorten it, and lower the frame rate and width.

### Is my video uploaded when I convert it here?

No. The browser opens the file from your disk, reads its frames and writes the GIF in the same tab. The video is not sent anywhere.

## Related posts

- [How to screen record on Mac](/blog/how-to-screen-record-on-mac)
- [Where do screen recordings go on Mac?](/blog/where-do-screen-recordings-go-on-mac)
- [Auto zoom in screen recordings: how it works](/blog/auto-zoom-screen-recording)
- [All posts](/blog/)

</div>
