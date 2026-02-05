import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../controllers/cashier_controller.dart';
import '../../providers/cart_provider.dart';
import '../../models/cart_item_model.dart';
import '../../utils/currency_format.dart';
import '../../config/app_theme.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'widgets/search_product_sheet.dart';

class CashierPage extends StatefulWidget {
  const CashierPage({super.key});

  @override
  State<CashierPage> createState() => _CashierPageState();
}

class _CashierPageState extends State<CashierPage> {
  @override
  void initState() {
    super.initState();
    // Setup Controller saat halaman dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = Provider.of<CashierController>(context, listen: false);
      ctrl.fetchProductList();

      // MENDENGARKAN PESAN DARI CONTROLLER (Pengganti context)
      ctrl.onShowMessage = (message, color) {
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

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: Provider.of<CashierController>(
        context,
      ), // Gunakan controller global
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          title: const Text("Kasir Toko"),
          actions: [
            Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.search),
                onPressed: () => _showSearchSheet(ctx),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            const _PrinterStatusHeader(),
            Expanded(
              child: Consumer<CartProvider>(
                builder: (context, cart, _) {
                  if (cart.items.isEmpty) return _EmptyCartView();
                  return ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: cart.items.length,
                    itemBuilder: (ctx, i) => _CartItemTile(item: cart.items[i]),
                  );
                },
              ),
            ),
            const _CheckoutPanel(),
          ],
        ),
        floatingActionButton: Consumer2<CashierController, CartProvider>(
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
        ),
      ),
    );
  }

  void _showSearchSheet(BuildContext context) {
    final myController = Provider.of<CashierController>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ChangeNotifierProvider.value(
        value: myController,
        child: const SearchProductSheet(),
      ),
    );
  }
}

void _openScanner(
  BuildContext context,
  CashierController cashierCtrl,
  CartProvider cart,
) {
  bool isScanned = false;
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(
          title: const Text("Scan Barcode"),
          backgroundColor: Colors.black,
        ),
        body: MobileScanner(
          onDetect: (capture) {
            final barcodes = capture.barcodes;
            ;
            if (!isScanned &&
                barcodes.isNotEmpty &&
                barcodes.first.rawValue != null) {
              isScanned = true;
              final code = barcodes.first.rawValue!;
              cashierCtrl.handleScannedCode(code, cart);
              Navigator.pop(context);
            }
          },
        ),
      ),
    ),
  );
}

class _PrinterStatusHeader extends StatelessWidget {
  const _PrinterStatusHeader();

