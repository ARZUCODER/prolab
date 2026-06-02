import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:ui';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/core/services/remote_config_service.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/features/payment/presentation/bloc/payment_cubit.dart';
import 'package:prolab/features/payment/presentation/bloc/payment_state.dart';
import 'package:prolab/presentation/widgets/background_wrapper.dart';
import 'package:prolab/presentation/widgets/glassmorphic_card.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentScreen extends StatelessWidget {
  final String resultId;
  final TestModel test;

  const PaymentScreen({
    super.key,
    required this.resultId,
    required this.test,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PaymentCubit(resultId: resultId, test: test),
      child: BackgroundWrapper(
        child: PaymentView(test: test, resultId: resultId),
      ),
    );
  }
}

class PaymentView extends StatelessWidget {
  final TestModel test;
  final String resultId;

  const PaymentView({super.key, required this.test, required this.resultId});

  Future<void> _launchSmartUrl(String urlString, BuildContext context) async {
    final uri = Uri.parse(urlString);
    try {
      // Avval ilovada (masalan Payme ilovasida) ochishga harakat qiladi
      final bool nativeAppLaunched = await launchUrl(
        uri,
        mode: LaunchMode.externalNonBrowserApplication,
      );
      if (!nativeAppLaunched) {
        throw Exception("error_app_not_found".tr());
      }
    } catch (e) {
      // Agar ilova bo'lmasa, brauzerda ochadi
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _initiateClickPayment(BuildContext context) async {
    context.read<PaymentCubit>().setPaymentPending();
    try {
      final functions = FirebaseFunctions.instanceFor(region: 'us-central1');
      final callable = functions.httpsCallable('createClickInvoice');

      final response = await callable.call(<String, dynamic>{
        'resultId': resultId,
        'amount': test.price,
        'testId': test.id,
      });

      final url = response.data['paymentUrl'];
      if (url != null) {
        await _launchSmartUrl(url, context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('payment_error'.tr())));
      }
    }
  }

  Future<void> _initiatePaymePayment(BuildContext context) async {
    context.read<PaymentCubit>().setPaymentPending();
    try {
      final merchantId = RemoteConfigService().paymeMerchantId;
      final amountTiyin = (test.price * 100).toInt();

      // 1. Tilni aniqlash (uz, ru, en)
      String lang = context.locale.languageCode;
      if (!['uz', 'ru', 'en'].contains(lang)) {
        lang = 'uz';
      }

      // 2. Qaytish manzili (Return URL)
      // Bu parametr brauzerda xato bermasligi uchun juda muhim!
      const String returnUrl = "https://myprolab.uz";

      // 3. Parametrlarni yig'ish
      // m = Merchant ID
      // ac.order_id = Account ID
      // a = Amount (tiyin)
      // l = Language (til)
      // c = Callback/Return URL (qaytish manzili)
      final String params =
          "m=$merchantId;ac.order_id=$resultId;a=$amountTiyin;l=$lang;c=$returnUrl";

      final String encodedParams = base64Encode(utf8.encode(params));
      final String url = "https://checkout.paycom.uz/$encodedParams";

      await _launchSmartUrl(url, context);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('payment_error'.tr())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isIos = Platform.isIOS;
    final locale = context.locale.languageCode;
    final remoteConfig = RemoteConfigService();
    final neonCyan = const Color(0xFF00E5FF);
    final textGlow = [
      Shadow(color: neonCyan.withOpacity(0.5), blurRadius: 8, offset: Offset.zero)
    ];

    bool showLocals = !isIos || (isIos && remoteConfig.iosShowLocalPayments);

    return BlocListener<PaymentCubit, PaymentState>(
      listener: (context, state) {
        if (state.status == PaymentStatus.verified) {
          context.go('/results/$resultId');
        } else if (state.status == PaymentStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'payment_error'.tr()),
                backgroundColor: Colors.red,
              ),
            );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('payment_title'.tr().toUpperCase(),
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  shadows: textGlow)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
          ),
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: BlocBuilder<PaymentCubit, PaymentState>(
                    builder: (context, state) {
                      if (state.status == PaymentStatus.verified) {
                        return Center(child: CircularProgressIndicator(color: neonCyan));
                      }

                      if (state.status == PaymentStatus.pending) {
                        return _buildPendingState(context);
                      }

                      final storeProduct = state.product;
                      final bool forceShowApple = isIos;

                      String displayPrice;
                      if (storeProduct != null) {
                        displayPrice = storeProduct.price;
                      } else if (isIos) {
                        if (test.price > 20000) {
                          displayPrice = "\$2.99";
                        } else {
                          displayPrice = "\$1.99";
                        }
                      } else {
                        displayPrice = '${test.price.toStringAsFixed(0)} ${'currency_sum'.tr()}';
                      }

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildCyberInfoCard(theme, locale, neonCyan, displayPrice),

                          const SizedBox(height: 40),

                          Text(
                            "payment_select_method".tr(),
                            style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white.withOpacity(0.8),
                                letterSpacing: 0.5
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),

                          if (storeProduct != null || forceShowApple)
                            _CyberGradientButton(
                              label: isIos
                                  ? "payment_apple_pay".tr()
                                  : "payment_google_play".tr(args: [displayPrice]),
                              icon: isIos ? Icons.apple : Icons.shop,
                              gradient: isIos
                                  ? const LinearGradient(colors: [Colors.black, Colors.grey])
                                  : const LinearGradient(colors: [Color(0xFF34A853), Color(0xFF0F9D58)]),
                              shadowColor: isIos ? Colors.white : const Color(0xFF34A853),
                              onTap: () {
                                if (storeProduct != null) {
                                  context.read<PaymentCubit>().buyProduct();
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("visual_preview_only".tr())),
                                  );
                                }
                              },
                            ),

                          if (showLocals) ...[
                            if (storeProduct != null || forceShowApple) const SizedBox(height: 20),

                            if (remoteConfig.showPaymentClick)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 20.0),
                                child: _CyberGradientButton(
                                  label: "payment_method_click".tr(),
                                  imagePath: 'assets/images/click_logo.png',
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF00308F), Color(0xFF007FFF)],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                  shadowColor: const Color(0xFF007FFF),
                                  onTap: () => _initiateClickPayment(context),
                                ),
                              ),

                            if (remoteConfig.showPaymentPayme)
                              _CyberGradientButton(
                                label: "payment_method_payme".tr(),
                                imagePath: 'assets/images/payme_logo.png',
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF00695C), Color(0xFF00E5FF)],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                shadowColor: const Color(0xFF00E5FF),
                                onTap: () => _initiatePaymePayment(context),
                              ),
                          ],

                          const SizedBox(height: 40),

                          Center(
                            child: TextButton(
                              onPressed: () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go('/home');
                                }
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white.withOpacity(0.8),
                              ),
                              child: Text(
                                "btn_cancel".tr(),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.white.withOpacity(0.5),
                                ),
                              ),
                            ),
                          )
                        ],
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCyberInfoCard(ThemeData theme, String locale, Color neonCyan, String priceText) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A1A2F).withOpacity(0.85),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: neonCyan.withOpacity(0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: neonCyan.withOpacity(0.15),
            blurRadius: 25,
            spreadRadius: 0,
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
            child: Column(
              children: [
                Text(
                  test.getLocalizedTitle(locale),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: neonCyan.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: neonCyan.withOpacity(0.3)),
                  ),
                  child: Text(
                    "payment_premium_badge".tr(),
                    style: TextStyle(
                        color: neonCyan,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        letterSpacing: 1.2
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  priceText,
                  style: theme.textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      shadows: [
                        Shadow(color: neonCyan.withOpacity(0.8), blurRadius: 15),
                      ]
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "payment_full_analysis".tr(),
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPendingState(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GlassmorphicCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: Color(0xFF00E5FF)),
              const SizedBox(height: 24),
              Text(
                "payment_pending_title".tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 12),
              Text(
                "payment_pending_subtitle".tr(),
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.7)),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => context.go('/home'),
                child: Text("btn_back".tr(),
                    style: const TextStyle(color: Color(0xFFFF5252))),
              )
            ],
          ),
        ),
      ],
    );
  }
}

class _CyberGradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String? imagePath;
  final LinearGradient gradient;
  final Color shadowColor;
  final VoidCallback onTap;

  const _CyberGradientButton({
    required this.label,
    this.icon,
    this.imagePath,
    required this.gradient,
    required this.shadowColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: gradient,
        boxShadow: [
          BoxShadow(
            color: shadowColor.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          splashColor: Colors.white.withOpacity(0.2),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: 50,
                  height: 50,
                  child: Center(
                    child: icon != null
                        ? Icon(icon, size: 32, color: Colors.white)
                        : imagePath != null
                        ? Image.asset(
                      imagePath!,
                      height: 38,
                      fit: BoxFit.contain,
                      errorBuilder: (c, o, s) => const Icon(Icons.payment, color: Colors.white),
                    )
                        : const SizedBox(),
                  ),
                ),
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(
                    width: 40,
                    child: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white54)
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}