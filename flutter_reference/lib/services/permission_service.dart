import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

enum AudioPermissionState {
  unknown,
  granted,
  denied,
  permanentlyDenied,
}

class PermissionService {
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  Future<bool> _isAndroid13OrAbove() async {
    if (!Platform.isAndroid) return false;
    final info = await _deviceInfo.androidInfo;
    return info.version.sdkInt >= 33;
  }

  Future<Permission> _audioPermission() async {
    final is13Plus = await _isAndroid13OrAbove();
    return is13Plus ? Permission.audio : Permission.storage;
  }

  Future<AudioPermissionState> checkStatus() async {
    final permission = await _audioPermission();
    final status = await permission.status;
    return _mapStatus(status);
  }

  Future<AudioPermissionState> requestAudioPermission() async {
    final permission = await _audioPermission();
    final status = await permission.request();
    return _mapStatus(status);
  }

  Future<bool> openSystemAppSettings() {
    return openAppSettings();
  }

  AudioPermissionState _mapStatus(PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return AudioPermissionState.granted;
    }
    if (status.isPermanentlyDenied) {
      return AudioPermissionState.permanentlyDenied;
    }
    return AudioPermissionState.denied;
  }
}
