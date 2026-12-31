/**
 * MOV to MP4 without encoding. Both are lists of boxes: the picture and sound data (mdat) stay as they are,
 * and only the index (moov) is written again the way MP4 wants it. The file is read in slices, so its size does not matter.
 */
export type Done = { blob: Blob; video: string; audio: string; left: string[]; hevc: boolean }
export class MovError extends Error {}

type Box = { type: string; start: number; body: number; end: number }

const text = (b: Uint8Array, at: number, n = 4) => String.fromCharCode(...b.subarray(at, at + n))
const view = (b: Uint8Array) => new DataView(b.buffer, b.byteOffset, b.byteLength)
const u32 = (b: Uint8Array, at: number) => view(b).getUint32(at)
const u16 = (b: Uint8Array, at: number) => view(b).getUint16(at)
const damaged = () => new MovError('This file is damaged or was not finished. Try to open it in QuickTime Player first.')

function join(parts: Uint8Array[]) {
  const out = new Uint8Array(parts.reduce((sum, part) => sum + part.length, 0))
  let at = 0
  for (const part of parts) { out.set(part, at); at += part.length }
  return out
}
function box(type: string, ...parts: Uint8Array[]) {
  const head = new Uint8Array(8)
  const body = join(parts)
  view(head).setUint32(0, body.length + 8)
  for (let i = 0; i < 4; i++) head[4 + i] = type.charCodeAt(i)
  return join([head, body])
}

/** Boxes between two places. Four zero bytes may end a QuickTime list, so a rest under eight bytes is ignored. */
function boxes(b: Uint8Array, from: number, to: number): Box[] {
  const list: Box[] = []
  while (from + 8 <= to) {
    let size = u32(b, from)
    let head = 8
    if (size === 1 && from + 16 <= to) { size = Number(view(b).getBigUint64(from + 8)); head = 16 }
    if (size === 0) size = to - from
    if (size < head || from + size > to) break
    list.push({ type: text(b, from + 4), start: from, body: from + head, end: from + size })
    from += size
  }
  return list
}
const inside = (b: Uint8Array, parent: Box) => boxes(b, parent.body, parent.end)
const whole = (b: Uint8Array, one: Box) => b.slice(one.start, one.end)
const first = (list: Box[], type: string) => list.find((one) => one.type === type)

const VIDEO: Record<string, string> = { avc1: 'H.264', avc3: 'H.264', hvc1: 'HEVC', hev1: 'HEVC', dvh1: 'HEVC', dvhe: 'HEVC', av01: 'AV1', vp09: 'VP9', mp4v: 'MPEG-4' }
const AUDIO: Record<string, string> = { mp4a: 'AAC', alac: 'Apple Lossless', 'ac-3': 'Dolby Digital', 'ec-3': 'Dolby Digital Plus' }
const SETUP: Record<string, string> = { mp4a: 'esds', alac: 'alac', 'ac-3': 'dac3', 'ec-3': 'dec3' }
const OTHER: Record<string, string> = { apcn: 'ProRes', apch: 'ProRes', apcs: 'ProRes', apco: 'ProRes', ap4h: 'ProRes', ap4x: 'ProRes', jpeg: 'Motion JPEG', mjpa: 'Motion JPEG', mjpb: 'Motion JPEG', 'rle ': 'Animation' }

function videoEntry(b: Uint8Array, entry: Box) {
  const head = b.slice(entry.body, entry.body + 78)
  // QuickTime keeps its version, maker and quality here. MP4 wants zeros.
  head.fill(0, 8, 24)
  head.fill(0, 36, 40)
  const extra = boxes(b, entry.body + 78, entry.end).flatMap((one) => {
    if (one.type === 'colr') {
      if (text(b, one.body) !== 'nclc') return text(b, one.body) === 'nclx' ? [whole(b, one)] : []
      return [box('colr', new TextEncoder().encode('nclx'), b.slice(one.body + 4, one.body + 10), new Uint8Array(1))]
    }
    return ['avcC', 'hvcC', 'lhvC', 'av1C', 'vpcC', 'esds', 'pasp', 'clap', 'dvcC', 'dvvC', 'mdcv', 'clli', 'btrt'].includes(one.type) ? [whole(b, one)] : []
  })
  return box(entry.type, head, ...extra)
}

