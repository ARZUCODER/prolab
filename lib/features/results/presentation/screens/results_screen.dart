import 'dart:io';
import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/data/models/test_result_model.dart';
import 'package:prolab/data/repositories/test_repository.dart';
import 'package:prolab/data/repositories/test_results_repository.dart';
import 'package:prolab/features/results/presentation/bloc/results_cubit.dart';
import 'package:prolab/features/results/presentation/bloc/results_state.dart';
import 'package:prolab/features/results/presentation/widgets/riasec_bar_chart.dart';
import 'package:prolab/presentation/widgets/background_wrapper.dart';
import 'package:prolab/presentation/widgets/glassmorphic_card.dart';
import 'package:prolab/presentation/widgets/loading_indicator.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class ResultsScreen extends StatelessWidget {
  final String resultId;

  const ResultsScreen({super.key, required this.resultId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ResultsCubit(
        resultsRepository: context.read<TestResultsRepository>(),
        testRepository: context.read<TestRepository>(),
        resultId: resultId,
      ),
      child: BackgroundWrapper(child: ResultsView()),
    );
  }
}

class ResultsView extends StatelessWidget {
  final ScreenshotController screenshotController = ScreenshotController();

  ResultsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ResultsCubit, ResultsState>(
      builder: (context, state) {
        final testTitle = state.test?.getLocalizedTitle(context.locale.languageCode) ?? 'results_title'.tr();
        final theme = Theme.of(context);

        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(testTitle, style: TextStyle(color: theme.colorScheme.onSurface)),
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
              onPressed: () => context.go('/home'),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
          ),
          body: Screenshot(
            controller: screenshotController,
            child: switch (state.status) {
              ResultsStatus.loading => const LoadingIndicator(),
              ResultsStatus.processing => _ProcessingView(result: state.result),
              ResultsStatus.success => _SuccessView(result: state.result!, test: state.test!),
              ResultsStatus.failure => _FailureView(
                message: state.errorMessage ?? 'error_generic'.tr(),
              ),
            },
          ),
          bottomNavigationBar: state.status == ResultsStatus.success
              ? _ActionsBar(screenshotController: screenshotController)
              : null,
        );
      },
    );
  }
}

class _ProcessingView extends StatelessWidget {
  final TestResultModel? result;
  const _ProcessingView({this.result});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: GlassmorphicCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 24),
              Text(
                'results_processing_title'.tr(),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.onSurface, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                "results_processing_subtitle".tr(),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.8)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  final TestResultModel result;
  final TestModel test;
  const _SuccessView({required this.result, required this.test});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (result.scores != null) ...[
            _StandardAnalysisCard(result: result, test: test),
            const SizedBox(height: 16),
          ],
          _AiAnalysisCard(analysis: result.aiAnalysis ?? "results_ai_not_found".tr()),
          const SizedBox(height: 90),
        ],
      ),
    );
  }
}

class _FailureView extends StatelessWidget {
  final String message;
  const _FailureView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 60),
            const SizedBox(height: 16),
            Text("results_error".tr(), style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                context.read<ResultsCubit>().retryAiGeneration(context.locale.languageCode);
              },
              icon: const Icon(Icons.refresh),
              label: Text("btn_retry_free".tr()),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F0FF), foregroundColor: Colors.black),
            )
          ],
        ),
      ),
    );
  }
}

class _StandardAnalysisCard extends StatelessWidget {
  final TestResultModel result;
  final TestModel test;

  const _StandardAnalysisCard({required this.result, required this.test});

  Widget _buildContent(BuildContext context) {
    switch (test.testType) {
      case 'riasec':
        return RiasecBarChart(scores: result.scores!);
      case 'eysenck':
        return _EysenckScoresView(scores: result.scores!);
      case 'iq':
        return _IqScoresView(scores: result.scores!);
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassmorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'results_your_scores'.tr(),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface
            ),
          ),
          const SizedBox(height: 24),
          _buildContent(context),
        ],
      ),
    );
  }
}

