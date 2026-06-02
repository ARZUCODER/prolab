import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/data/models/test_result_model.dart';
import 'package:prolab/data/models/test_session_model.dart';
import 'package:prolab/data/repositories/test_repository.dart';
import 'package:prolab/data/repositories/test_results_repository.dart';
import 'package:prolab/data/repositories/test_session_repository.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/home/presentation/bloc/home_bloc.dart';
import 'package:prolab/features/home/presentation/bloc/home_event.dart';
import 'package:prolab/features/home/presentation/bloc/home_state.dart';
import 'package:prolab/presentation/widgets/glassmorphic_card.dart';
import 'package:prolab/presentation/widgets/loading_indicator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeBloc(
        testRepository: context.read<TestRepository>(),
        sessionRepository: context.read<TestSessionRepository>(),
        resultsRepository: context.read<TestResultsRepository>(),
        authBloc: context.read<AuthBloc>(),
      )..add(LoadHomeData()),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text('home_screen_title'.tr(), style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          centerTitle: true,
          automaticallyImplyLeading: false,
        ),
        body: const HomeView(),
      ),
    );
  }
}

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        switch (state.status) {
          case HomeStatus.loading:
          case HomeStatus.initial:
            return const LoadingIndicator();
          case HomeStatus.failure:
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      state.errorMessage ?? 'error_generic'.tr(),
                      style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => context.read<HomeBloc>().add(LoadHomeData()),
                      icon: const Icon(Icons.refresh),
                      label: Text("error_retry_button".tr()),
                    )
                  ],
                ),
              ),
            );
          case HomeStatus.success:
            final visibleTests = state.tests.where((t) => t.id != 'complex_analysis_v1').toList();

            if (visibleTests.isEmpty) {
              return Center(child: Text('home_no_tests_available'.tr(), style: TextStyle(color: Theme.of(context).colorScheme.onSurface)));
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: visibleTests.length,
              itemBuilder: (context, index) {
                final test = visibleTests[index];
                final session = state.inProgressSessions.firstWhereOrNull((s) => s.testId == test.id);
                final testResults = state.completedResults.where((r) => r.testId == test.id).toList();
                final lastResult = testResults.isNotEmpty ? testResults.first : null;
                return TestCard(test: test, session: session, lastResult: lastResult);
              },
            );
        }
      },
    );
  }
}

class TestCard extends StatelessWidget {
  final TestModel test;
  final TestSessionModel? session;
  final TestResultModel? lastResult;
  const TestCard({super.key, required this.test, this.session, this.lastResult});

  Map<String, Gradient> _getGradientsForTag(String tag) {
    if (tag.toUpperCase() == 'PREMIUM' || tag.toUpperCase() == 'CYBER') {
      return {
        'background': const LinearGradient(colors: [Color(0xFF00C6FF), Color(0xFF0072FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        'border': const LinearGradient(colors: [Color(0xFF55EAFF), Color(0xFF0055FF)], begin: Alignment.topLeft, end: Alignment.bottomRight)
      };
    } else if (tag.toUpperCase() == 'PRO') {
      return {
        'background': const LinearGradient(colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        'border': const LinearGradient(colors: [Color(0xFFD980FA), Color(0xFF8000FF)], begin: Alignment.topLeft, end: Alignment.bottomRight)
      };
    } else {
      return {
        'background': const LinearGradient(colors: [Color(0xFF007BFF), Color(0xFF0056D6)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        'border': const LinearGradient(colors: [Color(0xFF66A6FF), Color(0xFF0044AA)], begin: Alignment.topLeft, end: Alignment.bottomRight)
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.languageCode;
    final textTheme = Theme.of(context).textTheme;
    String buttonText = test.tag;
    String status = 'new';

    if (session != null) {
      status = 'session';
      buttonText = 'home_button_resume'.tr();
    } else if (lastResult != null) {
      switch (lastResult!.status) {
        case 'pending_payment':
          status = 'pending_payment';
          buttonText = "home_button_view_result".tr();
          break;
        case 'processing':
        case 'processing_ai':
          status = 'processing';
          buttonText = "home_button_processing".tr();
          break;
        case 'completed':
        case 'paid':
          status = 'completed';
          buttonText = "home_button_results".tr();
          break;
        case 'failed':
          status = 'failed';
          buttonText = "home_button_error_retry".tr();
          break;
      }
    } else if (test.isFree) {
      buttonText = "home_free_test_tag".tr();
    }

    final gradients = _getGradientsForTag(test.tag);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: GestureDetector(
        onTap: () {
          switch (status) {
            case 'session':
              context.push('/test_taking', extra: test);
              break;
            case 'pending_payment':
              context.push('/payment', extra: {'resultId': lastResult!.id, 'test': test});
              break;
            case 'processing':
            case 'completed':
              context.push('/results/${lastResult!.id}');
              break;
            default:
              context.push('/test_intro', extra: test);
          }
        },
        child: GlassmorphicCard(
          backgroundGradient: gradients['background'],
          borderGradient: gradients['border'],
          borderRadius: BorderRadius.circular(24),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(test.getLocalizedTitle(locale), style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 22, height: 1.2)),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.3), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.3), width: 1)),
                    child: Text(buttonText.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(test.getLocalizedDescription(locale), maxLines: 3, overflow: TextOverflow.ellipsis, style: textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.9), height: 1.4)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(Icons.access_time_filled, size: 18, color: Colors.white.withOpacity(0.9)),
                  const SizedBox(width: 6),
                  Text('home_test_duration'.tr(args: [test.durationMinutes.toString()]), style: TextStyle(color: Colors.white.withOpacity(0.95), fontWeight: FontWeight.w500)),
                  const Spacer(),
                  if (!test.isFree && status == 'new')
                    Text('${test.price.toStringAsFixed(0)} ${'currency_sum'.tr()}', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(color: Colors.black.withOpacity(0.3), blurRadius: 4, offset: const Offset(0, 2))])),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}