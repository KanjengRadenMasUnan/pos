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
    controller.disposeEditControllers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: controller,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: _buildAppBar(),
        body: _buildBody(),
        floatingActionButton: _buildFloatingActionButton(),
      ),
    );
  }

  // AppBar Builder
  AppBar _buildAppBar() {
    return AppBar(
      elevation: 0,
      title: const Text(
        "Stok Barang",
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
      ),
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      actions: [_buildSortButton(), const SizedBox(width: 10)],
    );
  }

  // Body Builder
  Widget _buildBody() {
    return Column(
      children: [
        _buildHeaderSection(),
        Expanded(child: _buildProductList()),
      ],
    );
  }

  // Header Section
  Widget _buildHeaderSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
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
    );
  }

  // Product List Builder
  Widget _buildProductList() {
    return Consumer<ProductListController>(
      builder: (context, controller, child) {
        if (controller.isLoading) {
          return _buildLoadingState();
        }

        if (controller.products.isEmpty) {
          return _buildEmptyState();
        }

        return _buildProductListView(controller);
      },
    );
  }

  // Loading State
  Widget _buildLoadingState() {
    return const Padding(padding: EdgeInsets.all(15), child: ShimmerList());
  }

  // Empty State
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 60, color: Colors.grey[300]),
          const SizedBox(height: 10),
          Text(
            "Barang tidak ditemukan",
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  // Product List View
  Widget _buildProductListView(ProductListController controller) {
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
                  onEdit: () => _showEditDialog(context, product, controller),
                  onDelete: () =>
                      _showDeleteDialog(context, product, controller),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Floating Action Button
  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      backgroundColor: AppTheme.primaryColor,
      icon: const Icon(Icons.add_rounded, color: Colors.white),
      label: const Text("Barang Baru", style: TextStyle(color: Colors.white)),
      onPressed: () => _navigateToAddProductPage(context),
    );
  }

  // Helper Widgets
  Widget _buildSortButton() {
    return Consumer<ProductListController>(
      builder: (context, controller, _) => PopupMenuButton<String>(
        icon: const Icon(Icons.sort_rounded, color: Colors.black87),
        tooltip: "Urutkan",
        onSelected: controller.sortProducts,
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
        builder: (context, controller, _) => TextField(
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
          onChanged: controller.setSearch,
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SizedBox(
      height: 40,
      child: Consumer<ProductListController>(
        builder: (context, controller, _) => ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          itemCount: controller.filterCategories.length,
          itemBuilder: (context, index) {
            final category = controller.filterCategories[index];
            final isSelected = controller.selectedCategory == category;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(category),
                selected: isSelected,
                onSelected: (_) => controller.setCategory(category),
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

  // Navigation Handlers
  void _navigateToAddProductPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddProductPage()),
    ).then((_) {
      context.read<ProductListController>().fetchProducts();
    });
  }

  // Dialog Handlers
  void _showDeleteDialog(
    BuildContext context,
    Product product,
    ProductListController controller,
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
            onPressed: () => _handleDeleteProduct(
              context,
              dialogContext,
              product,
              controller,
            ),
            child: const Text("HAPUS", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    Product product,
    ProductListController controller,
  ) {
    controller.prepareEdit(product);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Edit Barang"),
        content: _buildEditForm(controller),
        actions: [
          TextButton(
            onPressed: () => _cancelEdit(controller, dialogContext),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () => _saveEditChanges(
              context,
              dialogContext,
              product.id,
              controller,
            ),
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  // Edit Form Builder
  Widget _buildEditForm(ProductListController controller) {
    return SingleChildScrollView(
      child: Column(
        children: [
          TextField(
            controller: controller.nameEditCtrl,
            decoration: const InputDecoration(labelText: "Nama"),
          ),
          TextField(
            controller: controller.priceEditCtrl,
            decoration: const InputDecoration(labelText: "Harga"),
            keyboardType: TextInputType.number,
          ),
          TextField(
            controller: controller.stockEditCtrl,
            decoration: const InputDecoration(labelText: "Stok"),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          _buildCategoryDropdown(controller),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown(ProductListController controller) {
    return DropdownButtonFormField<String>(
      value: controller.selectedEditCategory,
      decoration: const InputDecoration(labelText: "Kategori"),
      items: AppConstants.categories
          .map(
            (category) =>
                DropdownMenuItem(value: category, child: Text(category)),
          )
          .toList(),
      onChanged: (value) {
        if (value != null) {
          controller.selectedEditCategory = value;
        }
      },
    );
  }

  // Action Handlers
  Future<void> _handleDeleteProduct(
    BuildContext context,
    BuildContext dialogContext,
    Product product,
    ProductListController controller,
  ) async {
    try {
      final success = await controller.deleteProduct(product.id);

      if (context.mounted) Navigator.pop(dialogContext);

      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("${product.name} terhapus"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (error) {
      if (context.mounted) Navigator.pop(dialogContext);
      print("Error saat klik hapus: $error");
    }
  }

  void _cancelEdit(
    ProductListController controller,
    BuildContext dialogContext,
  ) {
    controller.disposeEditControllers();
    Navigator.pop(dialogContext);
  }

  Future<void> _saveEditChanges(
    BuildContext context,
    BuildContext dialogContext,
    int productId,
    ProductListController controller,
  ) async {
    Navigator.pop(dialogContext);

    final success = await controller.saveEdit(productId);
    controller.disposeEditControllers();

    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Berhasil diupdate!"),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}

// Product Card Widget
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
        leading: _buildProductAvatar(),
        title: _buildProductName(),
        subtitle: _buildProductPrice(),
        trailing: _buildActionButtons(),
      ),
    );
  }

  Widget _buildProductAvatar() {
    return CircleAvatar(
      backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
      child: Text(
        product.name[0].toUpperCase(),
        style: TextStyle(color: AppTheme.primaryColor),
      ),
    );
  }

  Widget _buildProductName() {
    return Text(
      product.name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildProductPrice() {
    return Text(CurrencyFormat.convertToIdr(product.price, 0));
  }

  Widget _buildActionButtons() {
    return Row(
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
    );
  }
}
