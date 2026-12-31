/** A small GIF encoder: one palette for the whole clip, and only the pixels that changed in each frame. */

const CLEAR = 256
const END = 257
/** The last palette entry marks pixels that stay as they were in the frame before. */
export const SAME = 255

type Color = [number, number, number]

const bucket = (r: number, g: number, b: number) => ((r >> 3) << 10) | ((g >> 3) << 5) | (b >> 3)

/** Counts colors in 32,768 buckets, so sampling many frames costs little memory. */
export class Histogram {
  private sums = new Float64Array(32768 * 4)

  add(rgba: Uint8ClampedArray) {
    for (let i = 0; i < rgba.length; i += 4) {
      const at = bucket(rgba[i], rgba[i + 1], rgba[i + 2]) * 4
      this.sums[at] += rgba[i]
      this.sums[at + 1] += rgba[i + 1]
      this.sums[at + 2] += rgba[i + 2]
      this.sums[at + 3]++
    }
  }

  /** Median cut: splits the box with the widest spread until there are enough colors. */
  palette(size = SAME): Color[] {
    type Entry = { c: Color; n: number }
    const entries: Entry[] = []
    for (let i = 0; i < 32768; i++) {
      const n = this.sums[i * 4 + 3]
      if (n) entries.push({ c: [this.sums[i * 4] / n, this.sums[i * 4 + 1] / n, this.sums[i * 4 + 2] / n], n })
    }
    const measure = (list: Entry[]) => {
      let axis = 0
      let widest = -1
      for (let a = 0; a < 3; a++) {
        let low = 255
        let high = 0
        for (const e of list) {
          low = Math.min(low, e.c[a])
          high = Math.max(high, e.c[a])
        }
        if (high - low > widest) [axis, widest] = [a, high - low]
      }
      const count = list.reduce((sum, e) => sum + e.n, 0)
      return { list, axis, score: list.length > 1 ? widest * Math.sqrt(count) : -1 }
    }
    const boxes = entries.length ? [measure(entries)] : []
    while (boxes.length < size) {
      let pick = 0
      for (let i = 1; i < boxes.length; i++) if (boxes[i].score > boxes[pick].score) pick = i
      const box = boxes[pick]
      if (!box || box.score < 0) break
      const sorted = [...box.list].sort((x, y) => x.c[box.axis] - y.c[box.axis])
      const half = sorted.reduce((sum, e) => sum + e.n, 0) / 2
      let cut = 1
      let seen = sorted[0].n
      while (cut < sorted.length - 1 && seen + sorted[cut].n <= half) seen += sorted[cut++].n
      boxes.splice(pick, 1, measure(sorted.slice(0, cut)), measure(sorted.slice(cut)))
    }
    return boxes.map(({ list }) => {
      const count = list.reduce((sum, e) => sum + e.n, 0)
      return [0, 1, 2].map((a) => Math.round(list.reduce((sum, e) => sum + e.c[a] * e.n, 0) / count)) as Color
    })
  }
}

/** A 4 by 4 pattern that stays in place, so still parts of the picture stay the same between frames. */
const BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5].map((v) => (v - 7.5) * 1.1)

export class GifEncoder {
  private bytes = new Uint8Array(1 << 16)
  private length = 0
  private nearest = new Int16Array(32768).fill(-1)
  private last: Uint8Array | null = null

  constructor(
    private width: number,
    private height: number,
    private palette: Color[],
    private smooth = false,
  ) {
    this.text('GIF89a')
    this.short(width)
    this.short(height)
    this.push(0xf7, 0, 0)
    for (let i = 0; i < 256; i++) this.push(...(palette[i] ?? [0, 0, 0]))
    // The Netscape block makes the GIF loop forever.
    this.push(0x21, 0xff, 11)
    this.text('NETSCAPE2.0')
    this.push(3, 1, 0, 0, 0)
  }

  get size() {
    return this.length
  }

  private push(...values: number[]) {
    if (this.length + values.length > this.bytes.length) {
      const bigger = new Uint8Array(this.bytes.length * 2)
      bigger.set(this.bytes)
      this.bytes = bigger
    }
    for (const value of values) this.bytes[this.length++] = value
  }

  private short(value: number) {
    this.push(value & 255, value >> 8)
  }