function audioEntry(b: Uint8Array, entry: Box) {
  const version = u16(b, entry.body + 8)
  const from = entry.body + 28 + (version === 1 ? 16 : version === 2 ? 36 : 0)
  let channels = u16(b, entry.body + 16)
  let rate = u32(b, entry.body + 24)
  if (version === 2) {
    const hertz = view(b).getFloat64(entry.body + 32)
    channels = u32(b, entry.body + 40)
    rate = hertz < 65536 ? Math.round(hertz) * 65536 : 0
  }
  const list = boxes(b, from, entry.end)
  const wave = first(list, 'wave')
  const setup = first(list, SETUP[entry.type]) ?? (wave && first(inside(b, wave), SETUP[entry.type]))
  if (!setup) return null
  const head = new Uint8Array(28)
  head.set(b.subarray(entry.body, entry.body + 8))
  view(head).setUint16(16, channels || 2)
  view(head).setUint16(18, 16)
  view(head).setUint32(24, rate)
  return box(entry.type, head, whole(b, setup))
}

type Track = { kind: 'vide' | 'soun'; codec: string; name: string; build: (move: (at: number) => number, wide: boolean) => Uint8Array }

function readTrack(b: Uint8Array, trak: Box): Track | { kind: string; codec: string } | null {
  const parts = inside(b, trak)
  const mdia = first(parts, 'mdia')
  const tkhd = first(parts, 'tkhd')
  if (!mdia || !tkhd) return null
  const media = inside(b, mdia)
  const hdlr = first(media, 'hdlr')
  const mdhd = first(media, 'mdhd')
  const minf = first(media, 'minf')
  if (!hdlr || !mdhd || !minf) return null
  const kind = text(b, hdlr.body + 8)
  const info = inside(b, minf)
  const stbl = first(info, 'stbl')
  const table = stbl ? inside(b, stbl) : []
  const stsd = first(table, 'stsd')
  const entries = stsd ? boxes(b, stsd.body + 8, stsd.end) : []
  const codec = entries[0]?.type ?? ''
  if (kind !== 'vide' && kind !== 'soun') return { kind, codec }
  const names = kind === 'vide' ? VIDEO : AUDIO
  const header = first(info, kind === 'vide' ? 'vmhd' : 'smhd')
  const offsets = first(table, 'stco') ?? first(table, 'co64')
  const dinf = first(info, 'dinf')
  const dref = dinf && first(inside(b, dinf), 'dref')
  const outside = dref && boxes(b, dref.body + 8, dref.end).some((one) => !(b[one.body + 3] & 1))
  if (outside) throw new MovError('This movie only points to other files on the computer that made it. Export it again as one file.')
  const made = entries.map((entry) => (names[entry.type] ? (kind === 'vide' ? videoEntry(b, entry) : audioEntry(b, entry)) : null))
  if (!made.length || !header || !offsets || made.some((entry) => !entry)) return { kind, codec }

  const time = whole(b, mdhd)
  const language = mdhd.body - mdhd.start + (b[mdhd.body] === 1 ? 32 : 20)
  // Below 0x400 it is an old Mac language number, which MP4 does not know. 0x55c4 means "not set".
  if (u16(time, language) < 0x400) view(time).setUint16(language, 0x55c4)
  const title = new TextEncoder().encode(`\0\0\0\0\0\0\0\0${kind}\0\0\0\0\0\0\0\0\0\0\0\0${kind === 'vide' ? 'VideoHandler' : 'SoundHandler'}\0`)
  const count = new Uint8Array(8)
  view(count).setUint32(4, made.length)
  const edts = first(parts, 'edts')
  const here = new Uint8Array([0, 0, 0, 0, 0, 0, 0, 1])

  return {
    kind, codec, name: names[codec],
    build(move, wide) {
      const from = offsets.type === 'co64'
      const n = u32(b, offsets.body + 4)
      const list = new Uint8Array(8 + n * (wide ? 8 : 4))
      const out = view(list)
      const old = view(b)
      out.setUint32(4, n)
      for (let i = 0; i < n; i++) {
        const to = move(from ? Number(old.getBigUint64(offsets.body + 8 + i * 8)) : old.getUint32(offsets.body + 8 + i * 4))
        if (wide) out.setBigUint64(8 + i * 8, BigInt(to))
        else out.setUint32(8 + i * 4, to)
      }
      const rest = table.filter((one) => ['stts', 'ctts', 'cslg', 'stss', 'sdtp', 'stsc', 'stsz', 'stz2', 'sgpd', 'sbgp'].includes(one.type)).map((one) => whole(b, one))
      return box('trak', whole(b, tkhd), ...(edts ? [whole(b, edts)] : []), box('mdia', time, box('hdlr', title), box('minf',
        whole(b, header),
        box('dinf', box('dref', here, box('url ', new Uint8Array([0, 0, 0, 1])))),
        box('stbl', box('stsd', count, ...(made as Uint8Array[])), ...rest, box(wide ? 'co64' : 'stco', list)),
      )))
    },
  }
}

