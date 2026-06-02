import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/presentation/widgets/cyber_background.dart'; // Import

class WebPrivacyScreen extends StatelessWidget {
  const WebPrivacyScreen({super.key});

  final String _privacyText = """... (Eski matn o'z joyida qoladi) ...""";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CyberBackground(
        child: Column(
          children: [
            AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: const Text("Maxfiylik Siyosati", style: TextStyle(color: Colors.white)),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => context.go('/'),
              ),
            ),
            Expanded(
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 900),
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6), // Matn o'qilishi uchun fon
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Markdown(
                    data: _privacyText,
                    styleSheet: MarkdownStyleSheet(
                      h1: const TextStyle(color: Color(0xFF00F0FF), fontSize: 32, fontWeight: FontWeight.bold),
                      h2: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, height: 2),
                      p: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
                      listBullet: const TextStyle(color: Colors.white70),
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