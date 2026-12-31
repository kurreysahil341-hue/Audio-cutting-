import 'package:flutter/services.dart';

enum RingtoneTargetType { phone, notification, alarm, contact }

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
