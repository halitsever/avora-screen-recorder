---
title: Privacy
titleTemplate: What Avora Records, Stores and Sends
description: "What Avora records, where recordings stay on your Mac, what it sends over the internet, and what this website loads."
---

<div class="post wrap">

# Privacy

<p class="lead">Recordings stay on your Mac. Avora has no account, no ads and no analytics, and its developer receives nothing from it.</p>

## What Avora records {#records}

Avora records only between the moment you, or an assistant you let in, start a recording and the moment it stops. The menu bar shows a timer the whole time.

- **Screen:** the display, window or area you picked.
- **Pointer:** where it is, when a mouse button goes down and what the cursor looks like. Zooms are made from this.
- **Microphone, camera and the Mac's sound:** only the ones you turned on.
- **Keyboard:** nothing by default. **Show keyboard shortcuts** keeps shortcuts such as ⌘C, never plain typing. **Note when you type** keeps the moments you pressed a key, never which key.

## Where it stays {#stored}

Finished videos are in `~/Movies/Avora` until you delete them. The raw recordings they are made from are deleted after 7 days, or sooner with **Clear Raw Recordings** in the menu. They are in `~/Library/Application Support/Avora/Recordings`, and in the Mac App Store copy under `~/Library/Containers/app.avora.Avora`.

Finding private details and faces to blur happens on your Mac.

## What leaves your Mac {#sent}

- **Captions:** Apple's speech recognition writes them on your Mac when it supports the language you picked. For other languages macOS sends the sound to Apple, under [Apple's privacy policy](https://www.apple.com/legal/privacy/).
- **Updates:** the copy from GitHub asks GitHub's API for the latest release once a day and downloads an update when you install it. GitHub sees your IP address, like any server would. The Mac App Store copy doesn't do this, because the App Store installs updates.
- **AI assistants:** off until you turn on **Let AI assistants use Avora**. The assistant talks to Avora on your Mac, not over the internet. What it reads through Avora, such as a transcript, a list of your windows or the path of a video, may go to the company behind that assistant, under its own terms. While this is on, any app you run can connect.

## This website {#website}

- Visits are counted with [Cloudflare Web Analytics](https://www.cloudflare.com/web-analytics/), which sets no cookies.
- The heading font comes from Google Fonts, so Google sees your IP address.
- The site is hosted on GitHub Pages, which may keep server logs. See the [GitHub Privacy Statement](https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement).

Questions? Open an [issue on GitHub](https://github.com/halitsever/avora-screen-recorder/issues).

</div>
