# Changelog

## 0.6.3 - 2026-12-29

- Recordings of an assistant at work show its pointer, its clicks and the zooms. Assistants that click without moving the Mac's mouse, as browser tools do, tell Avora where they click with the new MCP tool `show_pointer`.
- An assistant that stops a recording is told how many clicks it has, and what to do when there are none.
- Very short clicks are no longer missed.

## 0.6.2 - 2026-12-29

- Avora's icon and logo are red, like the rest of the app since 0.6.0. The leaf stays.

## 0.6.1 - 2026-12-29

- Avora is signed with a Developer ID and notarized by Apple, so it opens with a double-click like any other app.
- macOS asks for Screen Recording permission one last time after this update. Updates after it keep the permission.

## 0.6.0 - 2026-12-29

- Avora's window is about a third narrower and its preview is live: it plays a short zoom when the window opens, and clicking anywhere in it zooms in on that spot. Pointing at a backdrop tries it on, and the microphone, the Mac's sound and the camera can be switched right in the window.
- Settings have a sidebar with seven short parts instead of four long tabs. **Look**, **Cursor & Zoom** and **Camera** show their changes in a live preview.
- Recording red replaces orange in every window and the editor. The orange backdrops are still there, at the end of the list, and **Iris** is the gradient Avora starts with.

## 0.5.0 - 2026-12-29

- Avora has an MCP server, so assistants such as Claude, Cursor and VS Code can start, pause and stop recordings, list them, read what was said, export them in any shape or format and open them in the editor. It is off until you turn on **Let AI assistants use Avora** in the new **MCP** tab of **Settings…**, which also has the setup to copy.
- `Avora mcp` is the command assistants start. It opens Avora in the background when needed, and recording keeps using Avora's own Screen Recording permission.
- Blurring private info and faces no longer risks getting stuck on Macs with few cores.

## 0.4.2 - 2026-11-16

- An update waits if a recording starts while it downloads, instead of quitting in the middle of it.
- The documentation site covers downloading Avora, updates and the default backdrop.

## 0.4.1 - 2026-11-16

- Each release comes with a ready-built `Avora.zip`.
- Avora checks for a new release once a day, and **Check for Updates…** in the menu checks right away. **Update to Avora…** downloads the new version, swaps it in and restarts. Install 0.4.1 by hand once; updates after it come through the menu.

## 0.4.0 - 2026-11-16

- Videos have no backdrop by default: the recording fills the frame with no padding, corners or shadow. Pick **None** or a backdrop type in the window, the Background menu or Settings, or pass `--background none`.
- Clicking a block on the timeline always selects it. A click could be ignored before, so the first part of a split clip could not be selected or cut.

## 0.3.0 - 2026-11-07

- The editor opens filling the screen, with a bigger preview and a timeline that zooms (pinch, ⌘-scroll, ⌘= and ⌘−) and scrolls.
- Clicking a block on the timeline selects it again, so ⌫ deletes it and its edges can be dragged. The hit area of every block used to sit at the left end of its row.
- Dragging a block or an edge follows the pointer one to one, and edges snap to the playhead and to other blocks.
- The inspector takes a typed start, end or length, and has tabs for the backdrop, frame and shape, cursor, camera, captions and export settings, with the preview updating as they change.
- Right-click a block for its level, speed, layout or kind, to jump to it, or to set an edge at the playhead.
- New editor keys: ← and → move the playhead, Z adds a zoom at the playhead, ⌘0 fits the timeline.
- The editor and Settings use neutral zinc colors in place of orange.

## 0.2.0 - 2026-11-01

- Start and stop recording from any app with ⌃⌥⌘R.
- Raw recordings are deleted after 7 days. **Clear Raw Recordings** in the menu removes them sooner and shows how much space they use.
- Tests run on GitHub Actions for every pull request.
- Motion blur on zooms, pans and the cursor, set from 0 to 100%.
- Microphone and system audio, each recorded on its own track and mixed on export. The microphone is evened out to a −6 dBFS peak.
- Pause and resume with ⌃⌥⌘P; video, audio and input skip the paused time together.
- Record one window or a dragged area as well as the whole screen.
- Settings window (⌘,): MP4 (H.264 or HEVC), ProRes 422 HQ or GIF, resolution, frame rate, quality, zoom level, padding, corners, shadow, cursor size and smoothing.
- Zoom editor (**Edit Last Recording…**, ⌘E): live preview with sound, zooms you can move, resize, add and remove, a level from 1× to 4× and an automatic or pinned focus per zoom. Edits are saved next to the raw recording and used by every export after them.
- `Avora render` takes `--format` and `--motion-blur`, and uses zooms edited in the editor.
- A recorded window is followed when it moves and stays visible when other windows cover it.
- The editor shows the audio waveform under the zooms.
- The test workflow can also be started by hand.
- Camera: a bubble in any corner, square to 16:9, rounded or circular, that shrinks during zooms; a floating preview while recording; hidden ranges in the editor.
- Captions written on the Mac from what was said, burned into the video or saved as .srt, editable in the editor.
- Voice presets: as recorded, even level, or clear, which removes background noise with Apple's voice isolation.
- Editor: cut, split and speed up clips with pitch kept, blur and highlight masks, crop, cursor-hidden ranges, undo and redo, export and copy, copy or save the current frame.
- Cursor: click effects (circle or ripple), fading out when idle, holding still at the end, hiding it entirely.
- A badge for the keyboard shortcuts pressed while recording, which never records plain typing.
- Output shapes from 16:9 to 9:16, and backdrops from a solid color, your own picture or the desktop wallpaper, with blur.
- Restart (⌃⌥⌘⌫) and discard a recording; send a finished video to the clipboard; save looks as presets.
- Recordings are written as they go, and Avora offers to recover one cut short by a crash.
- `Avora render` takes `--preset` and `--setting key=value`.
- Camera layouts for any stretch of the video: side by side with the screen (stacked in a tall video) or full screen, easing in and out.
- After each recording the camera is lined up with the microphone by matching the speaker's lips to their voice.
- **Auto Blur** in the editor finds email addresses, phone and card numbers, IBANs, API keys or faces on screen and blurs them. Masks may now overlap.
- **Speed Up Typing** in the editor plays stretches of steady typing at 3×, when **Note when you type** is on.
- In square, 4:5 and 9:16 videos a zoom fills the frame instead of leaving bands of backdrop.
- The editor opens after each recording unless turned off in **Settings…**.
- Avora starts in the menu bar without opening its window; **Open Avora…** opens it. The window previews the backdrop around a more lifelike desktop.
- The headline describes the whole app instead of the zoom alone.
- A recording that fails to start no longer leaves an empty folder behind.

## 0.1.0 - 2026-10-31

- First version: records the screen and zooms in on clicks, with a smoothed cursor drawn by Avora.
- Twelve background presets, chosen from the menu bar or Avora's own window.
- `Avora render` renders a raw recording again, optionally with another background.
- Documentation site at https://halitsever.github.io/avora-screen-recorder/.
