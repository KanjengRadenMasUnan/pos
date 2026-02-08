import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import 'add_product_page.dart';
import '../../config/app_constants.dart';
import '../../config/app_theme.dart';
import '../../controllers/product_list_controller.dart';
import '../../models/product_model.dart';
import '../../utils/currency_format.dart';
import '../../widgets/shimmer_loading.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  late final ProductListController controller;

  @override
  void initState() {
    super.initState();
    controller = ProductListController()..fetchProducts();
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
        appBar: const _ProductListAppBar(),
        body: const _Body(),
        floatingActionButton: const _AddButton(),
      ),
    );
  }
}

/* ================= APP BAR ================= */

class _ProductListAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const _ProductListAppBar();

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      title: const Text(
        "Stok Barang",
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
      ),
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      actions: const [_SortButton(), SizedBox(width: 10)],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/* ================= BODY ================= */

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _HeaderSection(),
        Expanded(child: _ProductList()),
      ],
    );
  }
}

/* ================= HEADER ================= */

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

  @override
  Widget build(BuildContext context) {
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
        children: const [_SearchBar(), _CategoryFilter(), SizedBox(height: 10)],
      ),
    );
  }
}

/* ================= LIST ================= */

class _ProductList extends StatelessWidget {
  const _ProductList();

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductListController>(
      builder: (_, controller, __) {
        if (controller.isLoading) {
          return const Padding(
            padding: EdgeInsets.all(15),
            child: ShimmerList(),
          );
        }

        if (controller.products.isEmpty) {
          return const _EmptyState();
        }

        return AnimationLimiter(
          child: ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: controller.products.length,
            itemBuilder: (_, index) {
              final product = controller.products[index];
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 350),
                child: SlideAnimation(
                  verticalOffset: 50,
                  child: FadeInAnimation(
                    child: _ProductCard(
                      product: product,
                      onEdit: () =>
                          _EditDialog.show(context, product, controller),
                      onDelete: () =>
                          _DeleteDialog.show(context, product, controller),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/* ================= STATES ================= */

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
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
}

/* ================= SEARCH ================= */

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Consumer<ProductListController>(
        builder: (_, controller, __) => TextField(
          onChanged: controller.setSearch,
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
        ),
      ),
    );
  }
}

/* ================= FILTER ================= */

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: Consumer<ProductListController>(
        builder: (_, controller, __) => ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          itemCount: controller.filterCategories.length,
          itemBuilder: (_, index) {
            final category = controller.filterCategories[index];
            final selected = controller.selectedCategory == category;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(category),
                selected: selected,
                onSelected: (_) => controller.setCategory(category),
                selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                labelStyle: TextStyle(
                  color: selected ? AppTheme.primaryColor : Colors.black87,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                ),
                checkmarkColor: AppTheme.primaryColor,
              ),
            );
          },
        ),
      ),
    );
  }
}

/* ================= SORT ================= */

class _SortButton extends StatelessWidget {
  const _SortButton();

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductListController>(
      builder: (_, controller, __) => PopupMenuButton<String>(
        icon: const Icon(Icons.sort_rounded),
        onSelected: controller.sortProducts,
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'name_asc', child: Text('Nama (A-Z)')),
          PopupMenuItem(value: 'name_desc', child: Text('Nama (Z-A)')),
          PopupMenuItem(value: 'price_asc', child: Text('Termurah')),
          PopupMenuItem(value: 'price_desc', child: Text('Termahal')),
        ],
      ),
    );
  }
}

/* ================= ADD ================= */

class _AddButton extends StatelessWidget {
  const _AddButton();

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      backgroundColor: AppTheme.primaryColor,
      icon: const Icon(Icons.add_rounded, color: Colors.white),
      label: const Text("Barang Baru", style: TextStyle(color: Colors.white)),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddProductPage()),
        ).then((_) {
          context.read<ProductListController>().fetchProducts();
        });
      },
    );
  }
}

/* ================= CARD ================= */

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

/* ================= DIALOGS ================= */

class _DeleteDialog {
  static void show(
    BuildContext context,
    Product product,
    ProductListController controller,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Barang?"),
        content: Text("Yakin hapus '${product.name}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final success = await controller.deleteProduct(product.id);
              if (context.mounted) Navigator.pop(context);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${product.name} terhapus")),
                );
              }
            },
            child: const Text("HAPUS", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _EditDialog {
  static void show(
    BuildContext context,
    Product product,
    ProductListController controller,
  ) {
    controller.prepareEdit(product);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Barang"),
        content: _EditForm(controller: controller),
        actions: [
          TextButton(
            onPressed: () {
              controller.disposeEditControllers();
              Navigator.pop(context);
            },
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await controller.saveEdit(product.id);
              controller.disposeEditControllers();
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Berhasil diupdate")),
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

class _EditForm extends StatelessWidget {
  final ProductListController controller;
  const _EditForm({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          TextField(
            controller: controller.nameEditCtrl,
            decoration: const InputDecoration(labelText: "Nama"),
          ),
          TextField(
            controller: controller.priceEditCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Harga"),
          ),
          TextField(
            controller: controller.stockEditCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Stok"),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: controller.selectedEditCategory,
            decoration: const InputDecoration(labelText: "Kategori"),
            items: AppConstants.categories
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) {
              if (v != null) controller.selectedEditCategory = v;
            },
          ),
        ],
      ),
    );
  }
}
