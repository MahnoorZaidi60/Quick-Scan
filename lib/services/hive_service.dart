import 'package:hive_flutter/hive_flutter.dart';
import '../models/scan_model.dart';

class HiveService {
  static const String boxName = 'scan_history_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(ScanModelAdapter());
    await Hive.openBox<ScanModel>(boxName);
  }

  static Future<void> addScan(ScanModel scan) async {
    final box = Hive.box<ScanModel>(boxName);


    final existingIndex = box.values.toList().indexWhere((item) =>
    item.code == scan.code &&
        item.format == scan.format &&
        item.isGenerated == scan.isGenerated
    );


    if (existingIndex != -1) {

      final keyToDelete = box.keyAt(existingIndex);
      await box.delete(keyToDelete);
    }

    await box.add(scan);
  }

  static List<ScanModel> getScannedHistory() {
    final box = Hive.box<ScanModel>(boxName);
    return box.values
        .where((scan) => !scan.isGenerated)
        .toList()
        .reversed
        .toList();
  }

  static List<ScanModel> getGeneratedHistory() {
    final box = Hive.box<ScanModel>(boxName);
    return box.values
        .where((scan) => scan.isGenerated)
        .toList()
        .reversed
        .toList();
  }

  static Future<void> deleteScan(ScanModel scan) async {
    await scan.delete();
  }

  static Future<void> clearScanned() async {
    final box = Hive.box<ScanModel>(boxName);
    final scannedKeys = box.values
        .where((scan) => !scan.isGenerated)
        .map((e) => e.key)
        .toList();

    await box.deleteAll(scannedKeys);
  }

  static Future<void> clearGenerated() async {
    final box = Hive.box<ScanModel>(boxName);
    final generatedKeys = box.values
        .where((scan) => scan.isGenerated)
        .map((e) => e.key)
        .toList();

    await box.deleteAll(generatedKeys);
  }
}