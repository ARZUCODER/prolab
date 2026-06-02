import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/core/services/audio_service.dart';
import 'package:prolab/data/models/question_model.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/data/repositories/test_repository.dart';
import 'package:prolab/presentation/widgets/glassmorphic_card.dart';
import 'package:prolab/presentation/widgets/loading_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestIntroScreen extends StatelessWidget {
  final TestModel test;

  const TestIntroScreen({super.key, required this.test});

  Future<void> _showFirstTestWarning(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final isFirstTest = prefs.getBool('isFirstTest_${test.id}') ?? true;

    if (isFirstTest && context.mounted) {
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('dialog_important_note'.tr()),
          content: Text("dialog_honest_answers".tr()),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("btn_understood".tr()),
            ),
          ],
        ),
      );
      await prefs.setBool('isFirstTest_${test.id}', false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.languageCode;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(test.getLocalizedTitle(locale), style: TextStyle(color: colorScheme.onSurface)),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.onSurface),
          onPressed: () => context.pop(),
        ),
        iconTheme: IconThemeData(color: colorScheme.onSurface),
      ),
      body: FutureBuilder<List<QuestionModel>>(
        future: context.read<TestRepository>().getQuestionsForTest(test.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator();
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
                child: Text('test_intro_error'.tr(),
                    style: TextStyle(color: colorScheme.onSurface)));
          }
          final questions = snapshot.data!;
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                GlassmorphicCard(
                  child: Column(
                    children: [
                      Text(
                        test.getLocalizedTitle(locale),
                        textAlign: TextAlign.center,
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        test.getLocalizedDescription(locale),
                        textAlign: TextAlign.center,
                        style: textTheme.bodyLarge
                            ?.copyWith(color: colorScheme.onSurface.withOpacity(0.8)),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: _InfoChip(
                              icon: Icons.help_outline,
                              label:
                              '${questions.length} ${'test_intro_questions'.tr()}',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _InfoChip(
                              icon: Icons.timer_outlined,
                              label: 'home_test_duration'.tr(
                                  args: [test.durationMinutes.toString()]),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () async {
                    await _showFirstTestWarning(context);
                    if (context.mounted) {
                      AudioService.play(SoundEffect.testStart);
                      context.pushReplacement('/test_taking', extra: test);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: Text(
                    'test_intro_start_button'.tr(),
                    style: TextStyle(
                        color: colorScheme.onPrimary, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GlassmorphicCard(
      borderRadius: BorderRadius.circular(30),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: colorScheme.onSurface.withOpacity(0.8), size: 20),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: TextStyle(color: colorScheme.onSurface),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}