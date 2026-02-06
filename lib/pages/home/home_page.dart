import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/app_theme.dart';
import '../../config/app_config.dart';
import '../product/add_product_page.dart';
import '../../controllers/server_status_controller.dart';
import 'package:provider/provider.dart';
import '../product/product_list_page.dart';
import '../cashier/cashier_page.dart';
import '../printing/bulk_print_page.dart';
import '../history/history_page.dart';
import 'package:smartcampus/utils/permission_helper.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _permissionRequested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_permissionRequested) {
        _permissionRequested = true;
        PermissionHelper.requestAppPermissions(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          Config.appName,
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2),
        ),
        elevation: 0,
        actions: [
          Selector<ServerStatusController, ServerStatus>(
            selector: (_, controller) => controller.status,
            builder: (context, status, _) {
              Color statusColor;
              String tooltip;

              switch (status) {
                case ServerStatus.online:
                  statusColor = const Color.fromARGB(255, 0, 255, 8);
                  tooltip = "Server Terhubung";
                  break;
                case ServerStatus.sleeping:
                  statusColor = const Color.fromARGB(255, 0, 0, 0);
                  tooltip = "Server Tertidur (Menunggu Bangun...)";
                  break;
                case ServerStatus.checking:
                  statusColor = Colors.grey;
                  tooltip = "Mengecek Koneksi...";
                  break;
              }

              return Tooltip(
                message: tooltip,
                child: Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      if (status == ServerStatus.online)
                        BoxShadow(
                          color: Colors.green.withOpacity(0.4),
                          blurRadius: 7,
                          spreadRadius: 2,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 10), // Spasi antar icon

          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: "Keluar Aplikasi",
            onPressed: () {
              if (Theme.of(context).platform == TargetPlatform.android) {
                SystemNavigator.pop();
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Dashboard
            const _DashboardHeader(),

            const SizedBox(height: 25),

            // Menu Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "MENU UTAMA",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 15),

                  _MenuCard(
                    title: "KASIR / TRANSAKSI",
                    subtitle: "Scan barang & proses pembayaran",
                    icon: Icons.point_of_sale_rounded,
                    iconColor: Colors.white,
                    // Gunakan warna dari AppTheme
                    gradient: LinearGradient(
                      colors: [AppTheme.primaryColor, AppTheme.seedColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    textColor: Colors.white,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CashierPage()),
                    ),
                  ),

                  const SizedBox(height: 15),

                  _MenuCard(
                    title: "INPUT BARANG BARU",
                    subtitle: "Tambah stok produk ke database",
                    icon: Icons.add_box_rounded,
                    iconColor: AppTheme.secondaryColor,
                    bgColor: Colors.white,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddProductPage()),
                    ),
                  ),

                  const SizedBox(height: 15),

                  _MenuCard(
                    title: "DAFTAR & EDIT STOK",
                    subtitle: "Cek sisa stok, ubah harga, hapus",
                    icon: Icons.inventory_2_rounded,
                    iconColor: Colors.purple.shade700,
                    bgColor: Colors.white,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProductListPage(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  _MenuCard(
                    title: "RIWAYAT TRANSAKSI",
                    subtitle: "Lihat riwayat transaksi penjualan",
                    icon: Icons.history_rounded,
                    iconColor: Colors.orange.shade700,
                    bgColor: Colors.white,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const HistoryPage()),
                    ),
                  ),

                  const SizedBox(height: 15),

                  _MenuCard(
                    title: "CETAK LABEL QR",
                    subtitle: "Cetak label QR Code massal (A4)",
                    icon: Icons.print_rounded,
                    iconColor: Colors.green.shade700,
                    bgColor: Colors.white,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BulkPrintPage()),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Footer Version
                  Center(
                    child: Text(
                      "${Config.appName} ${Config.appVersion}",
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget Header Biru
class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(25, 10, 25, 35),
      decoration: const BoxDecoration(
        color: AppTheme.primaryColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Selamat Datang,",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  SizedBox(height: 5),
                  Text(
                    "Admin Toko",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  color: AppTheme.primaryColor,
                  size: 30,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Widget Kartu Menu
class _MenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color? bgColor;
  final Gradient? gradient;
  final Color? textColor;
  final VoidCallback onTap;

  const _MenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.onTap,
    this.bgColor,
    this.gradient,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: gradient != null
                        ? Colors.white.withOpacity(0.2)
                        : iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textColor ?? Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color:
                              textColor?.withOpacity(0.8) ??
                              Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: textColor?.withOpacity(0.7) ?? Colors.grey.shade300,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
