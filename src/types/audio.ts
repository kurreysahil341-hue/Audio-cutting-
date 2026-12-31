import { generateWaveform } from '../utils/formatTime';

export type AudioFormat = 'MP3' | 'WAV' | 'M4A' | 'OGG';

export type PermissionStatus = 'unknown' | 'granted' | 'denied' | 'permanently_denied';

export interface AudioItem {
  id: string;
  name: string;
  format: AudioFormat;
  durationSec: number;
  sizeLabel: string;
  sourceLabel?: string;
  dateAdded: string;
  waveform: number[];
  isCut?: boolean;
  isJoined?: boolean;
  objectUrl?: string;
  isRealFile?: boolean;
}

export interface SampleContact {
  id: string;
  nameHi: string;
  nameEn: string;
  phone: string;
  initials: string;
}

export type RingtoneType = 'phone' | 'notification' | 'alarm' | 'contact';

export type RouteName =
  | 'home'
  | 'permissions'
  | 'select_audio'
  | 'cutting_workspace'
  | 'cut_result'
  | 'my_cuts'
  | 'join_cuts'
  | 'join_preview'
  | 'ringtone'
  | 'settings';

export const SAMPLE_DEVICE_AUDIO: AudioItem[] = [
  {
    id: 'dev-1',
    name: 'Morning_Flute_Melody',
    format: 'MP3',
    durationSec: 184,
    sizeLabel: '4.2 MB',
    sourceLabel: 'Music',
    dateAdded: 'Today',
    waveform: generateWaveform(11),
  },
  {
    id: 'dev-2',
    name: 'Acoustic_Guitar_Hook',
    format: 'WAV',
    durationSec: 96,
    sizeLabel: '8.6 MB',
    sourceLabel: 'Downloads',
    dateAdded: 'Yesterday',
    waveform: generateWaveform(23),
  },
  {
    id: 'dev-3',
    name: 'Classic_Bell_Ring',
    format: 'M4A',
    durationSec: 42,
    sizeLabel: '1.1 MB',
    sourceLabel: 'Ringtones',
    dateAdded: '2 days ago',
    waveform: generateWaveform(37),
  },
  {
    id: 'dev-4',
    name: 'Rain_LoFi_Instrumental',
    format: 'MP3',
    durationSec: 215,
    sizeLabel: '5.1 MB',
    sourceLabel: 'Music',
    dateAdded: '4 days ago',
    waveform: generateWaveform(51),
  },
  {
    id: 'dev-5',
    name: 'Soft_Piano_Prelude',
    format: 'OGG',
    durationSec: 128,
    sizeLabel: '2.9 MB',
    sourceLabel: 'Audio',
    dateAdded: 'Last week',
    waveform: generateWaveform(64),
  },
  {
    id: 'dev-6',
    name: 'Evening_Sitar_Theme',
    format: 'MP3',
    durationSec: 152,
    sizeLabel: '3.6 MB',
    sourceLabel: 'Music',
    dateAdded: 'Last week',
    waveform: generateWaveform(79),
  },
];

export const INITIAL_CUT_CLIPS: AudioItem[] = [
  {
    id: 'cut-1',
    name: 'Morning_Flute_Hook',
    format: 'MP3',
    durationSec: 28,
    sizeLabel: '640 KB',
    dateAdded: 'Today',
    waveform: generateWaveform(14, 56),
    isCut: true,
  },
  {
    id: 'cut-2',
    name: 'Guitar_Chorus_Cut',
    format: 'WAV',
    durationSec: 21,
    sizeLabel: '1.8 MB',
    dateAdded: 'Yesterday',
    waveform: generateWaveform(29, 56),
    isCut: true,
  },
  {
    id: 'cut-3',
    name: 'Sweet_Bell_Intro',
    format: 'M4A',
    durationSec: 14,
    sizeLabel: '380 KB',
    dateAdded: '3 days ago',
    waveform: generateWaveform(42, 56),
    isCut: true,
  },
];

export const SAMPLE_CONTACTS: SampleContact[] = [
  { id: 'c1', nameHi: 'माँ', nameEn: 'Mom', phone: '+91 98765 11001', initials: 'म' },
  { id: 'c2', nameHi: 'पापा', nameEn: 'Dad', phone: '+91 98765 11002', initials: 'प' },
  { id: 'c3', nameHi: 'राहुल शर्मा', nameEn: 'Rahul Sharma', phone: '+91 98201 44510', initials: 'रा' },
  { id: 'c4', nameHi: 'प्रिया वर्मा', nameEn: 'Priya Verma', phone: '+91 98112 78234', initials: 'प्रि' },
  { id: 'c5', nameHi: 'ऑफिस', nameEn: 'Office', phone: '+91 99001 55320', initials: 'ऑ' },
];
