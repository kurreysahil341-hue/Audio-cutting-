import React, { useEffect, useRef, useState } from 'react';
import {
  Home,
  Scissors,
  FolderOpen,
  Layers,
  BellRing,
  Settings,
} from 'lucide-react';
import {
  INITIAL_CUT_CLIPS,
  SAMPLE_DEVICE_AUDIO,
  type AudioItem,
  type PermissionStatus,
  type RingtoneType,
  type RouteName,
  type SampleContact,
} from './types/audio';
import type { Language, ThemeMode } from './theme/appTheme';
import { getTranslations } from './i18n/translations';
import { loadRealAudioFiles } from './utils/deviceAudioLoader';
import {
  AudioProcessError,
  joinAudioOffline,
  trimAudioOffline,
} from './utils/audioProcessor';
import { AppLogo } from './widgets/AppLogo';
import { ToastMessage, type ToastState } from './widgets/ToastMessage';
import { HomeScreen } from './screens/HomeScreen';
import { PermissionScreen } from './screens/permissions/PermissionScreen';
import { SelectAudioScreen } from './screens/cutAudio/SelectAudioScreen';
import { CuttingWorkspaceScreen } from './screens/cutAudio/CuttingWorkspaceScreen';
import { CutResultScreen } from './screens/cutAudio/CutResultScreen';
import { MyCutsScreen } from './screens/myCuts/MyCutsScreen';
import { JoinCutsScreen } from './screens/joinCuts/JoinCutsScreen';
import { JoinPreviewScreen } from './screens/joinCuts/JoinPreviewScreen';
import { RingtoneScreen } from './screens/ringtone/RingtoneScreen';
import { SettingsScreen } from './screens/settings/SettingsScreen';

function loadStored<T extends string>(key: string, fallback: T): T {
  try {
    const val = window.localStorage.getItem(key);
    return (val as T) || fallback;
  } catch {
    return fallback;
  }
}

