import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/presentation/widgets/cyber_background.dart';

class AdminResultDetailScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  const AdminResultDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final jsonScores = const JsonEncoder.withIndent('  ').convert(data['scores'] ?? {});
    final aiAnalysis = data['aiAnalysis'] ?? "result_ai_missing".tr();

    return Scaffold(
      body: CyberBackground(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              color: Colors.black.withOpacity(0.5),
              child: Row(
                children: [
                  IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back, color: Colors.white)),
                  const SizedBox(width: 16),
                  Text("${'admin_table_result'.tr()}: ${data['testName']}", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("result_raw_scores".tr(), style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 18)),
                            const SizedBox(height: 10),
                            SelectableText(jsonScores, style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace')),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 2,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("label_ai_analysis_short".tr(), style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 18)),
                            const SizedBox(height: 10),
                            SelectableText(aiAnalysis, style: const TextStyle(color: Colors.white70, height: 1.5, fontSize: 16)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}