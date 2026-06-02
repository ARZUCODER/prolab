import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/results/presentation/bloc/complex_analysis_cubit.dart';
import 'package:prolab/features/results/presentation/bloc/complex_analysis_state.dart';
import 'package:prolab/presentation/widgets/background_wrapper.dart';
import 'package:prolab/presentation/widgets/glassmorphic_card.dart';

class ComplexAnalysisIntroScreen extends StatelessWidget {
  const ComplexAnalysisIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthBloc>().state.user.id;

    return BlocProvider(
      create: (_) => ComplexAnalysisCubit(userId)..checkStatus(),
      child: const _IntroView(),
    );
  }
}

class _IntroView extends StatelessWidget {
  const _IntroView();

  String _getTestName(String typeCode) {
    switch (typeCode.toLowerCase()) {
      case 'riasec':
        return "test_name_riasec".tr();
      case 'eysenck':
        return "test_name_eysenck".tr();
      case 'iq':
        return "test_name_iq".tr();
      default:
        return typeCode.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.pop(),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: BlocConsumer<ComplexAnalysisCubit, ComplexAnalysisState>(
            listener: (context, state) {
              if (state is AnalysisCompleted) {
                context.push('/results/${state.result.id}');
              } else if (state is AnalysisPaidButProcessing) {
                context.push('/results/${state.resultId}');
              }
            },
            builder: (context, state) {
              if (state is AnalysisChecking) {
                return const Center(child: CircularProgressIndicator(color: Color(0xFF00F0FF)));
              }

              if (state is AnalysisError) {
                return Center(child: Text(state.message, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center));
              }

              if (state is AnalysisRequirementsNotMet) {
                return _buildRequirementsWarning(context, state.missingTestTypes);
              }

              final isReadyToPay = state is AnalysisReadyToPay;
              final testModel = isReadyToPay ? state.configTest : null;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.psychology, size: 100, color: Color(0xFF00F0FF)),
                  const SizedBox(height: 30),
                  Text(
                    "results_ai_analysis".tr(),
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "ai_intro_desc".tr(),
                    style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  if (state is AnalysisCompleted || state is AnalysisPaidButProcessing) ...[
                    ElevatedButton(
                      onPressed: () {
                        final resultId = state is AnalysisCompleted
                            ? state.result.id
                            : (state as AnalysisPaidButProcessing).resultId;
                        context.push('/results/$resultId');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text("btn_view_result".tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: () => context.read<ComplexAnalysisCubit>().startNewAnalysis(),
                      child: Text("btn_buy_new_analysis".tr(), style: const TextStyle(color: Colors.white54, decoration: TextDecoration.underline)),
                    )
                  ] else if (isReadyToPay && testModel != null) ...[
                    GlassmorphicCard(
                      child: Column(
                        children: [
                          Text(
                            testModel.isFree
                                ? "home_free_test_tag".tr()
                                : NumberFormat.currency(locale: context.locale.languageCode, symbol: 'currency_sum'.tr(), decimalDigits: 0).format(testModel.price),
                            style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                final userId = context.read<AuthBloc>().state.user.id;
                                final lang = context.locale.languageCode;

                                try {
                                  final resultRef = await FirebaseFirestore.instance.collection('test_results').add({
                                    'userId': userId,
                                    'testId': testModel.id,
                                    'status': testModel.isFree ? 'processing' : 'pending_payment',
                                    'languageCode': lang,
                                    'createdAt': FieldValue.serverTimestamp(),
                                    'answers': {},
                                  });

                                  if (context.mounted) {
                                    if (testModel.isFree) {
                                      context.push('/results/${resultRef.id}');
                                    } else {
                                      context.push('/payment', extra: {
                                        'resultId': resultRef.id,
                                        'test': testModel
                                      });
                                    }
                                  }
                                } catch (e) {
                                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("error_generic".tr())));
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF00F0FF),
                                  foregroundColor: Colors.black,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                              ),
                              child: Text(testModel.isFree ? "btn_start_payment".tr() : "btn_make_payment".tr(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRequirementsWarning(BuildContext context, List<String> missing) {
    return Center(
      child: GlassmorphicCard(
        borderGradient: LinearGradient(colors: [Colors.orange.withOpacity(0.5), Colors.transparent]),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber_rounded, size: 60, color: Colors.orange),
            const SizedBox(height: 20),
            Text(
              "warning_attention".tr(),
              style: const TextStyle(color: Colors.orange, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              "warning_ai_requirements".tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 20),

            ...missing.map((key) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle_outlined, size: 12, color: Color(0xFF00F0FF)),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        _getTestName(key),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00F0FF),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
              ),
              child: Text("btn_solve_tests".tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}