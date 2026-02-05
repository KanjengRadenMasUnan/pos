import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product_model.dart';
import '../services/sound_service.dart';

class AddProductController extends ChangeNotifier {
  final ApiService _api = ApiService();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController codeController = TextEditingController();

  bool isLoading = false;
  String? get scannedBarcode =>
      codeController.text.trim().isEmpty ? null : codeController.text.trim();
  String selectedCategory = "Umum";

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

  void setCategory(String? newVal) {
    if (newVal != null) {
      selectedCategory = newVal;
      notifyListeners();
    }
  }

  Future<Product?> saveProduct(BuildContext context) async {
    if (nameController.text.isEmpty || priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Nama dan Harga wajib diisi!"),
          backgroundColor: Colors.red,
        ),
      );
      return null;
    }

    isLoading = true;
    notifyListeners();

    try {
      int harga = int.parse(priceController.text.replaceAll('.', ''));
      int stok = stockController.text.isEmpty
          ? 0
          : int.parse(stockController.text.replaceAll('.', ''));

      String? kodeKirim = codeController.text.trim().isEmpty
          ? null
          : codeController.text.trim();

      Product? result = await _api.addProduct(
        nameController.text,
        harga,
        stok,
        selectedCategory,
        code: kodeKirim, // <--- Kuncinya di sini
      );

      isLoading = false;
      notifyListeners();

      if (result != null) {
        _clearForm();
        return result;
      }
      return null;
    } catch (e) {
      isLoading = false;
      notifyListeners();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal: ${e.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
      return null;
    }
  }

  void fillFormFromExisting(Product product) {
    nameController.text = product.name;
    priceController.text = product.price.toString();
    stockController.text = product.stock.toString();
    codeController.text = product.code;

    String incoming = product.category.trim().toLowerCase();
    try {
      selectedCategory = categories.firstWhere(
        (cat) =>
            cat.toLowerCase() == incoming ||
            incoming.contains(cat.toLowerCase()),
      );
    } catch (_) {
      selectedCategory = "Umum";
    }

    notifyListeners();
  }

  void setScannedCode(String code) {
    codeController.text = code;
    SoundService.playBeep();
    notifyListeners();
  }

  void resetScan() {
    codeController.clear();
    notifyListeners();
  }

  void _clearForm() {
    nameController.clear();
    priceController.clear();
    stockController.clear();
    codeController.clear();
    codeController.clear();
    selectedCategory = "Umum";
    notifyListeners();
  }

  Future<List<Product>> searchProducts(String query) =>
      _api.searchProducts(query);

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    codeController.dispose();
    super.dispose();
  }
}
