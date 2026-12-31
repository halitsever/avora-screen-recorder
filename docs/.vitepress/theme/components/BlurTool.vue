<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref, shallowRef, watch } from 'vue'
import { SMALLEST, areaAt, clock, cover, inside, place, recorderType } from '../blur'
import type { Area, Box, Cover } from '../blur'

const canvas = ref<HTMLCanvasElement>()
const video = shallowRef<HTMLVideoElement>()
const image = shallowRef<HTMLImageElement>()
const url = ref('')
const name = ref('')
const problem = ref('')
const over = ref(false)
const length = ref(0)
const time = ref(0)
const playing = ref(false)
const boxes = ref<Box[]>([])
const chosen = ref(0)
const how = ref<Cover>('pixels')
const saving = ref(-1)
const paused = ref(false)
const result = ref<{ url: string; bytes: number; file: string } | null>(null)
let nextId = 1
let opened = 0
let frame = 0
let stop: (() => void) | undefined
let sound: { context: AudioContext; out: MediaStreamAudioDestinationNode; speakers: GainNode } | undefined

const ready = computed(() => !!image.value || length.value > 0)
const box = computed(() => boxes.value.find((b) => b.id === chosen.value))
const sizeOf = (bytes: number) => (bytes < 1e6 ? `${Math.max(1, Math.round(bytes / 1000))} KB` : `${(bytes / 1e6).toFixed(1)} MB`)

function dropResult() {
  if (result.value) URL.revokeObjectURL(result.value.url)
  result.value = null
}

function clear() {
  stop?.()
  opened++
  dropResult()
  video.value?.pause()
  sound?.context.close()
  sound = undefined
  video.value = image.value = undefined
  if (url.value) URL.revokeObjectURL(url.value)
  url.value = problem.value = ''
  boxes.value = []
  chosen.value = length.value = time.value = 0
  playing.value = false
}

const failed = () => {
  problem.value = 'This browser cannot open the file. Photos work as JPG, PNG or WebP, videos as MP4, and MOV if your browser plays it.'
}

function open(file?: File) {
  if (!file) return
  clear()
  const mine = opened
  name.value = file.name
  url.value = URL.createObjectURL(file)
  if (file.type.startsWith('image/')) {
    const img = new Image()
    img.onload = () => mine === opened && start(img.naturalWidth, img.naturalHeight, () => (image.value = img))
    img.onerror = () => mine === opened && failed()
    img.src = url.value
    return
  }
  const v = document.createElement('video')
  v.playsInline = true
  v.preload = 'auto'
  v.onerror = () => mine === opened && failed()
  v.onloadeddata = () => {
    if (mine !== opened) return
    if (!v.videoWidth) return failed()
    v.onloadeddata = null
    const go = () => start(v.videoWidth, v.videoHeight, () => ((video.value = v), (length.value = v.duration)))
    if (Number.isFinite(v.duration)) return go()
    // Recordings made in a browser have no length until the end was reached once.
    v.ondurationchange = () => {
      if (!Number.isFinite(v.duration)) return
      v.ondurationchange = null
      v.onseeked = () => ((v.onseeked = null), mine === opened && go())
      v.currentTime = 0
    }
    v.currentTime = 1e7
  }
  v.onplay = () => (playing.value = true)
  v.onpause = () => (playing.value = false)
  v.src = url.value
}

async function start(width: number, height: number, show: () => void) {
  show()
  await nextTick()
  canvas.value!.width = width
  canvas.value!.height = height
  canvas.value!.focus({ preventScroll: true })
}

/** The picture at this second with every box on it, as it will be saved. */
function paint(ctx: CanvasRenderingContext2D, t: number) {
  const source = video.value ?? image.value
  if (!source) return
  ctx.drawImage(source, 0, 0, ctx.canvas.width, ctx.canvas.height)
  for (const b of boxes.value) {
    const area = areaAt(b, t)
    if (area) cover(ctx, area, how.value)
  }
}

