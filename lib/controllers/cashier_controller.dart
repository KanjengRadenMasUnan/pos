import 'package:flutter/material.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import '../services/api_service.dart';
import '../services/printer_service.dart';
import '../services/sound_service.dart';
import '../services/security_service.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart'; // Butuh akses ke cart

class CashierController extends ChangeNotifier {
  final ApiService _api = ApiService();
  final PrinterService _printerService = PrinterService();
  List<Product> _allProducts = [];
  List<Product> get allProducts => _allProducts;
  List<Product> _searchResults = [];

  List<BluetoothInfo> devices = [];
  BluetoothInfo? selectedDevice;
  bool isPrinterConnected = false;
  bool isPrinterLoading = false;
  String searchQuery = "";
  bool withStruk = true;

  Future<void> fetchProductList() async {
    try {
      List<Product> products = await _api.getAllProducts();

      _allProducts = products;
      notifyListeners();
      print("✅ Berhasil load ${_allProducts.length} produk.");
    } catch (e) {
      print("❌ Gagal load produk: $e");
    }
  }

  void addToCartFromSearch(
    BuildContext context,
    Product product,
    CartProvider cart,
  ) {
    int currentQty = 0;
    try {
      var existing = cart.items.firstWhere((i) => i.product.id == product.id);
      currentQty = existing.qty;
    } catch (_) {}

    if (currentQty < product.stock) {
      cart.addToCart(product);
      _showSnack(
        context,
        "✅ ${product.name} (+1)",
        Colors.green,
        duration: 800,
      );
      SoundService.playBeep();
    } else {
      _showSnack(context, "Stok tidak cukup!", Colors.orange);
    }
  }

  void initPrinter() async {
    isPrinterLoading = true;
    notifyListeners();

    bool isConnected = await _printerService.checkConnection();
    if (isConnected) {
      devices = await _printerService.getPairedDevices();
    }

    isPrinterLoading = false;
    notifyListeners();
  }

  Future<void> connectPrinter(BluetoothInfo device) async {
    isPrinterLoading = true;
    notifyListeners();

    bool connected = await _printerService.connect(device.macAdress);
    // Double check status
    if (!connected) connected = await PrintBluetoothThermal.connectionStatus;

    if (connected) {
      selectedDevice = device;
      isPrinterConnected = true;
    }

    isPrinterLoading = false;
    notifyListeners();
  }

  void searchProducts(String query) {
    if (query.isEmpty) {
      _searchResults = _allProducts;
    } else {
      _searchResults = _allProducts.where((product) {
        return product.name.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
    notifyListeners();
  }

  void toggleStrukOption(bool value) {
    withStruk = value;
    notifyListeners();
  }

  // --- Logic Scanner & Cart ---

  // Fungsi ini dipanggil saat Scanner mendeteksi barcode
  Future<void> handleScannedCode(
    String rawCode,
    CartProvider cartProvider,
    BuildContext context,
  ) async {
    SoundService.playBeep();

    // 1. Decrypt jika perlu (Security Service)
    String codeToSend = rawCode;
    try {
      if (rawCode.length > 15 || rawCode.contains("=")) {
        String decrypted = SecurityService.decryptData(rawCode);
        codeToSend = decrypted.isNotEmpty ? decrypted : rawCode;
      }
    } catch (e) {
      codeToSend = rawCode;
    }

    // 2. Cari barang di API
    _showSnack(context, "Mencari barang...", Colors.blue, duration: 500);

    Product? product = await _api.getProductByCode(codeToSend);

    if (product != null) {
      // 3. Cek Stok Lokal (Validasi)
      // Kita cek apakah barang sudah ada di keranjang untuk validasi stok
      int currentQtyInCart = 0;
      try {
        var existing = cartProvider.items.firstWhere(
          (i) => i.product.id == product.id,
        );
        currentQtyInCart = existing.qty;
      } catch (_) {}

      if (currentQtyInCart < product.stock) {
        cartProvider.addToCart(product);
        _showSnack(context, "✅ ${product.name} (+1)", Colors.green);
      } else {
        _showSnack(context, "Stok tidak cukup!", Colors.orange);
      }
    } else {
      _showSnack(context, "Barang tidak ditemukan!", Colors.red);
    }
  }

  // --- Logic Checkout ---

  Future<bool> processCheckout(BuildContext context, CartProvider cart) async {
    // Validasi Printer
    if (withStruk && !isPrinterConnected) {
      _showSnack(
        context,
        "Printer belum konek! Matikan opsi struk atau hubungkan printer.",
        Colors.orange,
      );
      return false;
    }

    // 1. Panggil API Checkout
    String? invoice = await _api.checkout(cart.items, cart.totalAmount);

    if (invoice != null) {
      // 2. Cetak Struk (Jika opsi nyala)
      if (withStruk) {
        await _printerService.printStruk(invoice, cart.items, cart.totalAmount);
      }

      // 3. Bersihkan Keranjang
      cart.clearCart();
      return true; // Sukses
    } else {
      _showSnack(context, "Gagal transaksi server", Colors.red);
      return false; // Gagal
    }
  }

  void _showSnack(
    BuildContext context,
    String msg,
    Color color, {
    int duration = 2000,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: Duration(milliseconds: duration),
      ),
    );
  }
}
