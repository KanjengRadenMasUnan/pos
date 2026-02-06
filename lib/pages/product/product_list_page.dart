import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'add_product_page.dart';
import '../../config/app_constants.dart';
import '../../controllers/product_list_controller.dart';
import '../../models/product_model.dart';
import '../../utils/currency_format.dart';
import '../../config/app_theme.dart';
import '../../widgets/shimmer_loading.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});
  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  late ProductListController controller;

  @override
  void initState() {
    super.initState();
    controller = ProductListController();
    controller.fetchProducts();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: controller,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          elevation: 0,
          title: const Text(
            "Stok Barang",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          actions: [_buildSortButton(), const SizedBox(width: 10)],
        ),
        body: Column(
          children: [
            // Header: Search & Filter
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildSearchBar(),
                  _buildCategoryFilter(),
                  const SizedBox(height: 10),
                ],
              ),
            ),

            // List Produk
            Expanded(
              child: Consumer<ProductListController>(
                builder: (context, controller, child) {
                  // 1. Loading
                  if (controller.isLoading) {
                    return const Padding(
                      padding: EdgeInsets.all(15),
                      child: ShimmerList(),
                    );
                  }

                  // 2. Kosong
                  if (controller.products.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 60,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "Barang tidak ditemukan",
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    );
                  }

                  // 3. Ada Data
                  return AnimationLimiter(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(15),
                      itemCount: controller.products.length,
                      itemBuilder: (context, index) {
                        final product = controller.products[index];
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
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppTheme.primaryColor,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: const Text(
            "Barang Baru",
            style: TextStyle(color: Colors.white),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddProductPage()),
            ).then((_) {
              context.read<ProductListController>().fetchProducts();
            });
          },
        ),
      ),
    );
  }

  // --- WIDGETS ---

  Widget _buildSortButton() {
    return Consumer<ProductListController>(
      builder: (context, ctrl, _) => PopupMenuButton<String>(
        icon: const Icon(Icons.sort_rounded, color: Colors.black87),
        tooltip: "Urutkan",
        onSelected: ctrl.sortProducts,
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'name_asc', child: Text('Nama (A-Z)')),
          const PopupMenuItem(value: 'name_desc', child: Text('Nama (Z-A)')),
          const PopupMenuItem(value: 'price_asc', child: Text('Termurah')),
          const PopupMenuItem(value: 'price_desc', child: Text('Termahal')),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Consumer<ProductListController>(
        builder: (_, ctrl, __) => TextField(
          decoration: InputDecoration(
            hintText: "Cari nama barang...",
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: ctrl.setSearch,
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SizedBox(
      height: 40,
      child: Consumer<ProductListController>(
        builder: (_, ctrl, __) => ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          itemCount: ctrl.filterCategories.length,
          itemBuilder: (ctx, index) {
            final cat = ctrl.filterCategories[index];
            final isSelected = ctrl.selectedCategory == cat;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(cat),
                selected: isSelected,
                onSelected: (_) => ctrl.setCategory(cat),
                backgroundColor: Colors.white,
                selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                labelStyle: TextStyle(
                  color: isSelected ? AppTheme.primaryColor : Colors.black87,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                checkmarkColor: AppTheme.primaryColor,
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
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Hapus Barang?"),
        content: Text("Yakin hapus '${product.name}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              try {
                final success = await ctrl.deleteProduct(product.id);
                if (context.mounted) Navigator.pop(dialogContext);

                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("${product.name} terhapus"),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) Navigator.pop(dialogContext);
                print("Error saat klik hapus: $e");
              }
            },
            child: const Text("HAPUS", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // (Fungsi _showEditDialog dan _ProductCard sama seperti sebelumnya,
  //  pastikan _showEditDialog memanggil ctrl.saveEdit)
  void _showEditDialog(
    BuildContext context,
    Product product,
    ProductListController ctrl,
  ) {
    ctrl.prepareEdit(product);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Edit Barang"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: ctrl.nameEditCtrl,
                decoration: const InputDecoration(labelText: "Nama"),
              ),
              TextField(
                controller: ctrl.priceEditCtrl,
                decoration: const InputDecoration(labelText: "Harga"),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: ctrl.stockEditCtrl,
                decoration: const InputDecoration(labelText: "Stok"),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: ctrl.selectedEditCategory,
                decoration: const InputDecoration(labelText: "Kategori"),
                items: AppConstants.categories
                    .map(
                      (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    ctrl.selectedEditCategory = value;
                  }
                },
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
                  const SnackBar(
                    content: Text("Berhasil diupdate!"),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }
}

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
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
          child: Text(
            product.name[0].toUpperCase(),
            style: TextStyle(color: AppTheme.primaryColor),
          ),
        ),
        title: Text(
          product.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(CurrencyFormat.convertToIdr(product.price, 0)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
