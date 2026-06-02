import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/presentation/widgets/cyber_background.dart';

class WebTermsScreen extends StatelessWidget {
  const WebTermsScreen({super.key});

  final String _termsText = """
# FOYDALANISH SHARTLARI

**So'nggi yangilanish: 15 Dekabr, 2025**

## 1. UMUMIY QOIDALAR
1.1. Ushbu Foydalanish Shartlari siz ("Foydalanuvchi") va "Prolab" mobil ilovasi ("Ilova") o'rtasidagi munosabatlarni tartibga soladi.
1.2. Ilovani yuklab olish va undan foydalanish orqali siz ushbu Shartlarga rozilik bildirasiz.

## 2. XIZMATLAR
2.1. Prolab - bu kasbiy yo'naltirish platformasi.
2.2. Xizmatlar pullik va bepul bo'lishi mumkin.

## 3. TO'LOVLAR
3.1. To'lovlar uchinchi tomon tizimlari (Click, Payme, Google Play, Apple Pay) orqali amalga oshiriladi.
3.2. Raqamli mahsulotlar tabiati tufayli, xizmat ko'rsatilgandan so'ng mablag'lar qaytarilmaydi (texnik xatoliklar bundan mustasno).

## 4. MAS'ULIYAT
4.1. Ilova tavsiyalari maslahat xarakteriga ega. Yakuniy qaror foydalanuvchi zimmasida.

## 5. BOG'LANISH
Email: support@prolab.uz
""";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CyberBackground(
        child: Column(
          children: [
            // --- Header ---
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
                  const Text(
                    "FOYDALANISH SHARTLARI",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),

            // --- Content ---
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
                      data: _termsText,
                      styleSheet: MarkdownStyleSheet(
                        h1: const TextStyle(color: Color(0xFF00F0FF), fontSize: 32, fontWeight: FontWeight.bold),
                        h2: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, height: 2),
                        p: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.6),
                        listBullet: const TextStyle(color: Colors.white70),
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