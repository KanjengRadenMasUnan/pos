import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/product_list_controller.dart';
import '../../models/product_model.dart';
import '../../utils/currency_format.dart';
import '../../config/app_theme.dart';
import '../../widgets/shimmer_loading.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          ProductListController()..loadProducts(), // Load data saat dibuka
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          title: const Text("Daftar Stok Barang"),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          actions: [
            // Tombol Sort
            Consumer<ProductListController>(
              builder: (_, ctrl, __) => IconButton(
                icon: Icon(ctrl.isAscending ? Icons.sort_by_alpha : Icons.sort),
                color: Colors.black,
                tooltip: "Urutkan A-Z / Z-A",
                onPressed: ctrl.toggleSort,
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Search Bar
            _buildSearchBar(),

            // Filter Categories
            _buildCategoryFilter(),

            // List Produk
            Expanded(
              child: Consumer<ProductListController>(
                builder: (context, controller, child) {
                  if (controller.isLoading) {
                    return const ShimmerList();
                  }

                  if (controller.filteredProducts.isEmpty) {
                    return Center(
                      child: Text(
                        "Barang tidak ditemukan",
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    );
                  }

                  return AnimationLimiter(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(10),
                      itemCount: controller.filteredProducts.length,
                      itemBuilder: (context, index) {
                        final product = controller.filteredProducts[index];

                        return AnimationConfiguration.staggeredList(
                          position: index,
                          duration: const Duration(milliseconds: 375),
                          child: SlideAnimation(
                            verticalOffset: 50.0,
                            child: FadeInAnimation(
                              child: _ProductCard(
                                product: product,
                                onEdit: () => _showEditDialog(
                                  context,
                                  product,
                                  controller,
                                ),
                                onDelete: () => _showDeleteDialog(
                                  context,
                                  product,
                                  controller,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
      color: Colors.white,
      child: Consumer<ProductListController>(
        builder: (_, ctrl, __) => TextField(
          decoration: const InputDecoration(
            hintText: "Cari nama barang...",
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: ctrl.setSearch,
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      height: 50,
      color: Colors.white,
      child: Consumer<ProductListController>(
        builder: (_, ctrl, __) => ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          itemCount: ctrl.filterCategories.length,
          itemBuilder: (ctx, index) {
            final cat = ctrl.filterCategories[index];
            final isSelected = ctrl.selectedCategory == cat;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(cat),
                selected: isSelected,
                onSelected: (val) {
                  if (val) ctrl.setCategory(cat);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    Product product,
    ProductListController ctrl,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Barang?"),
        content: Text("Yakin ingin menghapus '${product.name}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              bool success = await ctrl.deleteProduct(product.id);
              if (success && context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text("Barang dihapus")));
              }
            },
            child: const Text("HAPUS"),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    Product product,
    ProductListController ctrl,
  ) {
    ctrl.prepareEdit(product);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Edit Produk"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: ctrl.nameEditCtrl,
                    decoration: const InputDecoration(labelText: "Nama"),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: ctrl.selectedEditCategory,
                    items: ctrl.editCategories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) =>
                        setStateDialog(() => ctrl.selectedEditCategory = v!),
                    decoration: const InputDecoration(labelText: "Kategori"),
                  ),
                  TextField(
                    controller: ctrl.priceEditCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Harga"),
                  ),
                  TextField(
                    controller: ctrl.stockEditCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Stok"),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  ctrl.disposeEditControllers();
                  Navigator.pop(context);
                },
                child: const Text("Batal"),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  bool success = await ctrl.saveEdit(product.id);
                  ctrl.disposeEditControllers();
                  if (success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Data berhasil diupdate")),
                    );
                  }
                },
                child: const Text("SIMPAN"),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Widget Kartu Produk Kecil
class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProductCard({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.seedColor.withOpacity(0.2),
          child: Text(
            product.name[0].toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          maxLines: 6,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(CurrencyFormat.convertToIdr(product.price, 0)),
            Text(
              "Stok: ${product.stock}",
              style: TextStyle(
                fontSize: 12,
                color: product.stock < 5 ? Colors.red : Colors.grey,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
