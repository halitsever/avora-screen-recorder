<script setup lang="ts">
import { computed, onBeforeUnmount, ref } from 'vue'
import { GifEncoder, Histogram, fit, seconds } from '../gif'

/** More frames than this take minutes and give a file nobody can post. */
const MOST_FRAMES = 600
const WIDTHS = [480, 640, 800, 960, 1280]
/** Hundredths of a second between frames. */
const SPEEDS = [
  [20, '5 a second, smallest file'],
  [10, '10 a second'],
  [7, '14 a second'],
  [5, '20 a second, smoothest'],
] as const

const video = ref<HTMLVideoElement>()
const url = ref('')
const name = ref('')
const problem = ref('')
const size = ref({ width: 0, height: 0 })
const length = ref(0)
const from = ref('0')
const to = ref('')
const width = ref(800)
const delay = ref(10)
const smooth = ref(false)
const over = ref(false)
const progress = ref(-1)
const result = ref<{ url: string; bytes: number; width: number; height: number; frames: number } | null>(null)
let run = 0

const start = computed(() => seconds(from.value))
const end = computed(() => seconds(to.value))
const span = computed(() => (start.value === null || end.value === null ? 0 : Math.min(end.value, length.value) - start.value))
const frames = computed(() => Math.max(1, Math.round((span.value * 100) / delay.value)))
const trouble = computed(() => {
  if (start.value === null || end.value === null) return 'Type times as seconds (12.5) or as minutes and seconds (1:05).'
  if (span.value <= 0) return 'The end has to come after the start, inside the video.'
  if (frames.value > MOST_FRAMES) return `That is ${frames.value} frames. Pick a shorter part or fewer frames a second, ${MOST_FRAMES} is the most.`
  return ''
})
const sizeOf = (bytes: number) => (bytes < 1e6 ? `${Math.max(1, Math.round(bytes / 1000))} KB` : `${(bytes / 1e6).toFixed(1)} MB`)

function drop() {
  run++
  progress.value = -1
  if (result.value) URL.revokeObjectURL(result.value.url)
  result.value = null
}

function open(file?: File) {
  if (!file) return
  drop()
  if (url.value) URL.revokeObjectURL(url.value)
  problem.value = ''
  length.value = 0
  name.value = file.name
  url.value = URL.createObjectURL(file)
}

function loaded() {
  const v = video.value!
  if (!v.videoWidth) return failed()
  if (!Number.isFinite(v.duration)) {
    // Recordings made in a browser have no length until the end was reached once.
    v.ondurationchange = () => {
      if (!Number.isFinite(v.duration)) return
      v.ondurationchange = null
      loaded()
    }
    v.currentTime = 1e7
    return
  }
  size.value = { width: v.videoWidth, height: v.videoHeight }
  length.value = v.duration
  from.value = '0'
  to.value = String(Math.floor(Math.min(v.duration, 15) * 10) / 10 || 0.1)
}

function failed() {
  length.value = 0
  problem.value = 'This browser cannot play the file, so it cannot turn it into a GIF. Try Safari, or use the ffmpeg command below.'
}

const seek = (v: HTMLVideoElement, time: number) =>
  new Promise<void>((resolve, reject) => {
    if (Math.abs(v.currentTime - time) < 0.0005 && v.readyState >= 2) return resolve()
    const timer = setTimeout(() => reject(new Error('seek')), 15000)
    v.onseeked = () => {
      clearTimeout(timer)
      resolve()
    }
    v.currentTime = time
  })

