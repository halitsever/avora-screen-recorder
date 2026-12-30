export interface Guide {
  label: string
  first: { legend: string; options: [string, string][] }
  second: { legend: string; options: [string, string][] }
  answer: (first: string, second: string) => { title: string; steps: string[]; note?: string }
}

/** Which steps stop a recording, by recorder and by what is going wrong. */
const stop: Guide = {
  label: 'Find the way to stop your recording',
  first: { legend: 'What is recording?', options: [['mac', 'Shift-Command-5 or QuickTime'], ['app', 'Another app'], ['unknown', 'I don’t know']] },
  second: { legend: 'What is happening?', options: [['stop', 'I just want to stop it'], ['button', 'I can’t find the button'], ['frozen', 'It won’t stop']] },
  answer(who, what) {
    if (who === 'unknown')
      return {
        title: 'Find the app first',
        steps: [
          'Look at the right end of the menu bar for a stop button or a recorder’s icon, and click it.',
          'Press Command-Control-Esc. If the Mac’s own recorder is running, that stops it.',
          'Open System Settings › Privacy & Security › Screen & System Audio Recording. The apps switched on there are allowed to record.',
          'Quit the one you suspect, or switch it off in that list.',
        ],
      }
    if (who === 'app')
      return what === 'frozen'
        ? {
            title: 'Quit the recorder',
            steps: [
              'Try Quit from the app’s own menu first, so it can still save the file.',
              'Press Option-Command-Esc, select the recorder and click Force Quit.',
              'Open the recorder again and look for the unfinished recording.',
            ],
            note: 'A forced quit can cost you the recording.',
          }
        : {
            title: 'Use that app’s own control',
            steps: [
              'Click the recorder’s icon in the menu bar and choose stop. In full screen, move the pointer to the top edge first.',
              'No icon? Click the app in the Dock and stop from its window.',
              'Check the app’s settings for its stop shortcut. In Avora it is Control-Option-Command-R.',
            ],
            note: 'Command-Control-Esc belongs to the Mac’s own recorder.',
          }
    if (what === 'button')
      return {
        title: 'Press Command-Control-Esc',
        steps: [
          'Press Command-Control-Esc. It needs no button.',
          'To see the button, move the pointer to the top edge of the screen. The menu bar hides in full screen.',
          'Still missing? Quit a few menu bar apps. On a crowded bar, icons can end up behind the camera notch.',
        ],
      }
    if (what === 'frozen')
      return {
        title: 'Stop the recorder itself',
        steps: [
          'Click the Stop button in the menu bar, even if the shortcut did nothing.',
          'Wait a moment. A long recording needs time to be saved.',
          'Open Activity Monitor, search for screencaptureui, select it and click the Stop button in the toolbar, then Quit.',
          'If that fails, restart the Mac from the Apple menu.',
        ],
        note: 'Steps 3 and 4 can cost you the recording, so try the first two properly.',
      }
    return {
      title: 'Press Command-Control-Esc',
      steps: ['Press Command-Control-Esc, or click the Stop button in the menu bar.', 'Click the thumbnail in the corner to trim it, or wait and the file is saved to the desktop.'],
    }
  },
}

/** What to set in QuickTime's Options menu for the sound you want. */
const audio: Guide = {
  label: 'Set up the sound for a QuickTime screen recording',
  first: { legend: 'What should be heard?', options: [['mac', 'The Mac’s sound'], ['voice', 'My voice'], ['both', 'Both']] },
  second: { legend: 'Which macOS?', options: [['new', 'macOS 27'], ['old', 'macOS 26 or earlier']] },
  answer(sound, os) {
    const start = 'Choose File › New Screen Recording and click Options.'
    if (sound === 'voice')
      return {
        title: 'Pick a microphone',
        steps: [start, 'Under Microphone, click the one you want. None means a silent recording.', 'Click Record, say a few words, stop and play it back before the real take.'],
      }
    if (os === 'new')
      return {
        title: 'Turn on Include System Audio',
        steps: [
          start,
          'Choose Include System Audio.',
          sound === 'both' ? 'Under Microphone, pick your mic as well.' : 'Set Microphone to None, so the room stays out.',
          sound === 'both' ? 'Wear headphones, or the mic picks up the speakers too.' : 'Click Record and play the sound you want to capture.',
        ],
      }
    return {
      title: 'QuickTime needs help here',
      steps:
        sound === 'both'
          ? [
              'QuickTime takes one input, so the Mac’s sound and your mic have to be joined first.',
              'With BlackHole: make a Multi-Output Device to hear the sound, and an Aggregate Device of BlackHole and your mic. Pick the Aggregate Device under Microphone.',
              'Or use a recorder that takes both by itself, such as OBS or Avora.',
            ]
          : [
              'Install a virtual audio driver such as BlackHole.',
              'In Audio MIDI Setup, make a Multi-Output Device with your speakers and BlackHole, and set it as the Mac’s output.',
              start,
              'Pick BlackHole under Microphone and record. Set the output back afterwards.',
            ],
      note: sound === 'both' ? undefined : 'No driver wanted? OBS and Avora record the Mac’s sound directly.',
    }
  },
}

export const GUIDES = { stop, audio }
