import 'package:flutter_dotenv/flutter_dotenv.dart';

class Config {
  static String get baseUrl =>
      dotenv.env['BASE_URL'] ?? 'http://192.168.1.109:8000/api';
  static const String appName = "Toko Nanda Cell";
  static const String appVersion = "v1.0.0 Stable";
}
