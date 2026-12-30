<script setup lang="ts">
import { computed, ref } from 'vue'
import { clock, decode, parse, retime, toSrt, toText, toVtt } from '../srt'

const EXAMPLE = `1
00:00:01,200 --> 00:00:04,000
This is the new export panel.

2
00:00:04.500 --> 00:00:07.850
Pick a shape, then click Export.
4
00:00:07,000 --> 00:00:10,400
The file lands next to your video.
`
const ENCODINGS = [
  ['windows-1252', 'Western European'],
  ['windows-1254', 'Turkish'],
  ['windows-1250', 'Central European'],
  ['windows-1251', 'Cyrillic'],
  ['windows-1253', 'Greek'],
  ['windows-1256', 'Arabic'],
  ['gb18030', 'Chinese'],
  ['shift_jis', 'Japanese'],
  ['euc-kr', 'Korean'],
]
const SPEEDS = [
  ['1', 'Leave as is'],
  [String(25 / (24000 / 1001)), 'Subtitles for 25 fps, video 23.976'],
  [String(24000 / 1001 / 25), 'Subtitles for 23.976 fps, video 25'],
]

const source = ref(EXAMPLE)
const name = ref('example.srt')
const bytes = ref<Uint8Array | null>(null)
const encoding = ref('utf-8')
const fallback = ref('windows-1252')
const seconds = ref('0')
const speed = ref('1')
const over = ref(false)
const all = ref(false)

const parsed = computed(() => parse(source.value))
const shift = computed(() => {
  const n = Number(seconds.value.replace(',', '.'))
  return Number.isFinite(n) ? n * 1000 : null
})
const cues = computed(() => retime(parsed.value.cues, shift.value ?? 0, Number(speed.value)))
const lost = computed(() => parsed.value.cues.length - cues.value.length)
const shown = computed(() => (all.value ? cues.value : cues.value.slice(0, 5)))
const legacy = computed(() => bytes.value !== null && !encoding.value.startsWith('utf'))

function read() {
  if (!bytes.value) return
  const result = decode(bytes.value, fallback.value)
  source.value = result.text
  encoding.value = result.encoding
}

async function open(file?: File) {
  if (!file) return
  bytes.value = new Uint8Array(await file.arrayBuffer())
  name.value = file.name
  seconds.value = '0'
  speed.value = '1'
  all.value = false
  read()
}

function typed() {
  bytes.value = null
  encoding.value = 'utf-8'
}

function save(kind: 'srt' | 'vtt' | 'txt') {
  const text = { srt: toSrt, vtt: toVtt, txt: toText }[kind](cues.value)
  const link = document.createElement('a')
  link.href = URL.createObjectURL(new Blob([text], { type: 'text/plain;charset=utf-8' }))
  link.download = name.value.replace(/\.[^.]*$/, '') + (kind === 'srt' ? '-fixed.srt' : `.${kind}`)
  link.click()
  setTimeout(() => URL.revokeObjectURL(link.href), 1000)
}
</script>

<template>
  <section class="tool srt" aria-label="SRT file viewer">
    <label
      class="drop"
      :class="{ over }"
      @dragover.prevent="over = true"
      @dragleave="over = false"
      @drop.prevent="((over = false), open($event.dataTransfer?.files[0]))"
    >
      <span><b>Choose an .srt file</b> or drop it here</span>
      <input type="file" accept=".srt,.txt,text/plain" @change="open(($event.target as HTMLInputElement).files?.[0])" />
    </label>

    <p class="state" role="status">
      <template v-if="parsed.cues.length">
        <b>{{ name }}</b>: {{ parsed.cues.length }} {{ parsed.cues.length === 1 ? 'subtitle' : 'subtitles' }},
        {{ parsed.problems.length || 'no' }} {{ parsed.problems.length === 1 ? 'problem' : 'problems' }}
      </template>
      <template v-else>No subtitle found. Each one needs a line such as 00:00:01,200 --&gt; 00:00:04,000.</template>
    </p>

    <ul v-if="parsed.problems.length" class="problems">
      <li v-for="problem in parsed.problems.slice(0, 6)" :key="problem">{{ problem }}</li>
      <li v-if="parsed.problems.length > 6">and {{ parsed.problems.length - 6 }} more</li>
    </ul>

    <ol v-if="cues.length" class="cues">
      <li v-for="(cue, i) in shown" :key="i">
        <span class="time">{{ clock(cue.start) }} – {{ clock(cue.end) }}</span>
        <span class="words">{{ cue.text }}</span>
      </li>
    </ol>
    <button v-if="cues.length > 5" type="button" class="more" @click="all = !all">
      {{ all ? 'Show the first 5' : `Show all ${cues.length}` }}
    </button>

    <div class="fields">
      <label v-if="legacy">
        Letters look wrong? Written in
        <select v-model="fallback" @change="read">
          <option v-for="[id, label] in ENCODINGS" :key="id" :value="id">{{ label }}</option>
        </select>
      </label>
      <label>
        Move by seconds (-2.5 is earlier)
        <input v-model="seconds" type="text" inputmode="text" autocomplete="off" />
      </label>
      <label>
        Drifts apart over time?
        <select v-model="speed">
          <option v-for="[value, label] in SPEEDS" :key="value" :value="value">{{ label }}</option>
        </select>
      </label>
    </div>
    <p v-if="shift === null" class="warn">Type a number of seconds, such as 1.5 or -2.</p>
    <p v-if="lost" class="warn">{{ lost }} {{ lost === 1 ? 'subtitle falls' : 'subtitles fall' }} before the start of the video and will be left out.</p>

    <div class="saves">
      <button type="button" class="main" :disabled="!cues.length" @click="save('srt')">Save fixed .srt</button>
      <button type="button" :disabled="!cues.length" @click="save('vtt')">Save as .vtt</button>
      <button type="button" :disabled="!cues.length" @click="save('txt')">Save text only</button>
    </div>

    <details>
      <summary>Edit or paste the text</summary>
      <textarea v-model="source" rows="10" spellcheck="false" aria-label="SRT text" @input="typed"></textarea>
    </details>
    <p class="note">The file stays in your browser. Nothing is uploaded.</p>
  </section>
</template>
