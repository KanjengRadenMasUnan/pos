import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product_model.dart';

class ProductListController extends ChangeNotifier {
  final ApiService _api = ApiService();

  // --- CONTROLLER FORM EDIT ---
  late TextEditingController nameEditCtrl;
  late TextEditingController priceEditCtrl;
  late TextEditingController stockEditCtrl;
  String selectedEditCategory = "Umum";

  // --- DATA ---
  List<Product> _allProducts = []; // Data Master (Jangan diubah)
  List<Product> products = []; // <--- INI KUNCINYA (Harus 'products')

  // --- STATE ---
  bool isLoading = true;
  String searchQuery = "";
  String selectedCategory = "Semua";
  String _currentSort = "name_asc";

  // --- KATEGORI ---
  final List<String> editCategories = [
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

  List<String> get filterCategories => ["Semua", ...editCategories];
  String get currentSort => _currentSort;

  // --- 1. LOAD DATA ---
  Future<void> fetchProducts() async {
    isLoading = true;
    notifyListeners();

    try {
      _allProducts = await _api.getAllProducts();
      _runFilter(); // Jalankan filter awal
    } catch (e) {
      print("Error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Alias (jika UI panggil ini)
  void loadProducts() => fetchProducts();

  // --- 2. LOGIKA UTAMA ---
  void _runFilter() {
    // A. FILTERING
    List<Product> temp = _allProducts.where((p) {
      bool matchName = p.name.toLowerCase().contains(searchQuery.toLowerCase());
      bool matchCategory = true;
      if (selectedCategory != "Semua") {
        matchCategory = p.category.toLowerCase().contains(
          selectedCategory.toLowerCase(),
        );
      }
      return matchName && matchCategory;
    }).toList();

    // B. SORTING
    switch (_currentSort) {
      case 'name_asc':
        temp.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
      case 'name_desc':
        temp.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
        break;
      case 'price_asc':
        temp.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        temp.sort((a, b) => b.price.compareTo(a.price));
        break;
    }

    products = temp; // Simpan ke variabel 'products'
    notifyListeners();
  }

  // --- 3. INTERAKSI UI ---
  void setSearch(String query) {
    searchQuery = query;
    _runFilter();
  }

  void setCategory(String category) {
    selectedCategory = category;
    _runFilter();
  }

  void sortProducts(String sortType) {
    _currentSort = sortType;
    _runFilter();
  }

  void searchProduct(String query) => setSearch(query);

  Future<bool> deleteProduct(int id) async {
    try {
      bool success = await _api.deleteProduct(id);
      if (success) {
        // Hapus dari data master agar UI langsung sinkron
        _allProducts.removeWhere((p) => p.id == id);
        _runFilter(); // Jalankan ulang filter untuk update list 'products'
        return true;
      }
      return false;
    } catch (e) {
      print("Error delete: $e");
      return false;
    }
  }

  void prepareEdit(Product product) {
    nameEditCtrl = TextEditingController(text: product.name);
    priceEditCtrl = TextEditingController(text: product.price.toString());
    stockEditCtrl = TextEditingController(text: product.stock.toString());

    // Cari kategori yang cocok
    String incoming = product.category.trim().toLowerCase();
    try {
      selectedEditCategory = editCategories.firstWhere(
        (c) =>
            c.toLowerCase() == incoming || incoming.contains(c.toLowerCase()),
      );
    } catch (_) {
      selectedEditCategory = "Umum";
    }
  }

  Future<bool> saveEdit(int id) async {
    try {
      int price = int.parse(
        priceEditCtrl.text.replaceAll('.', '').replaceAll(',', ''),
      );
      int stock = int.parse(
        stockEditCtrl.text.replaceAll('.', '').replaceAll(',', ''),
      );

      bool success = await _api.updateProduct(
        id,
        nameEditCtrl.text,
        price,
        stock,
        selectedEditCategory,
      );

      if (success) fetchProducts();
      return success;
    } catch (e) {
      return false;
    }
  }

  void disposeEditControllers() {
    nameEditCtrl.dispose();
    priceEditCtrl.dispose();
    stockEditCtrl.dispose();
  }
}
