export interface Guide {
  label: string
  first: { legend: string; options: [string, string][] }
  second?: { legend: string; options: [string, string][] }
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

/** What to do about BlackHole, from its README and wiki. */
const blackhole: Guide = {
  label: 'Find the BlackHole steps you need',
  first: {
    legend: 'What do you need?',
    options: [
      ['setup', 'Set it up'],
      ['voice', 'Add my voice'],
      ['mute', 'I hear nothing'],
      ['silent', 'The recording is silent'],
      ['glitch', 'The sound crackles'],
      ['volume', 'Volume keys don’t work'],
      ['remove', 'Uninstall it'],
    ],
  },
  answer(need) {
    if (need === 'voice')
      return {
        title: 'Join your mic and BlackHole',
        steps: [
          'In Audio MIDI Setup, click + and choose Create Aggregate Device.',
          'Tick your microphone first, then BlackHole. The built-in one has to be at the top.',
          'Turn on Drift Correction for every device except the clock source.',
          'In the recorder, pick the Aggregate Device as the microphone.',
        ],
        note: 'Keep the Multi-Output Device as the Mac’s output, so you still hear the sound.',
      }
    if (need === 'mute')
      return {
        title: 'Send the sound to your speakers too',
        steps: [
          'BlackHole makes no sound itself. In Audio MIDI Setup, click + and choose Create Multi-Output Device.',
          'Tick your speakers first, then BlackHole.',
          'Right-click the new device and choose Use This Device For Sound Output.',
        ],
        note: 'Already done? Untick and tick BlackHole again, so your speakers move to the top of the list.',
      }
    if (need === 'silent')
      return {
        title: 'Check these in order',
        steps: [
          'The recorder’s microphone is set to BlackHole, not to the Mac’s own mic.',
          'The Mac’s output is the Multi-Output Device and BlackHole is ticked in it.',
          'In Audio MIDI Setup, BlackHole’s input and output volume are all the way up.',
          'In System Settings › Privacy & Security › Microphone, the recorder is switched on.',
        ],
      }
    if (need === 'glitch')
      return {
        title: 'Turn on Drift Correction',
        steps: [
          'Open Audio MIDI Setup and select your Multi-Output or Aggregate Device.',
          'Tick Drift Correction for every device except the clock source.',
          'With AirPods, make the built-in speakers or BlackHole 2ch the clock source. The AirPods mic runs at a lower sample rate.',
        ],
      }
    if (need === 'volume')
      return {
        title: 'Set the volume in Audio MIDI Setup',
        steps: ['macOS can’t change the volume of a Multi-Output Device.', 'Open Audio MIDI Setup, select your speakers and move their slider.', 'After recording, set the Mac’s output back to your speakers. The keys work again.'],
      }
    if (need === 'remove')
      return {
        title: 'Remove the driver, then your devices',
        steps: [
          'Set the Mac’s sound output back to your speakers and close your audio apps.',
          'Run BlackHole’s own uninstaller, or use the commands further down this page.',
          'In Audio MIDI Setup, select the Multi-Output or Aggregate Device you made and click the minus button.',
        ],
      }
    return {
      title: 'Record the Mac’s sound with BlackHole',
      steps: [
        'Install BlackHole 2ch and restart the Mac.',
        'In Audio MIDI Setup, click + and choose Create Multi-Output Device. Tick your speakers first, then BlackHole.',
        'Right-click the new device and choose Use This Device For Sound Output.',
        'In the recorder, pick BlackHole as the microphone and record.',
        'Afterwards, set the output back to your speakers.',
      ],
      note: 'On macOS 27 you can skip all of this. See below.',
    }
  },
}

/** How to get the wanted sound into a screen recording, by macOS version. */
const record: Guide = {
  label: 'Find the steps for a screen recording with sound',
  first: { legend: 'What should be heard?', options: [['mac', 'The Mac’s sound'], ['voice', 'My voice'], ['both', 'Both']] },
  second: { legend: 'Which macOS?', options: [['new', 'macOS 27'], ['mid', 'macOS 14 to 26'], ['old', 'macOS 13 or earlier']] },
  answer(sound, os) {
    const open = 'Press Shift-Command-5 and click Options.'
    const go = 'Choose what to record and click Record. Stop with Command-Control-Esc.'
    if (sound === 'voice')
      return {
        title: 'Use the Mac’s own recorder',
        steps: [open, 'Under Microphone, choose your mic. With None, the recording is silent.', go],
        note: 'This works the same on every macOS since Mojave.',
      }
    if (os === 'new')
      return {
        title: 'Use the Mac’s own recorder',
        steps: [open, 'Choose Include System Audio.', sound === 'both' ? 'Under Microphone, choose your mic as well.' : 'Set Microphone to None.', go],
        note: sound === 'both' ? 'Wear headphones, or the mic picks up the speakers too.' : undefined,
      }
    if (os === 'mid')
      return {
        title: 'Use a recorder that takes the Mac’s sound',
        steps: [
          'The Mac’s own recorder can’t do it on this version. Install Avora or OBS Studio, both free.',
          sound === 'both' ? 'In Avora, open Settings, turn on Record system audio and choose your microphone.' : 'In Avora, open Settings, turn on Record system audio and leave the microphone off.',
          'In OBS, add a macOS Screen Capture or macOS Audio Capture source.',
          'Allow Screen Recording when macOS asks, then record.',
        ],
      }
    return {
      title: 'Use OBS on macOS 13, BlackHole before that',
      steps: [
        'On macOS 13, add a macOS Audio Capture source in OBS Studio.',
        'On macOS 12 or earlier, install the BlackHole audio driver and send the Mac’s sound to it.',
        sound === 'both' ? 'Add your microphone: as a second source in OBS, or joined with BlackHole in an Aggregate Device.' : 'With BlackHole, press Shift-Command-5 and choose it under Microphone.',
      ],
      note: 'The BlackHole steps are in the post linked below.',
    }
  },
}

export const GUIDES = { stop, audio, blackhole, record }
