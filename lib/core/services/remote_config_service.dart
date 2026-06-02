import 'dart:convert';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

class RemoteConfigService {
  static final RemoteConfigService _instance = RemoteConfigService._internal();
  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;

  bool _showPaymentClick = true;
  bool _showPaymentPayme = true;
  bool _iosShowLocalPayments = false;
  String _supportUrl = "https://t.me/prolab_uz_admin";
  String _privacyUrl = "https://myprolab.uz/#/privacy";
  String _termsUrl = "https://myprolab.uz/#/terms";
  String _paymeMerchantId = "6926ac68813d46baa12b19a8";

  bool _showCenterButton = true;
  String _centerButtonUrl = "https://myprolab.uz";
  String _centerButtonLabel = "XALFA";

  Map<String, String> _socialLinks = {
    'instagram': 'https://instagram.com/prolab_kasblar_ustaxonasi/',
    'telegram': 'https://t.me/myprolab',
    'youtube': 'https://youtube.com/@prolab',
    'facebook': 'https://facebook.com/prolab',
  };

  factory RemoteConfigService() {
    return _instance;
  }

  RemoteConfigService._internal();

  Future<void> initialize() async {
    try {
      await _remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(minutes: 1),
        minimumFetchInterval: kIsWeb
            ? const Duration(seconds: 0)
            : (kDebugMode ? const Duration(minutes: 0) : const Duration(hours: 1)),
      ));

      await _remoteConfig.setDefaults({
        'show_payment_click': true,
        'show_payment_payme': true,
        'ios_show_local_payments': false,
        'support_url': "https://t.me/prolab_uz_admin",
        'privacy_policy_url': "https://myprolab.uz/#/privacy",
        'terms_url': "https://myprolab.uz/#/terms",
        'payme_merchant_id': "6926ac68813d46baa12b19a8",
        'show_center_button': true,
        'center_button_url': "https://xalfa.uz",
        'center_button_label': "ProLab",
        'social_links': jsonEncode({
          'instagram': 'https://instagram.com/prolab_kasblar_ustaxonasi/',
          'telegram': 'https://t.me/myprolab',
          'youtube': 'https://youtube.com/@prolab',
          'facebook': 'https://facebook.com/prolab',
        }),
      });

      await _remoteConfig.fetchAndActivate();

      _showPaymentClick = _remoteConfig.getBool('show_payment_click');
      _showPaymentPayme = _remoteConfig.getBool('show_payment_payme');
      _iosShowLocalPayments = _remoteConfig.getBool('ios_show_local_payments');
      _supportUrl = _remoteConfig.getString('support_url');
      _privacyUrl = _remoteConfig.getString('privacy_policy_url');
      _termsUrl = _remoteConfig.getString('terms_url');
      _paymeMerchantId = _remoteConfig.getString('payme_merchant_id');

      _showCenterButton = _remoteConfig.getBool('show_center_button');
      _centerButtonUrl = _remoteConfig.getString('center_button_url');
      _centerButtonLabel = _remoteConfig.getString('center_button_label');

      final socialJson = _remoteConfig.getString('social_links');
      if (socialJson.isNotEmpty) {
        final Map<String, dynamic> decoded = jsonDecode(socialJson);
        _socialLinks = decoded.map((key, value) => MapEntry(key, value.toString()));
      }

    } catch (e) {
      if (kDebugMode) {
        print("Remote Config Error: $e");
      }
    }
  }

  bool get showPaymentClick => _showPaymentClick;
  bool get showPaymentPayme => _showPaymentPayme;
  bool get iosShowLocalPayments => _iosShowLocalPayments;
  String get supportUrl => _supportUrl;
  String get privacyUrl => _privacyUrl;
  String get termsUrl => _termsUrl;
  String get paymeMerchantId => _paymeMerchantId;
  Map<String, String> get socialLinks => _socialLinks;

  bool get showCenterButton => _showCenterButton;
  String get centerButtonUrl => _centerButtonUrl;
  String get centerButtonLabel => _centerButtonLabel;
}