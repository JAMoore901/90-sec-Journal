import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureKeyStorage {
  static const _keyName = 'hive_encryption_key_v1';
  final FlutterSecureStorage _storage;

  const SecureKeyStorage(this._storage);

  Future<List<int>?> readKey() async {
    final encoded = await _storage.read(key: _keyName);
    if (encoded == null) {
      return null;
    }
    try {
      return base64Url.decode(encoded);
    } catch (_) {
      return null;
    }
  }

  Future<List<int>> createAndStoreKey() async {
    final random = Random.secure();
    final key = List<int>.generate(32, (_) => random.nextInt(256));
    await _storage.write(key: _keyName, value: base64UrlEncode(key));
    return key;
  }

  Future<void> deleteKey() async {
    await _storage.delete(key: _keyName);
  }
}
