import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../controllers/cashier_controller.dart';
import '../../providers/cart_provider.dart';
import '../../models/cart_item_model.dart';
import '../../utils/currency_format.dart';
import '../../config/app_theme.dart';
import 'widgets/search_product_sheet.dart';

class CashierPage extends StatefulWidget {
  const CashierPage({super.key});

  @override
  State<CashierPage> createState() => _CashierPageState();
}

class _CashierPageState extends State<CashierPage> {
  // Lifecycle Methods
  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void dispose() {
    _cleanupController();
    super.dispose();
  }

  // Controller Initialization
  void _initializeController() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = Provider.of<CashierController>(context, listen: false);
      controller.fetchProductList();

      controller.onShowMessage = (message, color) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: color,
            duration: const Duration(milliseconds: 1000),
          ),
        );
      };
    });
  }

  void _cleanupController() {
    final controller = Provider.of<CashierController>(context, listen: false);
    controller.onShowMessage = null;
  }

  // Build Method
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: _buildScannerFAB(),
    );
  }

  // AppBar Builder
  AppBar _buildAppBar() {
    return AppBar(
      title: const Text("Kasir Toko"),
      actions: [
        Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchSheet(context),
          ),
        ),
      ],
    );
  }

  // Body Builder
  Widget _buildBody() {
    return Column(
      children: [
        const _PrinterStatusHeader(),
        Expanded(child: _buildCartContent()),
        const _CheckoutPanel(),
      ],
    );
  }

  // Cart Content Builder
  Widget _buildCartContent() {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        if (cart.items.isEmpty) return const _EmptyCartView();

        return ListView.builder(
          padding: const EdgeInsets.all(15),
          itemCount: cart.items.length,
          itemBuilder: (context, index) =>
              _CartItemTile(item: cart.items[index]),
        );
      },
    );
  }

  // Scanner FAB Builder
  Widget _buildScannerFAB() {
    return Consumer2<CashierController, CartProvider>(
      builder: (context, cashierCtrl, cart, _) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 220),
          child: FloatingActionButton(
            backgroundColor: AppTheme.secondaryColor,
            child: const Icon(
              Icons.qr_code_scanner,
              color: Colors.white,
              size: 30,
            ),
            onPressed: () => _openScanner(context, cashierCtrl, cart),
          ),
        );
      },
    );
  }

  // Search Sheet Helper
  void _showSearchSheet(BuildContext context) {
    final controller = Provider.of<CashierController>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ChangeNotifierProvider.value(
        value: controller,
        child: const SearchProductSheet(),
      ),
    );
  }
}

// Scanner Function
void _openScanner(
  BuildContext context,
  CashierController cashierCtrl,
  CartProvider cart,
) {
  final scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool isScanned = false;

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: const Text("Scan Barcode"),
          backgroundColor: Colors.black,
        ),
        body: MobileScanner(
          controller: scannerController,
          onDetect: (capture) {
            if (isScanned) return;

            final barcode = capture.barcodes.first.rawValue;
            if (barcode == null) return;

            isScanned = true;
            scannerController.stop();

            cashierCtrl.handleScannedCode(barcode, cart);
            Navigator.pop(context);
          },
        ),
      ),
    ),
  );
}

// Printer Status Header Widget
class _PrinterStatusHeader extends StatelessWidget {
  const _PrinterStatusHeader();

  @override
  Widget build(BuildContext context) {
    return Consumer<CashierController>(
      builder: (context, controller, _) {
        return InkWell(
          onTap: () => _showPrinterDialog(context, controller),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            color: controller.isPrinterConnected
                ? Colors.green[50]
                : Colors.orange[50],
            child: Row(
              children: [
                _buildPrinterIcon(controller),
                const SizedBox(width: 15),
                _buildPrinterInfo(controller),
                _buildLoadingIndicator(controller),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPrinterIcon(CashierController controller) {
    return Icon(
      controller.isPrinterConnected
          ? Icons.print_rounded
          : Icons.print_disabled,
      color: controller.isPrinterConnected
          ? Colors.green[700]
          : Colors.orange[800],
    );
  }

  Widget _buildPrinterInfo(CashierController controller) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            controller.isPrinterConnected
                ? "Printer Terhubung"
                : "Printer Terputus",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: controller.isPrinterConnected
                  ? Colors.green[800]
                  : Colors.orange[900],
            ),
          ),
          Text(
            controller.isPrinterConnected
                ? (controller.selectedDevice?.name ?? "Ready")
                : "Ketuk untuk menyambungkan",
            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator(CashierController controller) {
    if (controller.isPrinterLoading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    return const Icon(Icons.keyboard_arrow_down, color: Colors.grey);
  }

  void _showPrinterDialog(BuildContext context, CashierController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Pilih Printer"),
        content: SizedBox(
          width: double.maxFinite,
          child: _buildPrinterList(controller),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              controller.initPrinter();
            },
            child: const Text("Scan Ulang"),
          ),
        ],
      ),
    );
  }

  Widget _buildPrinterList(CashierController controller) {
    if (controller.devices.isEmpty) {
      return const Text("Tidak ada perangkat bluetooth.");
    }

    return ListView.builder(
      shrinkWrap: true,
      itemCount: controller.devices.length,
      itemBuilder: (context, index) => ListTile(
        leading: const Icon(Icons.print),
        title: Text(controller.devices[index].name),
        subtitle: Text(controller.devices[index].macAdress),
        onTap: () {
          Navigator.pop(context);
          controller.connectPrinter(controller.devices[index]);
        },
      ),
    );
  }
}

// Checkout Panel Widget
class _CheckoutPanel extends StatelessWidget {
  const _CheckoutPanel();

  @override
  Widget build(BuildContext context) {
    return Consumer2<CartProvider, CashierController>(
      builder: (context, cart, cashierCtrl, _) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: _buildPanelDecoration(),
          child: SafeArea(
            child: Column(
              children: [
                _buildStrukSwitch(cashierCtrl),
                _buildTotalRow(cart),
                const SizedBox(height: 15),
                _buildCheckoutButton(context, cart, cashierCtrl),
              ],
            ),
          ),
        );
      },
    );
  }

