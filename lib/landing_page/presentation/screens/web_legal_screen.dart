import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/features/legal/data/repositories/legal_repository.dart';
import 'package:prolab/presentation/widgets/cyber_background.dart';

class WebLegalScreen extends StatelessWidget {
  final LegalDocumentType type;

  const WebLegalScreen({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final content = LegalRepository().getDocumentContent(type, lang);
    final title = type == LegalDocumentType.termsOfService ? "terms_of_use".tr() : "privacy_policy".tr();

    return Scaffold(
      body: CyberBackground(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              color: Colors.black.withOpacity(0.5),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => context.go('/'),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const Spacer(),
                  _LangSwitch(),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 800),
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: MarkdownBody(
                      data: content,
                      styleSheet: MarkdownStyleSheet(
                        h1: const TextStyle(color: Color(0xFF00F0FF), fontSize: 32, fontWeight: FontWeight.bold),
                        h2: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, height: 2),
                        p: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.6),
                        listBullet: const TextStyle(color: Colors.white70),
                        strong: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LangSwitch extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DropdownButton<Locale>(
      value: context.locale,
      dropdownColor: Colors.black,
      underline: const SizedBox(),
      icon: const Icon(Icons.language, color: Colors.white),
      onChanged: (val) {
        if (val != null) context.setLocale(val);
      },
      items: const [
        DropdownMenuItem(value: Locale('uz'), child: Text("O'zbek", style: TextStyle(color: Colors.white))),
        DropdownMenuItem(value: Locale('ru'), child: Text("Русский", style: TextStyle(color: Colors.white))),
        DropdownMenuItem(value: Locale('en'), child: Text("English", style: TextStyle(color: Colors.white))),
      ],
    );
  }
}