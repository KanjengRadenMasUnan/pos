import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/api_service.dart';

class HistoryController extends ChangeNotifier {
  final ApiService _api = ApiService();

  // --- State Variables ---
  List<TransactionModel> transactions = [];
  bool isLoading = true;
  DateTimeRange? selectedDateRange;

  // --- Getters ---
  String get filterStatusText {
    if (selectedDateRange == null) {
      return 'Menampilkan 50 Transaksi Terakhir';
    }

    final start = _formatDate(selectedDateRange!.start);
    final end = _formatDate(selectedDateRange!.end);

    return 'Filter: $start - $end';
  }

  // --- Public Methods (Data Fetching) ---

  Future<void> loadHistory() async {
    isLoading = true;
    notifyListeners();

    try {
      transactions = await _api.getTransactionHistory(
        startDate: selectedDateRange?.start,
        endDate: selectedDateRange?.end,
      );
    } catch (e) {
      debugPrint('Error loading history: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // --- Filter Management ---

  void applyDateFilter(DateTimeRange range) {
    selectedDateRange = range;
    loadHistory();
  }

  void resetFilter() {
    selectedDateRange = null;
    loadHistory();
  }

  // --- Private Helpers ---

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}';
  }
}
