import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prolab/features/common/update_required_screen.dart';

class VersionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> checkVersionInBackground(BuildContext context) async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      final doc = await _firestore.collection('app_config').doc('version_control').get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        final minRequiredVersion = data['minVersion'] as String? ?? '0.0.0';
        final updateMessage = data['updateMessage'] as String? ?? "msg_update_app".tr();

        if (_isVersionOutdated(currentVersion, minRequiredVersion)) {
          if (context.mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (BuildContext dialogContext) {
                return PopScope(
                  canPop: false,
                  child: UpdateRequiredDialog(message: updateMessage),
                );
              },
            );
          }
        }
      }
    } catch (e) {
      debugPrint("Version check error: $e");
    }
  }

  bool _isVersionOutdated(String currentVersion, String minVersion) {
    final currentParts = currentVersion.split('.').map(int.parse).toList();
    final minParts = minVersion.split('.').map(int.parse).toList();

    for (int i = 0; i < minParts.length; i++) {
      if (i >= currentParts.length) return true;
      if (currentParts[i] < minParts[i]) return true;
      if (currentParts[i] > minParts[i]) return false;
    }
    return false;
  }
}