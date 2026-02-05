import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

enum ServerStatus { checking, online, sleeping }

class ServerStatusController extends ChangeNotifier {
  final ApiService _api = ApiService();
  ServerStatus status = ServerStatus.checking;
  Timer? _timer;

  ServerStatusController() {
    checkStatus();
    // Cek otomatis setiap 30 detik
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      checkStatus();
    });
  }

  Future<void> checkStatus() async {
    // Jangan set 'checking' di timer periodic agar tidak kedap-kedip loading
    bool isOnline = await _api.checkServerStatus();
    status = isOnline ? ServerStatus.online : ServerStatus.sleeping;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
