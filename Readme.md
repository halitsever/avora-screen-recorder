<p align="center" class="logo-section">
<img src="Resources/Brand/AppIcon/avora-icon-256.png" alt="Avora app icon" height="80" width="80"/>
</br>
<img src="https://halitsever-api.vercel.app/api/repo-title?title=Avora">

<p align="center">
Open-source screen recorder for Mac with automatic click-to-zoom, a smooth cursor and backgrounds that turns a raw take into a finished, shareable video. A free alternative to Screen Studio, built with Swift and ScreenCaptureKit.<br>
<br/>
<br/>
<img src="https://img.shields.io/github/sponsors/halitsever" alt="GitHub Sponsors"/>
</p>
<p align="center">
<a align="center" href="https://projects.halit.org/avora-screen-recorder/">Documentation</a>
  </p>
</p>

<p align="center">
<img src="https://halitsever-api.vercel.app/api/details"/>
</p>

- [**Automatic zoom**](https://projects.halit.org/avora-screen-recorder/#zoom) - every click zooms the video in on that spot, and the camera follows the area you work in.
- [**Smooth cursor**](https://projects.halit.org/avora-screen-recorder/#zoom) - Avora draws the cursor itself, larger and with smoothed movement.
- [**Motion blur**](https://projects.halit.org/avora-screen-recorder/#zoom) - zooms, pans and the cursor smear naturally within each frame.
- [**Sound**](https://projects.halit.org/avora-screen-recorder/guide#sound) - record your microphone and the Mac's audio; your voice is evened out or cleaned of background noise on export.
- [**Camera**](https://projects.halit.org/avora-screen-recorder/guide#camera) - a bubble in any corner that steps aside when the screen zooms in, or side by side and full screen, lined up with your voice.
- [**Captions**](https://projects.halit.org/avora-screen-recorder/guide#captions) - captions written on your Mac from what you say, burned in or saved as .srt.
- [**Screen, window or area**](https://projects.halit.org/avora-screen-recorder/guide#record) - record the whole display, one window or an area you drag out, and pause with ⌃⌥⌘P.
- [**Backgrounds**](https://projects.halit.org/avora-screen-recorder/#backgrounds) - off by default, so the recording fills the video. Turn one on for twelve gradients, a color, your own picture or your wallpaper, behind a screen with rounded corners and a soft shadow.
- [**Menu bar first**](https://projects.halit.org/avora-screen-recorder/guide#record) - start and stop recording from the menu bar, Avora's own window, or ⌃⌥⌘R in any app.
- [**Editor**](https://projects.halit.org/avora-screen-recorder/guide#editor) - cut, split and speed up clips or just the typing, adjust zooms, blur private info and faces automatically, crop, edit captions, with undo.
- [**Cursor and shortcuts**](https://projects.halit.org/avora-screen-recorder/guide#keyboard) - click effects, a cursor that fades when idle, and a badge for the shortcuts you press.
- [**Export settings**](https://projects.halit.org/avora-screen-recorder/guide#export) - MP4, HEVC, ProRes or GIF in any shape from 16:9 to 9:16, saved as presets, copied straight to the clipboard if you like.
- [**AI assistants**](https://projects.halit.org/avora-screen-recorder/#mcp) - a built-in MCP server lets Claude, Cursor and others record, read transcripts and export videos, once you turn it on in Settings.
- [**Re-render**](https://projects.halit.org/avora-screen-recorder/guide#render) - raw recordings are kept for 7 days, so you can render them again with another background.

<p align="center" >
<img src="https://halitsever-api.vercel.app/api/installation"/>
</p>

Avora needs macOS 14 or later. Download `Avora.zip` from the [latest release](https://github.com/halitsever/avora-screen-recorder/releases/latest), unzip it and move Avora to Applications. Releases are signed with a Developer ID and notarized by Apple. Avora looks for a new release once a day and shows **Update to Avora…** in the menu when there is one; **Check for Updates…** looks right away. Updates install with one click. Updating from 0.6.0 or earlier asks for Screen Recording permission one last time.

To build it yourself you also need Xcode 16 or later:

```sh
./scripts/build-app.sh
open build/Avora.app
```

The first recording asks for Screen Recording permission. Run the tests with `swift test`.

<p align="center" href="https://github.com/halitsever/avora-screen-recorder/issues">
<img src="https://halitsever-api.vercel.app/api/issue"/>
</p>

<p align="center">
Found a bug or have an idea? Open an <a href="https://github.com/halitsever/avora-screen-recorder/issues">issue</a>.<br/>
Read the <a href=".github/CONTRIBUTING.md">contributing guide</a> before sending a pull request.
</p>

<p align="center">
<img src="https://halitsever-api.vercel.app/api/sponsor"/>
</p>

<p align="center">
<img src="https://halitsever-api.vercel.app/api/license"/>
</p>

<p align="center">
MIT. The Sora font in <code>Resources/Fonts</code> is under the SIL Open Font License.
</p>
