interface Box { type: string; start: number; end: number }

/** The boxes inside a piece of a MOV or MP4 file. */
function* boxes(view: DataView, from: number, to: number): Generator<Box> {
  let at = from
  while (at + 8 <= to) {
    let size = view.getUint32(at)
    let head = 8
    if (size === 1 && at + 16 <= to) {
      size = Number(view.getBigUint64(at + 8))
      head = 16
    } else if (size === 0) size = to - at
    if (size < head || at + size > to) return
    yield { type: text(view, at + 4), start: at + head, end: at + size }
    at += size
  }
}
const text = (view: DataView, at: number) => String.fromCharCode(...[0, 1, 2, 3].map((i) => view.getUint8(at + i)))

/** The table of contents of the file. Only a few bytes of each part are read, so size doesn't matter. */
async function contents(file: Blob): Promise<DataView | null> {
  let at = 0
  while (at + 8 <= file.size) {
    const view = new DataView(await file.slice(at, at + 16).arrayBuffer())
    let size = view.getUint32(0)
    if (size === 1 && view.byteLength === 16) size = Number(view.getBigUint64(8))
    else if (size === 0) size = file.size - at
    if (size < 8) return null
    if (text(view, 4) === 'moov') return new DataView(await file.slice(at, at + size).arrayBuffer())
    at += size
  }
  return null
}

/** How many sound tracks a MOV or MP4 has, or null when it isn't one. */
export async function soundTracks(file: Blob): Promise<number | null> {
  const moov = await contents(file)
  if (!moov) return null
  let count = 0
  for (const trak of boxes(moov, 8, moov.byteLength)) {
    if (trak.type !== 'trak') continue
    for (const mdia of boxes(moov, trak.start, trak.end)) {
      if (mdia.type !== 'mdia') continue
      for (const hdlr of boxes(moov, mdia.start, mdia.end)) if (hdlr.type === 'hdlr' && text(moov, hdlr.start + 8) === 'soun') count++
    }
  }
  return count
}

export interface Loudness { peak: number; bars: number[]; seconds: number }

/** The loudest point in decibels below full scale, and the loudest point of each part. */
export function loudness(channels: Float32Array[], rate: number, parts = 48): Loudness {
  const length = channels[0]?.length ?? 0
  const bars = new Array<number>(parts).fill(0)
  for (const data of channels) for (let i = 0; i < length; i++) {
    const part = Math.floor((i * parts) / length)
    const value = Math.abs(data[i])
    if (value > bars[part]) bars[part] = value
  }
  const top = Math.max(0, ...bars)
  return { peak: top ? 20 * Math.log10(top) : -Infinity, bars, seconds: length / rate }
}
