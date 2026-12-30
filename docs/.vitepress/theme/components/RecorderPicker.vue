<script setup lang="ts">
import { computed, ref } from 'vue'

interface App {
  name: string
  jobs: string[]
  free: boolean
  open: boolean
  windows: boolean
  price: string
  why: string
}

const APPS: App[] = [
  { name: 'Meld Studio', jobs: ['stream'], free: true, open: false, windows: true, price: 'Free, paid AI plans', why: 'Sends one stream to several sites and records in 4K without plugins.' },
  { name: 'Streamlabs Desktop', jobs: ['stream'], free: true, open: true, windows: true, price: 'Free, paid Ultra plan', why: 'Built on OBS, with alerts and overlays already in it.' },
  { name: 'PRISM Live Studio', jobs: ['stream'], free: true, open: false, windows: true, price: 'Free, paid Plus plan', why: 'Effects, masks and an avatar for your camera. Needs an Apple silicon Mac.' },
  { name: 'Ecamm Live', jobs: ['stream'], free: false, open: false, windows: false, price: 'From $16 a month, billed yearly', why: 'Made for the Mac only, with a live camera switcher and a 14-day trial.' },
  { name: 'Avora', jobs: ['demo'], free: true, open: true, windows: false, price: 'Free', why: 'Zooms in on your clicks and smooths the cursor by itself. Ours.' },
  { name: 'Screen Studio', jobs: ['demo'], free: false, open: false, windows: false, price: 'From $9 a month, billed yearly', why: 'The same look, plus shareable links and iPhone recording.' },
  { name: 'Screenshot toolbar', jobs: ['clip'], free: true, open: false, windows: false, price: 'Free, part of macOS', why: 'Shift Command 5. Nothing to install.' },
  { name: 'QuickTime Player', jobs: ['clip'], free: true, open: false, windows: false, price: 'Free, part of macOS', why: 'Opens the same toolbar and trims the file afterwards.' },
]
const JOBS = [
  ['stream', 'Stream live'],
  ['demo', 'Record a demo or tutorial'],
  ['clip', 'Record a quick clip'],
]

const job = ref('stream')
const free = ref(false)
const open = ref(false)
const windows = ref(false)
const found = computed(() =>
  APPS.filter((a) => a.jobs.includes(job.value) && (!free.value || a.free) && (!open.value || a.open) && (!windows.value || a.windows)),
)
</script>

<template>
  <section class="tool picker" aria-label="Pick an OBS alternative">
    <fieldset>
      <legend>What do you want to do?</legend>
      <label v-for="[id, label] in JOBS" :key="id" class="job" :class="{ on: job === id }">
        <input v-model="job" type="radio" name="job" :value="id" /> {{ label }}
      </label>
    </fieldset>
    <div class="checks">
      <label><input v-model="free" type="checkbox" /> Free</label>
      <label><input v-model="open" type="checkbox" /> Open source</label>
      <label><input v-model="windows" type="checkbox" /> Runs on Windows too</label>
    </div>
    <ul class="found" role="status">
      <li v-for="app in found" :key="app.name">
        <b>{{ app.name }}</b> <span class="price">{{ app.price }}</span>
        <span class="why">{{ app.why }}</span>
      </li>
      <li v-if="!found.length">
        <b>OBS Studio itself</b> <span class="price">Free</span>
        <span class="why">None of the eight apps here fits all of that. OBS streams, records, is open source and runs on Windows too.</span>
      </li>
    </ul>
  </section>
</template>
