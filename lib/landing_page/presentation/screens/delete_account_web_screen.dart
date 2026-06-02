import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/presentation/widgets/cyber_background.dart';

class DeleteAccountWebScreen extends StatelessWidget {
  const DeleteAccountWebScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CyberBackground(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.redAccent.withOpacity(0.5)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.warning_amber_rounded, size: 60, color: Colors.redAccent),
                const SizedBox(height: 20),
                Text("profile_delete_account".tr(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                const Text(
                  "Hisobingizni o'chirish uchun mobil ilovaga kiring:\n\n1. Ilovani oching\n2. 'Profil' bo'limiga o'ting\n3. 'Hisobni o'chirish' tugmasini bosing",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () => context.go('/'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white10),
                  child: Text("btn_back".tr()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}