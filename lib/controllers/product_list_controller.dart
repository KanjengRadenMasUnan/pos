import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product_model.dart';

class ProductListController extends ChangeNotifier {
  final ApiService _api = ApiService();

  late TextEditingController nameEditCtrl;
  late TextEditingController priceEditCtrl;
  late TextEditingController stockEditCtrl;
  String selectedEditCategory = "Umum";

  List<Product> _allProducts = [];
  List<Product> filteredProducts = [];
  bool isLoading = true;
  bool isAscending = true;
  String searchQuery = "";
  String selectedCategory = "Semua";

  // List Categories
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
  final List<String> filterCategories = [
    "Semua",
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

  void loadProducts() async {
    isLoading = true;
    notifyListeners();
    _allProducts = await _api.getAllProducts();
    _runFilter();
    isLoading = false;
    notifyListeners();
  }

  // LOGIC EDIT
  void prepareEdit(Product product) {
    nameEditCtrl = TextEditingController(text: product.name);
    priceEditCtrl = TextEditingController(text: product.price.toString());
    stockEditCtrl = TextEditingController(text: product.stock.toString());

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
      int price = int.parse(priceEditCtrl.text.replaceAll('.', ''));
      int stock = int.parse(stockEditCtrl.text.replaceAll('.', ''));
      bool success = await _api.updateProduct(
        id,
        nameEditCtrl.text,
        price,
        stock,
        selectedEditCategory,
      );
      if (success) loadProducts();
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
    filteredProducts = _allProducts.where((p) {
      bool matchName = p.name.toLowerCase().contains(searchQuery.toLowerCase());
      bool matchCategory = true;

      if (selectedCategory != "Semua") {
        // Logika "Mirip" (Contains) agar data lama "Headset / Tws" tetap muncul di filter "Headset"
        matchCategory = p.category.toLowerCase().contains(
          selectedCategory.toLowerCase(),
        );
      }

      return matchName && matchCategory;
    }).toList();

    filteredProducts.sort(
      (a, b) => isAscending
          ? a.name.toLowerCase().compareTo(b.name.toLowerCase())
          : b.name.toLowerCase().compareTo(a.name.toLowerCase()),
    );

    notifyListeners();
  }

  Future<bool> deleteProduct(int id) async {
    bool success = await _api.deleteProduct(id);
    if (success) loadProducts();
    return success;
  }
}
