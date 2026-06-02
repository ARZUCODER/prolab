import 'package:flutter/material.dart';

class BackgroundWrapper extends StatelessWidget {
  final Widget child;

  // Ba'zi hollarda (masalan, intro screen) SafeArea kerak bo'lmasligi mumkin,
  // shuning uchun buni boshqarish imkonini qoldiramiz.
  final bool useSafeArea;

  const BackgroundWrapper({
    super.key,
    required this.child,
    this.useSafeArea = true, // Standart holatda xavfsiz hudud yoqilgan
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Fon ustidagi qoraytirish darajasi
    final overlayColor = isDarkMode
        ? Colors.black.withOpacity(0.6)
        : Colors.black.withOpacity(0.1);

    return Scaffold(
      // Bu muhim: Body AppBar orqasiga ham o'tishi kerak (agar AppBar transparent bo'lsa)
      extendBodyBehindAppBar: true,
      // Klaviatura chiqqanda fon buzilmasligi uchun
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // 1-QAVAT: Fon Rasmi (To'liq ekran)
          Positioned.fill(
            child: Image.asset(
              'assets/images/background_dark.png',
              fit: BoxFit.cover,
            ),
          ),

          // 2-QAVAT: Qoraytirish (Overlay)
          Positioned.fill(
            child: Container(
              color: overlayColor,
            ),
          ),

          // 3-QAVAT: Kontent
          // Agar useSafeArea true bo'lsa, kontent tizim panellari ostiga kirmaydi
          Positioned.fill(
            child: useSafeArea
                ? SafeArea(child: child)
                : child,
          ),
        ],
      ),
    );
  }
}