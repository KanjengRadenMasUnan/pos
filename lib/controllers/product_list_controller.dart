import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/api_service.dart';

class ProductListController extends ChangeNotifier {
  final ApiService _api = ApiService();

  late TextEditingController nameEditCtrl;
  late TextEditingController priceEditCtrl;
  late TextEditingController stockEditCtrl;

  String selectedEditCategory = 'Umum';

  List<Product> _allProducts = [];
  List<Product> products = [];

  bool isLoading = true;
  String searchQuery = '';
  String selectedCategory = 'Semua';
  String _currentSort = 'name_asc';

  final List<String> editCategories = [
    'Umum',
    'Kabel Data',
    'Powerbank',
    'Memory',
    'Charger',
    'Batok',
    'Headset',
    'Casing',
    'Kartu Perdana',
    'Tempered Glass',
    'Voucher',
    'Service',
  ];

  List<String> get filterCategories => ['Semua', ...editCategories];
  String get currentSort => _currentSort;

  Future<void> fetchProducts() async {
    isLoading = true;
    notifyListeners();

    try {
      _allProducts = await _api.getAllProducts();
      _applyFilters();
    } catch (error) {
      print('Error loading products: $error');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void loadProducts() {
    fetchProducts();
  }

  void setSearch(String query) {
    searchQuery = query;
    _applyFilters();
  }

  void setCategory(String category) {
    selectedCategory = category;
    _applyFilters();
  }

  void sortProducts(String sortType) {
    _currentSort = sortType;
    _applyFilters();
  }

  void searchProduct(String query) {
    setSearch(query);
  }

  void _applyFilters() {
    final filteredProducts = _filterProducts();
    final sortedProducts = _sortProducts(filteredProducts);

    products = sortedProducts;
    notifyListeners();
  }

  List<Product> _filterProducts() {
    return _allProducts.where((product) {
      final matchesName = product.name.toLowerCase().contains(
        searchQuery.toLowerCase(),
      );

      final matchesCategory =
          selectedCategory == 'Semua' ||
          product.category.toLowerCase().contains(
            selectedCategory.toLowerCase(),
          );

      return matchesName && matchesCategory;
    }).toList();
  }

  List<Product> _sortProducts(List<Product> productsToSort) {
    switch (_currentSort) {
      case 'name_asc':
        productsToSort.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
      case 'name_desc':
        productsToSort.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
        break;
      case 'price_asc':
        productsToSort.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        productsToSort.sort((a, b) => b.price.compareTo(a.price));
        break;
    }

    return productsToSort;
  }

  Future<bool> deleteProduct(int id) async {
    try {
      final success = await _api.deleteProduct(id);

      if (success) {
        _allProducts.removeWhere((product) => product.id == id);
        _applyFilters();
      }

      return success;
    } catch (error) {
      print('Error deleting product: $error');
      return false;
    }
  }

  void prepareEdit(Product product) {
    nameEditCtrl = TextEditingController(text: product.name);
    priceEditCtrl = TextEditingController(text: product.price.toString());
    stockEditCtrl = TextEditingController(text: product.stock.toString());

    final incomingCategory = (product.category ?? 'Umum').trim().toLowerCase();

    selectedEditCategory = editCategories.firstWhere(
      (category) => category.toLowerCase() == incomingCategory,
      orElse: () => 'Umum',
    );
  }

  Future<bool> saveEdit(int id) async {
    try {
      final price = _parseNumber(priceEditCtrl.text);
      final stock = _parseNumber(stockEditCtrl.text);

      final success = await _api.updateProduct(
        id,
        nameEditCtrl.text,
        price,
        stock,
        selectedEditCategory,
      );

      if (success) {
        await fetchProducts();
      }

      return success;
    } catch (error) {
      print('Error saving edit: $error');
      return false;
    }
  }

  int _parseNumber(String text) {
    return int.parse(text.replaceAll('.', '').replaceAll(',', ''));
  }

  void disposeEditControllers() {
    nameEditCtrl.dispose();
    priceEditCtrl.dispose();
    stockEditCtrl.dispose();
  }
}
