import type { AudioFormat, AudioItem } from '../types/audio';
import { generateWaveform } from './formatTime';

const SUPPORTED_FORMATS: AudioFormat[] = ['MP3', 'WAV', 'M4A'];

function detectFormat(file: File): AudioFormat | null {
  const ext = file.name.split('.').pop()?.toUpperCase();
  if (ext === 'MP3' || ext === 'WAV' || ext === 'M4A') {
    return ext;
  }
  const mime = file.type.toLowerCase();
  if (mime.includes('mpeg') || mime.includes('mp3')) return 'MP3';
  if (mime.includes('wav')) return 'WAV';
  if (mime.includes('mp4') || mime.includes('m4a') || mime.includes('aac')) return 'M4A';
  return null;
}

function formatSize(bytes: number): string {
  if (bytes >= 1024 * 1024) {
    return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
  }
  return `${Math.max(1, Math.round(bytes / 1024))} KB`;
}

function readAudioDuration(objectUrl: string): Promise<number> {
  return new Promise((resolve) => {
    const audio = new Audio();
    audio.preload = 'metadata';

    const finish = (sec: number) => {
      audio.src = '';
      resolve(Number.isFinite(sec) && sec > 0 ? Math.round(sec) : 0);
    };

    const timer = window.setTimeout(() => finish(0), 2500);
    audio.onloadedmetadata = () => {
      window.clearTimeout(timer);
      finish(audio.duration);
    };
    audio.onerror = () => {
      window.clearTimeout(timer);
      finish(0);
    };
    audio.src = objectUrl;
  });
}

export async function loadRealAudioFiles(
  fileList: FileList | File[]
): Promise<{ items: AudioItem[]; skippedCount: number }> {
  const files = Array.from(fileList);
  const items: AudioItem[] = [];
  let skippedCount = 0;

  for (let i = 0; i < files.length; i++) {
    const file = files[i];
    const format = detectFormat(file);
    if (!format || !SUPPORTED_FORMATS.includes(format)) {
      skippedCount += 1;
      continue;
    }

    const objectUrl = URL.createObjectURL(file);
    const durationSec = await readAudioDuration(objectUrl);
    const baseName = file.name.replace(/\.[^/.]+$/, '');
    const seed = baseName.split('').reduce((acc, ch) => acc + ch.charCodeAt(0), i + 7);

    items.push({
      id: `real-${Date.now()}-${i}`,
      name: baseName,
      format,
      durationSec,
      sizeLabel: formatSize(file.size),
      sourceLabel: 'Device',
      dateAdded: 'Now',
      waveform: generateWaveform(seed),
      objectUrl,
      isRealFile: true,
    });
  }

  return { items, skippedCount };
}
