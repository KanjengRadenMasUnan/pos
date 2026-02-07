import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../controllers/server_status_controller.dart';
import '../../config/app_theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: _buildContent(context),
    );
  }

  // AppBar Builder
  AppBar _buildAppBar() {
    return AppBar(
      title: const Text("Pengaturan"),
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      elevation: 0.5,
    );
  }

  // Main Content Builder
  Widget _buildContent(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 20),
        _buildConnectionSection(context),
        const Divider(height: 40),
        _buildAccountSection(context),
      ],
    );
  }

  // Connection Section
  Widget _buildConnectionSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("KONEKSI & PERANGKAT"),
        _buildMenuTile(
          context,
          icon: Icons.cloud_queue,
          title: "Alamat IP Server",
          subtitle: "Atur alamat API backend",
          color: Colors.blue,
          onTap: () => _showUrlSettingDialog(context),
        ),
        _buildMenuTile(
          context,
          icon: Icons.print,
          title: "Printer Thermal",
          subtitle: "Cek koneksi bluetooth printer",
          color: Colors.orange,
          onTap: () => _showPrinterComingSoon(context),
        ),
      ],
    );
  }

  // Account Section
  Widget _buildAccountSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("AKUN & APLIKASI"),
        _buildMenuTile(
          context,
          icon: Icons.logout,
          title: "Keluar Aplikasi",
          subtitle: "Tutup sesi dan keluar",
          color: Colors.red,
          onTap: () => _showLogoutConfirm(context),
        ),
      ],
    );
  }

  // Helper Widgets
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey[600],
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildMenuTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      color: Colors.white,
      child: ListTile(
        leading: _buildMenuIcon(icon, color),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildMenuIcon(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color),
    );
  }

  // Dialogs
  void _showUrlSettingDialog(BuildContext context) {
    final apiService = ApiService();
    final textController = TextEditingController(
      text: apiService.currentBaseUrl,
    );

    showDialog(
      context: context,
      builder: (context) =>
          _buildUrlDialog(context, apiService, textController),
    );
  }

  AlertDialog _buildUrlDialog(
    BuildContext context,
    ApiService apiService,
    TextEditingController textController,
  ) {
    return AlertDialog(
      title: const Text("Konfigurasi Server"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Masukkan alamat IP server API lengkap.",
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: textController,
            decoration: const InputDecoration(
              labelText: "Base URL",
              hintText: "http://192.168.1.XX:8000/api",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.cloud_queue),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Batal"),
        ),
        ElevatedButton(
          onPressed: () => _handleUrlSave(context, textController.text.trim()),
          child: const Text("SIMPAN"),
        ),
      ],
    );
  }

  Future<void> _handleUrlSave(BuildContext context, String url) async {
    if (url.isEmpty) return;

    final apiService = ApiService();
    await apiService.updateBaseUrl(url);

    if (context.mounted) {
      Navigator.pop(context);
      _showUrlSuccessMessage(context, url);
      _refreshServerStatus(context);
    }
  }

  void _showUrlSuccessMessage(BuildContext context, String url) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("✅ URL Server: $url"),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _refreshServerStatus(BuildContext context) {
    final statusController = context.read<ServerStatusController>();
    statusController.checkStatus();
  }

  void _showPrinterComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Menu Printer akan segera hadir.")),
    );
  }

  void _showLogoutConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _buildLogoutDialog(context),
    );
  }

  AlertDialog _buildLogoutDialog(BuildContext context) {
    return AlertDialog(
      title: const Text("Konfirmasi"),
      content: const Text("Yakin ingin keluar aplikasi?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Batal"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => _handleLogout(context),
          child: const Text("KELUAR", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  void _handleLogout(BuildContext context) {
    if (Theme.of(context).platform == TargetPlatform.android) {
      SystemNavigator.pop();
    }
  }
}
