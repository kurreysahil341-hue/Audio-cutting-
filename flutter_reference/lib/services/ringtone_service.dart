import 'package:flutter/services.dart';

enum RingtoneTargetType { phone, notification, alarm, contact }

class PickedContact {
  final String displayName;
  final String lookupUri;

  const PickedContact({
    required this.displayName,
    required this.lookupUri,
  });
}

class RingtoneBridgeException implements Exception {
  final String code;
  final String message;

  const RingtoneBridgeException(this.code, this.message);

  @override
  String toString() => message;
}

class RingtoneService {
  static const MethodChannel _channel =
      MethodChannel('com.sahilkurrey.audiocutter/ringtone');

  Future<bool> canWriteSettings() async {
    try {
      final result = await _channel.invokeMethod<bool>('canWriteSettings');
      return result ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> openWriteSettings() async {
    try {
      final result = await _channel.invokeMethod<bool>('openWriteSettings');
      return result ?? false;
    } on PlatformException catch (e) {
      throw RingtoneBridgeException(
        e.code,
        e.message ?? 'Could not open Android system settings.',
      );
    } on MissingPluginException {
      return false;
    }
  }

  Future<PickedContact?> pickContact() async {
    try {
      final result =
          await _channel.invokeMapMethod<String, dynamic>('pickContact');
      if (result == null) return null;
      final uri = result['lookupUri'] as String?;
      if (uri == null || uri.isEmpty) return null;
      final name = (result['displayName'] as String?) ?? 'Contact';
      return PickedContact(displayName: name, lookupUri: uri);
    } on PlatformException catch (e) {
      throw RingtoneBridgeException(
        e.code,
        e.message ?? 'Could not pick a contact.',
      );
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> applySystemRingtone({
    required String filePath,
    required String title,
    required RingtoneTargetType type,
  }) async {
    if (type == RingtoneTargetType.contact) {
      throw const RingtoneBridgeException(
        'INVALID_TYPE',
        'Use applyContactRingtone for contact ringtones.',
      );
    }

    final typeArg = switch (type) {
      RingtoneTargetType.phone => 'phone',
      RingtoneTargetType.notification => 'notification',
      RingtoneTargetType.alarm => 'alarm',
      RingtoneTargetType.contact => '',
    };

    try {
      final ok = await _channel.invokeMethod<bool>('setSystemRingtone', {
        'filePath': filePath,
        'title': title,
        'type': typeArg,
      });
      if (ok != true) {
        throw const RingtoneBridgeException(
          'RINGTONE_WRITE_FAILED',
          'System ringtone update did not complete.',
        );
      }
    } on PlatformException catch (e) {
      throw RingtoneBridgeException(
        e.code,
        e.message ?? 'Failed to apply ringtone.',
      );
    }
  }

  Future<void> applyContactRingtone({
    required String filePath,
    required String title,
    required String contactLookupUri,
  }) async {
    try {
      final ok = await _channel.invokeMethod<bool>('setContactRingtone', {
        'filePath': filePath,
        'title': title,
        'contactLookupUri': contactLookupUri,
      });
      if (ok != true) {
        throw const RingtoneBridgeException(
          'CONTACT_RINGTONE_FAILED',
          'Contact ringtone update did not complete.',
        );
      }
    } on PlatformException catch (e) {
      throw RingtoneBridgeException(
        e.code,
        e.message ?? 'Failed to apply contact ringtone.',
      );
    }
  }
}
