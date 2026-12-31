---
title: "MOV to MP4 Converter: Free, No Upload, Same Quality"
titleTemplate: false
description: "Turn a MOV into an MP4 in your browser. The picture and sound are not encoded again, so nothing gets worse, and the file never leaves your device."
headline: "Convert MOV to MP4 on a Mac or in any browser"
date: "2026-11-28"
updated: "2026-12-31"
keyword: "convert mov to mp4 mac"
faq: [{"q": "Does converting MOV to MP4 lose quality?", "a": "Not with this converter, which copies the picture and sound as they are into an MP4 file. A converter that encodes the video again, such as HandBrake, loses a little."}, {"q": "Can I just rename .mov to .mp4?", "a": "Apple suggests it for H.264 files, and it often works. The inside is still a QuickTime movie, though, so a website or app can refuse it. Then you need a real MP4, which this converter writes."}, {"q": "Can QuickTime Player export MP4?", "a": "No. Export As writes QuickTime movies (.mov). macOS has a Terminal command, avconvert, that can write an MP4 without installing anything."}, {"q": "Is it safe to convert a video online?", "a": "Most online converters upload the file to their server. This one does the work in your browser, so a recording with private details stays on your device."}, {"q": "Can I convert iPhone videos?", "a": "Yes. They are usually HEVC with AAC sound, and both fit in an MP4. The place and camera details are left out of the new file."}]
---

<div class="post wrap">

# Convert MOV to MP4 on a Mac or in any browser

<p class="post-meta">By <a href="https://halit.org">Halit Sever</a> · <time datetime="2026-12-31">Updated 31 December 2026</time></p>

<p class="lead">Choose your .mov files and save them as .mp4. The converter runs on your own device, so there is no upload and no size limit from us. It works with the usual recordings from a Mac or an iPhone.</p>

<MovTool />

## Why this takes no time

MOV and MP4 are two kinds of package. Inside, a Mac or iPhone recording normally has H.264 or HEVC video and AAC sound, and both packages can hold those. So the converter leaves the picture and sound alone and writes a new list of contents around them. A 15-second test recording took a few milliseconds.

It does not work when the inside does not fit in an MP4. ProRes video and uncompressed sound, as some cameras and editing apps save them, have to be encoded again. The converter tells you if that is the case.

## In Terminal, without installing anything

macOS comes with a command named `avconvert`. This one also copies the video without encoding it:

```bash
avconvert -s "Screen Recording.mov" -p PresetPassthrough -o "Screen Recording.mp4"
```

For ProRes or uncompressed sound, let it encode the file again:

```bash
avconvert -s "Clip.mov" -p PresetHighestQuality -o "Clip.mp4"
```

Both were tested on macOS 26.7. The first gave a real MP4 from an H.264 recording. The second did so for a ProRes file and for a recording with uncompressed sound.

To convert every .mov in a folder, go there with `cd` and run:

```bash
for f in *.mov; do avconvert -s "$f" -p PresetPassthrough -o "${f%.mov}.mp4"; done
```

Videos copied from an iPhone often end in capital letters. For those, write `.MOV` in both places.

## In QuickTime Player and iMovie

QuickTime Player cannot do it. **File › Export As** writes QuickTime movies, and Apple's [export guide](https://support.apple.com/guide/quicktime-player/export-movies-qtp20e395859/mac) says that it does not export MP4.

iMovie can. Start a new movie, import the .mov, add it to the movie, then click the **Share** button and choose **Export File**. It encodes the video again, so it takes longer. Apple has the [full steps](https://support.apple.com/en-us/120755).

The same Apple page has a shorter way for H.264 files: change the ending of the name from .mov to .mp4. That changes only the name, so if a website still refuses the file, make a real MP4 with the converter above.

## HandBrake, to make the file smaller

[HandBrake](https://handbrake.fr) is a free, open source video converter for Mac, Windows and Linux.

1. Open HandBrake and drag the .mov file onto its window, or click **Open Source**.
2. Keep the default preset, **Fast 1080p30**, or pick another from the **Presets** list. HandBrake's General presets all use the MP4 container.
3. Check the **Format** is MP4 on the **Summary** tab, and choose a destination at the bottom.
4. Click **Start**.

HandBrake re-encodes the video, which takes a while for long files and can make the file smaller. Its [container documentation](https://handbrake.fr/docs/en/latest/technical/containers.html) notes that it may name the file .m4v when chapters or AC3 audio are enabled; there is a preference to keep .mp4.

## ffmpeg

If you have ffmpeg, it can copy the streams too:

```bash
ffmpeg -i "Screen Recording.mov" -c copy "Screen Recording.mp4"
```

`-c copy` is ffmpeg's [stream copy](https://ffmpeg.org/ffmpeg.html#Stream-copy) mode, so it finishes in seconds and the quality does not change. If ffmpeg reports that a codec is not supported in MP4, drop `-c copy` and let it re-encode. ffmpeg is not part of macOS; it is commonly installed with Homebrew (`brew install ffmpeg`).

## Skip the conversion: record to MP4

[Avora](/), a free and open source screen recorder for Mac (macOS 14 or later), exports straight to MP4. Under its export settings, H.264 and HEVC produce `.mp4` files, ProRes 422 HQ produces `.mov` and GIF produces `.gif`, in shapes from 16:9 to 9:16. The finished video lands in `~/Movies/Avora` and can be copied to the clipboard on export, so it pastes into a chat or an upload form as it is. Start and stop with <kbd>Control</kbd> <kbd>Option</kbd> <kbd>Command</kbd> <kbd>R</kbd> in any app. [Download Avora](https://github.com/halitsever/avora-screen-recorder/releases/latest).

## FAQ

### Does converting MOV to MP4 lose quality?

Not with this converter, which copies the picture and sound as they are into an MP4 file. A converter that encodes the video again, such as HandBrake, loses a little.

### Can I just rename .mov to .mp4?

Apple suggests it for H.264 files, and it often works. The inside is still a QuickTime movie, though, so a website or app can refuse it. Then you need a real MP4, which this converter writes.

### Can QuickTime Player export MP4?

No. Export As writes QuickTime movies (.mov). macOS has a Terminal command, avconvert, that can write an MP4 without installing anything.

### Is it safe to convert a video online?

Most online converters upload the file to their server. This one does the work in your browser, so a recording with private details stays on your device.

### Can I convert iPhone videos?

Yes. They are usually HEVC with AAC sound, and both fit in an MP4. The place and camera details are left out of the new file.

## Related posts

- [Where do screen recordings go on Mac?](/blog/where-do-screen-recordings-go-on-mac)
- [Convert a screen recording from MOV to GIF](/blog/screen-recording-to-gif-mac)
- [Record your screen with QuickTime Player](/blog/quicktime-screen-recording)
- [All posts](/blog/)

</div>
