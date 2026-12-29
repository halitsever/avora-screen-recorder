<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, provide, ref, watch } from 'vue'
import FakeScreen from './FakeScreen.vue'
import { BACKGROUND_PARALLAX, BASE, CURSOR_SCALE, SOURCE, clamp, frameAt } from '../zoom'
import { presetCSS, selectedBackground } from '../backgrounds'

/** One frame of Avora's output: backdrop, zoomed screen, shadow and cursor, composed like FrameRenderer. */
const props = defineProps<{ time: number }>()

const stage = ref<HTMLElement>()
const backdrop = ref<HTMLElement>()
const incoming = ref<HTMLElement>()
const screen = ref<HTMLElement>()
const pointer = ref<HTMLElement>()
const ready = ref(false)
const resting = ref(presetCSS(selectedBackground.value))
provide('stageClock', computed(() => props.time))

let size = { w: 1, h: 1 }
let fadeTimer = 0
let resize: ResizeObserver | undefined

function draw(t: number) {
  if (!screen.value || !backdrop.value || !pointer.value) return
  const f = frameAt(t)
  const sx = f.x * size.w, sy = f.y * size.h, scale = (f.w * size.w) / SOURCE.width
  const zoom = f.w / BASE.w
  // The backdrop grows around the point of the screen under the frame center.
  const ax = clamp((BASE.x + BASE.w / 2 - f.x) / f.w, 0, 1) * size.w
  const ay = clamp((BASE.y + BASE.h / 2 - f.y) / f.h, 0, 1) * size.h
  backdrop.value.style.transformOrigin = `${ax}px ${ay}px`
  backdrop.value.style.transform = `scale(${1 + Math.max(zoom - 1, 0) * BACKGROUND_PARALLAX})`
  screen.value.style.transform = `translate(${sx}px, ${sy}px) scale(${scale})`
  const pt = scale * CURSOR_SCALE
  pointer.value.style.transform = `translate(${sx + f.cursor.x * scale - 2 * pt}px, ${sy + f.cursor.y * scale - 2 * pt}px) scale(${pt})`
}

watch(() => props.time, draw)

watch(selectedBackground, id => {
  const layer = incoming.value
  if (!layer) return
  const css = presetCSS(id)
  layer.style.transition = 'none'
  layer.style.opacity = '0'
  layer.style.background = css
  void layer.offsetWidth
  layer.style.transition = 'opacity .6s ease'
  layer.style.opacity = '1'
  clearTimeout(fadeTimer)
  fadeTimer = window.setTimeout(() => {
    resting.value = css
    layer.style.transition = 'none'
    layer.style.opacity = '0'
  }, 650)
})

onMounted(() => {
  const el = stage.value!
  resize = new ResizeObserver(() => {
    size = { w: el.clientWidth, h: el.clientHeight }
    draw(props.time)
  })
  resize.observe(el)
  ready.value = true
})

onBeforeUnmount(() => {
  clearTimeout(fadeTimer)
  resize?.disconnect()
})
</script>

<template>
  <div ref="stage" class="stage" :class="{ ready }" role="img" aria-label="Avora output: a screen recording on a backdrop that zooms in where the pointer clicks">
    <div ref="backdrop" class="st-bg"><i :style="{ background: resting }" /><i ref="incoming" /></div>
    <div ref="screen" class="st-screen"><FakeScreen /></div>
    <div ref="pointer" class="st-cursor">
      <svg viewBox="0 0 18 24"><path d="M2 2 L2 19 L6.3 15.2 L9 21.3 L11.7 20.1 L9.1 14.3 L14.7 14.3 Z" fill="#111" stroke="#fff" stroke-width="1.4" stroke-linejoin="round" /></svg>
    </div>
  </div>
</template>
