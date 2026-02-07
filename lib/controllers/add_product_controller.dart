import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product_model.dart';
import '../services/sound_service.dart';

class AddProductController extends ChangeNotifier {
  final ApiService _api = ApiService();

  // Text Editing Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController codeController = TextEditingController();

  // State Variables
  bool isLoading = false;
  String selectedCategory = "Umum";

  // Categories List
  final List<String> categories = [
    "Umum",
    "Kabel Data",
    "Powerbank",
    "Memory",
    "Charger",
    "Batok",
    "Headset",
    "Casing",
    "Kartu Perdana",
    "Tempered Glass",
    "Voucher",
    "Service",
  ];

  // Computed Properties
  String? get scannedBarcode =>
      codeController.text.trim().isEmpty ? null : codeController.text.trim();

  // Category Management
  void setCategory(String? newVal) {
    if (newVal != null) {
      selectedCategory = newVal;
      notifyListeners();
    }
  }

  // Product Operations
  Future<Product?> saveProduct(BuildContext context) async {
    if (nameController.text.isEmpty || priceController.text.isEmpty) {
      _showValidationError(context);
      return null;
    }

    isLoading = true;
    notifyListeners();

    try {
      final product = await _createAndSendProduct();

      isLoading = false;
      notifyListeners();

      if (product != null) {
        _clearForm();
        return product;
      }
      return null;
    } catch (e) {
      _handleError(context, e);
      return null;
    }
  }

  Future<Product?> _createAndSendProduct() async {
    final harga = int.parse(priceController.text.replaceAll('.', ''));
    final stok = stockController.text.isEmpty
        ? 0
        : int.parse(stockController.text.replaceAll('.', ''));

    final kodeKirim = codeController.text.trim().isEmpty
        ? null
        : codeController.text.trim();

    return await _api.addProduct(
      nameController.text,
      harga,
      stok,
      selectedCategory,
      code: kodeKirim,
    );
  }

  // Form Operations
  void fillFormFromExisting(Product product) {
    nameController.text = product.name;
    priceController.text = product.price.toString();
    stockController.text = product.stock.toString();
    codeController.text = product.code;

    _setCategoryFromProduct(product);
    notifyListeners();
  }

  void _setCategoryFromProduct(Product product) {
    final incoming = product.category.trim().toLowerCase();

    try {
      selectedCategory = categories.firstWhere(
        (cat) =>
            cat.toLowerCase() == incoming ||
            incoming.contains(cat.toLowerCase()),
      );
    } catch (_) {
      selectedCategory = "Umum";
    }
  }

  // Barcode Operations
  void setScannedCode(String code) {
    codeController.text = code;
    SoundService.playBeep();
    notifyListeners();
  }

  void resetScan() {
    codeController.clear();
    notifyListeners();
  }

  // Form Management
  void _clearForm() {
    nameController.clear();
    priceController.clear();
    stockController.clear();
    codeController.clear();
    selectedCategory = "Umum";
    notifyListeners();
  }

  // Search Functionality
  Future<List<Product>> searchProducts(String query) =>
      _api.searchProducts(query);

  // Error Handling
  void _showValidationError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Nama dan Harga wajib diisi!"),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _handleError(BuildContext context, Object error) {
    isLoading = false;
    notifyListeners();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Gagal: ${error.toString()}"),
        backgroundColor: Colors.red,
      ),
    );
  }

  // Cleanup
  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    codeController.dispose();
    super.dispose();
  }
}
