import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:smartcampus/utils/permission_helper.dart';
import '../../config/app_theme.dart';
import '../../config/app_config.dart';
import '../../controllers/server_status_controller.dart';

// Import Pages
import '../product/add_product_page.dart';
import '../product/product_list_page.dart';
import '../cashier/cashier_page.dart';
import '../printing/bulk_print_page.dart';
import '../history/history_page.dart';
import '../settings/settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // State Variables
  bool _permissionRequested = false;

  // Lifecycle Methods
  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  // Permission Handling
  void _requestPermissions() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_permissionRequested) {
        _permissionRequested = true;
        PermissionHelper.requestAppPermissions(context);
      }
    });
  }

  // Build Method
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: _buildDrawer(context),
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(child: _buildMainContent()),
        ],
      ),
    );
  }

  // Drawer Builder
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      width: 280,
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            _buildSettingsMenuItem(context),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsMenuItem(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.settings, size: 28, color: Colors.grey),
      title: const Text(
        "Pengaturan",
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      subtitle: const Text(
        "IP Server, Printer & Akun",
        style: TextStyle(fontSize: 12),
      ),
      onTap: () {
        Navigator.pop(context); // Tutup drawer
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsPage()),
        );
      },
    );
  }

  // Header Builder
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
      decoration: _buildHeaderDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              _buildMenuButton(context),
              const SizedBox(width: 15),
              _buildTitleSection(),
              const _ServerStatusBadge(),
            ],
          ),
        ],
      ),
    );
  }

  BoxDecoration _buildHeaderDecoration() {
    return const BoxDecoration(
      color: AppTheme.primaryColor,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      boxShadow: [
        BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5)),
      ],
    );
  }

  Widget _buildMenuButton(BuildContext context) {
    return Builder(
      builder: (context) => IconButton(
        icon: const Icon(Icons.menu, color: Colors.white, size: 28),
        onPressed: () => Scaffold.of(context).openDrawer(),
      ),
    );
  }

  Widget _buildTitleSection() {
    return const Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Halo Admin,",
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          Text(
            "Dashboard",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Main Content Builder
  Widget _buildMainContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMenuTitle(),
          const SizedBox(height: 15),
          _buildMenuGrid(),
          const SizedBox(height: 30),
          _buildAppVersion(),
        ],
      ),
    );
  }

  Widget _buildMenuTitle() {
    return Text(
      "MENU UTAMA",
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Colors.grey[600],
        letterSpacing: 1.0,
      ),
    );
  }

  Widget _buildMenuGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 1.1,
      children: _buildMenuCards(),
    );
  }

  List<Widget> _buildMenuCards() {
    return [
      _MenuCard(
        title: "KASIR",
        icon: Icons.point_of_sale,
        color: Colors.blue,
        page: const CashierPage(),
      ),
      _MenuCard(
        title: "PRODUK",
        icon: Icons.inventory_2,
        color: Colors.orange,
        page: const ProductListPage(),
      ),
      _MenuCard(
        title: "INPUT BARU",
        icon: Icons.add_box,
        color: Colors.green,
        page: const AddProductPage(),
      ),
      _MenuCard(
        title: "RIWAYAT",
        icon: Icons.history,
        color: Colors.purple,
        page: const HistoryPage(),
      ),
      _MenuCard(
        title: "LABEL QR",
        icon: Icons.qr_code_2,
        color: Colors.teal,
        page: const BulkPrintPage(),
      ),
    ];
  }

  Widget _buildAppVersion() {
    return Center(
      child: Text(
        "${Config.appName} ${Config.appVersion}",
        style: TextStyle(color: Colors.grey[400], fontSize: 12),
      ),
    );
  }
}

// Server Status Badge Widget
class _ServerStatusBadge extends StatelessWidget {
  const _ServerStatusBadge();

  @override
  Widget build(BuildContext context) {
    return Selector<ServerStatusController, ServerStatus>(
      selector: (_, controller) => controller.status,
      builder: (_, status, __) {
        final (color, text) = _getStatusInfo(status);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      },
    );
  }

  (Color, String) _getStatusInfo(ServerStatus status) {
    switch (status) {
      case ServerStatus.online:
        return (const Color(0xFF4CAF50), "ONLINE");
      case ServerStatus.checking:
        return (Colors.orange, "CHECKING");
      case ServerStatus.sleeping:
      default:
        return (Colors.redAccent, "OFFLINE");
    }
  }
}

// Menu Card Widget
class _MenuCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget page;

  const _MenuCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      shadowColor: Colors.grey.withOpacity(0.1),
      child: InkWell(
        onTap: () => _handleTap(context),
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildIconContainer(),
            const SizedBox(height: 15),
            _buildTitleText(),
          ],
        ),
      ),
    );
  }

  void _handleTap(BuildContext context) {
    HapticFeedback.mediumImpact();
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _buildIconContainer() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 34, color: color),
    );
  }

  Widget _buildTitleText() {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Colors.grey[800],
      ),
    );
  }
}
