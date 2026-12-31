/** A place in the picture, as fractions of its width and height. */
export interface Area {
  x: number
  y: number
  w: number
  h: number
}
export interface Key extends Area {
  t: number
}
export interface Box {
  id: number
  /** Where the box is at which second, in order of time. Between two keys it moves in a straight line. */
  keys: Key[]
  from: number
  to: number
}
export type Cover = 'pixels' | 'black'

/** The longest side of a box is shown as this many squares, so a face or a line of text cannot be read back. */
const SQUARES = 7
/** Boxes smaller than this are a click, not a drag. */
export const SMALLEST = 0.015

const between = (value: number, low: number, high: number) => Math.min(Math.max(value, low), high)

/** Keeps an area inside the picture. */
export function inside(a: Area): Area {
  const w = between(a.w, SMALLEST, 1)
  const h = between(a.h, SMALLEST, 1)
  return { x: between(a.x, 0, 1 - w), y: between(a.y, 0, 1 - h), w, h }
}

export function areaAt(box: Box, t: number): Area | null {
  if (t < box.from - 0.001 || t > box.to + 0.001) return null
  const { keys } = box
  const next = keys.findIndex((k) => k.t >= t)
  if (next === 0) return keys[0]
  if (next < 0) return keys[keys.length - 1]
  const [a, b] = [keys[next - 1], keys[next]]
  const part = (t - a.t) / (b.t - a.t)
  const mix = (from: number, to: number) => from + (to - from) * part
  return { x: mix(a.x, b.x), y: mix(a.y, b.y), w: mix(a.w, b.w), h: mix(a.h, b.h) }
}

/** Remembers where the box is at this second. A key within a twentieth of a second is replaced. */
export function place(box: Box, t: number, area: Area) {
  box.keys = [...box.keys.filter((k) => Math.abs(k.t - t) > 0.05), { ...inside(area), t }].sort((a, b) => a.t - b.t)
}

let tiny: HTMLCanvasElement | undefined

/** Covers one area of a canvas for good: what was there is not in the picture any more. */
export function cover(ctx: CanvasRenderingContext2D, area: Area, how: Cover) {
  const { width, height } = ctx.canvas
  const left = Math.max(0, Math.floor(area.x * width))
  const top = Math.max(0, Math.floor(area.y * height))
  const w = Math.min(width, Math.ceil((area.x + area.w) * width)) - left
  const h = Math.min(height, Math.ceil((area.y + area.h) * height)) - top
  if (w < 1 || h < 1) return
  if (how === 'black') {
    ctx.fillStyle = '#000'
    ctx.fillRect(left, top, w, h)
    return
  }
  const square = Math.max(w, h) / SQUARES
  const across = Math.max(1, Math.round(w / square))
  const down = Math.max(1, Math.round(h / square))
  tiny ??= document.createElement('canvas')
  tiny.width = across
  tiny.height = down
  const small = tiny.getContext('2d')!
  small.imageSmoothingEnabled = true
  small.imageSmoothingQuality = 'high'
  small.drawImage(ctx.canvas, left, top, w, h, 0, 0, across, down)
  ctx.save()
  ctx.imageSmoothingEnabled = false
  ctx.drawImage(tiny, 0, 0, across, down, left, top, w, h)
  ctx.restore()
}

/** H.264 first, because QuickTime and phones play it. */
export function recorderType(): string {
  if (typeof MediaRecorder === 'undefined') return ''
  const types = ['video/mp4;codecs=avc1.640033,mp4a.40.2', 'video/mp4;codecs=avc1.42E01E,mp4a.40.2', 'video/mp4', 'video/webm;codecs=vp9,opus', 'video/webm']
  return types.find((t) => MediaRecorder.isTypeSupported(t)) ?? ''
}

export const clock = (t: number) => `${Math.floor(t / 60)}:${(Math.floor((t % 60) * 10) / 10).toFixed(1).padStart(4, '0')}`