  BoxDecoration _buildPanelDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 20,
          offset: const Offset(0, -5),
        ),
      ],
    );
  }

  Widget _buildStrukSwitch(CashierController controller) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text(
        "Cetak Struk",
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
      subtitle: Text(
        controller.withStruk ? "Printer wajib konek" : "Simpan tanpa print",
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      value: controller.withStruk,
      activeColor: AppTheme.primaryColor,
      onChanged: controller.toggleStrukOption,
    );
  }

  Widget _buildTotalRow(CartProvider cart) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Total Tagihan", style: TextStyle(color: Colors.grey)),
        Text(
          CurrencyFormat.convertToIdr(cart.totalAmount, 0),
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildCheckoutButton(
    BuildContext context,
    CartProvider cart,
    CashierController cashierCtrl,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: cart.items.isEmpty
            ? null
            : () => _handleCheckout(context, cart, cashierCtrl),
        child: const Text("PROSES PEMBAYARAN"),
      ),
    );
  }

  Future<void> _handleCheckout(
    BuildContext context,
    CartProvider cart,
    CashierController cashierCtrl,
  ) async {
    final shouldProceed = await _showConfirmationDialog(
      context,
      cart.totalAmount,
    );

    if (!shouldProceed) return;

    final itemsBackup = List<CartItem>.from(cart.items);
    final totalBackup = cart.totalAmount;
    final waktuBackup = DateTime.now();

    final invoice = await cashierCtrl.processCheckout(cart);

    if (invoice != null && context.mounted) {
      await _showSuccessDialog(
        context,
        invoice,
        waktuBackup,
        itemsBackup,
        totalBackup,
      );
    }
  }

  Future<bool> _showConfirmationDialog(BuildContext context, int total) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Konfirmasi Bayar"),
            content: Text("Total: ${CurrencyFormat.convertToIdr(total, 0)}"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Batal"),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("BAYAR"),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _showSuccessDialog(
    BuildContext context,
    String invoice,
    DateTime waktuBackup,
    List<CartItem> itemsBackup,
    int totalBackup,
  ) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Column(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 50),
            const SizedBox(height: 10),
            const Text(
              "Transaksi Berhasil!",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              "No: $invoice",
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Text(
              "Jam: ${waktuBackup.hour}:${waktuBackup.minute}",
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Divider(),
              _buildItemsList(itemsBackup),
              const Divider(),
              _buildTotalRowDialog(totalBackup),
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("TUTUP"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList(List<CartItem> items) {
    return Flexible(
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "${item.product.name} x${item.qty}",
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                Text(
                  CurrencyFormat.convertToIdr(item.product.price * item.qty, 0),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTotalRowDialog(int total) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("TOTAL", style: TextStyle(fontWeight: FontWeight.bold)),
        Text(
          CurrencyFormat.convertToIdr(total, 0),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.green,
          ),
        ),
      ],
    );
  }
}

// Cart Item Tile Widget
class _CartItemTile extends StatelessWidget {
  final CartItem item;
  const _CartItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Slidable(
        key: ValueKey(item.product.id),
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          dismissible: DismissiblePane(
            onDismissed: () => cart.removeItem(item.product.id),
          ),
          children: [
            SlidableAction(
              onPressed: (context) => cart.removeItem(item.product.id),
              backgroundColor: const Color(0xFFFE4A49),
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: 'Hapus',
              borderRadius: BorderRadius.circular(12),
            ),
          ],
        ),
        child: _buildItemContainer(cart),
      ),
    );
  }

  Widget _buildItemContainer(CartProvider cart) {
    return Container(
      decoration: _buildItemDecoration(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [_buildProductInfo(), _buildQuantityControls(cart)],
        ),
      ),
    );
  }

  BoxDecoration _buildItemDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.08),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
      border: Border.all(color: Colors.grey.shade100),
    );
  }

  Widget _buildProductInfo() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            CurrencyFormat.convertToIdr(item.product.price * item.qty, 0),
            style: TextStyle(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          Text(
            "@ ${CurrencyFormat.convertToIdr(item.product.price, 0)}",
            style: TextStyle(color: Colors.grey[500], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityControls(CartProvider cart) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildQuantityButton(
            icon: Icons.remove,
            color: Colors.red,
            onTap: () => cart.removeOrDecrement(item.product),
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 30),
            alignment: Alignment.center,
            child: Text(
              "${item.qty}",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          _buildQuantityButton(
            icon: Icons.add,
            color: Colors.green,
            onTap: () => cart.addToCart(item.product),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }
}

// Empty Cart Widget
class _EmptyCartView extends StatelessWidget {
  const _EmptyCartView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 10),
          Text(
            "Keranjang Kosong",
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }
}