function loop() {
  frame = requestAnimationFrame(loop)
  const c = canvas.value
  if (!c || !ready.value || saving.value >= 0) return
  const ctx = c.getContext('2d')!
  if (video.value && !scrubbing) time.value = video.value.currentTime
  paint(ctx, time.value)
  const area = box.value && areaAt(box.value, time.value)
  if (!area) return
  const px = c.width / c.clientWidth
  const [x, y, w, h] = [area.x * c.width, area.y * c.height, area.w * c.width, area.h * c.height]
  for (const [color, wide] of [['#000', 4], ['#fff', 2]] as const) {
    ctx.strokeStyle = color
    ctx.lineWidth = wide * px
    ctx.strokeRect(x, y, w, h)
  }
  ctx.fillStyle = '#fff'
  ctx.strokeStyle = '#000'
  ctx.lineWidth = px
  const dot = 12 * px
  ctx.fillRect(x + w - dot / 2, y + h - dot / 2, dot, dot)
  ctx.strokeRect(x + w - dot / 2, y + h - dot / 2, dot, dot)
}

let scrubbing = false
function scrub(value: string) {
  const v = video.value!
  v.pause()
  scrubbing = true
  time.value = Number(value)
  v.onseeked = () => (scrubbing = false)
  v.currentTime = time.value
}

function add(area: Area) {
  dropResult()
  const b: Box = { id: nextId++, keys: [], from: 0, to: length.value || 1 }
  place(b, time.value, area)
  boxes.value.push(b)
  chosen.value = b.id
}
function move(area: Area) {
  dropResult()
  place(box.value!, time.value, area)
}
function remove() {
  dropResult()
  boxes.value = boxes.value.filter((b) => b.id !== chosen.value)
  chosen.value = boxes.value.at(-1)?.id ?? 0
}
watch(how, dropResult)

let drag: { mode: 'new' | 'move' | 'size'; x: number; y: number; area: Area } | undefined
const point = (e: PointerEvent) => {
  const r = canvas.value!.getBoundingClientRect()
  return { x: (e.clientX - r.left) / r.width, y: (e.clientY - r.top) / r.height, near: 22 / r.width, nearY: 22 / r.height }
}
function down(e: PointerEvent) {
  if (saving.value >= 0 || e.button) return
  canvas.value!.setPointerCapture(e.pointerId)
  const p = point(e)
  const now = box.value && areaAt(box.value, time.value)
  if (now && Math.abs(p.x - now.x - now.w) < p.near && Math.abs(p.y - now.y - now.h) < p.nearY) {
    drag = { mode: 'size', x: p.x, y: p.y, area: { ...now } }
    return
  }
  const hit = [...boxes.value].reverse().find((b) => {
    const a = areaAt(b, time.value)
    return a && p.x >= a.x && p.x <= a.x + a.w && p.y >= a.y && p.y <= a.y + a.h
  })
  if (hit) {
    chosen.value = hit.id
    drag = { mode: 'move', x: p.x, y: p.y, area: { ...areaAt(hit, time.value)! } }
  } else {
    chosen.value = 0
    drag = { mode: 'new', x: p.x, y: p.y, area: { x: p.x, y: p.y, w: 0, h: 0 } }
  }
}
function moved(e: PointerEvent) {
  if (!drag) return
  const p = point(e)
  const { area } = drag
  if (drag.mode === 'move') {
    if (box.value) move({ ...area, x: area.x + p.x - drag.x, y: area.y + p.y - drag.y })
  } else if (drag.mode === 'size') {
    move({ ...area, w: Math.min(area.w + p.x - drag.x, 1 - area.x), h: Math.min(area.h + p.y - drag.y, 1 - area.y) })
  } else {
    const [x, y] = [Math.min(Math.max(p.x, 0), 1), Math.min(Math.max(p.y, 0), 1)]
    const next = { x: Math.min(x, drag.x), y: Math.min(y, drag.y), w: Math.abs(x - drag.x), h: Math.abs(y - drag.y) }
    if (box.value) move(next)
    else if (next.w > SMALLEST && next.h > SMALLEST) add(next)
  }
}
const up = () => (drag = undefined)

