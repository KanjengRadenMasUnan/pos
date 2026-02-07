import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../controllers/add_product_controller.dart';
import '../../services/pdf_service.dart';
import '../../services/security_service.dart';
import '../../models/product_model.dart';

class AddProductPage extends StatelessWidget {
  const AddProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AddProductController(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: _buildAppBar(context),
        body: Consumer<AddProductController>(
          builder: (context, controller, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildScannerSection(context, controller),
                  const SizedBox(height: 25),
                  _buildFormSection(context, controller),
                  const SizedBox(height: 40),
                  _buildSaveButton(context, controller),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // AppBar Builder
  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text("Input Barang Baru"),
      elevation: 1,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      actions: [
        Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.search),
              color: Colors.black,
              tooltip: "Cari data lama",
              onPressed: () => _showSearchSheet(context),
            );
          },
        ),
      ],
    );
  }

  // Scanner Section
  Widget _buildScannerSection(
    BuildContext context,
    AddProductController controller,
  ) {
    final hasCode = controller.scannedBarcode != null;

    return InkWell(
      onTap: () => _openScanner(context, controller),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: _buildScannerDecoration(hasCode),
        child: Row(
          children: [
            _buildScannerIcon(hasCode),
            const SizedBox(width: 15),
            _buildScannerInfo(controller, hasCode),
            if (hasCode) _buildResetButton(controller),
          ],
        ),
      ),
    );
  }

  BoxDecoration _buildScannerDecoration(bool hasCode) {
    return BoxDecoration(
      color: hasCode
          ? Colors.green.shade50.withOpacity(0.5)
          : Colors.grey.shade50,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: hasCode ? Colors.green.shade400 : Colors.grey.shade300,
        width: 1.5,
      ),
    );
  }

  Widget _buildScannerIcon(bool hasCode) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: hasCode ? Colors.white : Colors.grey.shade200,
        shape: BoxShape.circle,
      ),
      child: Icon(
        hasCode ? Icons.qr_code_2 : Icons.qr_code_scanner_rounded,
        size: 24,
        color: hasCode ? Colors.green.shade700 : Colors.grey.shade600,
      ),
    );
  }

  Widget _buildScannerInfo(AddProductController controller, bool hasCode) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasCode) ...[
            _buildScannedHeader(),
            const SizedBox(height: 4),
            _buildBarcodeChip(controller),
          ] else ...[
            _buildScanPrompt(),
          ],
        ],
      ),
    );
  }

  Widget _buildScannedHeader() {
    return Text(
      "Barcode Terdeteksi",
      style: TextStyle(
        fontSize: 11,
        color: Colors.green.shade800,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildBarcodeChip(AddProductController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Text(
        controller.scannedBarcode!,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  Widget _buildScanPrompt() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Scan Barcode",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Colors.black87,
          ),
        ),
        Text(
          "Tap untuk scan kamera",
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildResetButton(AddProductController controller) {
    return IconButton(
      onPressed: controller.resetScan,
      icon: const Icon(Icons.close, size: 18),
      color: Colors.red,
      constraints: const BoxConstraints(),
      padding: EdgeInsets.zero,
    );
  }

  // Form Section
  Widget _buildFormSection(
    BuildContext context,
    AddProductController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInputField(
          label: "Nama Barang",
          controller: controller.nameController,
          hintText: "Masukan Nama Barang",
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 20),
        _buildInputField(
          label: "Harga Jual (Rp)",
          controller: controller.priceController,
          hintText: "0",
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 20),
        _buildInputField(
          label: "Stok Awal",
          controller: controller.stockController,
          hintText: "0",
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => controller.saveProduct(context),
        ),
        const SizedBox(height: 20),
        _buildCategoryDropdown(controller),
      ],
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    TextInputType? keyboardType,
    TextInputAction textInputAction = TextInputAction.next,
    Function(String)? onSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onSubmitted: onSubmitted,
          decoration: InputDecoration(
            hintText: hintText,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown(AddProductController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel("Kategori Produk"),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(5),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: controller.selectedCategory,
              isExpanded: true,
              items: controller.categories.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: controller.setCategory,
            ),
          ),
        ),
      ],
    );
  }

  // Save Button
  Widget _buildSaveButton(
    BuildContext context,
    AddProductController controller,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[800],
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: controller.isLoading
            ? null
            : () => _handleSaveProduct(context, controller),
        child: controller.isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                "SIMPAN BARANG",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  // Helper Widgets
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  // Handlers
  Future<void> _handleSaveProduct(
    BuildContext context,
    AddProductController controller,
  ) async {
    final savedProduct = await controller.saveProduct(context);

    if (savedProduct != null && context.mounted) {
      final isScanned = controller.scannedBarcode != null;

      if (!isScanned) {
        _showQrPopup(context, savedProduct);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Data berhasil disimpan!"),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  void _openScanner(BuildContext context, AddProductController controller) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _SimpleScannerPage(
          onDetect: (code) {
            controller.setScannedCode(code);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  // Dialogs
  void _showSearchSheet(BuildContext context) {
    final controller = Provider.of<AddProductController>(
      context,
      listen: false,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SearchSheet(
        onSearch: controller.searchProducts,
        onSelect: (product) {
          controller.fillFormFromExisting(product);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Data disalin dari ${product.name}")),
          );
        },
      ),
    );
  }

  void _showQrPopup(BuildContext context, Product product) {
    final pdfService = PdfService();

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 60),
                const SizedBox(height: 10),
                const Text(
                  "Berhasil Disimpan!",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                _buildQrCode(product),
                const SizedBox(height: 10),
                Text(
                  product.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(product.code, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 25),
                _buildPrintButton(context, pdfService, product),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Tutup",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQrCode(Product product) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
      child: QrImageView(
        data: SecurityService.encryptData(product.code),
        size: 180,
      ),
    );
  }

  Widget _buildPrintButton(
    BuildContext context,
    PdfService pdfService,
    Product product,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange[800],
          foregroundColor: Colors.white,
        ),
        icon: const Icon(Icons.print),
        label: const Text("CETAK STIKER"),
        onPressed: () => pdfService.printWithDialog(context, product),
      ),
    );
  }
}

// Scanner Page
class _SimpleScannerPage extends StatelessWidget {
  final Function(String) onDetect;
  const _SimpleScannerPage({required this.onDetect});

  @override
  Widget build(BuildContext context) {
    final cameraController = MobileScannerController(detectionTimeoutMs: 1500);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan Barcode"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: MobileScanner(
        controller: cameraController,
        onDetect: (capture) {
          final barcodes = capture.barcodes;
          if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
            cameraController.stop();
            onDetect(barcodes.first.rawValue!);
          }
        },
      ),
    );
  }
}

// Search Sheet
class _SearchSheet extends StatefulWidget {
  final Future<List<Product>> Function(String) onSearch;
  final Function(Product) onSelect;

  const _SearchSheet({required this.onSearch, required this.onSelect});

  @override
  State<_SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<_SearchSheet> {
  List<Product> _results = [];
  bool _loading = false;

  void _runSearch(String query) async {
    if (query.length < 2) return;
    setState(() => _loading = true);

    final results = await widget.onSearch(query);

    if (mounted) {
      setState(() {
        _results = results;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text(
            "Cari Produk (Copy Data)",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          TextField(
            autofocus: true,
            decoration: const InputDecoration(
              hintText: "Nama barang...",
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: _runSearch,
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
                    separatorBuilder: (_, __) => const Divider(),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final product = _results[index];
                      return ListTile(
                        title: Text(
                          product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text("Harga: ${product.price}"),
                        onTap: () => widget.onSelect(product),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
