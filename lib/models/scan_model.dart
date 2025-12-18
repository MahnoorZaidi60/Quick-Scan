import 'package:hive/hive.dart';

part 'scan_model.g.dart';

@HiveType(typeId: 0)
class ScanModel extends HiveObject {
  @HiveField(0)
  final String code;

  @HiveField(1)
  final String format;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final bool isGenerated;

  ScanModel({
    required this.code,
    required this.format,
    required this.date,
    this.isGenerated = false,
  });
}