<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, provide, ref } from 'vue'
import AvoraStage from './AvoraStage.vue'
import FakeScreen from './FakeScreen.vue'
import { CURSOR_SCALE, DURATION, SOURCE, clamp, cursorAt } from '../zoom'

/** A chat with an assistant next to the screen it records. Tool names and arguments are those in MCPTool.swift. */
interface Scenario { chip: string; ask: string; match?: RegExp; args?: string; second?: string; reply: string }

const scenarios: Scenario[] = [
  { chip: 'Record my screen', ask: 'Record my screen while I share today’s list.', reply: 'Saved in Movies/Avora. The zooms are already in.' },
  { chip: 'Make a GIF', ask: 'Record my screen and make a GIF for the pull request.', match: /\bgif/i, args: 'format: gif', second: '.gif', reply: 'The video and the GIF are in Movies/Avora.' },
  { chip: 'Vertical for Stories', ask: 'Record my screen. I need it vertical for Stories.', match: /vertical|stor(y|ies)|reels?|shorts?\b|tiktok|9:16/i, args: 'aspect: vertical', second: '9:16 .mp4', reply: 'Both videos are in Movies/Avora, one of them vertical.' },
]

/** Seconds into the demo. Recording plays the scripted clicks, then the finished video plays them again. */
const SENT = 2, START = 2.6, REC = 3.6, SPEED = 1.25, TAKE = 10.5
const DONE = REC + TAKE / SPEED + 0.3, STOP = DONE + 0.6, SAVED = STOP + 1.1, EXPORTED = SAVED + 1.5, END = SAVED + DURATION + 1

const root = ref<HTMLElement>()
const view = ref<HTMLElement>()
const width = ref(0)
const t = ref(END)
const scenario = ref(scenarios[0])
const message = ref(scenarios[0].ask)
const draft = ref('')
const focused = ref(false)
const paused = ref(false)
let still = false
let visible = false
let raf = 0
let last = 0
const observers: (ResizeObserver | IntersectionObserver)[] = []

const take = computed(() => clamp((t.value - REC) * SPEED, 0, TAKE))
provide('stageClock', take)

const phase = computed(() => (t.value < REC ? 'idle' : t.value < SAVED ? 'recording' : 'video'))
const elapsed = computed(() => `0:${String(Math.floor(clamp(t.value - REC, 0, STOP - REC))).padStart(2, '0')}`)
const playhead = computed(() => clamp(t.value - SAVED, 0, DURATION))
const answered = computed(() => t.value >= (scenario.value.args ? EXPORTED : SAVED) + 0.4)
const scale = computed(() => width.value / SOURCE.width)
const pointer = computed(() => {
  const { x, y } = cursorAt(take.value), size = scale.value * CURSOR_SCALE
  return `translate(${x * scale.value - 2 * size}px, ${y * scale.value - 2 * size}px) scale(${size})`
})
/** The demo types its request into the box, unless the visitor is using it. */
const typed = computed(() => {
  if (focused.value || draft.value) return draft.value
  return t.value < SENT ? message.value.slice(0, Math.ceil((t.value / (SENT - 0.4)) * message.value.length)) : ''
})

function step(now: number) {
  raf = requestAnimationFrame(step)
  t.value += Math.min((now - last) / 1000, 0.1)
  last = now
  if (t.value < END) return
  t.value = END
  // Starting over would take the box away from someone writing in it.
  if (!focused.value && !draft.value) t.value = 0
}

function run() {
  cancelAnimationFrame(raf)
  if (still || paused.value || !visible) return
  last = performance.now()
  raf = requestAnimationFrame(step)
}

function ask(next: Scenario, text = next.ask) {
  scenario.value = next
  message.value = text
  draft.value = ''
  paused.value = false
  t.value = still ? END : SENT
  run()
}

function send() {
  const text = draft.value.trim()
  if (text) ask(scenarios.find(s => s.match?.test(text)) ?? scenarios[0], text)
}

