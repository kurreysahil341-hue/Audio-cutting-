import type { AudioItem } from '../types/audio';
import { generateWaveform } from './formatTime';

export type AudioProcessErrorCode =
  | 'invalid_range'
  | 'corrupted_file'
  | 'low_storage'
  | 'need_two_clips'
  | 'process_failed';

export class AudioProcessError extends Error {
  code: AudioProcessErrorCode;
  constructor(code: AudioProcessErrorCode, message?: string) {
    super(message || code);
    this.code = code;
  }
}

export function generateTimestampedName(prefix: 'Clip' | 'Joined'): string {
  const now = new Date();
  const y = now.getFullYear();
  const m = String(now.getMonth() + 1).padStart(2, '0');
  const d = String(now.getDate()).padStart(2, '0');
  const hh = String(now.getHours()).padStart(2, '0');
  const mm = String(now.getMinutes()).padStart(2, '0');
  const ss = String(now.getSeconds()).padStart(2, '0');
  return `${prefix}_${y}${m}${d}_${hh}${mm}${ss}`;
}

export function validateCutRange(
  startSec: number,
  endSec: number,
  durationSec: number
): boolean {
  if (!Number.isFinite(startSec) || !Number.isFinite(endSec) || !Number.isFinite(durationSec)) {
    return false;
  }
  if (durationSec <= 0) return false;
  if (startSec < 0 || endSec > durationSec + 0.05) return false;
  if (startSec >= endSec || endSec - startSec < 0.5) return false;
  return true;
}

function formatByteSize(bytes: number): string {
  if (bytes >= 1024 * 1024) {
    return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
  }
  return `${Math.max(1, Math.round(bytes / 1024))} KB`;
}

function extractWaveformFromBuffer(buffer: AudioBuffer, bars = 60): number[] {
  const channel = buffer.getChannelData(0);
  const blockSize = Math.max(1, Math.floor(channel.length / bars));
  const result: number[] = [];

  let maxPeak = 0.01;
  for (let i = 0; i < bars; i++) {
    let peak = 0;
    const start = i * blockSize;
    const end = Math.min(channel.length, start + blockSize);
    for (let j = start; j < end; j += Math.max(1, Math.floor(blockSize / 64))) {
      const abs = Math.abs(channel[j]);
      if (abs > peak) peak = abs;
    }
    if (peak > maxPeak) maxPeak = peak;
    result.push(peak);
  }

  return result.map((v) => Number(Math.max(0.14, Math.min(0.98, v / maxPeak)).toFixed(3)));
}

function encodeAudioBufferToWav(buffer: AudioBuffer): Blob {
  const numChannels = Math.min(2, buffer.numberOfChannels);
  const sampleRate = buffer.sampleRate;
  const numFrames = buffer.length;
  const bytesPerSample = 2; // 16-bit PCM
  const blockAlign = numChannels * bytesPerSample;
  const dataByteLength = numFrames * blockAlign;
  const arrayBuffer = new ArrayBuffer(44 + dataByteLength);
  const view = new DataView(arrayBuffer);

  const writeString = (offset: number, str: string) => {
    for (let i = 0; i < str.length; i++) {
      view.setUint8(offset + i, str.charCodeAt(i));
    }
  };

  writeString(0, 'RIFF');
  view.setUint32(4, 36 + dataByteLength, true);
  writeString(8, 'WAVE');
  writeString(12, 'fmt ');
  view.setUint32(16, 16, true);
  view.setUint16(20, 1, true); // PCM
  view.setUint16(22, numChannels, true);
  view.setUint32(24, sampleRate, true);
  view.setUint32(28, sampleRate * blockAlign, true);
  view.setUint16(32, blockAlign, true);
  view.setUint16(34, 16, true);
  writeString(36, 'data');
  view.setUint32(40, dataByteLength, true);

  const channels: Float32Array[] = [];
  for (let c = 0; c < numChannels; c++) {
    channels.push(buffer.getChannelData(c));
  }

  let offset = 44;
  for (let i = 0; i < numFrames; i++) {
    for (let c = 0; c < numChannels; c++) {
      const sample = Math.max(-1, Math.min(1, channels[c][i]));
      view.setInt16(offset, sample < 0 ? sample * 0x8000 : sample * 0x7fff, true);
      offset += 2;
    }
  }

  return new Blob([arrayBuffer], { type: 'audio/wav' });
}

