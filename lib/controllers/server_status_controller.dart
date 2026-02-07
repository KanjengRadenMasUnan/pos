import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

enum ServerStatus { checking, online, sleeping }

class ServerStatusController extends ChangeNotifier {
  // Services
  final ApiService _api = ApiService();

  // State
  ServerStatus status = ServerStatus.checking;
  Timer? _timer;

  // Constructor
  ServerStatusController() {
    _initialize();
  }

  // Initialization
  void _initialize() {
    checkStatus();
    _startPeriodicCheck();
  }

  void _startPeriodicCheck() {
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      checkStatus();
    });
  }

  // Status Checking
  Future<void> checkStatus() async {
    // Jangan set 'checking' di timer periodic agar tidak kedap-kedip loading
    final isOnline = await _api.checkServerStatus();

    status = isOnline ? ServerStatus.online : ServerStatus.sleeping;
    notifyListeners();
  }

  // Cleanup
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
