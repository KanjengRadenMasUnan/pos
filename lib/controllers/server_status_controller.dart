import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

enum ServerStatus { checking, online, sleeping }

class ServerStatusController extends ChangeNotifier {
  final ApiService _api = ApiService();

  ServerStatus status = ServerStatus.checking;
  Timer? _timer;

  ServerStatusController() {
    _initialize();
  }

  void _initialize() {
    checkStatus();
    _startPeriodicCheck();
  }

  void _startPeriodicCheck() {
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => checkStatus());
  }

  Future<void> checkStatus() async {
    final isOnline = await _api.checkServerStatus();

    status = isOnline ? ServerStatus.online : ServerStatus.sleeping;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