  private text(value: string) {
    for (const letter of value) this.push(letter.charCodeAt(0))
  }

  private index(r: number, g: number, b: number) {
    const key = bucket(r, g, b)
    if (this.nearest[key] < 0) {
      let best = 0
      let distance = Infinity
      const [cr, cg, cb] = [(r & 248) + 4, (g & 248) + 4, (b & 248) + 4]
      this.palette.forEach(([pr, pg, pb], i) => {
        const d = 3 * (pr - cr) ** 2 + 6 * (pg - cg) ** 2 + (pb - cb) ** 2
        if (d < distance) [best, distance] = [i, d]
      })
      this.nearest[key] = best
    }
    return this.nearest[key]
  }

  /** `delay` is in hundredths of a second, the only unit a GIF has. */
  frame(rgba: Uint8ClampedArray, delay: number) {
    const { width, height, last } = this
    const now = new Uint8Array(width * height)
    let [left, top, right, bottom] = [width, height, -1, -1]
    for (let y = 0, i = 0; y < height; y++) {
      for (let x = 0; x < width; x++, i++) {
        const add = this.smooth ? BAYER[(y & 3) * 4 + (x & 3)] : 0
        const clamp = (v: number) => (v < 0 ? 0 : v > 255 ? 255 : v)
        now[i] = this.index(clamp(rgba[i * 4] + add), clamp(rgba[i * 4 + 1] + add), clamp(rgba[i * 4 + 2] + add))
        if (last && last[i] === now[i]) continue
        if (x < left) left = x
        if (x > right) right = x
        if (y < top) top = y
        if (y > bottom) bottom = y
      }
    }
    if (right < 0) [left, top, right, bottom] = [0, 0, 0, 0]
    const [w, h] = [right - left + 1, bottom - top + 1]
    const pixels = new Uint8Array(w * h)
    for (let y = 0; y < h; y++) {
      for (let x = 0; x < w; x++) {
        const i = (y + top) * width + x + left
        pixels[y * w + x] = last && last[i] === now[i] ? SAME : now[i]
      }
    }
    this.last = now
    // Keep the picture (disposal 1) and use SAME as the transparent color after the first frame.
    this.push(0x21, 0xf9, 4, last ? 0x05 : 0x04)
    this.short(delay)
    this.push(SAME, 0, 0x2c)
    this.short(left)
    this.short(top)
    this.short(w)
    this.short(h)
    this.push(0, 8)
    this.lzw(pixels)
  }

  private lzw(pixels: Uint8Array) {
    const block: number[] = []
    let bits = 0
    let held = 0
    let size = 9
    let next = END + 1
    let codes = new Map<number, number>()
    const write = (code: number) => {
      bits |= code << held
      held += size
      while (held >= 8) {
        block.push(bits & 255)
        if (block.length === 255) this.push(255, ...block.splice(0))
        bits >>>= 8
        held -= 8
      }
    }
    write(CLEAR)
    let prefix = pixels[0]
    for (let i = 1; i < pixels.length; i++) {
      const key = (prefix << 8) | pixels[i]
      const known = codes.get(key)
      if (known !== undefined) {
        prefix = known
        continue
      }
      write(prefix)
      if (next === 4096) {
        write(CLEAR)
        codes = new Map()
        next = END + 1
        size = 9
      } else {
        if (next === 1 << size) size++
        codes.set(key, next++)
      }
      prefix = pixels[i]
    }
    write(prefix)
    if (next === 1 << size && size < 12) size++
    write(END)
    if (held > 0) block.push(bits & 255)
    if (block.length) this.push(block.length, ...block)
    this.push(0)
  }

  finish() {
    this.push(0x3b)
    return this.bytes.slice(0, this.length)
  }
}

/** The size of the GIF: never wider than asked, never larger than the video. */
export function fit(width: number, height: number, max: number) {
  const scale = Math.min(1, max / width)
  return { width: Math.max(1, Math.round(width * scale)), height: Math.max(1, Math.round(height * scale)) }
}

/** Reads 12, 1:05 or 1:02:03.5 as seconds. */
export function seconds(text: string): number | null {
  if (!/^\d+(:\d{1,2}){0,2}([.,]\d+)?$/.test(text.trim())) return null
  return text.trim().replace(',', '.').split(':').reduce((sum, part) => sum * 60 + Number(part), 0)
}
