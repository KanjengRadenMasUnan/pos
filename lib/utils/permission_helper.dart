import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

class PermissionHelper {
  static Future<void> requestAppPermissions(BuildContext context) async {
    // Daftar izin yang mau diminta
    List<Permission> permissions = [
      Permission.camera, // Untuk Scan Barcode
    ];

    // Cek versi Android. Jika Android 12 (API 31) ke atas, butuh izin Bluetooth khusus
    if (Platform.isAndroid) {
      // Logika agar support Android lama dan baru
      // Android 12+ butuh Scan & Connect. Android lama butuh Location untuk Bluetooth.
      permissions.addAll([
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.location,
      ]);
    }

    // MEMINTA IZIN SEKALIGUS
    Map<Permission, PermissionStatus> statuses = await permissions.request();

    // Cek apakah ada yang ditolak permanen (User pernah klik "Don't ask again")
    bool isPermanentlyDenied = false;

    statuses.forEach((key, value) {
      if (value.isPermanentlyDenied) {
        isPermanentlyDenied = true;
      }
    });

    // Jika ditolak permanen, munculkan dialog paksa ke Setting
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
