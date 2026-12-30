export interface Cue {
  start: number
  end: number
  text: string
}

export interface Parsed {
  cues: Cue[]
  problems: string[]
}

const TIME = String.raw`(\d{1,3}):(\d{1,2}):(\d{1,2})(?:([,.])(\d{1,3}))?`
const RANGE = new RegExp(String.raw`^\s*${TIME}\s*-->\s*${TIME}(?:\s.*)?$`)

const ms = (h: string, m: string, s: string, f = '0') =>
  (Number(h) * 3600 + Number(m) * 60 + Number(s)) * 1000 + Number(f.padEnd(3, '0'))

export function clock(time: number, mark = ','): string {
  const t = Math.max(0, Math.round(time))
  const two = (n: number) => String(Math.floor(n)).padStart(2, '0')
  return `${two(t / 3600000)}:${two((t / 60000) % 60)}:${two((t / 1000) % 60)}${mark}${String(t % 1000).padStart(3, '0')}`
}

/** SRT has no agreed encoding, so a file that is not valid Unicode is read as `fallback`. */
export function decode(bytes: Uint8Array, fallback = 'windows-1252'): { text: string; encoding: string } {
  if (bytes[0] === 0xff && bytes[1] === 0xfe) return { text: new TextDecoder('utf-16le').decode(bytes), encoding: 'utf-16le' }
  if (bytes[0] === 0xfe && bytes[1] === 0xff) return { text: new TextDecoder('utf-16be').decode(bytes), encoding: 'utf-16be' }
  try {
    return { text: new TextDecoder('utf-8', { fatal: true }).decode(bytes), encoding: 'utf-8' }
  } catch {
    return { text: new TextDecoder(fallback).decode(bytes), encoding: fallback }
  }
}

export function parse(source: string): Parsed {
  const lines = source.replace(/^\uFEFF/, '').split(/\r\n|\r|\n/)
  const heads = lines.flatMap((line, i) => (RANGE.test(line) ? [i] : []))
  const cues: Cue[] = []
  const problems: string[] = []
  const isNumber = (i: number) => i >= 0 && /^\s*\d+\s*$/.test(lines[i])

  heads.forEach((at, n) => {
    const name = `Subtitle ${n + 1}`
    const [, h1, m1, s1, d1, f1, h2, m2, s2, d2, f2] = RANGE.exec(lines[at])!
    const start = ms(h1, m1, s1, f1)
    const end = ms(h2, m2, s2, f2)
    if (d1 !== ',' || d2 !== ',') problems.push(`${name}: the time needs a comma before three digits of milliseconds.`)
    if (!isNumber(at - 1)) problems.push(`${name}: the number above the time is missing.`)
    else if (Number(lines[at - 1]) !== n + 1) problems.push(`${name}: it is numbered ${lines[at - 1].trim()}.`)

    const next = n + 1 < heads.length ? heads[n + 1] : lines.length
    const numbered = n + 1 < heads.length && isNumber(next - 1) && next - 1 > at
    const stop = numbered ? next - 1 : next
    const body = lines.slice(at + 1, stop)
    if (n + 1 < heads.length && (body.length === 0 || body[body.length - 1].trim() !== ''))
      problems.push(`${name}: there is no blank line after it.`)
    const text = body.map((line) => line.trimEnd()).filter((line) => line.trim() !== '')
    for (const line of text) if (line.includes('-->')) problems.push(`${name}: "${line.trim()}" looks like a time but cannot be read.`)
    if (text.length === 0) problems.push(`${name}: it has no text.`)
    if (end <= start) problems.push(`${name}: it ends before it starts.`)
    const before = cues[cues.length - 1]
    if (before && start < before.start) problems.push(`${name}: it starts before the subtitle above it.`)
    else if (before && start < before.end) problems.push(`${name}: it starts while the one above is still shown.`)
    cues.push({ start, end, text: text.join('\n') })
  })

  if (heads.length > 0) {
    const lead = lines.slice(0, isNumber(heads[0] - 1) ? heads[0] - 1 : heads[0]).find((line) => line.trim() !== '')
    if (lead) problems.unshift(`"${lead.trim().slice(0, 40)}" stands before the first subtitle and is left out.`)
  }
  return { cues, problems }
}

/** Moves every cue by `shift` milliseconds after stretching the times by `factor`. */
export function retime(cues: Cue[], shift: number, factor = 1): Cue[] {
  return cues
    .map((cue) => ({
      start: Math.max(0, Math.round(cue.start * factor + shift)),
      end: Math.round(cue.end * factor + shift),
      text: cue.text,
    }))
    .filter((cue) => cue.end > 0)
}

const ordered = (cues: Cue[]) => cues.filter((cue) => cue.text !== '').sort((a, b) => a.start - b.start)

export const toSrt = (cues: Cue[]) =>
  ordered(cues)
    .map((cue, i) => `${i + 1}\n${clock(cue.start)} --> ${clock(cue.end)}\n${cue.text}\n`)
    .join('\n')

const plain = (text: string) => text.replace(/\{\\[^}]*\}/g, '').replace(/<\/?(?:b|i|u|s|font)(?:\s[^>]*)?>/gi, '')

const forVtt = (text: string) =>
  text
    .replace(/\{\\[^}]*\}/g, '')
    .replace(/<\/?(?:font|s)(?:\s[^>]*)?>/gi, '')
    .split(/(<\/?[biu]>)/i)
    .map((part, i) => (i % 2 ? part.toLowerCase() : part.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')))
    .join('')

export const toVtt = (cues: Cue[]) =>
  'WEBVTT\n\n' +
  ordered(cues)
    .map((cue) => `${clock(cue.start, '.')} --> ${clock(cue.end, '.')}\n${forVtt(cue.text)}\n`)
    .join('\n')

export const toText = (cues: Cue[]) =>
  ordered(cues)
    .map((cue) => plain(cue.text))
    .join('\n') + '\n'
