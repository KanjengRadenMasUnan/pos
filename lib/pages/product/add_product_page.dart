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
    // 1. Inject Controller
    return ChangeNotifierProvider(
      create: (_) => AddProductController(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text("Input Barang Baru"),
          elevation: 1,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          actions: [
            Builder(
              builder: (ctx) {
                return IconButton(
                  icon: const Icon(Icons.search),
                  color: Colors.black,
                  tooltip: "Cari data lama",
                  onPressed: () => _showSearchSheet(ctx),
                );
              },
            ),
          ],
        ),
        // 2. Consumer mendengarkan perubahan Controller
        body: Consumer<AddProductController>(
          builder: (context, controller, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- BAGIAN 1: SCANNER UI (TAMPILAN BARU) ---
                  _buildScannerSection(context, controller),

                  const SizedBox(height: 25),

                  // --- BAGIAN 2: FORM INPUT ---
                  _buildLabel("Nama Barang"),
                  TextField(
                    controller: controller.nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: "Masukan Nama Barang",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),
                  _buildLabel("Harga Jual (Rp)"),
                  TextField(
                    controller: controller.priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: "0",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),
                  _buildLabel("Stok Awal"),
                  TextField(
                    controller: controller.stockController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => controller.saveProduct(context),
                    decoration: const InputDecoration(
                      hintText: "0",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),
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

                  const SizedBox(height: 40),

                  // --- BAGIAN 3: TOMBOL SIMPAN ---
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[800],
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      // Logic loading handled by controller
                      onPressed: controller.isLoading
                          ? null
                          : () async {
                              // Panggil fungsi simpan
                              Product? savedProduct = await controller
                                  .saveProduct(context);

                              // Jika sukses (savedProduct tidak null), tampilkan Popup QR
                              if (savedProduct != null && context.mounted) {
                                // Cek apakah manual atau scan
                                bool isScanned =
                                    controller.scannedBarcode != null;

                                if (!isScanned) {
                                  // Jika Auto-ID (Barang Curah), Tampilkan QR untuk dicetak
                                  _showQrPopup(context, savedProduct);
                                } else {
                                  // Jika Scan (Barang Pabrikan), Cukup notifikasi sukses
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "✅ Data berhasil disimpan!",
                                      ),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                }
                              }
                            },
                      child: controller.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "SIMPAN BARANG",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // --- WIDGET HELPER KECIL ---

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildScannerSection(
    BuildContext context,
    AddProductController controller,
  ) {
    bool hasCode = controller.scannedBarcode != null;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (ctx) => _SimpleScannerPage(
              onDetect: (code) {
                controller.setScannedCode(code);
                Navigator.pop(ctx);
              },
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: hasCode
              ? Colors.green.shade50.withOpacity(0.5)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasCode ? Colors.green.shade400 : Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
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
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasCode) ...[
                    Text(
                      "Barcode Terdeteksi",
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.green.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Tampilan Chip Kode
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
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
                    ),
                  ] else ...[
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
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (hasCode)
              IconButton(
                onPressed: controller.resetScan,
                icon: const Icon(Icons.close, size: 18),
                color: Colors.red,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
          ],
        ),
      ),
    );
  }

  // --- DIALOGS (Search & QR) ---

  void _showSearchSheet(BuildContext context) {
    // Ambil controller dari context parent
    final controller = Provider.of<AddProductController>(
      context,
      listen: false,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SearchSheet(
        onSearch:
            controller.searchProducts, // Pass fungsi search dari controller
        onSelect: (p) {
          controller.fillFormFromExisting(p);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Data disalin dari ${p.name}")),
          );
        },
      ),
    );
  }

  void _showQrPopup(BuildContext context, Product product) {
    final pdfService = PdfService(); // Service Helper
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
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: QrImageView(
                    data: SecurityService.encryptData(product.code),
                    size: 180,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  product.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(product.code, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[800],
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.print),
                    label: const Text("CETAK STIKER"),
                    onPressed: () =>
                        pdfService.printWithDialog(context, product),
                  ),
                ),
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
}

// --- SUB-WIDGETS ---

class _SimpleScannerPage extends StatelessWidget {
  final Function(String) onDetect;
  const _SimpleScannerPage({required this.onDetect});

  @override
  Widget build(BuildContext context) {
    final MobileScannerController cameraController = MobileScannerController(
      detectionTimeoutMs: 1500,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan Barcode"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: MobileScanner(
        controller: cameraController,
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
            cameraController.stop(); // Stop kamera biar gak berat
            onDetect(barcodes.first.rawValue!);
          }
        },
      ),
    );
  }
}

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

    final res = await widget.onSearch(query);

    if (mounted) {
      setState(() {
        _results = res;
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
                    itemBuilder: (ctx, i) => ListTile(
                      title: Text(
                        _results[i].name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text("Harga: ${_results[i].price}"),
                      onTap: () => widget.onSelect(_results[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
