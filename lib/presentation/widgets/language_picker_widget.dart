import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class LanguagePickerWidget extends StatelessWidget {
  const LanguagePickerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextButton(
      onPressed: () => _showLanguagePicker(context),
      style: TextButton.styleFrom(
        foregroundColor: theme.colorScheme.onSurface,
        backgroundColor: theme.colorScheme.surface.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: theme.colorScheme.onSurface.withOpacity(0.2)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.locale.languageCode.toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_drop_down),
        ],
      ),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    final supportedLocales = context.supportedLocales;
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (builder) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'language_picker_title'.tr(),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: supportedLocales.length,
                separatorBuilder: (_, __) => Divider(color: Colors.white.withOpacity(0.1)),
                itemBuilder: (context, index) {
                  final locale = supportedLocales[index];
                  final langName = _getLangName(locale);
                  final isSelected = context.locale == locale;

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      langName,
                      style: TextStyle(
                        color: isSelected ? const Color(0xFF00F0FF) : Colors.white,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check, color: Color(0xFF00F0FF))
                        : null,
                    onTap: () {
                      context.setLocale(locale);
                      Navigator.of(context).pop();
                    },
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  String _getLangName(Locale locale) {
    switch (locale.languageCode) {
      case 'uz':
        return 'lang_uz'.tr();
      case 'ru':
        return 'lang_ru'.tr();
      case 'en':
        return 'lang_en'.tr();
      case 'kaa':
        return 'lang_kaa'.tr();
      default:
        return locale.languageCode.toUpperCase();
    }
  }
}