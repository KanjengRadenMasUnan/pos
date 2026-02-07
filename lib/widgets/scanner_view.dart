import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScannerView extends StatefulWidget {
  final void Function(String) onDetect;

  const ScannerView({super.key, required this.onDetect});

  @override
  State<ScannerView> createState() => _ScannerViewState();
}

class _ScannerViewState extends State<ScannerView> {
  // ====================
  // Properties
  // ====================

  late final MobileScannerController _controller;
  bool _isDetected = false;

  // ====================
  // Lifecycle Methods
  // ====================

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ====================
  // Widget Build Methods
  // ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildScannerView());
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text('Scan Barcode'),
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      centerTitle: true,
    );
  }

  Widget _buildScannerView() {
    return Stack(
      children: [
        _buildMobileScanner(),
        _buildScannerOverlay(),
        _buildInstructionText(),
      ],
    );
  }

  // ====================
  // Component Builders
  // ====================

  Widget _buildMobileScanner() {
    return MobileScanner(
      controller: _controller,
      onDetect: _handleBarcodeDetected,
    );
  }

  Widget _buildScannerOverlay() {
    return Center(
      child: Container(
        width: 250,
        height: 250,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.red, width: 2),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  Widget _buildInstructionText() {
    return Positioned(
      bottom: 50,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'Arahkan kamera ke barcode',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }

  // ====================
  // Helper Methods
  // ====================

  void _initializeController() {
    _controller = MobileScannerController(
      detectionTimeoutMs: 2000,
      formats: [BarcodeFormat.all],
      autoStart: true,
    );
  }

  void _handleBarcodeDetected(BarcodeCapture capture) {
    if (_isDetected) return;

    final barcodes = capture.barcodes;
    final hasValidBarcode =
        barcodes.isNotEmpty && barcodes.first.rawValue != null;

    if (!hasValidBarcode) return;

    _processBarcodeDetection(barcodes.first.rawValue!);
  }

  void _processBarcodeDetection(String barcodeValue) {
    setState(() => _isDetected = true);

    _controller.stop();
    widget.onDetect(barcodeValue);

    _navigateBack();
  }

  void _navigateBack() {
    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}
