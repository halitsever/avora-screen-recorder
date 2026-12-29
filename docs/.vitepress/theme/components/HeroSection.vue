<script setup lang="ts">
import McpDemo from './McpDemo.vue'
</script>

<template>
  <section id="top" class="hero">
    <div class="wrap hero-copy"><slot /></div>
    <div class="wrap mcp-frame"><McpDemo /><p class="mcp-note">This is a demo. Nothing is recorded in your browser.</p></div>
  </section>
</template>
