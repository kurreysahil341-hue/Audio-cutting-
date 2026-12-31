import React from 'react';
import {
  Scissors,
  FolderOpen,
  Layers,
  BellRing,
  Settings,
} from 'lucide-react';
import type { AudioItem, RouteName } from '../types/audio';
import type { Language } from '../theme/appTheme';
import { getTranslations } from '../i18n/translations';
import { AppLogo } from '../widgets/AppLogo';
import { MainFeatureCard } from '../widgets/MainFeatureCard';
import { AudioCard } from '../widgets/AudioCard';

interface HomeScreenProps {
  lang: Language;
  recentAudio: AudioItem[];
  savedClipsCount: number;
  playingId: string | null;
  onTogglePlay: (audio: AudioItem) => void;
  onNavigate: (route: RouteName) => void;
  onOpenAudioInCutter: (audio: AudioItem) => void;
}

export const HomeScreen: React.FC<HomeScreenProps> = ({
  lang,
  recentAudio,
  savedClipsCount,
  playingId,
  onTogglePlay,
  onNavigate,
  onOpenAudioInCutter,
}) => {
  const t = getTranslations(lang);

  return (
    <div className="w-full max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 pt-5 pb-28 md:pb-10 animate-screen-in">
      {/* Clean top creator bar */}
      <div className="mb-3 flex items-center justify-between gap-3 border-b border-[#EAE1F5] dark:border-[#2A223A] pb-2.5">
        <p className="text-xs font-semibold text-[#6E42BA] dark:text-[#D5C1F4] truncate">
          {t.creatorHeader}
        </p>
      </div>

      {/* Clean top bar with logo, app name, and settings button */}
      <div className="flex items-center justify-between gap-4 mb-6">
        <div className="flex items-center gap-3 min-w-0">
          <AppLogo size={42} />
          <div className="min-w-0">
            <h1 className="text-xl font-extrabold tracking-tight text-[#221833] dark:text-[#F4EFFB] truncate">
              {t.appName}
            </h1>
            <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD] truncate">
              {t.appSubtitle}
            </p>
          </div>
        </div>

        <button
          type="button"
          onClick={() => onNavigate('settings')}
          aria-label={t.navSettings}
          className="min-w-[46px] min-h-[46px] rounded-2xl bg-white dark:bg-[#1C1627] text-[#3A2D52] dark:text-[#E8E0F5] hover:bg-[#EFE8FA] dark:hover:bg-[#272038] flex items-center justify-center shadow-[0_4px_16px_rgba(91,51,155,0.08)] dark:shadow-[0_4px_16px_rgba(0,0,0,0.28)] active:scale-95 transition-all cursor-pointer shrink-0 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#8B5FD6]"
        >
          <Settings className="w-5 h-5" />
        </button>
      </div>

      {/* Gentle greeting */}
      <section className="mb-6">
        <h2 className="text-2xl sm:text-[28px] font-extrabold text-[#221833] dark:text-[#F4EFFB] leading-tight text-balance">
          {t.homeGreeting}
        </h2>
        <p className="mt-1.5 text-sm text-[#6D5F82] dark:text-[#B4A7C9] max-w-xl">
          {t.homeSubtitle}
        </p>
      </section>

      {/* Four large main feature buttons */}
      <section
        aria-label="Main features"
        className="grid grid-cols-2 gap-3.5 sm:gap-5 mb-8"
      >
        <MainFeatureCard
          title={t.featureCutTitle}
          description={t.featureCutDesc}
          icon={<Scissors className="w-6 h-6" />}
          accent="purple"
          onClick={() => onNavigate('select_audio')}
        />
        <MainFeatureCard
          title={t.featureMyCutsTitle}
          description={t.featureMyCutsDesc}
          icon={<FolderOpen className="w-6 h-6" />}
          accent="pink"
          meta={`${savedClipsCount} ${t.clipsCount}`}
          onClick={() => onNavigate('my_cuts')}
        />
        <MainFeatureCard
          title={t.featureJoinTitle}
          description={t.featureJoinDesc}
          icon={<Layers className="w-6 h-6" />}
          accent="lavender"
          onClick={() => onNavigate('join_cuts')}
        />
        <MainFeatureCard
          title={t.featureRingtoneTitle}
          description={t.featureRingtoneDesc}
          icon={<BellRing className="w-6 h-6" />}
          accent="rose"
          onClick={() => onNavigate('ringtone')}
        />
      </section>

      {/* Recently Used Audio */}
      <section aria-labelledby="recent-audio-heading">
        <div className="flex items-center justify-between gap-3 mb-3.5">
          <h3
            id="recent-audio-heading"
            className="text-base font-bold text-[#221833] dark:text-[#F4EFFB]"
          >
            {t.recentAudioTitle}
          </h3>
          <button
            type="button"
            onClick={() => onNavigate('select_audio')}
            className="text-xs font-semibold text-[#7244BE] dark:text-[#CEB9F0] hover:underline py-2 px-1 cursor-pointer whitespace-nowrap"
          >
            {t.viewAll}
          </button>
        </div>

        {recentAudio.length === 0 ? (
          <div className="rounded-3xl bg-white dark:bg-[#1C1627] p-8 text-center text-sm text-[#6D5F82] dark:text-[#A89BBD]">
            {t.recentAudioEmpty}
          </div>
        ) : (
          <div className="space-y-3">
            {recentAudio.slice(0, 3).map((item, index) => (
              <AudioCard
                key={item.id}
                audio={item}
                accent={index % 2 === 1 ? 'pink' : 'purple'}
                isPlaying={playingId === item.id}
                onTogglePlay={() => onTogglePlay(item)}
                onSelect={() => onOpenAudioInCutter(item)}
                trailing={
                  <button
                    type="button"
                    onClick={() => onOpenAudioInCutter(item)}
                    aria-label={t.featureCutTitle}
                    className="min-w-[44px] min-h-[44px] rounded-2xl text-[#7244BE] dark:text-[#C8B0EE] hover:bg-[#EFE8FA] dark:hover:bg-[#2C2242] flex items-center justify-center transition-colors cursor-pointer"
                  >
                    <Scissors className="w-4 h-4" />
                  </button>
                }
              />
            ))}
          </div>
        )}
      </section>
    </div>
  );
};
