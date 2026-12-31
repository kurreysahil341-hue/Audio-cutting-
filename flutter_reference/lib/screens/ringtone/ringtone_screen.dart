import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../services/ringtone_service.dart';

class RingtoneScreen extends StatefulWidget {
  final bool isHindi;
  final String filePath;
  final String title;
  final String? contactLookupUri;

  const RingtoneScreen({
    super.key,
    required this.isHindi,
    required this.filePath,
    required this.title,
    this.contactLookupUri,
  });

  @override
  State<RingtoneScreen> createState() => _RingtoneScreenState();
}

class _RingtoneScreenState extends State<RingtoneScreen> {
  final RingtoneService _service = RingtoneService();
  bool _canWrite = false;
  bool _busy = false;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final allowed = await _service.canWriteSettings();
    if (!mounted) return;
    setState(() => _canWrite = allowed);
  }

  Future<void> _confirmAndApply(RingtoneTargetType type) async {
    final hi = widget.isHindi;
    if (!_canWrite) {
      setState(() {
        _statusIsError = true;
        _statusMessage = hi
            ? 'पहले Android सेटिंग्स से WRITE_SETTINGS अनुमति चालू करें।'
            : 'Please enable WRITE_SETTINGS in Android Settings first.';
      });
      await _service.openWriteSettings();
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(hi ? 'रिंगटोन लागू करें?' : 'Apply Ringtone?'),
        content: Text(
          hi
              ? '${widget.title} को सेट करें? मूल और कट फ़ाइल सुरक्षित रहेंगी।'
              : 'Apply ${widget.title}? Original and cut files remain untouched.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(hi ? 'रद्द करें' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(hi ? 'लागू करें' : 'Apply'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      if (type == RingtoneTargetType.contact) {
        final contactStatus = await Permission.contacts.request();
        if (!contactStatus.isGranted) {
          throw RingtoneBridgeException(
            'CONTACTS_PERMISSION_DENIED',
            hi
                ? 'कॉन्टैक्ट रिंगटोन के लिए कॉन्टैक्ट्स अनुमति आवश्यक है।'
                : 'Contacts permission is required for contact ringtones.',
          );
        }
        if (widget.contactLookupUri == null || widget.contactLookupUri!.isEmpty) {
          throw const RingtoneBridgeException(
            'INVALID_CONTACT',
            'Please pick a contact first.',
          );
        }
        await _service.applyContactRingtone(
          filePath: widget.filePath,
          title: widget.title,
          contactLookupUri: widget.contactLookupUri!,
        );
      } else {
        await _service.applySystemRingtone(
          filePath: widget.filePath,
          title: widget.title,
          type: type,
        );
      }

      if (!mounted) return;
      setState(() {
        _statusIsError = false;
        _statusMessage = hi ? 'सफलतापूर्वक सेट हो गया' : 'Applied successfully';
      });
    } on RingtoneBridgeException catch (e) {
      if (!mounted) return;
      setState(() {
        _statusIsError = true;
        _statusMessage = e.message;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
            Text(hi ? 'रिंगटोन सेट करें' : 'Set Ringtone'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _checkPermission,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: Icon(
                _canWrite ? Icons.verified_user_rounded : Icons.warning_amber_rounded,
                color: _canWrite ? const Color(0xFF8B5FD6) : const Color(0xFFE05697),
              ),
              title: const Text('WRITE_SETTINGS'),
              subtitle: Text(
                _canWrite
                    ? (hi ? 'अनुमत' : 'Granted')
                    : (hi
                        ? 'अस्वीकृत — Android सेटिंग्स से चालू करें'
                        : 'Denied — enable in Android Settings'),
              ),
              trailing: !_canWrite
                  ? TextButton(
                      onPressed: () async {
                        await _service.openWriteSettings();
                        await _checkPermission();
                      },
                      child: Text(hi ? 'सेटिंग्स' : 'Settings'),
                    )
                  : null,
            ),
          ),
          if (_statusMessage != null) ...[
            const SizedBox(height: 12),
            Card(
              color: _statusIsError
                  ? const Color(0xFFFCE7F1)
                  : const Color(0xFFEFE8FA),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(_statusMessage!),
              ),
            ),
          ],
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.phone_in_talk_rounded),
            title: Text(hi ? 'फ़ोन रिंगटोन' : 'Phone Ringtone'),
            onTap: _busy ? null : () => _confirmAndApply(RingtoneTargetType.phone),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_active_rounded),
            title: Text(hi ? 'नोटिफिकेशन साउंड' : 'Notification Sound'),
            onTap:
                _busy ? null : () => _confirmAndApply(RingtoneTargetType.notification),
          ),
          ListTile(
            leading: const Icon(Icons.alarm_rounded),
            title: Text(hi ? 'अलार्म साउंड' : 'Alarm Sound'),
            onTap: _busy ? null : () => _confirmAndApply(RingtoneTargetType.alarm),
          ),
          ListTile(
            leading: const Icon(Icons.person_rounded),
            title: Text(hi ? 'कॉन्टैक्ट रिंगटोन' : 'Contact Ringtone'),
            onTap: _busy ? null : () => _confirmAndApply(RingtoneTargetType.contact),
          ),
        ],
      ),
    );
  }
}
