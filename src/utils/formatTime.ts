export function formatDuration(seconds: number): string {
  const safe = Math.max(0, Math.round(seconds));
  const mins = Math.floor(safe / 60);
  const secs = safe % 60;
  return `${String(mins).padStart(2, '0')}:${String(secs).padStart(2, '0')}`;
}

export function formatPreciseTime(seconds: number): string {
  const safe = Math.max(0, seconds);
  const mins = Math.floor(safe / 60);
  const secs = Math.floor(safe % 60);
  const tenths = Math.floor((safe - Math.floor(safe)) * 10);
  return `${String(mins).padStart(2, '0')}:${String(secs).padStart(2, '0')}.${tenths}`;
}

export function generateWaveform(seed: number, length = 84): number[] {
  const bars: number[] = [];
  let value = seed * 9301 + 49297;
  for (let i = 0; i < length; i++) {
    value = (value * 9301 + 49297) % 233280;
    const rand = value / 233280;
    // Create musical phrase envelopes so the waveform feels natural
    const phrase = Math.sin((i / length) * Math.PI * 3.2 + seed) * 0.25 + 0.55;
    const accent = i % 7 === 0 ? 0.2 : 0;
    const height = Math.min(0.98, Math.max(0.14, phrase * 0.6 + rand * 0.35 + accent));
    bars.push(Number(height.toFixed(3)));
  }
  return bars;
}