export default function App() {
  const [lang, setLang] = useState<Language>(() => loadStored('audio_cutter_lang', 'hi'));
  const [theme, setTheme] = useState<ThemeMode>(() => loadStored('audio_cutter_theme', 'light'));
  const [saveLocationId, setSaveLocationId] = useState<string>(() =>
    loadStored('audio_cutter_save_loc', 'music')
  );

  // Navigation stack
  const [routeStack, setRouteStack] = useState<RouteName[]>(['home']);
  const currentRoute = routeStack[routeStack.length - 1];

  // App audio data (sample + real loaded device audio files)
  const [permissionStatus, setPermissionStatus] = useState<PermissionStatus>(() =>
    loadStored('audio_cutter_perm', 'unknown')
  );
  const [deviceAudio, setDeviceAudio] = useState<AudioItem[]>(SAMPLE_DEVICE_AUDIO);
  const [isLoadingFiles, setIsLoadingFiles] = useState(false);
  const [isProcessing, setIsProcessing] = useState(false);
  const [myCuts, setMyCuts] = useState<AudioItem[]>(() => {
    try {
      const raw = window.localStorage.getItem('audio_cutter_my_cuts');
      if (raw) {
        const parsed = JSON.parse(raw) as AudioItem[];
        if (Array.isArray(parsed)) return parsed;
      }
    } catch {
      // fallback to initial sample clips
    }
    return INITIAL_CUT_CLIPS;
  });
  const [selectedCutIds, setSelectedCutIds] = useState<string[]>([]);
  const [joinOrderIds, setJoinOrderIds] = useState<string[]>(
    INITIAL_CUT_CLIPS.slice(0, 2).map((c) => c.id)
  );
  const [activeCutSource, setActiveCutSource] = useState<AudioItem>(SAMPLE_DEVICE_AUDIO[0]);
  const [latestCutClip, setLatestCutClip] = useState<AudioItem | null>(null);
  const [latestCutSaved, setLatestCutSaved] = useState(false);
  const [ringtoneTargetAudio, setRingtoneTargetAudio] = useState<AudioItem | null>(
    INITIAL_CUT_CLIPS[0]
  );

  // Playback preview (real HTMLAudioElement for device files, timer preview for sample items)
  const [playingId, setPlayingId] = useState<string | null>(null);
  const playTimerRef = useRef<number | null>(null);
  const audioElRef = useRef<HTMLAudioElement | null>(null);
  const deviceAudioRef = useRef<AudioItem[]>(deviceAudio);
  deviceAudioRef.current = deviceAudio;

  // Toast feedback
  const [toast, setToast] = useState<ToastState | null>(null);
  const toastTimerRef = useRef<number | null>(null);

  const t = getTranslations(lang);

  // Sync theme class on <html>
  useEffect(() => {
    const root = document.documentElement;
    if (theme === 'dark') {
      root.classList.add('dark');
    } else {
      root.classList.remove('dark');
    }
    try {
      window.localStorage.setItem('audio_cutter_theme', theme);
    } catch {
      // ignore storage errors
    }
  }, [theme]);

  useEffect(() => {
    document.documentElement.lang = lang;
    try {
      window.localStorage.setItem('audio_cutter_lang', lang);
    } catch {
      // ignore storage errors
    }
  }, [lang]);

  useEffect(() => {
    try {
      window.localStorage.setItem('audio_cutter_save_loc', saveLocationId);
    } catch {
      // ignore storage errors
    }
  }, [saveLocationId]);

  useEffect(() => {
    try {
      window.localStorage.setItem('audio_cutter_perm', permissionStatus);
    } catch {
      // ignore storage errors
    }
  }, [permissionStatus]);

  // Persist My Cuts metadata offline (omit temporary blob URLs from storage)
  useEffect(() => {
    try {
      const serializable = myCuts.map(({ objectUrl: _omit, ...rest }) => ({
        ...rest,
        isRealFile: false,
      }));
      window.localStorage.setItem('audio_cutter_my_cuts', JSON.stringify(serializable));
    } catch {
      // ignore quota/storage errors
    }
  }, [myCuts]);

  useEffect(() => {
    return () => {
      if (playTimerRef.current) window.clearTimeout(playTimerRef.current);
      if (toastTimerRef.current) window.clearTimeout(toastTimerRef.current);
      if (audioElRef.current) {
        audioElRef.current.pause();
        audioElRef.current.src = '';
      }
      deviceAudioRef.current.forEach((item) => {
        if (item.objectUrl) URL.revokeObjectURL(item.objectUrl);
      });
    };
  }, []);

  const showToast = (message: string, tone: ToastState['tone'] = 'success') => {
    setToast({ message, tone });
    if (toastTimerRef.current) window.clearTimeout(toastTimerRef.current);
    toastTimerRef.current = window.setTimeout(() => {
      setToast(null);
    }, 3200);
  };

  const stopPreview = () => {
    if (playTimerRef.current) {
      window.clearTimeout(playTimerRef.current);
      playTimerRef.current = null;
    }
    if (audioElRef.current) {
      audioElRef.current.pause();
      audioElRef.current.currentTime = 0;
    }
    setPlayingId(null);
  };

  const handleTogglePlay = (audio: AudioItem) => {
    if (playingId === audio.id) {
      stopPreview();
      return;
    }
    stopPreview();
    setPlayingId(audio.id);

    // Real HTMLAudioElement preview for user-loaded MP3/WAV/M4A files
    if (audio.isRealFile && audio.objectUrl) {
      if (!audioElRef.current) {
        audioElRef.current = new Audio();
      }
      const el = audioElRef.current;
      el.src = audio.objectUrl;
      el.onended = () => setPlayingId(null);
      el.onerror = () => {
        setPlayingId(null);
        showToast(t.unsupportedFilesNote, 'error');
      };
      el.play().catch(() => {
        setPlayingId(null);
      });
      return;
    }

    // Fallback timed UI preview for built-in sample clips
    const previewMs = Math.min(8000, Math.max(2500, audio.durationSec * 250));
    playTimerRef.current = window.setTimeout(() => {
      setPlayingId(null);
    }, previewMs);
  };

  const handleImportRealFiles = async (fileList: FileList) => {
    setIsLoadingFiles(true);
    try {
      const { items, skippedCount } = await loadRealAudioFiles(fileList);
      if (items.length > 0) {
        setPermissionStatus('granted');
        setDeviceAudio((prev) => {
          const sampleOnly = prev.filter((item) => !item.isRealFile);
          const existingReal = prev.filter((item) => item.isRealFile);
          return [...items, ...existingReal, ...sampleOnly];
        });
        showToast(`${items.length} ${t.loadedFilesSuccess}`, 'success');
      } else if (skippedCount > 0) {
        showToast(t.unsupportedFilesNote, 'error');
      }
    } finally {
      setIsLoadingFiles(false);
    }
  };

  const handleClearRealFiles = () => {
    stopPreview();
    setDeviceAudio((prev) => {
      prev.forEach((item) => {
        if (item.objectUrl) URL.revokeObjectURL(item.objectUrl);
      });
      return prev.filter((item) => !item.isRealFile);
    });
  };

  const pushRoute = (route: RouteName) => {
    stopPreview();
    setRouteStack((prev) => (prev[prev.length - 1] === route ? prev : [...prev, route]));
  };

  const navigateRoot = (route: RouteName) => {
    stopPreview();
    if (route === 'home') {
      setRouteStack(['home']);
    } else {
      setRouteStack(['home', route]);
    }
  };

  const goBack = () => {
    stopPreview();
    setRouteStack((prev) => (prev.length > 1 ? prev.slice(0, -1) : ['home']));
  };

  const handleOpenAudioInCutter = (audio: AudioItem) => {
    setActiveCutSource(audio);
    pushRoute('cutting_workspace');
  };

  const mapProcessError = (err: unknown): string => {
    if (err instanceof AudioProcessError) {
      if (err.code === 'invalid_range') return t.errorInvalidRange;
      if (err.code === 'corrupted_file') return t.errorCorruptedFile;
      if (err.code === 'low_storage') return t.errorLowStorage;
      if (err.code === 'need_two_clips') return t.joinNeedTwoError;
    }
    return t.errorProcessFailed;
  };

  const handlePerformCut = async (startSec: number, endSec: number) => {
    setIsProcessing(true);
    try {
      const newClip = await trimAudioOffline(activeCutSource, startSec, endSec);
      setLatestCutClip(newClip);
      setLatestCutSaved(false);
      pushRoute('cut_result');
    } catch (err) {
      showToast(mapProcessError(err), 'error');
    } finally {
      setIsProcessing(false);
    }
  };

  const handleSaveCutSeparately = (name: string) => {
    if (!latestCutClip) return;
    const base = name.trim() || latestCutClip.name;
    let uniqueName = base;
    let counter = 2;
    const existingNames = new Set(
      myCuts.filter((c) => c.id !== latestCutClip.id).map((c) => c.name.toLowerCase())
    );
    while (existingNames.has(uniqueName.toLowerCase())) {
      uniqueName = `${base}_${counter}`;
      counter += 1;
    }

    const savedClip: AudioItem = {
      ...latestCutClip,
      name: uniqueName,
    };
    setLatestCutClip(savedClip);
    setMyCuts((prev) => {
      const exists = prev.some((c) => c.id === savedClip.id);
      if (exists) return prev.map((c) => (c.id === savedClip.id ? savedClip : c));
      return [savedClip, ...prev];
    });
    setLatestCutSaved(true);
    setRingtoneTargetAudio(savedClip);
    showToast(t.savedSuccess, 'success');
  };

  const handleRenameCut = (id: string, newName: string) => {
    setMyCuts((prev) => prev.map((c) => (c.id === id ? { ...c, name: newName } : c)));
    if (ringtoneTargetAudio?.id === id) {
      setRingtoneTargetAudio((prev) => (prev ? { ...prev, name: newName } : null));
    }
    showToast(t.renameSuccess, 'success');
  };

  const handleDeleteCut = (id: string) => {
    setMyCuts((prev) => prev.filter((c) => c.id !== id));
    setSelectedCutIds((prev) => prev.filter((item) => item !== id));
    setJoinOrderIds((prev) => prev.filter((item) => item !== id));
    if (ringtoneTargetAudio?.id === id) {
      const next = myCuts.find((c) => c.id !== id) ?? deviceAudio[0] ?? null;
      setRingtoneTargetAudio(next);
    }
    showToast(t.deleteSuccess, 'success');
  };

  const handleToggleSelectCut = (id: string) => {
    setSelectedCutIds((prev) =>
      prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id]
    );
  };

  const handleJoinSelectedFromMyCuts = () => {
    if (selectedCutIds.length < 2) {
      showToast(t.joinNeedTwoError, 'error');
      return;
    }
    setJoinOrderIds(selectedCutIds);
    pushRoute('join_cuts');
  };

  const handleMoveJoinClip = (index: number, direction: 'up' | 'down') => {
    setJoinOrderIds((prev) => {
      const next = [...prev];
      const swapIdx = direction === 'up' ? index - 1 : index + 1;
      if (swapIdx < 0 || swapIdx >= next.length) return prev;
      [next[index], next[swapIdx]] = [next[swapIdx], next[index]];
      return next;
    });
  };

  const handleReorderJoinClip = (fromIndex: number, toIndex: number) => {
    setJoinOrderIds((prev) => {
      if (fromIndex < 0 || toIndex < 0 || fromIndex >= prev.length || toIndex >= prev.length) {
        return prev;
      }
      const next = [...prev];
      const [moved] = next.splice(fromIndex, 1);
      next.splice(toIndex, 0, moved);
      return next;
    });
  };

  const handleRemoveJoinClip = (id: string) => {
    setJoinOrderIds((prev) => prev.filter((item) => item !== id));
  };

  const handleToggleClipInJoin = (id: string) => {
    setJoinOrderIds((prev) =>
      prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id]
    );
  };

  const handleJoinAndSave = async (name: string) => {
    const orderedClips = joinOrderIds
      .map((id) => myCuts.find((c) => c.id === id))
      .filter((c): c is AudioItem => Boolean(c));

    if (orderedClips.length < 2) {
      showToast(t.joinNeedTwoError, 'error');
      return;
    }

    setIsProcessing(true);
    try {
      const joinedClip = await joinAudioOffline(orderedClips, name);
      setMyCuts((prev) => [joinedClip, ...prev]);
      setRingtoneTargetAudio(joinedClip);
      showToast(t.joinSuccess, 'success');
      setRouteStack(['home', 'my_cuts']);
    } catch (err) {
      showToast(mapProcessError(err), 'error');
    } finally {
      setIsProcessing(false);
    }
  };

  const handleApplyRingtone = (
    type: RingtoneType,
    audio: AudioItem,
    contact?: SampleContact
  ) => {
    const typeName =
      type === 'phone'
        ? t.ringtonePhoneTitle
        : type === 'notification'
        ? t.ringtoneNotifTitle
        : type === 'alarm'
        ? t.ringtoneAlarmTitle
        : contact
        ? `${t.ringtoneContactTitle} (${lang === 'hi' ? contact.nameHi : contact.nameEn})`
        : t.ringtoneContactTitle;

    showToast(`${audio.name} · ${typeName} — ${t.ringtoneAppliedSuccess}`, 'success');
  };

  const orderedJoinClips = joinOrderIds
    .map((id) => myCuts.find((c) => c.id === id))
    .filter((c): c is AudioItem => Boolean(c));

  // Determine which top-level tab is active
  const activeTab: RouteName =
    currentRoute === 'select_audio' ||
    currentRoute === 'cutting_workspace' ||
    currentRoute === 'cut_result'
      ? 'select_audio'
      : currentRoute === 'join_preview'
      ? 'join_cuts'
      : currentRoute;

  const navItems: Array<{
    route: RouteName;
    label: string;
    icon: React.ReactNode;
  }> = [
    { route: 'home', label: t.navHome, icon: <Home className="w-5 h-5" /> },
    { route: 'select_audio', label: t.navCut, icon: <Scissors className="w-5 h-5" /> },
    { route: 'my_cuts', label: t.navMyCuts, icon: <FolderOpen className="w-5 h-5" /> },
    { route: 'join_cuts', label: t.navJoin, icon: <Layers className="w-5 h-5" /> },
    { route: 'ringtone', label: t.navRingtone, icon: <BellRing className="w-5 h-5" /> },
  ];

  const renderScreen = () => {
    switch (currentRoute) {
      case 'home':
        return (
          <HomeScreen
            lang={lang}
            recentAudio={[...myCuts.slice(0, 1), ...deviceAudio.slice(0, 2)]}
            savedClipsCount={myCuts.length}
            playingId={playingId}
            onTogglePlay={handleTogglePlay}
            onNavigate={pushRoute}
            onOpenAudioInCutter={handleOpenAudioInCutter}
          />
        );
      case 'permissions':
        return (
          <PermissionScreen
            lang={lang}
            status={permissionStatus}
            onAllowPermission={() => {
              setPermissionStatus('granted');
              showToast(t.permissionGrantedTitle, 'success');
            }}
            onSimulateDenied={() => {
              setPermissionStatus('denied');
              showToast(t.permissionDeniedTitle, 'error');
            }}
            onOpenSettings={() => pushRoute('settings')}
            onContinueToAudio={() => pushRoute('select_audio')}
            onBack={goBack}
          />
        );
      case 'select_audio':
        return (
          <SelectAudioScreen
            lang={lang}
            files={deviceAudio}
            permissionStatus={permissionStatus}
            isLoadingFiles={isLoadingFiles}
            playingId={playingId}
            onTogglePlay={handleTogglePlay}
            onPickAudio={handleOpenAudioInCutter}
            onImportRealFiles={handleImportRealFiles}
            onClearRealFiles={handleClearRealFiles}
            onOpenPermissions={() => pushRoute('permissions')}
            onBack={goBack}
          />
        );
      case 'cutting_workspace':
        return (
          <CuttingWorkspaceScreen
            lang={lang}
            audio={activeCutSource}
            isProcessing={isProcessing}
            onCut={handlePerformCut}
            onChangeFile={() => pushRoute('select_audio')}
            onBack={goBack}
          />
        );
      case 'cut_result':
        return latestCutClip ? (
          <CutResultScreen
            lang={lang}
            cutClip={latestCutClip}
            isSaved={latestCutSaved}
            onSaveSeparately={handleSaveCutSeparately}
            onCutMore={() => setRouteStack(['home', 'select_audio', 'cutting_workspace'])}
            onSetRingtone={() => {
              setRingtoneTargetAudio(latestCutClip);
              pushRoute('ringtone');
            }}
            onReturnHome={() => navigateRoot('home')}
            onBack={goBack}
          />
        ) : (
          <HomeScreen
            lang={lang}
            recentAudio={deviceAudio.slice(0, 3)}
            savedClipsCount={myCuts.length}
            playingId={playingId}
            onTogglePlay={handleTogglePlay}
            onNavigate={pushRoute}
            onOpenAudioInCutter={handleOpenAudioInCutter}
          />
        );
      case 'my_cuts':
        return (
          <MyCutsScreen
            lang={lang}
            clips={myCuts}
            selectedIds={selectedCutIds}
            playingId={playingId}
            onTogglePlay={handleTogglePlay}
            onToggleSelect={handleToggleSelectCut}
            onSelectAll={() => setSelectedCutIds(myCuts.map((c) => c.id))}
            onClearSelection={() => setSelectedCutIds([])}
            onRename={handleRenameCut}
            onDelete={handleDeleteCut}
            onJoinSelected={handleJoinSelectedFromMyCuts}
            onGoCutAudio={() => pushRoute('select_audio')}
            onBack={goBack}
          />
        );
      case 'join_cuts':
        return (
          <JoinCutsScreen
            lang={lang}
            availableClips={myCuts}
            orderedIds={joinOrderIds}
            playingId={playingId}
            isProcessing={isProcessing}
            onTogglePlay={handleTogglePlay}
            onMoveClip={handleMoveJoinClip}
            onReorderClip={handleReorderJoinClip}
            onRemoveClip={handleRemoveJoinClip}
            onToggleClipInJoin={handleToggleClipInJoin}
            onPreviewCombined={() => pushRoute('join_preview')}
            onJoinAndSave={handleJoinAndSave}
            onNotifyError={(msg) => showToast(msg, 'error')}
            onBack={goBack}
          />
        );
      case 'join_preview':
        return (
          <JoinPreviewScreen
            lang={lang}
            clips={orderedJoinClips}
            isProcessing={isProcessing}
            onJoinAndSave={handleJoinAndSave}
            onBack={goBack}
          />
        );
      case 'ringtone':
        return (
          <RingtoneScreen
            lang={lang}
            selectedAudio={ringtoneTargetAudio}
            myCuts={myCuts}
            deviceAudio={deviceAudio}
            playingId={playingId}
            onTogglePlay={handleTogglePlay}
            onSelectAudio={setRingtoneTargetAudio}
            onApplyRingtone={handleApplyRingtone}
            onBack={goBack}
          />
        );
      case 'settings':
        return (
          <SettingsScreen
            lang={lang}
            theme={theme}
            saveLocationId={saveLocationId}
            permissionStatus={permissionStatus}
            onChangeLanguage={setLang}
            onChangeTheme={setTheme}
            onChangeSaveLocation={setSaveLocationId}
            onOpenPermissions={() => pushRoute('permissions')}
            onBack={goBack}
          />
        );
      default:
        return null;
    }
  };

  return (
    <div className="min-h-screen w-full bg-[#F8F5FC] dark:bg-[#13101A] text-[#221833] dark:text-[#F4EFFB] flex flex-col md:flex-row transition-colors duration-200">
      {/* Desktop / Tablet Side Navigation Rail */}
      <aside className="hidden md:flex md:flex-col md:w-64 lg:w-68 shrink-0 bg-white dark:bg-[#191423] border-r border-[#EAE2F5] dark:border-[#2A223A] p-5 sticky top-0 h-screen justify-between">
        <div>
          <button
            type="button"
            onClick={() => navigateRoot('home')}
            className="flex items-center gap-3 w-full text-left mb-8 cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#8B5FD6] rounded-2xl p-1"
          >
            <AppLogo size={40} />
            <div className="min-w-0">
              <p className="text-lg font-extrabold tracking-tight text-[#221833] dark:text-[#F4EFFB] truncate">
                {t.appName}
              </p>
              <p className="text-[11px] font-medium text-[#6E42BA] dark:text-[#D5C1F4] truncate">
                {t.creatorHeader}
              </p>
            </div>
          </button>

          <nav className="space-y-1.5" aria-label="Main navigation">
            {navItems.map((item) => {
              const active = activeTab === item.route;
              return (
                <button
                  key={item.route}
                  type="button"
                  onClick={() => navigateRoot(item.route)}
                  className={`w-full min-h-[48px] px-3.5 rounded-2xl flex items-center gap-3 text-sm font-semibold transition-all cursor-pointer ${
                    active
                      ? 'bg-[#EFE8FA] dark:bg-[#2C2242] text-[#5B339B] dark:text-[#F4EFFB]'
                      : 'text-[#5D5072] dark:text-[#A89BBD] hover:bg-[#F7F3FC] dark:hover:bg-[#221B30] hover:text-[#221833] dark:hover:text-white'
                  }`}
                >
                  <span
                    className={
                      active
                        ? 'text-[#8B5FD6] dark:text-[#C8B0EE]'
                        : 'text-[#7C6D92] dark:text-[#8E80A6]'
                    }
                  >
                    {item.icon}
                  </span>
                  <span className="truncate">{item.label}</span>
                </button>
              );
            })}
          </nav>
        </div>

        <button
          type="button"
          onClick={() => navigateRoot('settings')}
          className={`w-full min-h-[48px] px-3.5 rounded-2xl flex items-center gap-3 text-sm font-semibold transition-all cursor-pointer ${
            currentRoute === 'settings'
              ? 'bg-[#FCE7F1] dark:bg-[#3A2234] text-[#BE3373] dark:text-[#F4A9CC]'
              : 'text-[#5D5072] dark:text-[#A89BBD] hover:bg-[#FBF0F5] dark:hover:bg-[#261A26] hover:text-[#221833] dark:hover:text-white'
          }`}
        >
          <Settings className="w-5 h-5" />
          <span className="truncate">{t.navSettings}</span>
        </button>
      </aside>

      {/* Main Content Area */}
      <main className="flex-1 min-w-0 min-h-screen">{renderScreen()}</main>

      {/* Mobile Bottom Navigation Bar */}
      <nav
        aria-label="Mobile navigation"
        className="md:hidden fixed bottom-0 left-0 right-0 z-40 bg-white/92 dark:bg-[#191423]/92 backdrop-blur-md border-t border-[#E9E1F5] dark:border-[#2C243D] pb-safe"
      >
        <div className="grid grid-cols-5 h-16 items-center px-1">
          {navItems.map((item) => {
            const active = activeTab === item.route;
            return (
              <button
                key={item.route}
                type="button"
                onClick={() => navigateRoot(item.route)}
                className={`min-h-[48px] flex flex-col items-center justify-center gap-1 rounded-2xl transition-colors cursor-pointer ${
                  active
                    ? 'text-[#7244BE] dark:text-[#CEB9F0]'
                    : 'text-[#7C6D92] dark:text-[#988AB0]'
                }`}
              >
                <span
                  className={`px-3 py-1 rounded-xl transition-colors ${
                    active ? 'bg-[#EFE8FA] dark:bg-[#2D2242]' : 'bg-transparent'
                  }`}
                >
                  {item.icon}
                </span>
                <span className="text-[10px] font-semibold leading-none truncate max-w-full px-1">
                  {item.label}
                </span>
              </button>
            );
          })}
        </div>
      </nav>

      {/* Toast Feedback */}
      <ToastMessage toast={toast} onDismiss={() => setToast(null)} />
    </div>
  );
}
