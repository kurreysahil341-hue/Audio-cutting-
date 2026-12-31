import React, { useState } from 'react';
import {
  PhoneCall,
  Bell,
  AlarmClock,
  UserRound,
  ChevronRight,
  Music2,
  Play,
  Pause,
  Check,
  ShieldAlert,
  ShieldCheck,
  AlertCircle,
} from 'lucide-react';
import {
  SAMPLE_CONTACTS,
  type AudioItem,
  type RingtoneType,
  type SampleContact,
} from '../../types/audio';
import type { Language } from '../../theme/appTheme';
import { getTranslations } from '../../i18n/translations';
import { formatDuration } from '../../utils/formatTime';
import { AppHeader } from '../../widgets/AppHeader';
import { ConfirmDialog } from '../../widgets/ConfirmDialog';

interface RingtoneScreenProps {
  lang: Language;
  selectedAudio: AudioItem | null;
  myCuts: AudioItem[];
  deviceAudio: AudioItem[];
  playingId: string | null;
  onTogglePlay: (audio: AudioItem) => void;
  onSelectAudio: (audio: AudioItem) => void;
  onApplyRingtone: (type: RingtoneType, audio: AudioItem, contact?: SampleContact) => void;
  onBack: () => void;
}

const SUPPORTED_RINGTONE_FORMATS = new Set(['MP3', 'WAV', 'M4A', 'OGG']);

