import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/presentation/widgets/cyber_background.dart';
import 'package:url_launcher/url_launcher.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  Future<void> _launchUrl(String urlString) async {
    if (urlString.isEmpty) return;
    final uri = Uri.parse(urlString);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint("URL ochishda xato: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CyberBackground(
        child: Column(
          children: [
            _buildAppBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 60),
                    _buildHeroSection(),
                    const SizedBox(height: 60),
                    _buildDownloadButtons(),
                    const SizedBox(height: 100),
                    _buildFooter(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 40, vertical: 20),
      color: Colors.black.withOpacity(0.3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "PROLAB",
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 24,
              letterSpacing: 3,
              color: Colors.white,
              shadows: [Shadow(color: Color(0xFF00F0FF), blurRadius: 15)],
            ),
          ),

          if (!isMobile)
            Row(
              children: [
                _NavButton(
                  title: "privacy_policy".tr(),
                  onTap: () => context.go('/privacy'),
                ),
                const SizedBox(width: 20),
                _NavButton(
                  title: "terms_of_use".tr(),
                  onTap: () => context.go('/terms'),
                ),
              ],
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _buildHeroSection() {
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: DefaultTextStyle(
            style: const TextStyle(
              fontSize: 50,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.2,
              shadows: [Shadow(color: Colors.blueAccent, blurRadius: 20)],
            ),
            textAlign: TextAlign.center,
            child: AnimatedTextKit(
              repeatForever: true,
              animatedTexts: [
                TypewriterAnimatedText(
                  "welcome_subtitle".tr(),
                  textAlign: TextAlign.center,
                  speed: const Duration(milliseconds: 100),
                ),
                TypewriterAnimatedText(
                  "results_ai_analysis".tr(),
                  textAlign: TextAlign.center,
                  speed: const Duration(milliseconds: 100),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          constraints: const BoxConstraints(maxWidth: 700),
          child: Text(
            "welcome_subtitle".tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.white70,
              letterSpacing: 1,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDownloadButtons() {
    return Wrap(
      spacing: 30,
      runSpacing: 20,
      alignment: WrapAlignment.center,
      children: [
        _StoreButton(
          icon: Icons.android,
          label: "Google Play",
          color: const Color(0xFF00F0FF),
          onTap: () => _launchUrl("https://play.google.com/store/apps/details?id=com.arzucoder.prolab"),
        ),
        _StoreButton(
          icon: Icons.apple,
          label: "App Store",
          color: Colors.white,
          onTap: () => _launchUrl("https://apps.apple.com"),
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Column(
      children: [
        Divider(color: Colors.white.withOpacity(0.1)),
        const SizedBox(height: 20),
        Wrap(
          spacing: 20,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            _FooterLink(
              text: "privacy_policy".tr(),
              onTap: () => context.go('/privacy'),
            ),
            _FooterLink(
              text: "terms_of_use".tr(),
              onTap: () => context.go('/terms'),
            ),
            _FooterLink(
              text: "profile_delete_account".tr(),
              onTap: () => context.go('/delete-account'),
              color: Colors.redAccent,
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          "© 2025 Prolab. All rights reserved.",
          style: TextStyle(color: Colors.white30, fontSize: 12),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _NavButton({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      child: Text(
        title,
        style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _StoreButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _StoreButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      hoverColor: color.withOpacity(0.1),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, spreadRadius: 1),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final Color color;

  const _FooterLink({
    required this.text,
    required this.onTap,
    this.color = Colors.grey,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
          text,
          style: TextStyle(color: color, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}