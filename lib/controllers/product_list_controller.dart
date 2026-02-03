import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Untuk HapticFeedback
import '../services/api_service.dart';
import '../models/product_model.dart';
import '../utils/currency_format.dart'; // Pastikan utils ada

class ProductListController extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<Product> _allProducts = []; // Data mentah dari API
  List<Product> filteredProducts = []; // Data yang ditampilkan di UI

  bool isLoading = true;
  bool isAscending = true;
  String searchQuery = "";
  String selectedCategory = "Semua";

  // List Kategori untuk Filter
  final List<String> filterCategories = [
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

  // List Kategori untuk Edit (Tanpa 'Semua')
  final List<String> editCategories = [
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

  // --- Logic ---

  void loadProducts() async {
    isLoading = true;
    notifyListeners();

    _allProducts = await _api.getAllProducts();

    // Reset filter saat load ulang
    _runFilter();

    isLoading = false;
    notifyListeners();
  }

  void setSearch(String query) {
    searchQuery = query;
    _runFilter();
  }

  void setCategory(String category) {
    selectedCategory = category;
    _runFilter();
  }

  void toggleSort() {
    isAscending = !isAscending;
    _runFilter();
  }

  void _runFilter() {
    // 1. Filter
    filteredProducts = _allProducts.where((p) {
      bool matchName = p.name.toLowerCase().contains(searchQuery.toLowerCase());
      bool matchCategory =
          selectedCategory == "Semua" || p.category == selectedCategory;
      return matchName && matchCategory;
    }).toList();

    filteredProducts.sort((a, b) {
      return isAscending
          ? a.name.toLowerCase().compareTo(b.name.toLowerCase())
          : b.name.toLowerCase().compareTo(a.name.toLowerCase());
    });

    notifyListeners();
  }

  Future<bool> updateProduct(
    int id,
    String name,
    int price,
    int stock,
    String category,
  ) async {
    bool success = await _api.updateProduct(id, name, price, stock, category);
    if (success) {
      loadProducts();
    }
    return success;
  }

  Future<bool> deleteProduct(int id) async {
    HapticFeedback.lightImpact(); // Efek getar
    bool success = await _api.deleteProduct(id);
    if (success) {
      loadProducts();
    }
    return success;
  }
}
