import React, { useMemo, useRef, useState } from 'react';
import {
  Search,
  Scissors,
  X,
  FolderSearch,
  FolderPlus,
  ShieldCheck,
  Trash2,
} from 'lucide-react';
import type { AudioFormat, AudioItem, PermissionStatus } from '../../types/audio';
import type { Language } from '../../theme/appTheme';
import { getTranslations } from '../../i18n/translations';
import { AppHeader } from '../../widgets/AppHeader';
import { AudioCard } from '../../widgets/AudioCard';

interface SelectAudioScreenProps {
  lang: Language;
  files: AudioItem[];
  permissionStatus: PermissionStatus;
  isLoadingFiles: boolean;
  playingId: string | null;
  onTogglePlay: (audio: AudioItem) => void;
  onPickAudio: (audio: AudioItem) => void;
  onImportRealFiles: (files: FileList) => void;
  onClearRealFiles: () => void;
  onOpenPermissions: () => void;
  onBack: () => void;
}

const FORMAT_FILTERS: Array<'ALL' | AudioFormat> = ['ALL', 'MP3', 'WAV', 'M4A'];

export const SelectAudioScreen: React.FC<SelectAudioScreenProps> = ({
  lang,
  files,
  permissionStatus,
  isLoadingFiles,
  playingId,
  onTogglePlay,
  onPickAudio,
  onImportRealFiles,
  onClearRealFiles,
  onOpenPermissions,
  onBack,
}) => {
  const t = getTranslations(lang);
  const [query, setQuery] = useState('');
  const [formatFilter, setFormatFilter] = useState<'ALL' | AudioFormat>('ALL');
  const fileInputRef = useRef<HTMLInputElement | null>(null);

  const realFilesCount = useMemo(
    () => files.filter((f) => f.isRealFile).length,
    [files]
  );

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return files.filter((file) => {
      const matchesFormat = formatFilter === 'ALL' || file.format === formatFilter;
      const matchesQuery =
        !q ||
        file.name.toLowerCase().includes(q) ||
        file.format.toLowerCase().includes(q);
      return matchesFormat && matchesQuery;
    });
  }, [files, query, formatFilter]);

  const handleTriggerFilePicker = () => {
    if (permissionStatus === 'denied' || permissionStatus === 'permanently_denied') {
      onOpenPermissions();
      return;
    }
    fileInputRef.current?.click();
  };

  return (
    <div className="min-h-full animate-screen-in">
      <AppHeader
        title={t.selectAudioTitle}
        subtitle={t.selectAudioHint}
        onBack={onBack}
        rightAction={
          <button
            type="button"
            onClick={onOpenPermissions}
            aria-label={t.navPermissions}
            className="min-w-[42px] min-h-[42px] px-3 rounded-xl bg-[#EFE8FA] dark:bg-[#272038] text-[#5B339B] dark:text-[#D5C1F4] text-xs font-semibold flex items-center gap-1.5 cursor-pointer whitespace-nowrap"
          >
            <ShieldCheck className="w-4 h-4" />
            <span className="hidden sm:inline">{t.navPermissions}</span>
          </button>
        }
      />

      {/* Hidden real file picker for MP3, WAV, M4A */}
      <input
        ref={fileInputRef}
        type="file"
        accept=".mp3,.wav,.m4a,audio/mpeg,audio/wav,audio/mp4"
        multiple
        className="hidden"
        onChange={(e) => {
          if (e.target.files && e.target.files.length > 0) {
            onImportRealFiles(e.target.files);
          }
          e.target.value = '';
        }}
      />

      <div className="w-full max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 pt-5 pb-28 md:pb-12">
        {/* Load real device audio card */}
        <div className="rounded-3xl bg-gradient-to-r from-[#F1EAFC] to-[#FCEBF3] dark:from-[#261D38] dark:to-[#321E30] p-4 mb-4 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div className="min-w-0">
            <p className="text-sm font-bold text-[#221833] dark:text-[#F4EFFB]">
              {isLoadingFiles ? t.loadingAudioMetadata : t.loadDeviceAudioBtn}
            </p>
            <p className="text-xs text-[#66587A] dark:text-[#C2B6D6] mt-0.5">
              {t.realFilesHint}
            </p>
          </div>
          <div className="flex items-center gap-2 shrink-0">
            {realFilesCount > 0 && (
              <button
                type="button"
                onClick={onClearRealFiles}
                aria-label={t.clearLoadedFiles}
                className="min-h-[42px] px-3 rounded-2xl bg-white/80 dark:bg-[#1C1627] text-[#BE3373] dark:text-[#F4A9CC] text-xs font-semibold flex items-center gap-1.5 cursor-pointer"
              >
                <Trash2 className="w-3.5 h-3.5" />
                <span>{t.clearLoadedFiles}</span>
              </button>
            )}
            <button
              type="button"
              onClick={handleTriggerFilePicker}
              disabled={isLoadingFiles}
              className="min-h-[42px] px-4 rounded-2xl bg-[#8B5FD6] hover:bg-[#7A4EC6] dark:bg-[#B798EE] text-white dark:text-[#181026] text-xs font-bold flex items-center gap-2 shadow-[0_6px_16px_rgba(139,95,214,0.25)] disabled:opacity-60 active:scale-95 transition-all cursor-pointer whitespace-nowrap"
            >
              <FolderPlus className="w-4 h-4" />
              <span>{t.loadDeviceAudioBtn}</span>
            </button>
          </div>
        </div>

        {/* Search Input */}
        <div className="relative mb-4">
          <Search className="w-4 h-4 text-[#7C6D92] dark:text-[#A89BBD] absolute left-4 top-1/2 -translate-y-1/2 pointer-events-none" />
          <input
            type="text"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder={t.searchAudioPlaceholder}
            className="w-full h-12 pl-11 pr-11 rounded-2xl bg-white dark:bg-[#1C1627] text-sm text-[#221833] dark:text-[#F4EFFB] placeholder:text-[#8E7FA6] dark:placeholder:text-[#7E7096] shadow-[0_4px_16px_rgba(91,51,155,0.06)] dark:shadow-[0_4px_16px_rgba(0,0,0,0.22)] focus:outline-none focus:ring-2 focus:ring-[#8B5FD6]"
          />
          {query && (
            <button
              type="button"
              onClick={() => setQuery('')}
              aria-label={t.clearSearch}
              className="w-10 h-10 rounded-xl absolute right-1 top-1/2 -translate-y-1/2 flex items-center justify-center text-[#7C6D92] dark:text-[#A89BBD] hover:bg-[#EFE8FA] dark:hover:bg-[#2A223A] cursor-pointer"
            >
              <X className="w-4 h-4" />
            </button>
          )}
        </div>

        {/* Interactive Format Filter Tabs (MP3, WAV, M4A) */}
        <div
          className="flex items-center gap-1.5 p-1.5 rounded-2xl bg-[#EFE8FA] dark:bg-[#1C1627] mb-5 overflow-x-auto"
          role="tablist"
          aria-label="Audio format filter"
        >
          {FORMAT_FILTERS.map((fmt) => {
            const active = formatFilter === fmt;
            return (
              <button
                key={fmt}
                type="button"
                role="tab"
                aria-selected={active}
                onClick={() => setFormatFilter(fmt)}
                className={`min-h-[38px] px-4 rounded-xl text-xs font-semibold transition-all whitespace-nowrap shrink-0 cursor-pointer ${
                  active
                    ? 'bg-white dark:bg-[#2E2442] text-[#5B339B] dark:text-[#F4EFFB] shadow-sm'
                    : 'text-[#6D5F82] dark:text-[#A89BBD] hover:text-[#221833] dark:hover:text-white'
                }`}
              >
                {fmt === 'ALL' ? t.filterAll : fmt}
              </button>
            );
          })}
        </div>

        {/* Audio File List or Empty State */}
        {filtered.length === 0 ? (
          <div className="rounded-3xl bg-white dark:bg-[#1C1627] p-10 text-center shadow-[0_6px_22px_rgba(91,51,155,0.06)] dark:shadow-none">
            <div className="w-14 h-14 rounded-2xl bg-[#EFE8FA] dark:bg-[#2C2242] text-[#7244BE] dark:text-[#C8B0EE] flex items-center justify-center mx-auto mb-3">
              <FolderSearch className="w-7 h-7" />
            </div>
            <p className="text-base font-bold text-[#221833] dark:text-[#F4EFFB]">
              {files.length === 0 ? t.deviceAudioEmptyTitle : t.noSearchResults}
            </p>
            <p className="mt-1.5 text-xs text-[#6D5F82] dark:text-[#A89BBD] max-w-xs mx-auto">
              {files.length === 0 ? t.deviceAudioEmptyDesc : ''}
            </p>
            <div className="mt-4 flex items-center justify-center gap-2.5 flex-wrap">
              {files.length > 0 && (
                <button
                  type="button"
                  onClick={() => {
                    setQuery('');
                    setFormatFilter('ALL');
                  }}
                  className="min-h-[44px] px-5 rounded-2xl bg-[#EFE8FA] dark:bg-[#2D2342] text-[#5B339B] dark:text-[#D5C1F4] text-sm font-semibold cursor-pointer"
                >
                  {t.clearSearch}
                </button>
              )}
              <button
                type="button"
                onClick={handleTriggerFilePicker}
                className="min-h-[44px] px-5 rounded-2xl bg-[#8B5FD6] dark:bg-[#B798EE] text-white dark:text-[#181026] text-sm font-bold cursor-pointer inline-flex items-center gap-2"
              >
                <FolderPlus className="w-4 h-4" />
                <span>{t.loadDeviceAudioBtn}</span>
              </button>
            </div>
          </div>
        ) : (
          <div className="space-y-3">
            {filtered.map((file, idx) => (
              <AudioCard
                key={file.id}
                audio={file}
                accent={idx % 2 === 1 ? 'pink' : 'purple'}
                isPlaying={playingId === file.id}
                onTogglePlay={() => onTogglePlay(file)}
                onSelect={() => onPickAudio(file)}
                subtitleExtra={file.isRealFile ? t.realFileBadge : file.sourceLabel}
                trailing={
                  <button
                    type="button"
                    onClick={() => onPickAudio(file)}
                    className="min-h-[40px] px-3.5 rounded-xl bg-[#EFE8FA] hover:bg-[#8B5FD6] hover:text-white dark:bg-[#2B2140] dark:hover:bg-[#B798EE] dark:hover:text-[#181026] text-[#663BB0] dark:text-[#D5C1F4] text-xs font-bold flex items-center gap-1.5 transition-colors cursor-pointer whitespace-nowrap"
                  >
                    <Scissors className="w-3.5 h-3.5" />
                    <span className="hidden sm:inline">{t.featureCutTitle}</span>
                  </button>
                }
              />
            ))}
          </div>
        )}
      </div>
    </div>
  );
};
