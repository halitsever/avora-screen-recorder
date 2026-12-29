<script setup lang="ts">
import { useData, withBase } from 'vitepress'
import SiteNav from './components/SiteNav.vue'
import type { AvoraTheme } from './types'

const { page, theme } = useData<AvoraTheme>()
</script>

<template>
  <SiteNav />
  <main v-if="!page.isNotFound"><Content /></main>
  <main v-else class="wrap not-found">
    <h1>Not found</h1>
    <p>There is no page at this address. <a :href="withBase('/')">Go to the Avora docs</a>.</p>
  </main>
  <footer class="site-foot">
    <div class="wrap foot-row">
      <span>{{ theme.footer }}</span>
      <span class="foot-links"><a :href="withBase('/guide')">Guide</a><a :href="withBase('/blog/')">Blog</a><a :href="withBase('/screen-studio-alternative')">vs Screen Studio</a><a :href="withBase('/mac-screen-recorder-with-audio/')">Recording with audio</a><a :href="withBase('/privacy')">Privacy</a><a :href="theme.repo">GitHub</a><a :href="`${theme.repo}/issues`">Issues</a></span>
    </div>
  </footer>
</template>