  @override
  Widget build(BuildContext context) {
    return Consumer<CashierController>(
      builder: (context, ctrl, _) {
        return InkWell(
          onTap: () => _showPrinterDialog(context, ctrl),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            color: ctrl.isPrinterConnected
                ? Colors.green[50]
                : Colors.orange[50],
            child: Row(
              children: [
                Icon(
                  ctrl.isPrinterConnected
                      ? Icons.print_rounded
                      : Icons.print_disabled,
                  color: ctrl.isPrinterConnected
                      ? Colors.green[700]
                      : Colors.orange[800],
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ctrl.isPrinterConnected
                            ? "Printer Terhubung"
                            : "Printer Terputus",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: ctrl.isPrinterConnected
                              ? Colors.green[800]
                              : Colors.orange[900],
                        ),
                      ),
                      Text(
                        ctrl.isPrinterConnected
                            ? (ctrl.selectedDevice?.name ?? "Ready")
                            : "Ketuk untuk menyambungkan",
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ),
                if (ctrl.isPrinterLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPrinterDialog(BuildContext context, CashierController ctrl) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Pilih Printer"),
        content: SizedBox(
          width: double.maxFinite,
          child: ctrl.devices.isEmpty
              ? const Text("Tidak ada perangkat bluetooth.")
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: ctrl.devices.length,
                  itemBuilder: (_, i) => ListTile(
                    leading: const Icon(Icons.print),
                    title: Text(ctrl.devices[i].name),
                    subtitle: Text(ctrl.devices[i].macAdress),
                    onTap: () {
                      Navigator.pop(context);
                      ctrl.connectPrinter(ctrl.devices[i]);
                    },
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => {Navigator.pop(context), ctrl.initPrinter()},
            child: const Text("Scan Ulang"),
          ),
        ],
      ),
    );
  }
}

class _CheckoutPanel extends StatelessWidget {
  const _CheckoutPanel();

  @override
  Widget build(BuildContext context) {
    return Consumer2<CartProvider, CashierController>(
      builder: (context, cart, cashierCtrl, _) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    "Cetak Struk",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  subtitle: Text(
                    cashierCtrl.withStruk
                        ? "Printer wajib konek"
                        : "Simpan tanpa print",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  value: cashierCtrl.withStruk,
                  activeColor: AppTheme.primaryColor,
                  onChanged: cashierCtrl.toggleStrukOption,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Total Tagihan",
                      style: TextStyle(color: Colors.grey),
                    ),
                    Text(
                      CurrencyFormat.convertToIdr(cart.totalAmount, 0),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: cart.items.isEmpty
                        ? null
                        : () async {
                            bool confirm =
                                await showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: const Text("Konfirmasi Bayar"),
                                    content: Text(
                                      "Total: ${CurrencyFormat.convertToIdr(cart.totalAmount, 0)}",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text("Batal"),
                                      ),
                                      ElevatedButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: const Text("BAYAR"),
                                      ),
                                    ],
                                  ),
                                ) ??
                                false;

                            if (confirm) {
                              final itemsBackup = List.from(cart.items);
                              final totalBackup = cart.totalAmount;
                              final waktuBackup = DateTime.now();
                              String? invoice = await cashierCtrl
                                  .processCheckout(cart);

                              if (invoice != null && context.mounted) {
                                showDialog(
                                  context: context,
                                  barrierDismissible:
                                      false, // User wajib tekan tutup
                                  builder: (_) => AlertDialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    title: Column(
                                      children: [
                                        const Icon(
                                          Icons.check_circle,
                                          color: Colors.green,
                                          size: 50,
                                        ),
                                        const SizedBox(height: 10),
                                        const Text(
                                          "Transaksi Berhasil!",
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          "No: $invoice",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        Text(
                                          "Jam: ${waktuBackup.hour}:${waktuBackup.minute}",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                    content: SizedBox(
                                      width: double.maxFinite,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Divider(),
                                          // List Barang (Pakai data backup)
                                          Flexible(
                                            child: ListView.builder(
                                              shrinkWrap: true,
                                              itemCount: itemsBackup.length,
                                              itemBuilder: (ctx, i) {
                                                final item = itemsBackup[i];
                                                return Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 4,
                                                      ),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          "${item.product.name} x${item.qty}",
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 13,
                                                              ),
                                                        ),
                                                      ),
                                                      Text(
                                                        CurrencyFormat.convertToIdr(
                                                          item.product.price *
                                                              item.qty,
                                                          0,
                                                        ),
                                                        style: const TextStyle(
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                          const Divider(),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              const Text(
                                                "TOTAL",
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                CurrencyFormat.convertToIdr(
                                                  totalBackup,
                                                  0,
                                                ),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                  color: Colors.green,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    actions: [
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text("TUTUP"),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            }
                          },
                    child: const Text("PROSES PEMBAYARAN"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

Future<bool> _showConfirmDialog(BuildContext context, int total) async {
  return await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Konfirmasi Bayar"),
          content: Text(
            "Total tagihan: ${CurrencyFormat.convertToIdr(total, 0)}",
          ),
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

void _showSuccessDialog(BuildContext context, bool printed) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      icon: const Icon(Icons.check_circle, color: Colors.green, size: 50),
      title: const Text("Transaksi Sukses!"),
      content: Text(
        printed ? "Struk sedang dicetak." : "Data tersimpan ke server.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("OK"),
        ),
      ],
    ),
  );
}

class _CartItemTile extends StatelessWidget {
  final CartItem item;
  const _CartItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    // Ganti Dismissible dengan Slidable untuk efek geser yang lebih keren
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Slidable(
        key: ValueKey(item.product.id),

        // Aksi Geser dari Kanan (Hapus)
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          dismissible: DismissiblePane(
            onDismissed: () {
              cart.removeItem(item.product.id);
            },
          ),
          children: [
            SlidableAction(
              onPressed: (context) {
                cart.removeItem(item.product.id);
              },
              backgroundColor: const Color(0xFFFE4A49),
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: 'Hapus',
              borderRadius: BorderRadius.circular(12),
            ),
          ],
        ),

        child: Container(
          decoration: BoxDecoration(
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
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        // Hitung total per item (Harga x Qty)
                        CurrencyFormat.convertToIdr(
                          item.product.price * item.qty,
                          0,
                        ),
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
                ),

                // Tombol +/- Qty
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildQtyBtn(
                        icon: Icons.remove,
                        color: Colors.red,
                        onTap: () => cart.removeOrDecrement(item.product),
                      ),
                      Container(
                        constraints: const BoxConstraints(minWidth: 30),
                        alignment: Alignment.center,
                        child: Text(
                          "${item.qty}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      _buildQtyBtn(
                        icon: Icons.add,
                        color: Colors.green,
                        onTap: () => cart.addToCart(item.product),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget kecil untuk tombol +/-
  Widget _buildQtyBtn({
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

class _EmptyCartView extends StatelessWidget {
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
