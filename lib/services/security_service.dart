import 'package:encrypt/encrypt.dart' as encrypt;

class SecurityService {
  // Key 32 chars (AES-256)
  static final _key = encrypt.Key.fromUtf8('NandaCellCikandeSuksesSelalu2026');
  static final _iv = encrypt.IV.fromUtf8('NandaCellInitVec'); // 16 chars

  static final _encrypter = encrypt.Encrypter(encrypt.AES(_key));

  static String encryptData(String plainText) {
    try {
      final encrypted = _encrypter.encrypt(plainText, iv: _iv);
      return encrypted.base64;
    } catch (e) {
      return plainText; // Fallback jika gagal
    }
  }

  static String decryptData(String encryptedText) {
    try {
      final decrypted = _encrypter.decrypt64(encryptedText, iv: _iv);
      return decrypted;
    } catch (e) {
      return ""; // Return kosong jika gagal decrypt
    }
  }
}
