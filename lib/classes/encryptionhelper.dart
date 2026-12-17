import 'package:encrypt/encrypt.dart' as encrypt;
import 'dart:convert';

class EncryptionHelper {
  // (WIP) Encrypts email and password credentials using AES encryption and returns base64 encoded string
  // Method to encrypt email and password
  static String encryptCredentials(String email, String password, String key) {
    final keyBytes = utf8.encode(key); // Convert the key to bytes
    final iv = encrypt.IV.fromLength(16); // Initialization Vector (16 bytes)

    // Create an AES encrypter
    final encrypter = encrypt.Encrypter(
      encrypt.AES(encrypt.Key.fromLength(32)),
    );

    // Combine the email and password into a single string, e.g. "email:password"
    String combinedCredentials = "$email:$password";

    // Encrypt the combined credentials
    final encrypted = encrypter.encrypt(combinedCredentials, iv: iv);

    // Return the encrypted text as a base64 encoded string
    return encrypted.base64;
  }

  // (WIP) Decrypts encrypted credentials using AES decryption and returns map with email and password
  // Method to decrypt the encrypted credentials and extract email and password
  static Map<String, String> decryptCredentials(
    String encryptedText,
    String key,
  ) {
    final keyBytes = utf8.encode(key); // Convert the key to bytes
    final iv = encrypt.IV.fromLength(16); // Initialization Vector (16 bytes)

    // Create an AES encrypter
    final encrypter = encrypt.Encrypter(
      encrypt.AES(encrypt.Key.fromLength(32)),
    );

    // Decrypt the encrypted text
    final decrypted = encrypter.decrypt64(encryptedText, iv: iv);

    // Split the decrypted string into email and password
    final credentials = decrypted.split(':');
    if (credentials.length == 2) {
      return {'email': credentials[0], 'password': credentials[1]};
    } else {
      throw Exception("Decryption failed or invalid format.");
    }
  }
}

// (WIP) Test function demonstrating encryption and decryption of credentials
void main() {
  String email = "user@example.com";
  String password = "securePassword123";
  String key = "my32lengthsupersecretkey1234567890"; // Key must be 32 bytes

  // Encrypt the email and password
  String encryptedCredentials = EncryptionHelper.encryptCredentials(
    email,
    password,
    key,
  );
  print("Encrypted: $encryptedCredentials");

  // Decrypt the credentials
  Map<String, String> decryptedCredentials =
      EncryptionHelper.decryptCredentials(encryptedCredentials, key);
  print("Decrypted Email: ${decryptedCredentials['email']}");
  print("Decrypted Password: ${decryptedCredentials['password']}");
}
