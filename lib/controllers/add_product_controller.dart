import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product_model.dart';
import '../services/sound_service.dart';

class AddProductController extends ChangeNotifier {
  final ApiService _api = ApiService();

  // --- 1. Form Controllers ---
  // Kita simpan di sini agar UI bersih
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController stockController = TextEditingController();

  // --- 2. State Variables ---
  bool isLoading = false;
  String? scannedBarcode;
  String selectedCategory = "Umum";

  final List<String> categories = [
    "Umum",
    "Kabel Data",
    "PowerBank",
    "Memory",
    "Charger Set",
    "Batok",
    "Headset / Tws",
    "Softcase / Casing",
    "Kartu Perdana",
    "Tempered Glass",
  ];

  // --- 3. Actions / Logic ---

  void setCategory(String? newVal) {
    if (newVal != null) {
      selectedCategory = newVal;
      notifyListeners();
    }
  }

  void setScannedCode(String code) {
    scannedBarcode = code;
    SoundService.playBeep(); // Efek suara tetap dipanggil di sini
    notifyListeners();
  }

  void resetScan() {
    scannedBarcode = null;
    notifyListeners();
  }

  void fillFormFromExisting(Product product) {
    nameController.text = product.name;
    priceController.text = product.price.toString();
    stockController.text = product.stock.toString();

    // Cek apakah kategori lama ada di list kita
    if (categories.contains(product.category)) {
      selectedCategory = product.category;
    } else {
      selectedCategory = "Umum";
    }
    notifyListeners();
  }

  Future<List<Product>> searchProducts(String query) {
    return _api.searchProducts(query);
  }

  // Logic Simpan Data Utama
  Future<Product?> saveProduct(BuildContext context) async {
    // A. Validasi
    if (nameController.text.isEmpty || priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Nama dan Harga wajib diisi!"),
          backgroundColor: Colors.red,
        ),
      );
      return null;
    }

    // B. Loading Start
    isLoading = true;
    notifyListeners();

    try {
      // C. Formatting (Hilangkan titik ribuan jika ada)
      int harga = int.parse(priceController.text.replaceAll('.', ''));
      int stok = stockController.text.isEmpty
          ? 0
          : int.parse(stockController.text.replaceAll('.', ''));

      // D. Panggil API
      Product? result = await _api.addProduct(
        nameController.text,
        harga,
        stok,
        selectedCategory,
        code: scannedBarcode,
      );

      // E. Loading Stop
      isLoading = false;
      notifyListeners();

      if (result != null) {
        _clearForm(); // Bersihkan form jika sukses
        return result; // Kembalikan objek produk untuk ditampilkan di Popup QR
      }
      return null;
    } catch (e) {
      isLoading = false;
      notifyListeners();

      String err = e.toString().replaceAll("Exception: ", "");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal: $err"), backgroundColor: Colors.red),
      );
      return null;
    }
  }

  void _clearForm() {
    nameController.clear();
    priceController.clear();
    stockController.clear();
    scannedBarcode = null;
    notifyListeners();
  }

  // Penting: Hapus controller dari memori saat halaman ditutup
  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    super.dispose();
  }
}
