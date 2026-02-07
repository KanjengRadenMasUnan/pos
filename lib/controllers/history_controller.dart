import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/transaction_model.dart';

class HistoryController extends ChangeNotifier {
  // Services
  final ApiService _api = ApiService();

  // State Variables
  List<TransactionModel> transactions = [];
  bool isLoading = true;
  DateTimeRange? selectedDateRange;

  // Data Loading
  void loadHistory() async {
    isLoading = true;
    notifyListeners();

    transactions = await _api.getTransactionHistory(
      startDate: selectedDateRange?.start,
      endDate: selectedDateRange?.end,
    );

    isLoading = false;
    notifyListeners();
  }

  // Filter Operations
  void applyDateFilter(DateTimeRange range) {
    selectedDateRange = range;
    loadHistory(); // Panggil API ulang
  }

  void resetFilter() {
    selectedDateRange = null;
    loadHistory();
  }

  // UI Helpers
  String get filterStatusText {
    if (selectedDateRange == null) {
      return "Menampilkan 50 Transaksi Terakhir";
    }

    final start = _formatDate(selectedDateRange!.start);
    final end = _formatDate(selectedDateRange!.end);

    return "Filter: $start - $end";
  }

  // Private Helper Methods
  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}";
  }
}