async function decodeFromUrl(objectUrl: string): Promise<AudioBuffer> {
  const response = await fetch(objectUrl);
  const arr = await response.arrayBuffer();
  const AudioCtx = window.AudioContext || (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
  if (!AudioCtx) {
    throw new AudioProcessError('process_failed');
  }
  const ctx = new AudioCtx();
  try {
    return await ctx.decodeAudioData(arr);
  } catch {
    throw new AudioProcessError('corrupted_file');
  } finally {
    await ctx.close().catch(() => undefined);
  }
}

export async function trimAudioOffline(
  source: AudioItem,
  startSec: number,
  endSec: number
): Promise<AudioItem> {
  if (!validateCutRange(startSec, endSec, source.durationSec)) {
    throw new AudioProcessError('invalid_range');
  }

  const outputName = generateTimestampedName('Clip');
  const durationSec = Math.max(1, Math.round(endSec - startSec));

  // Real offline Web Audio trimming for user-loaded device audio files
  if (source.isRealFile && source.objectUrl) {
    const decoded = await decodeFromUrl(source.objectUrl);
    const sampleRate = decoded.sampleRate;
    const startFrame = Math.max(0, Math.floor(startSec * sampleRate));
    const endFrame = Math.min(decoded.length, Math.floor(endSec * sampleRate));
    const frameCount = endFrame - startFrame;

    if (frameCount <= 0) {
      throw new AudioProcessError('invalid_range');
    }

    const AudioCtx = window.AudioContext || (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
    const ctx = new AudioCtx();
    try {
      const sliced = ctx.createBuffer(decoded.numberOfChannels, frameCount, sampleRate);
      for (let ch = 0; ch < decoded.numberOfChannels; ch++) {
        const srcData = decoded.getChannelData(ch);
        sliced.getChannelData(ch).set(srcData.subarray(startFrame, endFrame));
      }

      const wavBlob = encodeAudioBufferToWav(sliced);
      const objectUrl = URL.createObjectURL(wavBlob);

      return {
        id: `cut-${Date.now()}`,
        name: outputName,
        format: 'WAV',
        durationSec: Math.max(1, Math.round(sliced.duration)),
        sizeLabel: formatByteSize(wavBlob.size),
        sourceLabel: 'Music/AudioCutter/MyCuts',
        dateAdded: 'Just now',
        waveform: extractWaveformFromBuffer(sliced, 56),
        isCut: true,
        isRealFile: true,
        objectUrl,
      };
    } catch (err) {
      if (err instanceof DOMException && err.name === 'QuotaExceededError') {
        throw new AudioProcessError('low_storage');
      }
      if (err instanceof RangeError) {
        throw new AudioProcessError('low_storage');
      }
      throw new AudioProcessError('process_failed');
    } finally {
      await ctx.close().catch(() => undefined);
    }
  }

  // Fallback for sample UI items when no local device file was imported yet
  const estimatedBytes = Math.max(80 * 1024, durationSec * 22 * 1024);
  return {
    id: `cut-${Date.now()}`,
    name: outputName,
    format: source.format,
    durationSec,
    sizeLabel: formatByteSize(estimatedBytes),
    sourceLabel: 'Music/AudioCutter/MyCuts',
    dateAdded: 'Just now',
    waveform: generateWaveform(Math.floor(startSec * 10 + endSec * 3) + 5, 56),
    isCut: true,
    isRealFile: false,
  };
}

export async function joinAudioOffline(
  clips: AudioItem[],
  customName?: string
): Promise<AudioItem> {
  if (clips.length < 2) {
    throw new AudioProcessError('need_two_clips');
  }

  const outputName = (customName || '').trim() || generateTimestampedName('Joined');
  const allReal = clips.every((c) => c.isRealFile && c.objectUrl);

  if (allReal) {
    const decodedList: AudioBuffer[] = [];
    for (const clip of clips) {
      decodedList.push(await decodeFromUrl(clip.objectUrl!));
    }

    const sampleRate = decodedList[0].sampleRate;
    const channels = Math.max(...decodedList.map((b) => Math.min(2, b.numberOfChannels)));
    const totalFrames = decodedList.reduce(
      (sum, buf) => sum + Math.round((buf.length * sampleRate) / buf.sampleRate),
      0
    );

    const AudioCtx = window.AudioContext || (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
    const ctx = new AudioCtx();
    try {
      const merged = ctx.createBuffer(channels, totalFrames, sampleRate);
      let cursor = 0;

      for (const buf of decodedList) {
        const resampledLength = Math.round((buf.length * sampleRate) / buf.sampleRate);
        for (let ch = 0; ch < channels; ch++) {
          const srcCh = buf.getChannelData(Math.min(ch, buf.numberOfChannels - 1));
          const destCh = merged.getChannelData(ch);
          if (buf.sampleRate === sampleRate) {
            destCh.set(srcCh, cursor);
          } else {
            const ratio = buf.sampleRate / sampleRate;
            for (let i = 0; i < resampledLength; i++) {
              destCh[cursor + i] = srcCh[Math.min(srcCh.length - 1, Math.floor(i * ratio))];
            }
          }
        }
        cursor += resampledLength;
      }

      const wavBlob = encodeAudioBufferToWav(merged);
      const objectUrl = URL.createObjectURL(wavBlob);

      return {
        id: `join-${Date.now()}`,
        name: outputName,
        format: 'WAV',
        durationSec: Math.max(1, Math.round(merged.duration)),
        sizeLabel: formatByteSize(wavBlob.size),
        sourceLabel: 'Music/AudioCutter/MyCuts',
        dateAdded: 'Just now',
        waveform: extractWaveformFromBuffer(merged, 64),
        isCut: true,
        isJoined: true,
        isRealFile: true,
        objectUrl,
      };
    } catch (err) {
      if (err instanceof DOMException && err.name === 'QuotaExceededError') {
        throw new AudioProcessError('low_storage');
      }
      if (err instanceof RangeError) {
        throw new AudioProcessError('low_storage');
      }
      throw new AudioProcessError('process_failed');
    } finally {
      await ctx.close().catch(() => undefined);
    }
  }

  const totalSec = clips.reduce((sum, c) => sum + c.durationSec, 0);
  const estimatedBytes = Math.max(120 * 1024, totalSec * 22 * 1024);
  return {
    id: `join-${Date.now()}`,
    name: outputName,
    format: clips[0].format,
    durationSec: totalSec,
    sizeLabel: formatByteSize(estimatedBytes),
    sourceLabel: 'Music/AudioCutter/MyCuts',
    dateAdded: 'Just now',
    waveform: generateWaveform(totalSec + clips.length * 13, 64),
    isCut: true,
    isJoined: true,
    isRealFile: false,
  };
}
