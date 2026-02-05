import 'package:flutter/material.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import '../services/api_service.dart';
import '../services/printer_service.dart';
import '../services/sound_service.dart';
import '../services/security_service.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart';

class CashierController extends ChangeNotifier {
  final ApiService _api = ApiService();
  final PrinterService _printerService = PrinterService();

  // --- 1. DEFINISI CALLBACK (PENTING AGAR TIDAK ERROR) ---
  Function(String message, Color color)? onShowMessage;

  List<Product> _allProducts = [];
  List<Product> get allProducts => _allProducts;
  List<Product> _searchResults = [];
  List<Product> get searchResults => _searchResults;

  List<BluetoothInfo> devices = [];
  BluetoothInfo? selectedDevice;
  bool isPrinterConnected = false;
  bool isPrinterLoading = false;
  bool withStruk = true;

  Future<void> fetchProductList() async {
    try {
      _allProducts = await _api.getAllProducts();
      notifyListeners();
    } catch (e) {
      print("Error load produk: $e");
    }
  }

  void searchProducts(String query) {
    if (query.isEmpty) {
      _searchResults = [];
    } else {
      _searchResults = _allProducts.where((product) {
        return product.name.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  // --- 2. LOGIC TAMBAH KE KERANJANG (YANG TADI ERROR) ---
  void addToCartFromSearch(Product product, CartProvider cart) {
    int currentQty = 0;
    int index = cart.items.indexWhere((i) => i.product.id == product.id);

    if (index != -1) {
      currentQty = cart.items[index].qty;
    }

    if (currentQty < product.stock) {
      cart.addToCart(product);
      onShowMessage?.call("✅ ${product.name} (+1)", Colors.green);
    } else {
      onShowMessage?.call("Stok tidak cukup!", Colors.orange);
    }
  }

  Future<void> handleScannedCode(
    String rawCode,
    CartProvider cartProvider,
  ) async {
    SoundService.playBeep();

    String codeToSend = rawCode;
    try {
      if (rawCode.length > 15 || rawCode.contains("=")) {
        String decrypted = SecurityService.decryptData(rawCode);
        codeToSend = decrypted.isNotEmpty ? decrypted : rawCode;
      }
    } catch (_) {}

    Product? foundLocal;
    try {
      foundLocal = _allProducts.firstWhere((p) => p.code == codeToSend);
    } catch (_) {}

    if (foundLocal != null) {
      addToCartFromSearch(foundLocal, cartProvider);
      return;
    }

    onShowMessage?.call("Mencari barang...", Colors.blue);

    Product? product = await _api.getProductByCode(codeToSend);

    if (product != null) {
      addToCartFromSearch(product, cartProvider);
    } else {
      onShowMessage?.call("Barang tidak ditemukan!", Colors.red);
    }
  }

  Future<String?> processCheckout(CartProvider cart) async {
    if (withStruk && !isPrinterConnected) {
      onShowMessage?.call(
        "Printer belum konek! Matikan opsi struk atau hubungkan.",
        Colors.orange,
      );
      return null;
    }

    String? invoice = await _api.checkout(cart.items, cart.totalAmount);

    if (invoice != null) {
      if (withStruk) {
        await _printerService.printStruk(invoice, cart.items, cart.totalAmount);
      }

      cart.clearCart();

      return invoice;
    } else {
      onShowMessage?.call("Gagal transaksi server", Colors.red);
      return null;
    }
  }

  void initPrinter() async {
    isPrinterLoading = true;
    notifyListeners();
    bool isConnected = await _printerService.checkConnection();
    if (isConnected) devices = await _printerService.getPairedDevices();
    isPrinterLoading = false;
    notifyListeners();
  }

  Future<void> connectPrinter(BluetoothInfo device) async {
    isPrinterLoading = true;
    notifyListeners();
    bool connected = await _printerService.connect(device.macAdress);
    if (!connected) connected = await PrintBluetoothThermal.connectionStatus;
    if (connected) {
      selectedDevice = device;
      isPrinterConnected = true;
    }
    isPrinterLoading = false;
    notifyListeners();
  }

  void toggleStrukOption(bool value) {
    withStruk = value;
    notifyListeners();
  }
}
