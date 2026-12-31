<script setup lang="ts">
import { onBeforeUnmount, ref } from 'vue'
import { MovError, movToMp4 } from '../mov'

type Item = { id: number; name: string; size: number; url: string; file: string; about: string; notes: string[]; problem: string; busy: boolean }
const items = ref<Item[]>([])
const over = ref(false)
let next = 1

const sizeOf = (n: number) => (n < 1e6 ? `${Math.max(1, Math.round(n / 1000))} KB` : n < 1e9 ? `${(n / 1e6).toFixed(1)} MB` : `${(n / 1e9).toFixed(2)} GB`)

async function add(list?: FileList | null) {
  for (const file of Array.from(list ?? [])) {
    items.value.push({ id: next++, name: file.name, size: file.size, url: '', file: file.name.replace(/\.[^.]+$/, '') + '.mp4', about: '', notes: [], problem: '', busy: true })
    const item = items.value[items.value.length - 1]
    try {
      const done = await movToMp4(file)
      item.url = URL.createObjectURL(done.blob)
      item.about = `${done.video} video, ${done.audio ? `${done.audio} sound` : 'no sound'}, ${sizeOf(done.blob.size)}`
      if (done.hevc) item.notes.push('HEVC video plays on Apple devices and most new computers. Some older players and websites want H.264. For them, use the PresetHighestQuality command below.')
      if (done.left.length) item.notes.push(`Left out: ${done.left.join(', ')}.`)
    } catch (error) {
      item.problem = error instanceof MovError ? error.message : 'This file could not be read. Try one of the other ways below.'
    }
    item.busy = false
  }
}
function pick(event: Event) {
  const input = event.target as HTMLInputElement
  add(input.files)
  input.value = ''
}
function clear() {
  for (const item of items.value) if (item.url) URL.revokeObjectURL(item.url)
  items.value = []
}
onBeforeUnmount(clear)
</script>

<template>
  <section class="tool mov" aria-label="Convert MOV to MP4">
    <label class="drop" :class="{ over }" @dragover.prevent="over = true" @dragleave="over = false" @drop.prevent="((over = false), add($event.dataTransfer?.files))">
      <span><b>Choose MOV files</b> or drop them here</span>
      <input type="file" multiple accept=".mov,.qt,.m4v,.mp4,video/quicktime" @change="pick" />
    </label>
    <p class="hint">The files stay on your device. Nothing is uploaded.</p>
    <ul v-if="items.length" class="found" aria-live="polite">
      <li v-for="item in items" :key="item.id">
        <b>{{ item.name }}</b>
        <p v-if="item.busy">Working…</p>
        <p v-else-if="item.problem" class="warn">{{ item.problem }}</p>
        <template v-else>
          <p>Ready as MP4: {{ item.about }}. Not encoded again.</p>
          <p v-for="note in item.notes" :key="note" class="note">{{ note }}</p>
          <p><a class="save" :href="item.url" :download="item.file">Save {{ item.file.length > 28 ? 'the MP4' : item.file }}</a></p>
        </template>
      </li>
    </ul>
    <template v-if="items.some((item) => item.url)">
      <p class="hint">Play the new file once before you delete the old one.</p>
    </template>
    <button v-if="items.length" type="button" class="more" @click="clear">Clear the list</button>
  </section>
</template>
