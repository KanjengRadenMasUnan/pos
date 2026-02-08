import 'package:flutter/material.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../services/api_service.dart';
import '../services/printer_service.dart';
import '../services/security_service.dart';
import '../services/sound_service.dart';

class CashierController extends ChangeNotifier {
  final ApiService _api = ApiService();
  final PrinterService _printerService = PrinterService();

  Function(String message, Color color)? onShowMessage;

  List<Product> _allProducts = [];
  List<Product> _searchResults = [];

  List<BluetoothInfo> devices = [];
  BluetoothInfo? selectedDevice;

  bool isPrinterConnected = false;
  bool isPrinterLoading = false;
  bool withStruk = true;

  List<Product> get allProducts => _allProducts;
  List<Product> get searchResults => _searchResults;

  Future<void> fetchProductList() async {
    try {
      _allProducts = await _api.getAllProducts();
      notifyListeners();
    } catch (error) {
      print('Error load produk: $error');
    }
  }

  void searchProducts(String query) {
    if (query.isEmpty) {
      _searchResults = [];
    } else {
      _searchResults = _allProducts
          .where(
            (product) =>
                product.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }

    notifyListeners();
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  void addToCartFromSearch(Product product, CartProvider cart) {
    final currentQty = _getCurrentQuantityInCart(product.id, cart);

    if (currentQty < product.stock) {
      cart.addToCart(product);
      _showSuccessMessage('✅ ${product.name} (+1)');
    } else {
      _showWarningMessage('Stok tidak cukup!');
    }
  }

  int _getCurrentQuantityInCart(int productId, CartProvider cart) {
    final index = cart.items.indexWhere((item) => item.product.id == productId);
    return index != -1 ? cart.items[index].qty : 0;
  }

  Future<void> handleScannedCode(
    String rawCode,
    CartProvider cartProvider,
  ) async {
    SoundService.playBeep();

    final codeToSend = _processRawBarcode(rawCode);
    final localProduct = _findLocalProduct(codeToSend);

    if (localProduct != null) {
      addToCartFromSearch(localProduct, cartProvider);
      return;
    }

    await _searchProductFromApi(codeToSend, cartProvider);
  }

  String _processRawBarcode(String rawCode) {
    try {
      if (rawCode.length > 15 || rawCode.contains('=')) {
        final decrypted = SecurityService.decryptData(rawCode);
        return decrypted.isNotEmpty ? decrypted : rawCode;
      }
    } catch (error) {
      print('Error decrypting barcode: $error');
    }

    return rawCode;
  }

  Product? _findLocalProduct(String code) {
    try {
      return _allProducts.firstWhere((product) => product.code == code);
    } catch (_) {
      return null;
    }
  }

  Future<void> _searchProductFromApi(
    String code,
    CartProvider cartProvider,
  ) async {
    _showInfoMessage('Mencari barang...');

    final product = await _api.getProductByCode(code);

    if (product != null) {
      addToCartFromSearch(product, cartProvider);
    } else {
      _showErrorMessage('Barang tidak ditemukan!');
    }
  }

  Future<String?> processCheckout(CartProvider cart) async {
    if (withStruk && !isPrinterConnected) {
      _showWarningMessage(
        'Printer belum konek! Matikan opsi struk atau hubungkan.',
      );
      return null;
    }

    final invoice = await _api.checkout(cart.items, cart.totalAmount);

    if (invoice != null) {
      await _handleSuccessfulCheckout(invoice, cart);
      return invoice;
    }

    _showErrorMessage('Gagal transaksi server');
    return null;
  }

  Future<void> _handleSuccessfulCheckout(
    String invoice,
    CartProvider cart,
  ) async {
    if (withStruk) {
      await _printerService.printStruk(invoice, cart.items, cart.totalAmount);
    }

    cart.clearCart();
  }

  void initPrinter() async {
    isPrinterLoading = true;
    notifyListeners();

    final isConnected = await _printerService.checkConnection();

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
    if (!connected) {
      connected = await PrintBluetoothThermal.connectionStatus;
    }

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

  void _showSuccessMessage(String message) {
    onShowMessage?.call(message, Colors.green);
  }

  void _showWarningMessage(String message) {
    onShowMessage?.call(message, Colors.orange);
  }

  void _showErrorMessage(String message) {
    onShowMessage?.call(message, Colors.red);
  }

  void _showInfoMessage(String message) {
    onShowMessage?.call(message, Colors.blue);
  }
}