const LIMIT = 0xffffffff

/** `wide` is for the tests: it writes 64-bit places as a file over 4 GB needs them. */
export async function movToMp4(file: Blob, wide = false): Promise<Done> {
  const read = async (from: number, to: number) => new Uint8Array(await file.slice(from, to).arrayBuffer())
  const data: { from: number; to: number; at: number }[] = []
  let moov: Uint8Array | null = null
  let at = 0
  for (let guard = 0; at + 8 <= file.size; guard++) {
    const head = await read(at, at + 16)
    const type = text(head, 4)
    let size = u32(head, 0)
    let skip = 8
    if (size === 1 && head.length === 16) { size = Number(view(head).getBigUint64(8)); skip = 16 }
    if (size === 0) size = file.size - at
    if (guard === 0 && !['ftyp', 'moov', 'mdat', 'wide', 'free', 'skip', 'pnot'].includes(type)) throw new MovError('This is not a MOV or MP4 file.')
    if (size < skip || guard > 100000) throw damaged()
    if (type === 'moof') throw new MovError('This file is stored in fragments, which this tool cannot repack. The other ways below can.')
    if (type === 'mdat') data.push({ from: at + skip, to: Math.min(at + size, file.size), at: 0 })
    if (type === 'moov') {
      if (at + size > file.size) throw damaged()
      moov = await read(at, at + size)
    }
    at += size
  }
  if (!moov || !data.length) throw damaged()
  const index = boxes(moov, 8, moov.length)
  if (first(index, 'cmov')) throw new MovError('This file has a packed index from a very old QuickTime. Open it in QuickTime Player and export it again.')
  const mvhd = first(index, 'mvhd')
  if (!mvhd) throw damaged()

  const good: Track[] = []
  const left: string[] = []
  let picture = ''
  let sound = ''
  for (const trak of index.filter((one) => one.type === 'trak')) {
    const track = readTrack(moov, trak)
    if (!track) continue
    if ('build' in track) good.push(track)
    else if (track.kind === 'vide') picture ||= track.codec
    else if (track.kind === 'soun') sound ||= track.codec
  }
  const video = good.find((track) => track.kind === 'vide')
  const audio = good.find((track) => track.kind === 'soun')
  if (picture || !video) {
    if (!picture && audio) throw new MovError('This file has sound but no picture.')
    throw new MovError(`The picture is stored as ${OTHER[picture] ?? (picture.trim() || 'an unknown format')}, which does not fit in an MP4. It has to be encoded again. The steps are below.`)
  }
  if (sound && !audio) throw new MovError('The sound is not compressed, which most MP4 players do not accept. It has to be encoded again. The steps are below.')
  if (sound) left.push('an extra sound track that MP4 players do not know, such as spatial audio')

  const bytes = data.reduce((sum, part) => sum + part.to - part.from, 0)
  const ftyp = box('ftyp', new TextEncoder().encode('isom\0\0\x02\0isomiso2mp41'))
  const same = (n: number) => n
  wide ||= file.size + 1e6 > LIMIT
  const build = (move: (n: number) => number) => box('moov', whole(moov!, mvhd), ...good.map((track) => track.build(move, wide)))
  // The index has the same length wherever the data goes, so its size is known before the places are.
  const long = wide || bytes + 8 > LIMIT
  let place = ftyp.length + build(same).length + (long ? 16 : 8)
  for (const part of data) { part.at = place; place += part.to - part.from }
  const made = build((n) => {
    const part = data.find((one) => n >= one.from && n < one.to)
    if (!part) throw damaged()
    return part.at + n - part.from
  })
  const head = new Uint8Array(long ? 16 : 8)
  view(head).setUint32(0, long ? 1 : bytes + 8)
  head.set(new TextEncoder().encode('mdat'), 4)
  if (long) view(head).setBigUint64(8, BigInt(bytes + 16))
  return {
    blob: new Blob([ftyp, made, head, ...data.map((part) => file.slice(part.from, part.to))], { type: 'video/mp4' }),
    video: video.name, audio: audio?.name ?? '', left, hevc: video.name === 'HEVC',
  }
}
