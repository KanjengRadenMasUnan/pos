import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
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
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CashierController>(context, listen: false).fetchProductList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CashierController()..initPrinter(),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          title: const Text("Kasir Toko"),
          actions: [
            Builder(
              builder: (ctx) {
                return IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => _showSearchSheet(ctx),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            // 1. Status Printer Header
            const _PrinterStatusHeader(),

            // 2. List Keranjang (Consumer CartProvider)
            Expanded(
              child: Consumer<CartProvider>(
                builder: (context, cart, _) {
                  if (cart.items.isEmpty) {
                    return _EmptyCartView();
                  }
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
              padding: const EdgeInsets.only(
                bottom: 220,
              ),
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
      isScrollControlled:
          true, 
      backgroundColor: Colors.transparent, 
      builder: (ctx) {
        return ChangeNotifierProvider.value(
          value: myController,
          child: const SearchProductSheet(),
        );
      },
    );
  }
}

void _openScanner(
  BuildContext context,
  CashierController cashierCtrl,
  CartProvider cart,
) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(
          title: const Text("Scan Barcode"),
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
        body: MobileScanner(
          onDetect: (capture) {
            final barcodes = capture.barcodes;
            if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
              cashierCtrl.handleScannedCode(
                barcodes.first.rawValue!,
                cart,
                context,
              );
              Navigator.pop(context); // Tutup scanner setelah scan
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
    // Kita butuh akses ke Cart dan Cashier Controller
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
                // Checkbox Struk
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

                // Total Amount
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

                // Tombol Bayar
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: cart.items.isEmpty
                        ? null
                        : () async {
                            // Konfirmasi Dialog dulu
                            bool confirm = await _showConfirmDialog(
                              context,
                              cart.totalAmount,
                            );
                            if (confirm) {
                              // Proses Checkout via Controller
                              bool success = await cashierCtrl.processCheckout(
                                context,
                                cart,
                              );
                              if (success && context.mounted) {
                                _showSuccessDialog(
                                  context,
                                  cashierCtrl.withStruk,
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
}

class _CartItemTile extends StatelessWidget {
  final CartItem item;
  const _CartItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    return Dismissible(
      key: Key(item.product.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red[100],
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.red),
      ),
      onDismissed: (_) {
        cart.removeOrDecrement(item.product);
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      CurrencyFormat.convertToIdr(item.product.price, 0),
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.remove_circle_outline,
                      color: Colors.red,
                    ),
                    onPressed: () => cart.removeOrDecrement(item.product),
                  ),
                  Text(
                    "${item.qty}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: Colors.green,
                    ),
                    onPressed: () => cart.addToCart(item.product),
                  ),
                ],
              ),
            ],
          ),
        ),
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