function key(e: KeyboardEvent) {
  const area = box.value && areaAt(box.value, time.value)
  if (!area || saving.value >= 0) return
  if (e.key === 'Delete' || e.key === 'Backspace') remove()
  else {
    const step = { ArrowLeft: [-0.01, 0], ArrowRight: [0.01, 0], ArrowUp: [0, -0.01], ArrowDown: [0, 0.01] }[e.key]
    if (!step) return
    move(e.shiftKey ? { ...area, w: Math.min(area.w + step[0], 1 - area.x), h: Math.min(area.h + step[1], 1 - area.y) } : inside({ ...area, x: area.x + step[0], y: area.y + step[1] }))
  }
  e.preventDefault()
}

const finish = (blob: Blob, ending: string) => (result.value = { url: URL.createObjectURL(blob), bytes: blob.size, file: `${name.value.replace(/\.[^.]*$/, '')}-blurred.${ending}` })

function saveImage() {
  dropResult()
  const c = document.createElement('canvas')
  c.width = canvas.value!.width
  c.height = canvas.value!.height
  paint(c.getContext('2d')!, 0)
  const jpeg = /\.jpe?g$/i.test(name.value)
  c.toBlob((blob) => (blob ? finish(blob, jpeg ? 'jpg' : 'png') : (problem.value = 'The photo is too large for this browser.')), jpeg ? 'image/jpeg' : 'image/png', 0.95)
}

async function saveVideo() {
  const v = video.value!
  const type = recorderType()
  dropResult()
  problem.value = ''
  if (!type || !HTMLCanvasElement.prototype.captureStream) {
    problem.value = 'This browser cannot save video. Open the page in a current Chrome, Edge, Firefox or Safari.'
    return
  }
  v.pause()
  saving.value = 0
  if (!sound) {
    const context = new AudioContext()
    const from = context.createMediaElementSource(v)
    const out = context.createMediaStreamDestination()
    const speakers = context.createGain()
    from.connect(out)
    from.connect(speakers).connect(context.destination)
    sound = { context, out, speakers }
  }
  await sound.context.resume()
  sound.speakers.gain.value = 0
  await new Promise<void>((done) => {
    if (v.currentTime === 0) return done()
    v.onseeked = () => done()
    v.currentTime = 0
  })
  const c = document.createElement('canvas')
  // H.264 needs even sides.
  c.width = v.videoWidth - (v.videoWidth % 2)
  c.height = v.videoHeight - (v.videoHeight % 2)
  const ctx = c.getContext('2d')!
  paint(ctx, 0)
  const stream = c.captureStream(60)
  sound.out.stream.getAudioTracks().forEach((t) => stream.addTrack(t))
  const recorder = new MediaRecorder(stream, { mimeType: type, videoBitsPerSecond: Math.min(Math.max(c.width * c.height * 5, 3e6), 3e7) })
  const parts: Blob[] = []
  let ended = false
  let cancelled = false
  recorder.ondataavailable = (e) => e.data.size && parts.push(e.data)
  const show = canvas.value!.getContext('2d')!
  const draw = (t: number) => {
    if (ended) return
    paint(ctx, t)
    show.drawImage(c, 0, 0, show.canvas.width, show.canvas.height)
    saving.value = Math.min(t / length.value, 1)
  }
  const next = () => {
    if (ended) return
    if (v.requestVideoFrameCallback) v.requestVideoFrameCallback((_, data) => (draw(data.mediaTime), next()))
    else requestAnimationFrame(() => (draw(v.currentTime), next()))
  }
  // A hidden tab gets no new frames, so wait until it is back.
  const visible = () => {
    if (ended) return
    paused.value = document.hidden
    if (document.hidden) {
      v.pause()
      if (recorder.state === 'recording') recorder.pause()
    } else {
      if (recorder.state === 'paused') recorder.resume()
      void v.play()
    }
  }
  const close = () => {
    if (ended) return
    ended = true
    document.removeEventListener('visibilitychange', visible)
    v.onended = null
    v.pause()
    if (recorder.state !== 'inactive') recorder.stop()
  }
  stop = () => {
    cancelled = true
    close()
  }
  recorder.onstop = () => {
    stop = undefined
    stream.getVideoTracks().forEach((t) => t.stop())
    if (sound) sound.speakers.gain.value = 1
    saving.value = -1
    paused.value = false
    if (!cancelled) finish(new Blob(parts, { type }), type.includes('mp4') ? 'mp4' : 'webm')
  }
  recorder.onerror = () => {
    problem.value = 'The browser stopped saving. Try a shorter or smaller video.'
    stop?.()
  }
  document.addEventListener('visibilitychange', visible)
  v.onended = close
  next()
  recorder.start(1000)
  try {
    await v.play()
  } catch {
    problem.value = 'The browser did not play the video. Press the button again.'
    stop?.()
  }
}

