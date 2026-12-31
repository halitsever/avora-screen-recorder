import type { Theme } from 'vitepress'
import Layout from './Layout.vue'
import BackgroundPicker from './components/BackgroundPicker.vue'
import BlurTool from './components/BlurTool.vue'
import DocSection from './components/DocSection.vue'
import GifTool from './components/GifTool.vue'
import HeroSection from './components/HeroSection.vue'
import InfoCard from './components/InfoCard.vue'
import MovTool from './components/MovTool.vue'
import RecorderPicker from './components/RecorderPicker.vue'
import SoundCheck from './components/SoundCheck.vue'
import SrtTool from './components/SrtTool.vue'
import StepFinder from './components/StepFinder.vue'
import './style.css'

/** A standalone theme: nothing from VitePress's default theme is loaded. */
export default {
  Layout,
  enhanceApp({ app }) {
    const components = { BackgroundPicker, BlurTool, DocSection, GifTool, HeroSection, InfoCard, MovTool, RecorderPicker, SoundCheck, SrtTool, StepFinder }
    for (const [name, component] of Object.entries(components)) app.component(name, component)
  },
} satisfies Theme
