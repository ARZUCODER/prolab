import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:prolab/core/services/remote_config_service.dart';
import 'package:prolab/features/authentication/data/models/user_model.dart';
import 'package:prolab/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:prolab/presentation/widgets/glassmorphic_card.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

const Color kNeonCyan = Color(0xFF00F0FF);

class ProfileHeaderCard extends StatelessWidget {
  final UserModel user;
  const ProfileHeaderCard({super.key, required this.user});

  Future<void> _changePhoto(BuildContext context) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);

    if (file != null && context.mounted) {
      context.read<ProfileCubit>().updateProfile(profileImage: File(file.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassmorphicCard(
      backgroundGradient: LinearGradient(
        colors: [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderGradient: LinearGradient(
        colors: [kNeonCyan.withOpacity(0.5), Colors.transparent],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: kNeonCyan.withOpacity(0.3), blurRadius: 15, spreadRadius: 2)
                    ]
                ),
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.black,
                  child: ClipOval(
                    child: user.photoUrl != null && user.photoUrl!.isNotEmpty
                        ? CachedNetworkImage(
                      imageUrl: user.photoUrl!,
                      fit: BoxFit.cover,
                      width: 80,
                      height: 80,
                      placeholder: (context, url) => const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: kNeonCyan)),
                      errorWidget: (context, error, stackTrace) => Image.asset('assets/images/default_avatar.png'),
                    )
                        : Image.asset('assets/images/default_avatar.png'),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _changePhoto(context),
                child: const CircleAvatar(
                  radius: 14,
                  backgroundColor: kNeonCyan,
                  child: Icon(Icons.camera_alt, size: 14, color: Colors.black),
                ),
              )
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      shadows: [Shadow(color: kNeonCyan, blurRadius: 10)]
                  ),
                ),
                if (user.patronymic != null && user.patronymic!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      user.patronymic!,
                      style: TextStyle(color: Colors.white.withOpacity(0.7)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  final UserModel user;
  final String registrationDate;

  const InfoCard({super.key, required this.user, required this.registrationDate});

  @override
  Widget build(BuildContext context) {
    if (user.email == null && user.phoneNumber == null) {
      return const GlassmorphicCard(
          child: SizedBox(
              height: 150,
              child: Center(
                child: CircularProgressIndicator(color: kNeonCyan),
              )
          )
      );
    }

    return GlassmorphicCard(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 0.0),
      backgroundGradient: LinearGradient(
        colors: [Colors.white.withOpacity(0.08), Colors.white.withOpacity(0.02)],
      ),
      child: Column(
        children: [
          ProfileInfoTile(
            icon: Icons.email_outlined,
            title: 'label_email'.tr(),
            subtitle: user.email ?? 'N/A',
          ),
          const ProfileDivider(),
          ProfileInfoTile(
            icon: Icons.phone_iphone,
            title: 'label_phone'.tr(),
            subtitle: (user.phoneNumber != null && user.phoneNumber!.isNotEmpty)
                ? user.phoneNumber!
                : 'profile_not_set'.tr(),
          ),
          const ProfileDivider(),
          ProfileInfoTile(
            icon: Icons.location_on_outlined,
            title: 'label_address'.tr(),
            subtitle: (user.region != null && user.region!.isNotEmpty)
                ? user.region!
                : 'profile_not_set'.tr(),
          ),
          const ProfileDivider(),
          ProfileInfoTile(
            icon: Icons.cake_outlined,
            title: 'label_dob'.tr(),
            subtitle: (user.dateOfBirth != null && user.dateOfBirth!.isNotEmpty)
                ? user.dateOfBirth!
                : 'profile_not_set'.tr(),
          ),
          const ProfileDivider(),
          ProfileInfoTile(
            icon: Icons.date_range_outlined,
            title: 'label_reg_date'.tr(),
            subtitle: registrationDate,
          ),
        ],
      ),
    );
  }
}

class ActionsCard extends StatelessWidget {
  const ActionsCard({super.key});

  Future<void> _launchUrl(String urlString, {bool isWebView = false}) async {
    if (urlString.isEmpty) return;
    final uri = Uri.parse(urlString);
    try {
      await launchUrl(
          uri,
          mode: isWebView ? LaunchMode.inAppWebView : LaunchMode.externalApplication
      );
    } catch (e) {
      debugPrint("Link error: $e");
    }
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: Text('profile_change_language'.tr(), style: const TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LangOption(title: "O'zbekcha", locale: const Locale('uz'), ctx: dialogContext),
              _LangOption(title: "Русский", locale: const Locale('ru'), ctx: dialogContext),
              _LangOption(title: "English", locale: const Locale('en'), ctx: dialogContext),
              _LangOption(title: "Qaraqalpaqsha", locale: const Locale('kaa'), ctx: dialogContext),
            ],
          ),
        );
      },
    );
  }

  Widget _LangOption({required String title, required Locale locale, required BuildContext ctx}) {
    final isSelected = ctx.locale == locale;

    return ListTile(
      title: Text(
          title,
          style: TextStyle(
              color: isSelected ? kNeonCyan : Colors.white,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
          )
      ),
      trailing: isSelected ? const Icon(Icons.check, color: kNeonCyan) : null,
      onTap: () {
        ctx.setLocale(locale);
        Navigator.of(ctx).pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = RemoteConfigService();

    return GlassmorphicCard(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 0.0),
      backgroundGradient: LinearGradient(
        colors: [Colors.white.withOpacity(0.08), Colors.white.withOpacity(0.02)],
      ),
      child: Column(
        children: [
          ProfileActionTile(
            icon: Icons.language,
            title: 'profile_change_language'.tr(),
            onTap: () => _showLanguageDialog(context),
          ),
          const ProfileDivider(),
          ProfileActionTile(
            icon: Icons.history,
            title: 'profile_history'.tr(),
            onTap: () => context.push('/history'),
          ),
          const ProfileDivider(),
          ProfileActionTile(
            icon: Icons.feedback_outlined,
            title: "admin_feedback_menu".tr(),
            onTap: () => context.push('/feedback'),
          ),
          const ProfileDivider(),
          ProfileActionTile(
            icon: Icons.description_outlined,
            title: 'terms_of_use'.tr(),
            onTap: () => context.push('/legal/terms'),
          ),
          const ProfileDivider(),
          ProfileActionTile(
            icon: Icons.privacy_tip_outlined,
            title: 'privacy_policy'.tr(),
            onTap: () => context.push('/legal/privacy'),
          ),
          const ProfileDivider(),
          ProfileActionTile(
            icon: FontAwesomeIcons.telegram,
            title: "profile_contact_telegram".tr(),
            onTap: () => _launchUrl(config.supportUrl),
          ),
        ],
      ),
    );
  }
}

