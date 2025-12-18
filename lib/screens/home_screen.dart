import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/scan_model.dart';
import '../services/hive_service.dart';
import '../widgets/scan_history_tile.dart';
import '../utils/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildList(List<ScanModel> data, bool isGenerated) {
    if (data.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: isGenerated ? AppColors.qrColor.withOpacity(0.1) : AppColors.accent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isGenerated ? Icons.qr_code_scanner : Icons.history,
                size: 60,
                color: isGenerated ? AppColors.qrColor : AppColors.accent,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isGenerated ? "No Codes Generated Yet" : "No Scan History",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isGenerated
                  ? "Go to the Generate tab to create one!"
                  : "Tap the big black button to scan!",
              style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80, top: 10),
      itemCount: data.length,
      itemBuilder: (context, index) {
        return ScanHistoryTile(
          scan: data[index],
          onDelete: () => setState(() {}),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "QuickScan",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.accent,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.accent,
          tabs: const [
            Tab(text: "Scanned"),
            Tab(text: "Created"),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined, color: AppColors.error),
            onPressed: () async {
              if (_tabController.index == 0) {
                await HiveService.clearScanned();
              } else {
                await HiveService.clearGenerated();
              }
            },
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<ScanModel>('scan_history_box').listenable(),
        builder: (context, box, _) {
          final scanned = HiveService.getScannedHistory();
          final generated = HiveService.getGeneratedHistory();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildList(scanned, false),
              _buildList(generated, true),
            ],
          );
        },
      ),
    );
  }
}