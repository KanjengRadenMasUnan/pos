import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

class PermissionHelper {
  // ====================
  // Public Methods
  // ====================

  /// Requests all necessary permissions for the app to function properly
  /// Shows settings dialog if any permission is permanently denied
  static Future<void> requestAppPermissions(BuildContext context) async {
    final permissions = await _getRequiredPermissions();
    final statuses = await permissions.request();

    if (_hasPermanentlyDeniedPermission(statuses) && context.mounted) {
      await _showPermissionSettingsDialog(context);
    }
  }

  // ====================
  // Private Helpers
  // ====================

  /// Determines which permissions are required based on platform and OS version
  static Future<List<Permission>> _getRequiredPermissions() async {
    final permissions = <Permission>[Permission.camera];

    if (Platform.isAndroid) {
      await _addAndroidPermissions(permissions);
    } else if (Platform.isIOS) {
      await _addIosPermissions(permissions);
    }

    return permissions;
  }

  /// Adds Android-specific permissions based on SDK version
  static Future<void> _addAndroidPermissions(
    List<Permission> permissions,
  ) async {
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    final isAndroid12OrHigher = androidInfo.version.sdkInt >= 31;

    if (isAndroid12OrHigher) {
      permissions.addAll([
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
      ]);
    } else {
      permissions.add(Permission.location);
    }
  }

  /// Adds iOS-specific permissions
  static Future<void> _addIosPermissions(List<Permission> permissions) async {
    // Add iOS-specific permissions here if needed
    // Example: permissions.add(Permission.photos);
  }

  /// Checks if any permission in the map is permanently denied
  static bool _hasPermanentlyDeniedPermission(
    Map<Permission, PermissionStatus> statuses,
  ) {
    return statuses.values.any((status) => status.isPermanentlyDenied);
  }

  /// Shows dialog to guide user to app settings
  static Future<void> _showPermissionSettingsDialog(
    BuildContext context,
  ) async {
    await showDialog(
      context: context,
      builder: (context) => _permissionSettingsDialog(context),
    );
  }

  /// Builds the permission settings dialog widget
  static Widget _permissionSettingsDialog(BuildContext context) {
    return AlertDialog(
      title: const Text('Izin Diperlukan'),
      content: const Text(
        'Aplikasi membutuhkan izin Kamera dan Bluetooth agar bisa berjalan normal.\n\n'
        'Mohon buka Pengaturan dan aktifkan izin secara manual.',
      ),
      actions: [_buildCancelButton(context), _buildSettingsButton(context)],
    );
  }

  /// Builds the cancel button for the dialog
  static Widget _buildCancelButton(BuildContext context) {
    return TextButton(
      onPressed: () => Navigator.pop(context),
      child: const Text('Batal'),
    );
  }

  /// Builds the settings button for the dialog
  static Widget _buildSettingsButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        Navigator.pop(context);
        openAppSettings();
      },
      child: const Text('Buka Pengaturan'),
    );
  }
}