export const RingtoneScreen: React.FC<RingtoneScreenProps> = ({
  lang,
  selectedAudio,
  myCuts,
  deviceAudio,
  playingId,
  onTogglePlay,
  onSelectAudio,
  onApplyRingtone,
  onBack,
}) => {
  const t = getTranslations(lang);
  const [writeSettingsState, setWriteSettingsState] = useState<'granted' | 'denied'>('granted');
  const [pickerOpen, setPickerOpen] = useState(false);
  const [pickerTab, setPickerTab] = useState<'cuts' | 'device'>('cuts');
  const [contactPickerOpen, setContactPickerOpen] = useState(false);
  const [settingsFallbackOpen, setSettingsFallbackOpen] = useState(false);
  const [pendingApply, setPendingApply] = useState<{
    type: RingtoneType;
    contact?: SampleContact;
  } | null>(null);
  const [resultState, setResultState] = useState<{
    tone: 'success' | 'error';
    message: string;
  } | null>(null);

  const isSelectedPlaying = Boolean(selectedAudio && playingId === selectedAudio.id);

  const typeTitle = (type: RingtoneType) => {
    if (type === 'phone') return t.ringtonePhoneTitle;
    if (type === 'notification') return t.ringtoneNotifTitle;
    if (type === 'alarm') return t.ringtoneAlarmTitle;
    return t.ringtoneContactTitle;
  };

  const handleChooseType = (type: RingtoneType) => {
    setResultState(null);
    if (!selectedAudio) {
      setPickerOpen(true);
      return;
    }
    if (!SUPPORTED_RINGTONE_FORMATS.has(selectedAudio.format.toUpperCase())) {
      setResultState({ tone: 'error', message: t.ringtoneUnsupportedFormat });
      return;
    }
    if (writeSettingsState !== 'granted') {
      setResultState({ tone: 'error', message: t.ringtonePermissionMissing });
      setSettingsFallbackOpen(true);
      return;
    }
    if (type === 'contact') {
      setContactPickerOpen(true);
    } else {
      setPendingApply({ type });
    }
  };

  const handleConfirmApply = () => {
    if (!pendingApply || !selectedAudio) return;
    if (writeSettingsState !== 'granted') {
      setPendingApply(null);
      setResultState({ tone: 'error', message: t.ringtonePermissionMissing });
      setSettingsFallbackOpen(true);
      return;
    }

    try {
      onApplyRingtone(pendingApply.type, selectedAudio, pendingApply.contact);
      const contactSuffix = pendingApply.contact
        ? ` — ${lang === 'hi' ? pendingApply.contact.nameHi : pendingApply.contact.nameEn}`
        : '';
      setResultState({
        tone: 'success',
        message: `${typeTitle(pendingApply.type)}${contactSuffix} — ${t.ringtoneAppliedSuccess}`,
      });
    } catch {
      setResultState({ tone: 'error', message: t.ringtoneWriteFailed });
    } finally {
      setPendingApply(null);
    }
  };

  const options: Array<{
    type: RingtoneType;
    title: string;
    desc: string;
    icon: React.ReactNode;
    accent: 'purple' | 'pink';
  }> = [
    {
      type: 'phone',
      title: t.ringtonePhoneTitle,
      desc: t.ringtonePhoneDesc,
      icon: <PhoneCall className="w-5 h-5" />,
      accent: 'purple',
    },
    {
      type: 'notification',
      title: t.ringtoneNotifTitle,
      desc: t.ringtoneNotifDesc,
      icon: <Bell className="w-5 h-5" />,
      accent: 'pink',
    },
    {
      type: 'alarm',
      title: t.ringtoneAlarmTitle,
      desc: t.ringtoneAlarmDesc,
      icon: <AlarmClock className="w-5 h-5" />,
      accent: 'purple',
    },
    {
      type: 'contact',
      title: t.ringtoneContactTitle,
      desc: t.ringtoneContactDesc,
      icon: <UserRound className="w-5 h-5" />,
      accent: 'pink',
    },
  ];

  const pickerList = pickerTab === 'cuts' ? myCuts : deviceAudio;

  return (
    <div className="min-h-full animate-screen-in">
      <AppHeader
        title={t.ringtoneTitle}
        subtitle={selectedAudio ? selectedAudio.name : t.ringtoneNoAudio}
        onBack={onBack}
      />

      <div className="w-full max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 pt-5 pb-28 md:pb-12 space-y-5">
        {/* WRITE_SETTINGS Runtime Permission Card */}
        <section
          className={`rounded-3xl p-4 sm:p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-3 ${
            writeSettingsState === 'granted'
              ? 'bg-white dark:bg-[#1C1627] shadow-[0_6px_20px_rgba(91,51,155,0.06)] dark:shadow-none'
              : 'bg-[#FCE7F1] dark:bg-[#361E2F]'
          }`}
        >
          <div className="flex items-start gap-3 min-w-0">
            <div
              className={`w-10 h-10 rounded-2xl flex items-center justify-center shrink-0 ${
                writeSettingsState === 'granted'
                  ? 'bg-[#EFE8FA] text-[#6E42BA] dark:bg-[#2D2242] dark:text-[#C8B0EE]'
                  : 'bg-white/80 text-[#BE3373] dark:bg-[#4A263F] dark:text-[#F4A9CC]'
              }`}
            >
              {writeSettingsState === 'granted' ? (
                <ShieldCheck className="w-5 h-5" />
              ) : (
                <ShieldAlert className="w-5 h-5" />
              )}
            </div>
            <div className="min-w-0">
              <p className="text-sm font-bold text-[#221833] dark:text-[#F4EFFB]">
                {t.writeSettingsTitle}
              </p>
              <p className="text-xs text-[#66587A] dark:text-[#C2B6D6] mt-0.5 leading-snug">
                {writeSettingsState === 'granted'
                  ? t.writeSettingsGranted
                  : t.writeSettingsDenied}
              </p>
            </div>
          </div>

          <div className="flex items-center gap-2 shrink-0">
            {writeSettingsState === 'granted' ? (
              <button
                type="button"
                onClick={() => {
                  setWriteSettingsState('denied');
                  setResultState({ tone: 'error', message: t.ringtonePermissionMissing });
                }}
                className="min-h-[40px] px-3.5 rounded-xl bg-[#F4EFFB] dark:bg-[#2A213C] text-[#6D5F82] dark:text-[#B8ABC9] text-xs font-semibold cursor-pointer whitespace-nowrap"
              >
                {t.testDeniedStateBtn}
              </button>
            ) : (
              <button
                type="button"
                onClick={() => {
                  setWriteSettingsState('granted');
                  setResultState(null);
                }}
                className="min-h-[40px] px-4 rounded-xl bg-[#E05697] hover:bg-[#CC4685] text-white text-xs font-bold cursor-pointer whitespace-nowrap"
              >
                {t.writeSettingsAction}
              </button>
            )}
          </div>
        </section>

        {/* Selected Audio Preview Card */}
        <section className="rounded-3xl bg-gradient-to-br from-[#F1EAFC] to-[#FCEBF3] dark:from-[#261D38] dark:to-[#321E30] p-5 shadow-[0_8px_26px_rgba(139,95,214,0.08)] dark:shadow-none">
          <div className="flex items-center justify-between gap-3 mb-3">
            <p className="text-xs font-semibold text-[#66587A] dark:text-[#C2B6D6]">
              {t.selectedAudioLabel}
            </p>
            <button
              type="button"
              onClick={() => setPickerOpen(true)}
              className="min-h-[36px] px-3.5 rounded-xl bg-white/85 dark:bg-[#1C1627] text-[#5B339B] dark:text-[#D5C1F4] text-xs font-bold hover:bg-white transition-colors cursor-pointer whitespace-nowrap"
            >
              {t.changeAudioBtn}
            </button>
          </div>

          {selectedAudio ? (
            <div className="flex items-center gap-3.5">
              <button
                type="button"
                onClick={() => onTogglePlay(selectedAudio)}
                aria-label={isSelectedPlaying ? t.pause : t.play}
                className="min-w-[54px] min-h-[54px] rounded-2xl bg-[#8B5FD6] hover:bg-[#7A4EC6] dark:bg-[#B798EE] text-white dark:text-[#181026] flex items-center justify-center shadow-[0_6px_18px_rgba(139,95,214,0.3)] active:scale-95 transition-all cursor-pointer shrink-0"
              >
                {isSelectedPlaying ? (
                  <Pause className="w-5 h-5 fill-current" />
                ) : (
                  <Play className="w-5 h-5 fill-current ml-0.5" />
                )}
              </button>
              <div className="min-w-0 flex-1">
                <h2 className="text-base sm:text-lg font-extrabold text-[#221833] dark:text-[#F4EFFB] truncate">
                  {selectedAudio.name}
                </h2>
                <p className="text-xs text-[#66587A] dark:text-[#C2B6D6] tabular-nums mt-0.5">
                  {selectedAudio.format} · {formatDuration(selectedAudio.durationSec)} ·{' '}
                  {selectedAudio.sizeLabel}
                </p>
              </div>
            </div>
          ) : (
            <button
              type="button"
              onClick={() => setPickerOpen(true)}
              className="w-full min-h-[54px] rounded-2xl bg-white dark:bg-[#1C1627] text-[#5B339B] dark:text-[#D5C1F4] font-semibold text-sm flex items-center justify-center gap-2 cursor-pointer"
            >
              <Music2 className="w-4 h-4" />
              <span>{t.chooseAudioTitle}</span>
            </button>
          )}

          <p className="mt-3 text-[11px] text-[#66587A] dark:text-[#B8ABC9]">
            {t.ringtoneOriginalSafe}
          </p>
        </section>

        {/* Clean Success / Error Result Banner */}
        {resultState && (
          <div
            role="status"
            className={`rounded-2xl px-4 py-3 flex items-center gap-2.5 text-sm font-medium ${
              resultState.tone === 'success'
                ? 'bg-[#EFE8FA] dark:bg-[#2A203E] text-[#4F2B8C] dark:text-[#E2D4FA]'
                : 'bg-[#FCE7F1] dark:bg-[#3A2234] text-[#9E2457] dark:text-[#F8B6D2]'
            }`}
          >
            {resultState.tone === 'success' ? (
              <Check className="w-4 h-4 text-[#C43B7B] dark:text-[#F4A9CC] shrink-0" />
            ) : (
              <AlertCircle className="w-4 h-4 shrink-0" />
            )}
            <span className="leading-snug">{resultState.message}</span>
          </div>
        )}

        {/* Ringtone Type Options */}
        <section className="space-y-3" aria-label="Ringtone options">
          {options.map((opt) => (
            <button
              key={opt.type}
              type="button"
              onClick={() => handleChooseType(opt.type)}
              className="w-full rounded-3xl bg-white dark:bg-[#1C1627] hover:bg-[#FAF6FE] dark:hover:bg-[#241D32] p-4 sm:p-5 flex items-center gap-4 text-left shadow-[0_6px_20px_rgba(91,51,155,0.06)] dark:shadow-[0_6px_20px_rgba(0,0,0,0.22)] active:scale-[0.988] transition-all cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#8B5FD6]"
            >
              <div
                className={`w-12 h-12 rounded-2xl flex items-center justify-center shrink-0 ${
                  opt.accent === 'pink'
                    ? 'bg-[#FCE7F1] text-[#C43B7B] dark:bg-[#3B2234] dark:text-[#F4A9CC]'
                    : 'bg-[#EFE8FA] text-[#6E42BA] dark:bg-[#2D2242] dark:text-[#C8B0EE]'
                }`}
              >
                {opt.icon}
              </div>
              <div className="flex-1 min-w-0">
                <h3 className="text-[15px] font-bold text-[#221833] dark:text-[#F4EFFB]">
                  {opt.title}
                </h3>
                <p className="mt-0.5 text-xs text-[#6D5F82] dark:text-[#A89BBD] leading-snug">
                  {opt.desc}
                </p>
              </div>
              <ChevronRight className="w-5 h-5 text-[#8E7FA6] dark:text-[#8E80A6] shrink-0" />
            </button>
          ))}
        </section>
      </div>

      {/* WRITE_SETTINGS Fallback Guidance Dialog */}
      <ConfirmDialog
        open={settingsFallbackOpen}
        title={t.writeSettingsTitle}
        description={t.writeSettingsFallback}
        onClose={() => setSettingsFallbackOpen(false)}
        secondaryLabel={t.closeBtn}
        primaryLabel={t.writeSettingsAction}
        primaryTone="pink"
        onPrimary={() => {
          setWriteSettingsState('granted');
          setResultState(null);
          setSettingsFallbackOpen(false);
        }}
      />

      {/* Audio Picker Dialog */}
      <ConfirmDialog
        open={pickerOpen}
        title={t.chooseAudioTitle}
        onClose={() => setPickerOpen(false)}
        secondaryLabel={t.closeBtn}
      >
        <div className="flex items-center gap-1.5 p-1 rounded-2xl bg-[#F3ECFB] dark:bg-[#15111E] mb-3">
          <button
            type="button"
            onClick={() => setPickerTab('cuts')}
            className={`flex-1 min-h-[38px] rounded-xl text-xs font-semibold transition-all cursor-pointer ${
              pickerTab === 'cuts'
                ? 'bg-white dark:bg-[#2A203E] text-[#5B339B] dark:text-white shadow-sm'
                : 'text-[#6D5F82] dark:text-[#A89BBD]'
            }`}
          >
            {t.tabMyCuts}
          </button>
          <button
            type="button"
            onClick={() => setPickerTab('device')}
            className={`flex-1 min-h-[38px] rounded-xl text-xs font-semibold transition-all cursor-pointer ${
              pickerTab === 'device'
                ? 'bg-white dark:bg-[#2A203E] text-[#5B339B] dark:text-white shadow-sm'
                : 'text-[#6D5F82] dark:text-[#A89BBD]'
            }`}
          >
            {t.tabDeviceAudio}
          </button>
        </div>

        <div className="max-h-64 overflow-y-auto space-y-2 pr-1">
          {pickerList.length === 0 ? (
            <p className="py-6 text-center text-xs text-[#6D5F82] dark:text-[#A89BBD]">
              {t.emptyCutsTitle}
            </p>
          ) : (
            pickerList.map((item) => {
              const isCurrent = selectedAudio?.id === item.id;
              return (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => {
                    onSelectAudio(item);
                    setResultState(null);
                    setPickerOpen(false);
                  }}
                  className={`w-full rounded-2xl p-3 flex items-center justify-between gap-3 text-left transition-colors cursor-pointer ${
                    isCurrent
                      ? 'bg-[#EFE8FA] dark:bg-[#2F2445]'
                      : 'bg-[#F8F5FC] hover:bg-[#EFE8FA] dark:bg-[#16121E] dark:hover:bg-[#251E34]'
                  }`}
                >
                  <div className="min-w-0">
                    <p className="text-sm font-semibold text-[#221833] dark:text-[#F4EFFB] truncate">
                      {item.name}
                    </p>
                    <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD] tabular-nums">
                      {item.format} · {formatDuration(item.durationSec)}
                    </p>
                  </div>
                  {isCurrent && (
                    <Check className="w-4 h-4 text-[#7244BE] dark:text-[#C8B0EE] shrink-0" />
                  )}
                </button>
              );
            })
          )}
        </div>
      </ConfirmDialog>

      {/* Contact Picker Dialog */}
      <ConfirmDialog
        open={contactPickerOpen}
        title={t.selectContactTitle}
        onClose={() => setContactPickerOpen(false)}
        secondaryLabel={t.cancelBtn}
      >
        <div className="max-h-68 overflow-y-auto space-y-2 pr-1">
          {SAMPLE_CONTACTS.map((contact, idx) => (
            <button
              key={contact.id}
              type="button"
              onClick={() => {
                setContactPickerOpen(false);
                setPendingApply({ type: 'contact', contact });
              }}
              className="w-full rounded-2xl p-3 flex items-center gap-3 bg-[#F8F5FC] hover:bg-[#EFE8FA] dark:bg-[#16121E] dark:hover:bg-[#272038] text-left transition-colors cursor-pointer"
            >
              <div
                className={`w-10 h-10 rounded-xl flex items-center justify-center font-bold text-sm shrink-0 ${
                  idx % 2 === 1
                    ? 'bg-[#FCE7F1] text-[#C43B7B] dark:bg-[#3A2234] dark:text-[#F4A9CC]'
                    : 'bg-[#EFE8FA] text-[#6E42BA] dark:bg-[#2C2242] dark:text-[#C8B0EE]'
                }`}
              >
                {lang === 'hi' ? contact.initials : contact.nameEn.slice(0, 1)}
              </div>
              <div className="min-w-0 flex-1">
                <p className="text-sm font-semibold text-[#221833] dark:text-[#F4EFFB] truncate">
                  {lang === 'hi' ? contact.nameHi : contact.nameEn}
                </p>
                <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD] tabular-nums">
                  {contact.phone}
                </p>
              </div>
              <ChevronRight className="w-4 h-4 text-[#8E7FA6] shrink-0" />
            </button>
          ))}
        </div>
      </ConfirmDialog>

      {/* Explicit Confirmation Dialog before Applying Ringtone */}
      <ConfirmDialog
        open={Boolean(pendingApply && selectedAudio)}
        title={t.confirmRingtoneTitle}
        description={
          pendingApply && selectedAudio
            ? `${selectedAudio.name} (${formatDuration(
                selectedAudio.durationSec
              )}) → ${typeTitle(pendingApply.type)}${
                pendingApply.contact
                  ? ` · ${
                      lang === 'hi'
                        ? pendingApply.contact.nameHi
                        : pendingApply.contact.nameEn
                    }`
                  : ''
              }`
            : ''
        }
        onClose={() => setPendingApply(null)}
        secondaryLabel={t.cancelBtn}
        primaryLabel={t.confirmRingtoneApply}
        primaryTone={
          pendingApply?.type === 'notification' || pendingApply?.type === 'contact'
            ? 'pink'
            : 'purple'
        }
        onPrimary={handleConfirmApply}
      />
    </div>
  );
};