class DangerZoneCard extends StatelessWidget {
  const DangerZoneCard({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text("dialog_logout_title".tr(), style: const TextStyle(color: Colors.white)),
        content: Text("dialog_logout_content".tr(), style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text("btn_no".tr(), style: const TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.orange),
            child: Text("btn_yes".tr()),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      context.read<ProfileCubit>().logout();
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text("delete_account_dialog_title".tr(), style: const TextStyle(color: Colors.white)),
        content: Text("delete_account_dialog_content".tr(), style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text("delete_account_dialog_cancel".tr(), style: const TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text("delete_account_dialog_confirm".tr()),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      context.read<ProfileCubit>().deleteAccount();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassmorphicCard(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 0.0),
      backgroundGradient: LinearGradient(
        colors: [
          const Color(0xFFEA5455).withOpacity(0.15),
          const Color(0xFFEA5455).withOpacity(0.05)
        ],
      ),
      borderGradient: LinearGradient(
        colors: [
          const Color(0xFFEA5455).withOpacity(0.5),
          const Color(0xFFEA5455).withOpacity(0.1)
        ],
      ),
      child: Column(
        children: [
          ProfileActionTile(
            icon: Icons.logout,
            title: 'profile_logout'.tr(),
            onTap: () => _confirmLogout(context),
            color: const Color(0xFFFF9F43),
            isDanger: true,
          ),
          const ProfileDivider(),
          ProfileActionTile(
            icon: Icons.delete_outline,
            title: 'profile_delete_account'.tr(),
            onTap: () => _deleteAccount(context),
            color: const Color(0xFFFF5252),
            isDanger: true,
          ),
        ],
      ),
    );
  }
}

class SocialLinksSection extends StatelessWidget {
  const SocialLinksSection({super.key});

  Future<void> _launchUrl(String urlString) async {
    if (urlString.isEmpty) return;
    final uri = Uri.parse(urlString);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint("Social link error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final socials = RemoteConfigService().socialLinks;

    return Column(
      children: [
        Text(
          "profile_socials_title".tr(),
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (socials.containsKey('instagram'))
              _SocialBtn(icon: FontAwesomeIcons.instagram, onTap: () => _launchUrl(socials['instagram']!)),
            if (socials.containsKey('telegram'))
              _SocialBtn(icon: FontAwesomeIcons.telegram, onTap: () => _launchUrl(socials['telegram']!)),
            if (socials.containsKey('youtube'))
              _SocialBtn(icon: FontAwesomeIcons.youtube, onTap: () => _launchUrl(socials['youtube']!)),
            if (socials.containsKey('facebook'))
              _SocialBtn(icon: FontAwesomeIcons.facebook, onTap: () => _launchUrl(socials['facebook']!)),
          ],
        ),
      ],
    );
  }

  Widget _SocialBtn({required IconData icon, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: GestureDetector(
        onTap: onTap,
        child: GlassmorphicCard(
          borderRadius: BorderRadius.circular(16),
          padding: const EdgeInsets.all(12),
          child: FaIcon(icon, size: 28, color: Colors.white),
        ),
      ),
    );
  }
}

class ProfileInfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const ProfileInfoTile({super.key, required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          Icon(icon, color: kNeonCyan.withOpacity(0.8), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;
  final bool isDanger;

  const ProfileActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    final tileColor = color ?? Colors.white;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: isDanger
            ? Colors.redAccent.withOpacity(0.2)
            : kNeonCyan.withOpacity(0.1),
        highlightColor: isDanger
            ? Colors.redAccent.withOpacity(0.1)
            : kNeonCyan.withOpacity(0.05),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Row(
            children: [
              Icon(icon, color: tileColor),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                    title,
                    style: TextStyle(
                        color: tileColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 16
                    )
                ),
              ),
              Icon(Icons.chevron_right, color: tileColor.withOpacity(0.7)),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileDivider extends StatelessWidget {
  const ProfileDivider({super.key});
  @override
  Widget build(BuildContext context) {
    return Divider(color: Colors.white.withOpacity(0.1), height: 1, indent: 16, endIndent: 16);
  }
}