onMounted(loop)
onBeforeUnmount(() => {
  cancelAnimationFrame(frame)
  clear()
})
</script>

<template>
  <section class="tool blur" aria-label="Blur faces in a video or photo">
    <label
      class="drop"
      :class="{ over }"
      @dragover.prevent="over = true"
      @dragleave="over = false"
      @drop.prevent="((over = false), open($event.dataTransfer?.files[0]))"
    >
      <span><b>Choose a video or photo</b> or drop it here</span>
      <input type="file" accept="video/*,image/*,.mov,.mp4,.m4v,.webm" @change="open(($event.target as HTMLInputElement).files?.[0])" />
    </label>
    <p class="hint">The file stays on your device. Nothing is uploaded.</p>
    <p v-if="problem" class="warn" role="alert">{{ problem }}</p>

    <template v-if="ready">
      <canvas
        ref="canvas"
        tabindex="0"
        role="img"
        aria-label="Your picture with the covered areas. Arrow keys move the chosen box, Shift and arrow keys change its size, Delete removes it."
        @pointerdown="down"
        @pointermove="moved"
        @pointerup="up"
        @pointercancel="up"
        @keydown="key"
      ></canvas>
      <div v-if="length" class="play">
        <button type="button" :disabled="saving >= 0" @click="playing ? video!.pause() : video!.play()">{{ playing ? 'Pause' : 'Play' }}</button>
        <input type="range" min="0" :max="length" step="0.01" :value="time" :disabled="saving >= 0" aria-label="Time in the video" @input="scrub(($event.target as HTMLInputElement).value)" />
        <span class="time">{{ clock(time) }}</span>
      </div>
      <p>
        {{
          !boxes.length
            ? 'Draw a box over each face.'
            : length
              ? 'Go forward in the video and drag the box back onto the face wherever it moved. The box glides between those places.'
              : 'Drag a box to move it, or its corner to change the size.'
        }}
      </p>
      <div class="saves">
        <button type="button" :disabled="saving >= 0" @click="add({ x: 0.4, y: 0.35, w: 0.2, h: 0.3 })">Add a box</button>
        <button type="button" :disabled="!box || saving >= 0" @click="remove">Remove this box</button>
        <template v-if="length && box">
          <button type="button" :disabled="saving >= 0 || time >= box.to" @click="((box.from = time), dropResult())">Start it here</button>
          <button type="button" :disabled="saving >= 0 || time <= box.from" @click="((box.to = time), dropResult())">End it here</button>
        </template>
      </div>
      <p v-if="length && box" class="hint">This box covers {{ clock(box.from) }} to {{ clock(box.to) }}, placed at {{ box.keys.length }} {{ box.keys.length === 1 ? 'point' : 'points' }}.</p>
      <div class="fields">
        <label>
          Cover with
          <select v-model="how" :disabled="saving >= 0">
            <option value="pixels">Large pixels</option>
            <option value="black">Black box</option>
          </select>
        </label>
      </div>
      <div class="saves">
        <button type="button" class="main" :disabled="!boxes.length || saving >= 0" @click="length ? saveVideo() : saveImage()">
          {{ saving >= 0 ? `${paused ? 'Waiting for this tab' : 'Saving'}, ${Math.round(saving * 100)}%` : length ? 'Make the video' : 'Make the photo' }}
        </button>
        <button v-if="saving >= 0" type="button" @click="stop?.()">Stop</button>
      </div>
      <p v-if="length" class="hint">Saving takes as long as the video plays. Keep this tab in front.</p>
    </template>

    <div v-if="result" class="result">
      <p role="status">Done, {{ sizeOf(result.bytes) }}. Look through it once before you share it.</p>
      <div class="saves">
        <a class="save" :href="result.url" :download="result.file">Save {{ length ? 'the video' : 'the photo' }}</a>
      </div>
    </div>
  </section>
</template>
