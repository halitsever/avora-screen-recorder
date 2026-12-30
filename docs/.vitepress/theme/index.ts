import type { Theme } from 'vitepress'
import Layout from './Layout.vue'
import BackgroundPicker from './components/BackgroundPicker.vue'
import DocSection from './components/DocSection.vue'
import HeroSection from './components/HeroSection.vue'
import InfoCard from './components/InfoCard.vue'
import RecorderPicker from './components/RecorderPicker.vue'
import SrtTool from './components/SrtTool.vue'
import './style.css'

/** A standalone theme: nothing from VitePress's default theme is loaded. */
export default {
  Layout,
  enhanceApp({ app }) {
    const components = { BackgroundPicker, DocSection, HeroSection, InfoCard, RecorderPicker, SrtTool }
    for (const [name, component] of Object.entries(components)) app.component(name, component)
  },
} satisfies Theme
