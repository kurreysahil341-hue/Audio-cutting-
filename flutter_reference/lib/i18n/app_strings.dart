class AppStrings {
  final bool hi;

  const AppStrings(this.hi);

  String get appName => 'Audio Cutter';
  String get appSubtitle =>
      hi ? 'ऑडियो कटर और रिंगटोन मेकर' : 'Audio Cutter & Ringtone Maker';
  String get creatorHeader => 'ऐप निर्माता: साहिल कुर्रे';

  // Bottom Navigation
  String get navHome => hi ? 'होम' : 'Home';
  String get navCut => hi ? 'कट करें' : 'Cut';
  String get navMyCuts => hi ? 'मेरे कट्स' : 'My Cuts';
  String get navJoin => hi ? 'जोड़ें' : 'Join';
  String get navRingtone => hi ? 'रिंगटोन' : 'Ringtone';
  String get navSettings => hi ? 'सेटिंग्स' : 'Settings';

  // Home Dashboard
  String get homeGreeting =>
      hi ? 'अपनी पसंदीदा रिंगटोन बनाएं' : 'Create your perfect ringtone';
  String get homeSubtitle => hi
      ? 'ऑडियो काटें, क्लिप्स जोड़ें और आसानी से रिंगटोन सेट करें।'
      : 'Cut audio, join clips, and set ringtones cleanly.';
  String get featureCutTitle => hi ? 'ऑडियो काटें' : 'CUT AUDIO';
  String get featureCutDesc => hi
      ? 'किसी भी गाने का बीच वाला हिस्सा काटें'
      : 'Trim any middle part of an audio file';
  String get featureMyCutsTitle => hi ? 'मेरे कट्स' : 'MY CUTS';
  String get featureMyCutsDesc => hi
      ? 'सहेजी गई सभी क्लिप्स देखें और चुनें'
      : 'View, play, rename, and select saved clips';
  String get featureJoinTitle => hi ? 'क्लिप्स जोड़ें' : 'JOIN CUTS';
  String get featureJoinDesc => hi
      ? 'कई ऑडियो कट्स को एक साथ जोड़ें'
      : 'Arrange and combine multiple audio cuts';
  String get featureRingtoneTitle => hi ? 'रिंगटोन सेट करें' : 'SET RINGTONE';
  String get featureRingtoneDesc => hi
      ? 'फोन, अलार्म या कॉल रिंगटोन लगाएं'
      : 'Apply as phone, alarm, or contact tone';
  String get recentAudioTitle =>
      hi ? 'हाल ही में उपयोग किए गए' : 'Recently Used Audio';
  String get recentAudioEmpty => hi
      ? 'ऑडियो लोड करने के लिए "ऑडियो काटें" पर टैप करें'
      : 'Tap "CUT AUDIO" to browse your device audio';
  String get viewAll => hi ? 'सभी देखें' : 'View all';
  String get clipsCount => hi ? 'क्लिप्स' : 'clips';

  // Permissions
  String get permissionScreenTitle =>
      hi ? 'ऑडियो स्टोरेज परमिशन' : 'Audio Storage Permission';
  String get permissionHeading => hi
      ? 'डिवाइस ऑडियो पढ़ने की अनुमति दें'
      : 'Allow access to device audio';
  String get permissionDesc => hi
      ? 'फ़ोन से MP3, WAV और M4A फ़ाइलें खोजने और सुनने के लिए स्टोरेज परमिशन ज़रूरी है। यह ऐप 100% ऑफ़लाइन है और आपकी मूल ऑडियो फ़ाइल को कभी बदलता या हटाता नहीं है।'
      : 'Storage permission is required to list and preview MP3, WAV, and M4A files on your phone. This app is 100% offline and never modifies or deletes your original audio files.';
  String get permissionAndroid13Title =>
      hi ? 'Android 13 और उससे नए संस्करण' : 'Android 13 and above';
  String get permissionOlderTitle =>
      hi ? 'Android 12 और पुराने संस्करण' : 'Android 12 and below';
  String get allowPermissionBtn => hi ? 'परमिशन दें' : 'Allow Permission';
  String get openSettingsBtn => hi ? 'सेटिंग्स खोलें' : 'Open App Settings';
  String get permissionGrantedTitle =>
      hi ? 'परमिशन मिल गई' : 'Permission granted';
  String get permissionDeniedTitle =>
      hi ? 'परमिशन अस्वीकार की गई' : 'Permission denied';
  String get permissionRetryBtn => hi ? 'फिर से कोशिश करें' : 'Try Again';
  String get continueToAudioBtn =>
      hi ? 'ऑडियो चुनने जाएं' : 'Go to Select Audio';
  String get safeFolderNotice => hi
      ? 'नए कट्स केवल Music/AudioCutter/MyCuts में सहेजे जाते हैं — मूल फ़ाइल सुरक्षित रहती है।'
      : 'New cuts save only to Music/AudioCutter/MyCuts — originals stay untouched.';
  String get permissionRowLabel =>
      hi ? 'स्टोरेज परमिशन' : 'Storage Permission';
  String get permissionStatusGranted => hi ? 'अनुमत' : 'Granted';
  String get permissionStatusDenied => hi ? 'अस्वीकृत' : 'Denied';
  String get permissionStatusUnknown => hi ? 'पूछी जानी बाकी' : 'Not requested';

  // Select Audio
  String get selectAudioTitle => hi ? 'ऑडियो चुनें' : 'Select Audio';
  String get selectAudioHint => hi
      ? 'काटने के लिए फ़ोन से कोई MP3, WAV या M4A फ़ाइल चुनें'
      : 'Choose a device MP3, WAV, or M4A file to start cutting';
  String get searchAudioPlaceholder =>
      hi ? 'ऑडियो का नाम खोजें...' : 'Search audio filename...';
  String get filterAll => hi ? 'सभी' : 'All';
  String get chooseForCut => hi ? 'कट के लिए चुनें' : 'Open in Cutter';
  String get noSearchResults => hi
      ? 'खोज के अनुसार कोई ऑडियो नहीं मिला'
      : 'No audio matches your search';
  String get clearSearch => hi ? 'खोज साफ़ करें' : 'Clear search';
  String get emptyDeviceAudioTitle =>
      hi ? 'कोई ऑडियो फ़ाइल नहीं मिली' : 'No audio files found';
  String get emptyDeviceAudioDesc => hi
      ? 'अपने डिवाइस से MP3, WAV या M4A फ़ाइलें लोड करने के लिए स्टोरेज परमिशन दें और रिफ्रेश करें।'
      : 'Grant storage permission and refresh to load MP3, WAV, or M4A audio files from your device.';

  // Cutting Workspace
  String get workspaceTitle => hi ? 'ऑडियो कटिंग' : 'Cut Workspace';
  String get startTime => hi ? 'शुरू समय' : 'Start Time';
  String get endTime => hi ? 'अंत समय' : 'End Time';
  String get selectedDuration => hi ? 'चुनी गई अवधि' : 'Selected';
  String get zoomIn => hi ? 'ज़ूम इन' : 'Zoom In';
  String get zoomOut => hi ? 'ज़ूम आउट' : 'Zoom Out';
  String get resetSelection => hi ? 'रीसेट' : 'Reset';
  String get play => hi ? 'चलाएं' : 'Play';
  String get pause => hi ? 'रोकें' : 'Pause';
  String get cutAudioAction => hi ? 'ऑडियो काटें' : 'Cut Audio';
  String get waveformHint => hi
      ? 'कोई भी बीच का हिस्सा चुनने के लिए दोनों हैंडल खींचें'
      : 'Drag both handles to pick any middle section';
  String get changeFile => hi ? 'फ़ाइल बदलें' : 'Change file';
  String get processingTrim =>
      hi ? 'ऑडियो काटा जा रहा है...' : 'Trimming audio offline...';
  String get processingJoin =>
      hi ? 'क्लिप्स जोड़ी जा रही हैं...' : 'Merging clips offline...';
  String get originalSafeNote => hi
      ? 'मूल ऑडियो फ़ाइल सुरक्षित रहती है (बदली या हटाई नहीं जाती)'
      : 'Original audio file remains untouched';

  // Cut Result
  String get cutResultTitle => hi ? 'कट तैयार है' : 'Cut Ready';
  String get cutResultSubtitle => hi
      ? 'आपकी ऑडियो क्लिप ऑफ़लाइन सहेजी गई और सुनने के लिए तैयार है'
      : 'Your trimmed clip is saved offline and ready to preview';
  String get previewCutAudio => hi ? 'क्लिप सुनें' : 'Preview Cut Audio';
  String get saveSeparately => hi ? 'नया नाम दें' : 'Rename / Save As';
  String get cutMore => hi ? 'और काटें' : 'Cut More';
  String get setAsRingtoneBtn => hi ? 'रिंगटोन सेट करें' : 'Set Ringtone';
  String get returnHome => hi ? 'होम पर लौटें' : 'Return to Home';
  String get savedToMyCuts =>
      hi ? 'मेरे कट्स में सहेजा गया' : 'Saved to My Cuts';
  String get renameTitle => hi ? 'क्लिप का नाम लिखें' : 'Rename Audio Clip';
  String get saveBtn => hi ? 'सहेजें' : 'Save';
  String get cancelBtn => hi ? 'रद्द करें' : 'Cancel';

  // My Cuts
  String get myCutsTitle => hi ? 'मेरे कट्स' : 'My Cuts';
  String get selectAll => hi ? 'सभी चुनें' : 'Select All';
  String get clearSelection => hi ? 'चयन हटाएं' : 'Clear Selection';
  String get joinSelected => hi ? 'चुनी क्लिप्स जोड़ें' : 'Join Selected';
  String get rename => hi ? 'नाम बदलें' : 'Rename';
  String get delete => hi ? 'हटाएं' : 'Delete';
  String get deleteConfirmTitle => hi ? 'क्लिप हटाएं?' : 'Delete Clip?';
  String get deleteConfirmMessage => hi
      ? 'क्या आप वाकई इस ऑडियो क्लिप को हटाना चाहते हैं?'
      : 'Are you sure you want to remove this audio clip?';
  String get deleteSuccess => hi ? 'क्लिप हटा दी गई' : 'Clip deleted';
  String get renameSuccess =>
      hi ? 'क्लिप का नाम अपडेट हुआ' : 'Clip name updated';
  String get emptyCutsTitle =>
      hi ? 'अभी कोई ऑडियो क्लिप नहीं है' : 'No saved clips yet';
  String get emptyCutsDesc => hi
      ? 'अपनी पहली रिंगटोन क्लिप बनाने के लिए कोई ऑडियो काटें।'
      : 'Cut an audio file to create your first ringtone clip.';
  String get startCuttingBtn => hi ? 'ऑडियो काटें' : 'Cut Audio';

  // Join Cuts
  String get joinCutsTitle => hi ? 'क्लिप्स जोड़ें' : 'Join Cuts';
  String get joinCutsSubtitle => hi
      ? 'जिस क्रम में क्लिप्स जोड़नी हैं, उन्हें खींचें या ऊपर-नीचे करें'
      : 'Drag or move clips up/down to set the joining order';
  String get moveUp => hi ? 'ऊपर ले जाएं' : 'Move up';
  String get moveDown => hi ? 'नीचे ले जाएं' : 'Move down';
  String get addMoreClips => hi ? 'और क्लिप जोड़ें' : 'Add more clips';
  String get previewCombinedBtn =>
      hi ? 'संयुक्त ऑडियो सुनें' : 'Preview Combined';
  String get joinAndSaveBtn => hi ? 'जोड़ें और सहेजें' : 'Join & Save';
  String get joinNeedTwoError => hi
      ? 'जोड़ने के लिए कम से कम 2 क्लिप्स चुनें'
      : 'Please select at least 2 clips to join';
  String get joinEmptyTitle =>
      hi ? 'जोड़ने के लिए क्लिप्स चुनें' : 'Select clips to join';
  String get joinEmptyDesc => hi
      ? 'अपने कट्स में से दो या अधिक क्लिप्स चुनकर उन्हें एक ऑडियो में जोड़ें।'
      : 'Choose two or more cuts to combine them in sequence.';
  String get pickClipsBtn => hi ? 'क्लिप्स चुनें' : 'Pick Clips';
  String get doneBtn => hi ? 'हो गया' : 'Done';
  String get joinSuccess => hi
      ? 'संयुक्त ऑडियो "मेरे कट्स" में सहेजा गया'
      : 'Combined clip saved to My Cuts';

  // Join Preview
  String get joinPreviewTitle => hi ? 'संयुक्त पूर्वावलोकन' : 'Combined Preview';
  String get joinPreviewSubtitle => hi
      ? 'सभी क्लिप्स इसी क्रम में एक साथ चलेंगी'
      : 'Clips play back-to-back in the exact order below';
  String get currentlyPlaying => hi ? 'अभी चल रही है' : 'Now playing';
  String get backToArrange => hi ? 'क्रम बदलें' : 'Edit Order';
  String get joinedNameTitle =>
      hi ? 'संयुक्त ऑडियो का नाम' : 'Name combined audio';

  // Ringtone
  String get ringtoneTitle => hi ? 'रिंगटोन सेट करें' : 'Set Ringtone';
  String get selectedAudioLabel => hi ? 'चुना गया ऑडियो' : 'Selected Audio';
  String get tabMyCuts => hi ? 'मेरे कट्स' : 'My Cuts';
  String get tabDeviceAudio => hi ? 'फ़ोन ऑडियो' : 'Device Audio';
  String get writeSettingsTitle => 'WRITE_SETTINGS';
  String get writeSettingsGranted => hi
      ? 'अनुमत — रिंगटोन सेट करने के लिए तैयार'
      : 'Granted — ready to apply system ringtones';
  String get writeSettingsDenied => hi
      ? 'अस्वीकृत — Android सेटिंग्स से अनुमति चालू करें'
      : 'Denied — enable in Android Settings to apply ringtones';
  String get writeSettingsAction => hi ? 'सेटिंग्स' : 'Settings';
  String get writeSettingsFallbackTitle =>
      hi ? 'रिंगटोन अनुमति कैसे चालू करें' : 'How to enable ringtone permission';
  String get writeSettingsFallbackSteps => hi
      ? 'यदि सेटिंग्स स्क्रीन सीधे न खुले, तो फ़ोन में यह चरण अपनाएं:\n\n1. Android सेटिंग्स खोलें\n2. ऐप्स (Apps) → Audio Cutter चुनें\n3. "Modify system settings" चालू करें\n4. ऐप में वापस आएं — स्थिति अपने आप अपडेट हो जाएगी।'
      : 'If the toggle screen does not open directly, follow these steps:\n\n1. Open Android Settings\n2. Go to Apps → Audio Cutter\n3. Enable "Modify system settings"\n4. Return to the app — status updates automatically.';
  String get openSystemSettingsBtn => hi ? 'सेटिंग्स खोलें' : 'Open Settings';
  String get ringtonePhoneTitle => hi ? 'फ़ोन रिंगटोन' : 'Phone Ringtone';
  String get ringtonePhoneDesc =>
      hi ? 'इनकमिंग कॉल के लिए मुख्य रिंगटोन' : 'Default tone for incoming calls';
  String get ringtoneNotifTitle =>
      hi ? 'नोटिफिकेशन साउंड' : 'Notification Sound';
  String get ringtoneNotifDesc =>
      hi ? 'मैसेज और ऐप अलर्ट के लिए आवाज़' : 'Alert tone for messages and apps';
  String get ringtoneAlarmTitle => hi ? 'अलार्म साउंड' : 'Alarm Sound';
  String get ringtoneAlarmDesc =>
      hi ? 'सुबह के अलार्म के लिए धुन' : 'Wake-up tone for daily alarms';
  String get ringtoneContactTitle =>
      hi ? 'कॉन्टैक्ट रिंगटोन' : 'Contact Ringtone';
  String get ringtoneContactDesc => hi
      ? 'किसी खास व्यक्ति के कॉल के लिए सेट करें'
      : 'Assign a special tone to one contact';
  String get confirmRingtoneTitle =>
      hi ? 'रिंगटोन लागू करें?' : 'Apply Ringtone?';
  String get confirmRingtoneApply => hi ? 'लागू करें' : 'Apply';
  String get ringtoneAppliedSuccess =>
      hi ? 'सफलतापूर्वक सेट हो गया' : 'Applied successfully';
  String get ringtoneNoAudio =>
      hi ? 'कृपया पहले कोई ऑडियो चुनें' : 'Please select an audio clip first';
  String get ringtoneOriginalSafe => hi
      ? 'मूल और कट ऑडियो फ़ाइलें सुरक्षित रखी जाएंगी।'
      : 'Original and cut audio files stay completely untouched.';

  // Settings
  String get settingsTitle => hi ? 'सेटिंग्स' : 'Settings';
  String get settingsAppearanceSection =>
      hi ? 'भाषा और थीम' : 'Language & Theme';
  String get languageLabel => hi ? 'भाषा' : 'Language';
  String get languageDesc => hi
      ? 'ऐप के लेबल हिंदी या अंग्रेज़ी में देखें'
      : 'Switch interface labels between Hindi and English';
  String get themeLabel => hi ? 'थीम' : 'Theme';
  String get themeDesc => hi
      ? 'हल्का (Light) या गहरा (Dark) मोड चुनें'
      : 'Choose Light or Dark appearance';
  String get lightMode => hi ? 'लाइट' : 'Light';
  String get darkMode => hi ? 'डार्क' : 'Dark';
  String get settingsStorageSection => hi ? 'स्टोरेज' : 'Storage';
  String get saveLocationLabel =>
      hi ? 'डिफ़ॉल्ट सेव स्थान' : 'Default Save Location';
  String get locationMusic => hi ? 'म्यूज़िक फ़ोल्डर' : 'Music folder';
  String get locationRingtones => hi ? 'रिंगटोन फ़ोल्डर' : 'Ringtones folder';
  String get locationDownloads => hi ? 'डाउनलोड फ़ोल्डर' : 'Downloads folder';
  String get settingsInfoSection => hi ? 'जानकारी' : 'Information';
  String get aboutAppLabel => hi ? 'ऐप के बारे में' : 'About App';
  String get aboutAppBody => hi
      ? 'Audio Cutter एक सरल, तेज़ और 100% ऑफ़लाइन Android ऑडियो कटर और रिंगटोन मेकर है। यह केवल ऑडियो काटने, मल्टीपल कटिंग, क्लिप्स जोड़ने और रिंगटोन सेट करने पर केंद्रित है।'
      : 'Audio Cutter is a simple, fast, 100% offline Android audio cutter and ringtone maker focused strictly on trimming, multiple cuts, joining clips, and setting ringtones.';
  String get privacyLabel => hi ? 'प्राइवेसी जानकारी' : 'Privacy Information';
  String get privacyBody => hi
      ? 'इस ऐप में कोई लॉगिन, विज्ञापन या ऑनलाइन सर्वर नहीं है। आपका कोई भी ऑडियो या कॉन्टैक्ट डेटा डिवाइस से बाहर नहीं भेजा जाता।'
      : 'This app requires no login, no ads, and no online server. Your audio files and contact selections never leave your device.';
  String get closeBtn => hi ? 'बंद करें' : 'Close';
}