async function make() {
  const v = video.value!
  drop()
  problem.value = ''
  const mine = run
  const [first, count, step] = [start.value!, frames.value, delay.value]
  const target = fit(size.value.width, size.value.height, width.value)
  const canvas = document.createElement('canvas')
  canvas.width = target.width
  canvas.height = target.height
  const ctx = canvas.getContext('2d', { willReadFrequently: true })!
  ctx.imageSmoothingQuality = 'high'
  const grab = async (i: number) => {
    // The middle of the frame's time: a seek to its very edge can land on the frame before.
    await seek(v, Math.min(first + ((i + 0.5) * step) / 100, length.value - 0.001))
    ctx.drawImage(v, 0, 0, target.width, target.height)
    return ctx.getImageData(0, 0, target.width, target.height).data
  }
  v.pause()
  progress.value = 0
  try {
    const colors = new Histogram()
    const samples = Math.min(count, 12)
    for (let i = 0; i < samples; i++) {
      colors.add(await grab(Math.floor((i * count) / samples)))
      if (mine !== run) return
      progress.value = (i + 1) / (samples + count)
    }
    const gif = new GifEncoder(target.width, target.height, colors.palette(), smooth.value)
    for (let i = 0; i < count; i++) {
      gif.frame(await grab(i), step)
      if (mine !== run) return
      progress.value = (samples + i + 1) / (samples + count)
    }
    const bytes = gif.finish()
    result.value = { url: URL.createObjectURL(new Blob([bytes], { type: 'image/gif' })), bytes: bytes.length, ...target, frames: count }
  } catch {
    if (mine === run) problem.value = 'The video stopped responding. Try a shorter part or a smaller width.'
  }
  if (mine === run) progress.value = -1
}

onBeforeUnmount(() => {
  drop()
  if (url.value) URL.revokeObjectURL(url.value)
})
</script>

<template>
  <section class="tool gif" aria-label="MOV to GIF converter">
    <label
      class="drop"
      :class="{ over }"
      @dragover.prevent="over = true"
      @dragleave="over = false"
      @drop.prevent="((over = false), open($event.dataTransfer?.files[0]))"
    >
      <span><b>Choose a .mov or .mp4</b> or drop it here</span>
      <input type="file" accept="video/*,.mov,.mp4,.m4v,.webm" @change="open(($event.target as HTMLInputElement).files?.[0])" />
    </label>
    <p class="hint">The file stays on your device. The GIF is made in this tab.</p>
    <p v-if="problem" class="warn" role="alert">{{ problem }}</p>

    <video v-if="url" v-show="length" ref="video" :src="url" controls muted playsinline preload="auto" @loadedmetadata="loaded" @error="failed"></video>

    <template v-if="length">
      <div class="fields">
        <label>From <input v-model="from" type="text" autocomplete="off" /></label>
        <label>To <input v-model="to" type="text" autocomplete="off" /></label>
        <label>
          Width
          <select v-model.number="width">
            <option v-for="w in WIDTHS" :key="w" :value="w">{{ w }} pixels</option>
          </select>
        </label>
        <label>
          Frames
          <select v-model.number="delay">
            <option v-for="[value, label] in SPEEDS" :key="value" :value="value">{{ label }}</option>
          </select>
        </label>
      </div>
      <label class="check"><input v-model="smooth" type="checkbox" /> Smoother gradients and photos (larger file)</label>
      <p v-if="trouble" class="warn">{{ trouble }}</p>
      <div class="saves">
        <button type="button" class="main" :disabled="!!trouble || progress >= 0" @click="make">
          {{ progress >= 0 ? `Making the GIF, ${Math.round(progress * 100)}%` : 'Make the GIF' }}
        </button>
        <button v-if="progress >= 0" type="button" @click="drop">Stop</button>
      </div>
    </template>

    <div v-if="result" class="result">
      <img :src="result.url" :width="result.width" :height="result.height" alt="The finished GIF" />
      <p role="status">{{ sizeOf(result.bytes) }}, {{ result.width }} × {{ result.height }}, {{ result.frames }} frames</p>
      <div class="saves">
        <a class="save" :href="result.url" :download="name.replace(/\.[^.]*$/, '') + '.gif'">Save the GIF</a>
      </div>
    </div>
  </section>
</template>
