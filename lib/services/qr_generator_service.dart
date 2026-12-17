import 'dart:convert';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart' as encrypt;

/// Flutter QR Code Generator - matches exact encryption used by ParamUploadController
class QRGeneratorService {
  // Same constants as ParamUploadController
  static const String ENCRYPTION_KEY =
      'PayX2024CloudLinkParams123456789'; // 32 chars
  static const String FIXED_IV = '1234567890123456'; // 16-byte IV

  // (WIP) Generates encrypted XML parameters string for terminal configuration using AES encryption with fixed key/IV
  /// Generate encrypted parameter string using Flutter's encrypt package
  static String generateEncryptedParams(
    String terminalSerial,
    String apiSecret,
    String paymentProvider,
  ) {
    try {
      // Create XML data (same format as Node.js version)
      final xmlData =
          '''<?xml version="1.0" encoding="UTF-8"?>
<parameters>
    <terminalSerialNumber>$terminalSerial</terminalSerialNumber>
    <apiSecret>$apiSecret</apiSecret>
    <paymentProvider>$paymentProvider</paymentProvider>
</parameters>''';

      print('🔒 Encrypting with Flutter encrypt package...');
      print('📝 XML Data: $xmlData');
      print('📏 XML Length: ${xmlData.length}');
      print('🔑 Key: "$ENCRYPTION_KEY" (${ENCRYPTION_KEY.length} chars)');
      print('🔐 IV: "$FIXED_IV" (${FIXED_IV.length} chars)');

      // Use EXACT same approach as ParamUploadController.decryptParameterData
      final key = encrypt.Key.fromUtf8(ENCRYPTION_KEY);
      final iv = encrypt.IV.fromUtf8(FIXED_IV);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      // Encrypt the data
      final encrypted = encrypter.encrypt(xmlData, iv: iv);
      final base64Result = encrypted.base64;

      print('✅ Encrypted successfully');
      print('📦 Base64 Length: ${base64Result.length}');
      print('📦 Base64 Result: $base64Result');

      // Test decryption to verify it works
      try {
        final testEncrypted = encrypt.Encrypted.fromBase64(base64Result);
        final testDecrypted = encrypter.decrypt(testEncrypted, iv: iv);
        final testMatch = testDecrypted == xmlData;
        print('🧪 Self-test: ${testMatch ? "✅ PASS" : "❌ FAIL"}');
        if (!testMatch) {
          print('❌ Expected: ${xmlData.substring(0, 50)}...');
          print('❌ Got: ${testDecrypted.substring(0, 50)}...');
        }
      } catch (testError) {
        print('❌ Self-test failed: $testError');
      }

      return base64Result;
    } catch (error) {
      print('❌ Encryption failed: $error');
      rethrow;
    }
  }

  // (WIP) Tests decryption of encrypted parameter data using same method as ParamUploadController for verification
  /// Test decryption using the same method as ParamUploadController
  static String testDecryptParameterData(String encryptedData) {
    try {
      print('\n🔓 Testing decryption with ParamUploadController method...');

      // Remove any whitespace and decode base64 (same as ParamUploadController)
      String cleanData = encryptedData.trim();
      Uint8List encryptedBytes = Uint8List.fromList(base64Decode(cleanData));

      // Create encrypter with AES using fixed IV (same as ParamUploadController)
      final key = encrypt.Key.fromUtf8(ENCRYPTION_KEY);
      final iv = encrypt.IV.fromUtf8(FIXED_IV);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      // Decrypt the data (same as ParamUploadController)
      final encrypted = encrypt.Encrypted(encryptedBytes);
      String decryptedXml = encrypter.decrypt(encrypted, iv: iv);

      print('✅ Decryption successful');
      print('📏 Decrypted XML length: ${decryptedXml.length}');
      return decryptedXml;
    } catch (e) {
      print('❌ Failed to decrypt: ${e.toString()}');
      rethrow;
    }
  }
}
