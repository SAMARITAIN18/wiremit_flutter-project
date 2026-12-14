import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

/// Stores document bytes only as AES-GCM ciphertext. The AES key is held in
/// platform secure storage; the nonce and ciphertext are stored in app support.
/// This is a local practical demo, not a production identity-verification system.
class EncryptedDocumentVault {
  const EncryptedDocumentVault();

  static const _storage = FlutterSecureStorage();
  static const _keyName = 'wiremit.identity.aes_gcm_key.v1';
  static const _fileName = 'identity_document.enc';
  static final _algorithm = AesGcm.with256bits();

  Future<String> store(Uint8List clearBytes) async {
    if (clearBytes.isEmpty) throw ArgumentError('Document is empty.');
    final key = await _loadOrCreateKey();
    final nonce = _algorithm.newNonce();
    final box =
        await _algorithm.encrypt(clearBytes, secretKey: key, nonce: nonce);
    final directory = await getApplicationSupportDirectory();
    final file = File('${directory.path}/$_fileName');
    // Format: 12-byte nonce || ciphertext || 16-byte authentication tag.
    await file.writeAsBytes(
        <int>[...nonce, ...box.cipherText, ...box.mac.bytes],
        flush: true);
    return file.path;
  }

  Future<Uint8List> readForLocalReview(String path) async {
    final file = File(path);
    final bytes = await file.readAsBytes();
    if (bytes.length < 28)
      throw const FormatException('Encrypted document is invalid.');
    final nonce = bytes.sublist(0, 12);
    final cipherText = bytes.sublist(12, bytes.length - 16);
    final mac = Mac(bytes.sublist(bytes.length - 16));
    final clear = await _algorithm.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: mac),
      secretKey: await _loadOrCreateKey(),
    );
    return Uint8List.fromList(clear);
  }

  Future<void> delete(String? path) async {
    final directory = await getApplicationSupportDirectory();
    final target = path ?? '${directory.path}/$_fileName';
    final file = File(target);
    if (await file.exists()) await file.delete();
    // Remove the key too: any residual ciphertext is then unrecoverable.
    await _storage.delete(key: _keyName);
  }

  /// Removes an unfinished capture left behind if the operating system killed
  /// the app before the user submitted or abandoned the verification flow.
  Future<void> purgeStale() => delete(null);

  Future<SecretKey> _loadOrCreateKey() async {
    final existing = await _storage.read(key: _keyName);
    if (existing != null) return SecretKey(_decodeBase64(existing));
    final key = await _algorithm.newSecretKey();
    final bytes = await key.extractBytes();
    await _storage.write(key: _keyName, value: _encodeBase64(bytes));
    return SecretKey(bytes);
  }

  static String _encodeBase64(List<int> bytes) => base64Encode(bytes);
  static List<int> _decodeBase64(String value) => base64Decode(value);
}
