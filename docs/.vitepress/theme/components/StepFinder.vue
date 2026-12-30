<script setup lang="ts">
import { computed, ref } from 'vue'
import { GUIDES, type Guide } from '../steps'

const props = defineProps<{ guide: keyof typeof GUIDES }>()
const guide: Guide = GUIDES[props.guide]
const first = ref(guide.first.options[0][0])
const second = ref(guide.second?.options[0][0] ?? '')
const answer = computed(() => guide.answer(first.value, second.value))
</script>

<template>
  <section class="tool steps" :aria-label="guide.label">
    <fieldset>
      <legend>{{ guide.first.legend }}</legend>
      <label v-for="[id, label] in guide.first.options" :key="id" class="job" :class="{ on: first === id }">
        <input v-model="first" type="radio" :name="`${props.guide}-1`" :value="id" /> {{ label }}
      </label>
    </fieldset>
    <fieldset v-if="guide.second && first !== 'unknown'">
      <legend>{{ guide.second.legend }}</legend>
      <label v-for="[id, label] in guide.second.options" :key="id" class="job" :class="{ on: second === id }">
        <input v-model="second" type="radio" :name="`${props.guide}-2`" :value="id" /> {{ label }}
      </label>
    </fieldset>
    <div class="answer" role="status">
      <p><b>{{ answer.title }}</b></p>
      <ol>
        <li v-for="step in answer.steps" :key="step">{{ step }}</li>
      </ol>
      <p v-if="answer.note" class="note">{{ answer.note }}</p>
    </div>
  </section>
</template>