function toggle() {
  paused.value = !paused.value
  run()
}

onMounted(() => {
  still = matchMedia('(prefers-reduced-motion: reduce)').matches
  paused.value = still
  const resize = new ResizeObserver(() => (width.value = view.value!.clientWidth))
  resize.observe(view.value!)
  observers.push(resize)
  if (still) return
  t.value = 0
  const seen = new IntersectionObserver(([entry]) => {
    visible = entry.isIntersecting
    run()
  }, { threshold: 0.2 })
  seen.observe(root.value!)
  observers.push(seen)
})

onBeforeUnmount(() => {
  cancelAnimationFrame(raf)
  observers.forEach(o => o.disconnect())
})
</script>

<template>
  <div ref="root" class="mcp" role="group" aria-label="Demo: an assistant is asked to record the screen, starts Avora, and hands back the finished video">
    <div class="mcp-chat">
      <div class="mcp-bar"><b>Your assistant</b><span class="mcp-on">avora connected</span></div>
      <div class="mcp-log">
        <p v-if="t >= SENT" class="me">{{ message }}</p>
        <p v-if="t >= START" class="tool" :class="{ ok: t >= REC }"><i />start_recording</p>
        <p v-if="t >= REC + 0.3" class="ai">Recording. Tell me when you’re done.</p>
        <p v-if="t >= DONE" class="me">Done.</p>
        <p v-if="t >= STOP" class="tool" :class="{ ok: t >= SAVED }"><i />stop_recording</p>
        <p v-if="scenario.args && t >= SAVED + 0.3" class="tool" :class="{ ok: t >= EXPORTED }"><i />export_video <span>{{ scenario.args }}</span></p>
        <p v-if="answered" class="ai">{{ scenario.reply }}<span class="files"><span>.mp4</span><span v-if="scenario.second">{{ scenario.second }}</span></span></p>
      </div>
      <div class="mcp-chips">
        <button v-for="s in scenarios" :key="s.chip" type="button" :class="{ on: s === scenario }" @click="ask(s)">{{ s.chip }}</button>
      </div>
      <form class="mcp-box" @submit.prevent="send">
        <input :value="typed" type="text" maxlength="120" autocomplete="off" aria-label="Ask the demo assistant for a recording" placeholder="Ask for a recording" @input="draft = ($event.target as HTMLInputElement).value" @focus="focused = true" @blur="focused = false" />
        <button type="submit" aria-label="Send"><svg viewBox="0 0 16 16" width="16" height="16" aria-hidden="true"><path d="M8 13V3M3.5 7.5 8 3l4.5 4.5" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" /></svg></button>
      </form>
    </div>
    <div class="mcp-side">
      <div class="mcp-bar">
        <span v-if="phase === 'recording'" class="mcp-rec">Avora is recording <time>{{ elapsed }}</time></span>
        <span v-else>{{ phase === 'idle' ? 'Your screen' : 'The video you get' }}</span>
        <button v-if="!still" type="button" @click="toggle">{{ paused ? 'Play' : 'Pause' }}</button>
      </div>
      <div ref="view" class="mcp-view" :class="phase">
        <div class="mcp-raw" aria-hidden="true">
          <div v-if="width" class="mcp-screen" :style="{ transform: `scale(${scale})` }"><FakeScreen /></div>
          <div v-if="width" class="st-cursor" :style="{ transform: pointer }">
            <svg viewBox="0 0 18 24"><path d="M2 2 L2 19 L6.3 15.2 L9 21.3 L11.7 20.1 L9.1 14.3 L14.7 14.3 Z" fill="#111" stroke="#fff" stroke-width="1.4" stroke-linejoin="round" /></svg>
          </div>
        </div>
        <AvoraStage mode="scrub" :time="playhead" />
      </div>
    </div>
  </div>
</template>
