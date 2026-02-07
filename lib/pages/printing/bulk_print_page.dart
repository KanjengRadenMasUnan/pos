import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../controllers/bulk_print_controller.dart';
import '../../config/app_theme.dart';

class BulkPrintPage extends StatelessWidget {
  const BulkPrintPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BulkPrintController()..loadProducts(),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: _buildAppBar(),
        body: Column(
          children: [_buildSearchBar(), _buildProductList(), _buildBottomBar()],
        ),
      ),
    );
  }

  // AppBar Builder
  AppBar _buildAppBar() {
    return AppBar(
      title: const Text("Cetak Label Massal"),
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
    );
  }

  // Search Bar Builder
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Consumer<BulkPrintController>(
        builder: (context, controller, child) {
          return TextField(
            decoration: const InputDecoration(
              hintText: "Cari barang...",
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: controller.search,
          );
        },
      ),
    );
  }

  // Product List Builder
  Widget _buildProductList() {
    return Expanded(
      child: Consumer<BulkPrintController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return _buildLoadingIndicator();
          }

          if (controller.filteredProducts.isEmpty) {
            return _buildEmptyState();
          }

          return _buildProductsListView(controller);
        },
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory, size: 50, color: Colors.grey[300]),
          const SizedBox(height: 10),
          Text("Tidak ada produk", style: TextStyle(color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildProductsListView(BulkPrintController controller) {
    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: controller.filteredProducts.length,
      itemBuilder: (context, index) {
        final product = controller.filteredProducts[index];
        return _ProductListItem(product: product);
      },
    );
  }

  // Bottom Bar Builder
  Widget _buildBottomBar() {
    return Consumer<BulkPrintController>(
      builder: (context, controller, child) {
        final total = controller.getTotalStickers();

        return Container(
          padding: const EdgeInsets.all(20),
          color: Colors.white,
          child: Row(
            children: [
              _buildTotalInfo(total),
              _buildPrintButton(context, controller, total),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTotalInfo(int total) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Total Label:", style: TextStyle(color: Colors.grey)),
          Text(
            "$total Lembar",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrintButton(
    BuildContext context,
    BulkPrintController controller,
    int total,
  ) {
    return ElevatedButton.icon(
      icon: const Icon(Icons.print),
      label: const Text("CETAK PDF"),
      onPressed: total > 0 ? () => controller.printSelected(context) : null,
    );
  }
}

// Product List Item Widget
class _ProductListItem extends StatelessWidget {
  final Product product;

  const _ProductListItem({required this.product});

  @override
  Widget build(BuildContext context) {
    return Consumer<BulkPrintController>(
      builder: (context, controller, child) {
        final quantity = controller.printQuantities[product.id] ?? 0;
        final isSelected = quantity > 0;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(color: Colors.green, width: 2)
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _buildQRCodeIcon(isSelected),
                const SizedBox(width: 15),
                _buildProductInfo(),
                _buildQuantityControls(controller),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQRCodeIcon(bool isSelected) {
    return Icon(
      Icons.qr_code,
      size: 40,
      color: isSelected ? Colors.green : Colors.grey,
    );
  }

  Widget _buildProductInfo() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            "Stok: ${product.stock}",
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityControls(BulkPrintController controller) {
    final quantity = controller.printQuantities[product.id] ?? 0;

    return Row(
      children: [
        _buildQuantityButton(
          icon: Icons.remove,
          onPressed: () => controller.decrementQty(product.id),
        ),
        Container(
          constraints: const BoxConstraints(minWidth: 30),
          alignment: Alignment.center,
          child: Text(
            "$quantity",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        _buildQuantityButton(
          icon: Icons.add,
          onPressed: () => controller.incrementQty(product.id),
        ),
      ],
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return IconButton(icon: Icon(icon), onPressed: onPressed);
  }
}
