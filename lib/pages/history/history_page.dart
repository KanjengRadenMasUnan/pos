import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/history_controller.dart';
import '../../config/app_theme.dart';
import '../../utils/currency_format.dart';
import '../../widgets/empty_data.dart';
import '../../models/transaction_model.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HistoryController()..loadHistory(),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: _buildAppBar(),
        body: const _HistoryBody(),
      ),
    );
  }

  // AppBar Builder
  AppBar _buildAppBar() {
    return AppBar(
      title: const Text("Riwayat Transaksi"),
      backgroundColor: AppTheme.primaryColor,
      foregroundColor: Colors.white,
      actions: [
        // Tombol Refresh di Pojok Kanan Atas
        Consumer<HistoryController>(
          builder: (context, controller, _) => IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.loadHistory(),
          ),
        ),
      ],
    );
  }
}

// Main Body Widget
class _HistoryBody extends StatelessWidget {
  const _HistoryBody();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _FilterHeader(),
        Expanded(child: _buildTransactionList()),
      ],
    );
  }

  Widget _buildTransactionList() {
    return Consumer<HistoryController>(
      builder: (context, controller, _) {
        if (controller.isLoading) {
          return _buildLoadingState();
        }

        if (controller.transactions.isEmpty) {
          return _buildEmptyState();
        }

        return _buildTransactionListView(controller);
      },
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildEmptyState() {
    return const EmptyData(
      message: "Tidak ada transaksi pada periode ini",
      icon: Icons.date_range_outlined,
    );
  }

  Widget _buildTransactionListView(HistoryController controller) {
    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: controller.transactions.length,
      itemBuilder: (context, index) {
        final transaction = controller.transactions[index];
        return _TransactionCard(transaction: transaction);
      },
    );
  }
}

// Filter Header Widget
class _FilterHeader extends StatelessWidget {
  const _FilterHeader();

  @override
  Widget build(BuildContext context) {
    return Consumer<HistoryController>(
      builder: (context, controller, _) {
        return Container(
          padding: const EdgeInsets.all(15),
          decoration: _buildHeaderDecoration(),
          child: Row(
            children: [
              _buildFilterInfo(controller),
              if (controller.selectedDateRange != null)
                _buildResetButton(controller),
              _buildDatePickerButton(context, controller),
            ],
          ),
        );
      },
    );
  }

  BoxDecoration _buildHeaderDecoration() {
    return BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.1),
          spreadRadius: 1,
          blurRadius: 5,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  Widget _buildFilterInfo(HistoryController controller) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Periode Laporan",
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          Text(
            controller.filterStatusText,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildResetButton(HistoryController controller) {
    return IconButton(
      icon: const Icon(Icons.close, color: Colors.red),
      tooltip: "Reset Filter",
      onPressed: controller.resetFilter,
    );
  }

  Widget _buildDatePickerButton(
    BuildContext context,
    HistoryController controller,
  ) {
    return ElevatedButton.icon(
      onPressed: () => _showDatePicker(context, controller),
      icon: const Icon(Icons.calendar_month, size: 18),
      label: const Text("Pilih Tanggal"),
      style: _buildDatePickerButtonStyle(),
    );
  }

  ButtonStyle _buildDatePickerButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: AppTheme.primaryColor,
      foregroundColor: Colors.white,
      textStyle: const TextStyle(fontSize: 12),
      padding: const EdgeInsets.symmetric(horizontal: 15),
    );
  }
}

// Date Picker Helper
Future<void> _showDatePicker(
  BuildContext context,
  HistoryController controller,
) async {
  final DateTimeRange? pickedRange = await showDateRangePicker(
    context: context,
    firstDate: DateTime(2020),
    lastDate: DateTime.now(),
    builder: (context, child) {
      return Theme(
        data: ThemeData.light().copyWith(
          primaryColor: AppTheme.primaryColor,
          colorScheme: ColorScheme.light(primary: AppTheme.primaryColor),
        ),
        child: child!,
      );
    },
  );

  if (pickedRange != null) {
    controller.applyDateFilter(pickedRange);
  }
}

// Transaction Card Widget
class _TransactionCard extends StatelessWidget {
  final TransactionModel transaction;
  const _TransactionCard({required this.transaction});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: () => _showTransactionDetail(context, transaction),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        leading: _buildTransactionIcon(),
        title: _buildTransactionTitle(),
        subtitle: _buildTransactionSubtitle(),
        trailing: _buildTransactionAmount(),
      ),
    );
  }

  Widget _buildTransactionIcon() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.seedColor.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.receipt, color: AppTheme.primaryColor),
    );
  }

  Widget _buildTransactionTitle() {
    return Text(
      transaction.invoiceNumber,
      style: const TextStyle(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildTransactionSubtitle() {
    return Text(
      transaction.createdAt,
      style: TextStyle(color: Colors.grey[600], fontSize: 12),
    );
  }

  Widget _buildTransactionAmount() {
    return Text(
      CurrencyFormat.convertToIdr(transaction.totalAmount, 0),
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 16,
        color: Colors.green,
      ),
    );
  }
}

// Transaction Detail Dialog
void _showTransactionDetail(
  BuildContext context,
  TransactionModel transaction,
) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: _buildDialogTitle(transaction),
        content: _buildDialogContent(transaction),
        actions: _buildDialogActions(context),
      );
    },
  );
}

Widget _buildDialogTitle(TransactionModel transaction) {
  return Column(
    children: [
      const Text(
        "Detail Transaksi",
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 5),
      Text(
        transaction.invoiceNumber,
        style: const TextStyle(fontSize: 14, color: Colors.grey),
      ),
    ],
  );
}

Widget _buildDialogContent(TransactionModel transaction) {
  return SizedBox(
    width: double.maxFinite,
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTransactionInfo(transaction),
          const Divider(),
          _buildItemsList(transaction),
          const Divider(),
          _buildTotalAmount(transaction),
        ],
      ),
    ),
  );
}

Widget _buildTransactionInfo(TransactionModel transaction) {
  return Column(
    children: [
      _buildDetailRow("ID Transaksi", "#${transaction.id}"),
      _buildDetailRow("Tanggal", transaction.createdAt),
    ],
  );
}

Widget _buildDetailRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    ),
  );
}

Widget _buildItemsList(TransactionModel transaction) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        "Barang yang dibeli:",
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 10),
      ...transaction.items.map(_buildItemCard).toList(),
    ],
  );
}

Widget _buildItemCard(TransactionItemModel item) {
  return Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: Colors.grey[100],
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.productName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("${item.qty} x ${CurrencyFormat.convertToIdr(item.price, 0)}"),
            Text(
              CurrencyFormat.convertToIdr(item.subtotal, 0),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Text(
          "ID Produk: ${item.productId}",
          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
        ),
      ],
    ),
  );
}

Widget _buildTotalAmount(TransactionModel transaction) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      const Text("TOTAL BAYAR", style: TextStyle(fontWeight: FontWeight.bold)),
      Text(
        CurrencyFormat.convertToIdr(transaction.totalAmount, 0),
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
          color: AppTheme.primaryColor,
        ),
      ),
    ],
  );
}

List<Widget> _buildDialogActions(BuildContext context) {
  return [
    TextButton(
      onPressed: () => Navigator.pop(context),
      child: const Text("Tutup"),
    ),
    ElevatedButton.icon(
      onPressed: () {
        // Logic cetak struk ulang bisa ditaruh sini nanti
        Navigator.pop(context);
      },
      icon: const Icon(Icons.print, size: 16),
      label: const Text("Cetak Ulang"),
    ),
  ];
}
