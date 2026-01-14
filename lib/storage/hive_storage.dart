import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveStorage {
  static const entriesBoxName = 'entries';
  static const settingsBoxName = 'settings';

  Box<Map>? entriesBox;
  Box? settingsBox;

  Future<void> init(List<int> encryptionKey) async {
    await Hive.initFlutter();
    final cipher = HiveAesCipher(encryptionKey);
    entriesBox = await Hive.openBox<Map>(
      entriesBoxName,
      encryptionCipher: cipher,
    );
    settingsBox = await Hive.openBox(
      settingsBoxName,
      encryptionCipher: cipher,
    );
  }
}
