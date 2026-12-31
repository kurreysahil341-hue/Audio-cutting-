export type ThemeMode = 'light' | 'dark';
export type Language = 'hi' | 'en';

export const APP_COLORS = {
  light: {
    canvas: '#F8F5FC',
    surface: '#FFFFFF',
    surfaceTint: '#F2ECFA',
    primary: '#8B5FD6',
    secondary: '#E05697',
    ink: '#221833',
    muted: '#6D5F82',
  },
  dark: {
    canvas: '#13101A',
    surface: '#1C1627',
    surfaceTint: '#241D32',
    primary: '#B798EE',
    secondary: '#F18CBC',
    ink: '#F4EFFB',
    muted: '#A89BBD',
  },
} as const;

export const SAVE_LOCATIONS = [
  { id: 'music', path: 'Music/AudioCutter/MyCuts', labelKey: 'locationMusic' },
  { id: 'ringtones', path: 'Ringtones/AudioCutter/MyCuts', labelKey: 'locationRingtones' },
  { id: 'downloads', path: 'Download/AudioCutter/MyCuts', labelKey: 'locationDownloads' },
] as const;
