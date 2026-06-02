import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io' show Platform;

class UpdateRequiredDialog extends StatelessWidget {
  final String message;
  const UpdateRequiredDialog({super.key, required this.message});

  Future<void> _launchStore() async {
    final url = Platform.isAndroid
        ? 'https://play.google.com/store/apps/details?id=com.arzucoder.prolab'
        : 'https://apps.apple.com/app/id<YOUR_APP_ID>';

    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('update_available_title'.tr()),
      content: Text(message),
      actions: [
        FilledButton(
          onPressed: _launchStore,
          child: Text('update_button'.tr()),
        ),
      ],
    );
  }
}