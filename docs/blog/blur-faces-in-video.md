---
title: "How to Blur Faces in a Video or Photo, No Upload"
titleTemplate: false
description: "Blur or black out faces in a video or photo right in your browser, free and without uploading it. Also: YouTube's own blur, Photos on Mac, and automatic blur."
headline: "Blur faces in a video or photo"
date: "2026-11-28"
updated: "2026-12-31"
keyword: "how to blur faces in video"
faq: [{"q": "How do I blur a face that moves in a video?", "a": "Draw a box over the face, go forward a second or two, and drag the box back onto the face. Repeat until the end. The box glides between those places."}, {"q": "Can iMovie blur faces?", "a": "iMovie has no blur that follows a face. Use the tool on this page, YouTube Studio's face blur, or an app that finds faces for you, such as Avora."}, {"q": "Can a blurred face be made visible again?", "a": "A light blur can leave a face recognizable. Large pixels or a black box remove far more. The tool on this page puts at most seven squares along the longer side of a box."}, {"q": "Is my video uploaded?", "a": "No. The tool on this page works inside your browser, and Avora works on your Mac."}]
---

<div class="post wrap">

# Blur faces in a video or photo

<p class="post-meta">By <a href="https://halit.org">Halit Sever</a> · <time datetime="2026-11-28">28 November 2026</time> · Updated <time datetime="2026-12-31">31 December 2026</time></p>

<p class="lead">Choose a file, draw a box over each face and save the result. It works for number plates, names and addresses too.</p>

<BlurTool />

## How to blur a face that moves

1. Go to the start of the video and draw a box over the face.
2. Move the slider forward a second or two and drag the box back onto the face.
3. Repeat to the end. Between two places the box glides in a straight line, so set more of them where someone turns quickly.
4. If the person leaves the picture, press **End it here**.
5. Press **Make the video**, then watch the result once at full size.

Make the box a little larger than the face. For somebody who hardly moves, one large box is enough.

## Pixels or a black box?

A light blur can still leave a face recognizable to people who know the person. That is why the tool uses large squares, at most seven along the longer side of a box.

Take the black box for text, such as a card number, a password or an address. It leaves nothing to guess from. Hair, clothes, a voice or a room can also give a person away.

A saved photo is drawn anew, so details stored in the original file, such as the place it was taken, are not copied.

## Blur faces on YouTube

If the video goes to YouTube anyway, [YouTube Studio](https://support.google.com/youtube/answer/9057652) can do it on a computer:

1. Open **Content**, click the video and choose **Editor**.
2. Select **Blur**, then **Face blur**, and wait for the processing.
3. Pick the faces and click **Apply**, then **Save**.

**Custom blur** covers anything else, and **Track object** makes it follow. YouTube says saved changes can no longer be undone with "Revert to original", so keep your own copy.

## Blur a face in a photo on a Mac

The tool above takes photos too. In Apple's Photos app, **Clean Up** covers a face you circle with a mosaic, [as CNET shows](https://www.cnet.com/tech/services-and-software/how-to-use-apples-clean-up-tool-to-remove-unwanted-people-and-things-from-your-photos/). It [needs](https://support.apple.com/en-us/121429) a Mac with M1 or later and macOS 15.1 or later.

QuickTime Player has no blur. iMovie has none that follows a face.

## Find faces automatically on a Mac

[Avora](/) is a free, open source screen recorder for Mac (macOS 14 or later). Its editor can look through a recording and blur private things for you, using Apple's Vision framework on your Mac. Nothing is uploaded.

1. Record as usual, then choose **Edit Last Recording…** (<kbd>Command</kbd> <kbd>E</kbd>) from Avora's menu bar menu.
2. Click **Auto Blur** in the editor's toolbar and choose:
   - **Blur Faces** to find faces on screen. Avora reads two frames per second.
   - **Blur Private Info** to find email addresses, phone numbers, card numbers (checked with the Luhn digit check), IBANs (checked with their checksum) and keys or tokens, such as API keys. Text is read once per second, and a frame that has not changed reuses the previous result.
3. Each find becomes a blur on the timeline in the **Blur & highlight** lane. Sightings of the same thing in nearby frames are joined into one blur, which starts a moment early and ends a moment late, because the thing may have appeared between two frames that were read.
4. Check the results, delete a blur you do not want, and export.

If nothing is found, Avora says so, for example "No faces were found on screen."

## Add or adjust a blur by hand

Automatic detection can miss a face in profile or text in an unusual font, so look through the video before you share it. In the **Blur & highlight** lane, **Add Blur** places a new area that you resize and time with the playhead (**Start at Playhead**, **End at Playhead**). A mask can also be a **Highlight**, which keeps the area bright and dims the rest. Blurs fade in and out at their ends, and the blur is strong enough that text under it cannot be read back.

## Before you share

- Watch the finished video once at full size. A box that is a few frames late shows exactly what you wanted to hide.
- Look at mirrors, windows and screens in the background.
- If somebody else appears in it, ask them first.

The rest of the editor, from cutting clips to speeding up typing, is in [how to edit a screen recording on Mac](/blog/edit-screen-recording-mac). [Download Avora](https://github.com/halitsever/avora-screen-recorder/releases/latest).

## FAQ

### How do I blur a face that moves in a video?

Draw a box over the face, go forward a second or two, and drag the box back onto the face. Repeat until the end. The box glides between those places.

### Can iMovie blur faces?

iMovie has no blur that follows a face. Use the tool on this page, YouTube Studio's face blur, or an app that finds faces for you, such as Avora.

### Can a blurred face be made visible again?

A light blur can leave a face recognizable. Large pixels or a black box remove far more. The tool on this page puts at most seven squares along the longer side of a box.

### Is my video uploaded?

No. The tool on this page works inside your browser, and Avora works on your Mac.

## Related posts

- [How to screen record on Mac](/blog/how-to-screen-record-on-mac)
- [Editing a screen recording on a Mac](/blog/edit-screen-recording-mac)
- [Add captions to a video on your Mac](/blog/add-captions-to-video-mac)
- [All posts](/blog/)

</div>
