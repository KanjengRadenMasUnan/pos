import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

class PermissionHelper {
  static Future<void> requestAppPermissions(BuildContext context) async {
    List<Permission> permissions = [Permission.camera];

    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;

      if (androidInfo.version.sdkInt >= 31) {
        permissions.addAll([
          Permission.bluetoothScan,
          Permission.bluetoothConnect,
        ]);
      } else {
        permissions.add(Permission.location);
      }
    }

    Map<Permission, PermissionStatus> statuses = await permissions.request();

    bool isPermanentlyDenied = false;

    statuses.forEach((key, value) {
      if (value.isPermanentlyDenied) {
        isPermanentlyDenied = true;
      }
    });

    if (isPermanentlyDenied && context.mounted) {
      _showOpenSettingsDialog(context);
    }
  }

  static void _showOpenSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Izin Diperlukan"),
        content: const Text(
          "Aplikasi membutuhkan izin Kamera dan Bluetooth agar bisa berjalan normal. \n\n"
          "Mohon buka Pengaturan dan aktifkan izin secara manual.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings(); // Membuka halaman Setting HP
            },
            child: const Text("Buka Pengaturan"),
          ),
        ],
      ),
    );
  }
}
