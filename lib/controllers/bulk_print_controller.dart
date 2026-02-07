import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Untuk HapticFeedback
import '../services/api_service.dart';
import '../services/pdf_service.dart';
import '../models/product_model.dart';

class BulkPrintController extends ChangeNotifier {
  // Services
  final ApiService _api = ApiService();
  final PdfService _pdfService = PdfService();

  // State Variables
  List<Product> _allProducts = [];
  List<Product> filteredProducts = [];
  bool isLoading = true;

  // Print Quantities: Key = Product ID, Value = Jumlah Cetak
  // Contoh: {101: 5, 102: 10} -> ID 101 cetak 5 lembar, ID 102 cetak 10 lembar
  Map<int, int> printQuantities = {};

  // Data Loading
  void loadProducts() async {
    isLoading = true;
    notifyListeners();

    _allProducts = await _api.getAllProducts();
    filteredProducts = _allProducts;

    isLoading = false;
    notifyListeners();
  }

  // Search Functionality
  void search(String query) {
    if (query.isEmpty) {
      filteredProducts = _allProducts;
    } else {
      filteredProducts = _allProducts.where((product) {
        return product.name.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
    notifyListeners();
  }

  // Quantity Management
  void incrementQty(int productId) {
    HapticFeedback.lightImpact();
    int current = printQuantities[productId] ?? 0;
    printQuantities[productId] = current + 1;
    notifyListeners();
  }

  void decrementQty(int productId) {
    int current = printQuantities[productId] ?? 0;
    if (current > 0) {
      HapticFeedback.lightImpact();
      printQuantities[productId] = current - 1;
      notifyListeners();
    }
  }

  // Calculations
  int getTotalStickers() {
    int total = 0;
    printQuantities.forEach((key, value) {
      total += value;
    });
    return total;
  }

  // Print Execution
  Future<void> printSelected(BuildContext context) async {
    final total = getTotalStickers();
    if (total == 0) return;

    isLoading = true;
    notifyListeners();

    try {
      final itemsToPrint = _prepareItemsForPrinting();

      if (itemsToPrint.isEmpty) {
        throw Exception("List kosong.");
      }

      await _pdfService.printBulkLabels(itemsToPrint);
    } catch (error) {
      _showPrintError(context, error);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<Product> _prepareItemsForPrinting() {
    final List<Product> itemsToPrint = [];

    printQuantities.forEach((productId, quantity) {
      if (quantity > 0) {
        try {
          final product = _allProducts.firstWhere(
            (element) => element.id == productId,
          );

          // Tambahkan produk sebanyak quantity yang diminta
          for (int i = 0; i < quantity; i++) {
            itemsToPrint.add(product);
          }
        } catch (error) {
          print("Skip: ID $productId tidak ditemukan.");
        }
      }
    });

    return itemsToPrint;
  }

  void _showPrintError(BuildContext context, Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Gagal: $error"), backgroundColor: Colors.red),
    );
  }
}