class _EysenckScoresView extends StatelessWidget {
  final Map<String, dynamic> scores;
  const _EysenckScoresView({required this.scores});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titles = {'E': 'eysenck_extraversion'.tr(), 'N': 'eysenck_neuroticism'.tr(), 'L': 'eysenck_lie'.tr()};
    return Column(
      children: scores.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(titles[entry.key] ?? entry.key, style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.bold)),
                  Text('${entry.value}', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (entry.value as int) / 24.0,
                  minHeight: 10,
                  backgroundColor: theme.colorScheme.onSurface.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _IqScoresView extends StatelessWidget {
  final Map<String, dynamic> scores;
  const _IqScoresView({required this.scores});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final correct = scores['correctAnswers'] as int? ?? 0;
    final total = scores['totalQuestions'] as int? ?? 1;
    final percentage = total > 0 ? (correct / total * 100) : 0;

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              height: 150,
              width: 150,
              child: CircularProgressIndicator(
                value: percentage / 100,
                strokeWidth: 12,
                backgroundColor: theme.colorScheme.onSurface.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
              ),
            ),
            Column(
              children: [
                Text(
                  '${percentage.toStringAsFixed(0)}%',
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            )
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'results_correct_answers'.tr(args: [total.toString(), correct.toString()]),
          style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.8)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _AiAnalysisCard extends StatelessWidget {
  final String analysis;
  const _AiAnalysisCard({required this.analysis});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassmorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "results_ai_analysis".tr(),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          MarkdownBody(
            data: analysis,
            styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
              p: theme.textTheme.bodyLarge?.copyWith(height: 1.6, color: theme.colorScheme.onSurface.withOpacity(0.9)),
              h1: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
              h2: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
              listBullet: TextStyle(color: theme.colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionsBar extends StatelessWidget {
  final ScreenshotController screenshotController;

  const _ActionsBar({required this.screenshotController});

  Future<void> _shareScreenshot(BuildContext context) async {
    final state = context.read<ResultsCubit>().state;
    final result = state.result;
    final test = state.test;

    if (result == null || test == null || result.scores == null) return;

    try {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Rasm tayyorlanmoqda..."), duration: Duration(seconds: 1)));

      final double pixelRatio = MediaQuery.of(context).devicePixelRatio;

      final Uint8List imageBytes = await screenshotController.captureFromWidget(
        Container(
          width: 1080,
          padding: const EdgeInsets.all(40),
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/background_dark.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.psychology, size: 60, color: Color(0xFF00F0FF)),
                  const SizedBox(width: 15),
                  const Text(
                    "PROLAB",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 5
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              Theme(
                data: ThemeData.dark(),
                child: GlassmorphicCard(
                  backgroundGradient: LinearGradient(
                      colors: [Colors.black.withOpacity(0.6), Colors.black.withOpacity(0.4)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight
                  ),
                  child: Column(
                    children: [
                      Text(
                        test.getLocalizedTitle(context.locale.languageCode),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 20),
                      _StandardAnalysisCard(result: result, test: test),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 60),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "share_watermark".tr(),
                        style: const TextStyle(color: Colors.white70, fontSize: 20),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "www.myprolab.uz",
                        style: TextStyle(color: Color(0xFF00F0FF), fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),

                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.all(5),
                    child: const Icon(Icons.qr_code_2, size: 90, color: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
        delay: const Duration(milliseconds: 100),
        pixelRatio: 2.0,
      );

      final directory = await getTemporaryDirectory();
      final imagePath = await File('${directory.path}/prolab_result.png').create();
      await imagePath.writeAsBytes(imageBytes);

      final box = context.findRenderObject() as RenderBox?;
      final sharePositionOrigin = box != null ? box.localToGlobal(Offset.zero) & box.size : null;

      await Share.shareXFiles(
        [XFile(imagePath.path)],
        text: "results_share_text".tr() + "\n\n📲 Prolab ilovasini yuklab oling!",
        sharePositionOrigin: sharePositionOrigin,
      );
    } catch (e) {
      debugPrint("Share error: $e");
      if(context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('error_generic'.tr())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.watch<ResultsCubit>().state;
    final currentTest = state.test;
    final allTests = state.allTests;
    if (currentTest == null) return const SizedBox.shrink();

    final currentIndex = allTests.indexWhere((t) => t.id == currentTest.id);
    final hasNextTest = currentIndex != -1 && currentIndex < allTests.length - 1;
    final nextTest = hasNextTest ? allTests[currentIndex + 1] : null;

    bool suggestAiAnalysis = false;
    if (currentTest.testType == 'iq' || (nextTest != null && nextTest.id == 'complex_analysis_v1')) {
      suggestAiAnalysis = true;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _ActionButton(
            icon: Icons.share_outlined,
            label: 'results_share'.tr(),
            onTap: () => _shareScreenshot(context),
          ),
          _ActionButton(
            icon: Icons.refresh,
            label: 'results_retry'.tr(),
            onTap: () {
              if (currentTest.id == 'complex_analysis_v1') {
                context.read<ResultsCubit>().retryAiGeneration(context.locale.languageCode);
              } else {
                context.pushReplacement('/test_intro', extra: currentTest);
              }
            },
          ),

          if (suggestAiAnalysis)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 12.0),
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.push('/complex_analysis');
                  },
                  icon: const Icon(Icons.psychology),
                  label: Text("label_ai_analysis_short".tr(), overflow: TextOverflow.ellipsis),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00F0FF),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            )
          else if (hasNextTest && nextTest!.id != 'complex_analysis_v1')
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 12.0),
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.pushReplacement('/test_intro', extra: nextTest);
                  },
                  icon: const Icon(Icons.arrow_forward),
                  label: Text("results_next_test".tr(), overflow: TextOverflow.ellipsis),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: theme.colorScheme.onSurface.withOpacity(0.8)),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.8)),
            ),
          ],
        ),
      ),
    );
  }
}