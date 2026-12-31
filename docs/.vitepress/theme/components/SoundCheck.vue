<script setup lang="ts">
import { computed, ref } from 'vue'
import { loudness, soundTracks, type Loudness } from '../sound'

/** Decoded sound takes about 23 MB a minute, so long files only get their tracks counted. */
const MOST_BYTES = 400e6

type Verdict = 'none' | 'silent' | 'quiet' | 'good' | 'long' | 'unread'
const over = ref(false)
const busy = ref(false)
const name = ref('')
const problem = ref('')
const verdict = ref<Verdict | ''>('')
const tracks = ref(0)
const sound = ref<Loudness | null>(null)
let run = 0

const TEXT: Record<Verdict, [string, string]> = {
  none: ['This file has no sound track', 'No sound was recorded, so no player or editor can bring it back. Choose a microphone or Include System Audio and record again.'],
  silent: ['There is a sound track, but it is silent', 'The recorder listened to something that gave no sound. Check which microphone was chosen and that it is not muted. With BlackHole, check that the Mac’s output goes to it.'],
  quiet: ['There is sound, but it is very quiet', 'Move closer to the microphone, or raise its input volume in System Settings › Sound › Input.'],
  good: ['The recording has sound', 'If you hear nothing, look at the player’s volume and at System Settings › Sound › Output.'],
  long: ['There is a sound track', 'The file is too big to measure here. Record ten seconds with the same settings and check that.'],
  unread: ['There is a sound track', 'This browser can’t read it, so its volume stays unknown. Try Safari or Chrome.'],
}
const level = computed(() => (sound.value && Number.isFinite(sound.value.peak) ? `${Math.round(sound.value.peak)} dB` : ''))

async function open(file?: File) {
  if (!file) return
  const mine = ++run
  busy.value = true
  name.value = file.name
  problem.value = ''
  verdict.value = ''
  sound.value = null
  const found = await soundTracks(file).catch(() => null)
  if (mine !== run) return
  if (found === null) problem.value = 'This is not a finished MOV or MP4 file. Mac screen recordings end in .mov.'
  else {
    tracks.value = found
    let result: Verdict = 'none'
    if (found && file.size > MOST_BYTES) result = 'long'
    else if (found) {
      try {
        const audio = await new OfflineAudioContext(1, 1, 48000).decodeAudioData(await file.arrayBuffer())
        const measured = loudness(Array.from({ length: audio.numberOfChannels }, (_, i) => audio.getChannelData(i)), audio.sampleRate)
        if (mine !== run) return
        sound.value = measured
        result = measured.peak < -60 ? 'silent' : measured.peak < -30 ? 'quiet' : 'good'
      } catch {
        result = 'unread'
      }
    }
    if (mine !== run) return
    verdict.value = result
  }
  busy.value = false
}
</script>

<template>
  <section class="tool sound" aria-label="Screen recording sound check">
    <label class="drop" :class="{ over }" @dragover.prevent="over = true" @dragleave="over = false" @drop.prevent="(over = false), open($event.dataTransfer?.files[0])">
      <input type="file" accept="video/quicktime,video/mp4,.mov,.mp4,.m4v" aria-label="Choose a screen recording" @change="open(($event.target as HTMLInputElement).files?.[0])" />
      {{ name || 'Drop a screen recording here, or click to choose one' }}
    </label>
    <p class="hint">The file stays on your computer.</p>
    <div role="status">
      <p v-if="busy">Listening…</p>
      <p v-if="problem">{{ problem }}</p>
      <template v-if="verdict">
        <p><b>{{ verdict === 'silent' && tracks > 1 ? 'The sound track measured here is silent' : TEXT[verdict][0] }}</b></p>
        <p>{{ TEXT[verdict][1] }}</p>
        <p v-if="tracks > 1" class="note">It has {{ tracks }} sound tracks, for example your voice and the Mac’s sound kept apart.<template v-if="sound"> Only one of them is measured here.</template></p>
      </template>
    </div>
    <template v-if="sound && level">
      <div class="bars" aria-hidden="true"><i v-for="(bar, i) in sound.bars" :key="i" :style="{ height: `${Math.max(2, bar * 100)}%` }" /></div>
      <p class="hint">Loudest point: {{ level }}. 0 dB is the most a file can hold.</p>
    </template>
  </section>
</template>
