<script setup lang="ts">
defineProps<{ id: string }>()
</script>

<template>
  <section :id="id" class="sec">
    <div class="wrap sec-body">
      <slot />
    </div>
  </section>
</template>
