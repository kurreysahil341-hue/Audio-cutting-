import 'package:flutter/material.dart';
import '../../services/storage_path_service.dart';

class SettingsScreen extends StatefulWidget {
  final bool isHindi;
  final bool isDarkMode;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<bool> onThemeChanged;
  final VoidCallback onOpenPermissions;

  const SettingsScreen({
    super.key,
    required this.isHindi,
    required this.isDarkMode,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onOpenPermissions,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final StoragePathService _storagePathService = StoragePathService();
  String _savePath = StoragePathService.relativeDisplayPath;

  @override
  void initState() {
    super.initState();
    _loadPath();
  }

  Future<void> _loadPath() async {
    final path = await _storagePathService.getDisplayPath();
    if (!mounted) return;
    setState(() => _savePath = path);
  }

  @override
  Widget build(BuildContext context) {
    final hi = widget.isHindi;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ऐप निर्माता: साहिल कुर्रे',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            Text(hi ? 'सेटिंग्स' : 'Settings'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: Text(hi ? 'भाषा: हिंदी' : 'Language: Hindi'),
            value: widget.isHindi,
            onChanged: widget.onLanguageChanged,
          ),
          SwitchListTile(
            title: Text(hi ? 'डार्क थीम' : 'Dark Theme'),
            value: widget.isDarkMode,
            onChanged: widget.onThemeChanged,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: Text(hi ? 'ऑफ़लाइन सेव फ़ोल्डर' : 'Offline Save Directory'),
            subtitle: Text(
              '$_savePath\n${hi ? 'मूल ऑडियो फ़ाइलें कभी बदली या हटाई नहीं जातीं।' : 'Original audio files are never modified or deleted.'}',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.verified_user_outlined),
            title: Text(hi ? 'स्टोरेज परमिशन' : 'Storage Permission'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: widget.onOpenPermissions,
          ),
        ],
      ),
    );
  }
}
