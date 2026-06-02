import 'dart:async';
import 'dart:io' show Platform;
import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/features/payment/presentation/bloc/payment_state.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

class PaymentCubit extends Cubit<PaymentState> {
  final String resultId;
  final TestModel test;
  late final StreamSubscription<List<PurchaseDetails>> _iapSubscription;
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  StreamSubscription<DocumentSnapshot>? _resultSubscription;

  PaymentCubit({required this.resultId, required this.test})
      : super(const PaymentState()) {

    final Stream<List<PurchaseDetails>> purchaseUpdated = _inAppPurchase.purchaseStream;
    _iapSubscription = purchaseUpdated.listen(
          (purchaseDetailsList) => _listenToPurchaseUpdates(purchaseDetailsList),
      onDone: () => _iapSubscription.cancel(),
      onError: (error) => emit(state.copyWith(status: PaymentStatus.failure, errorMessage: "payment_error")),
    );

    _listenToPaymentStatus();
    _initializeIAP();
  }

  void _listenToPaymentStatus() {
    _resultSubscription?.cancel();

    _resultSubscription = FirebaseFirestore.instance
        .collection('test_results')
        .doc(resultId)
        .snapshots(includeMetadataChanges: true)
        .listen((snapshot) {

      if (!snapshot.exists) return;

      final data = snapshot.data();
      final status = data?['status'];

      if (state.status == PaymentStatus.verified) return;

      if (_isPaidStatus(status)) {
        emit(state.copyWith(status: PaymentStatus.verified));
      } else {
        if (state.status == PaymentStatus.loading) {
          emit(state.copyWith(status: PaymentStatus.pending));
        }
      }
    }, onError: (e) {
      emit(state.copyWith(
          status: PaymentStatus.failure,
          errorMessage: "error_network_request_failed"
      ));
    });
  }

  bool _isPaidStatus(String? status) {
    return status == 'paid' ||
        status == 'processing' ||
        status == 'processing_ai' ||
        status == 'completed';
  }

  void setPaymentPending() {
    if (state.status == PaymentStatus.verified) return;
    emit(state.copyWith(status: PaymentStatus.pending));
  }

  Future<void> _initializeIAP() async {
    try {
      final bool available = await _inAppPurchase.isAvailable();
      if (!available) return;

      if (test.productId != null && test.productId!.isNotEmpty) {
        await _loadProducts();
      }
    } catch (e) {
      if (kDebugMode) print("IAP Init Error: $e");
    }
  }

  Future<void> _loadProducts() async {
    if (state.status == PaymentStatus.verified) return;

    try {
      final Set<String> kIds = {test.productId!};
      final ProductDetailsResponse response = await _inAppPurchase.queryProductDetails(kIds);

      if (response.error != null || response.productDetails.isEmpty) {
        return;
      }

      emit(state.copyWith(
        product: response.productDetails.first,
      ));
    } catch (e) {
      if (kDebugMode) print("Load Products Error: $e");
    }
  }

  Future<void> buyProduct() async {
    if (state.product == null) {
      emit(state.copyWith(status: PaymentStatus.failure, errorMessage: "error_purchase_failed"));
      return;
    }

    emit(state.copyWith(status: PaymentStatus.loading));

    try {
      final PurchaseParam purchaseParam = PurchaseParam(productDetails: state.product!);
      await _inAppPurchase.buyConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      emit(state.copyWith(status: PaymentStatus.failure, errorMessage: "error_purchase_failed"));
    }
  }

  Future<void> _listenToPurchaseUpdates(List<PurchaseDetails> purchaseDetailsList) async {
    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      if (state.status == PaymentStatus.verified) continue;

      if (purchaseDetails.status == PurchaseStatus.pending) {
        emit(state.copyWith(status: PaymentStatus.loading));
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          emit(state.copyWith(status: PaymentStatus.failure, errorMessage: "payment_error"));
        } else if (purchaseDetails.status == PurchaseStatus.purchased || purchaseDetails.status == PurchaseStatus.restored) {

          bool valid = await _verifyPurchase(purchaseDetails);

          if (valid) {
            emit(state.copyWith(status: PaymentStatus.verified));
          } else {
            emit(state.copyWith(status: PaymentStatus.failure, errorMessage: "error_verification_failed"));
          }
        }

        if (purchaseDetails.pendingCompletePurchase) {
          await _inAppPurchase.completePurchase(purchaseDetails);
        }
      }
    }
  }

  Future<bool> _verifyPurchase(PurchaseDetails purchaseDetails) async {
    try {
      final functions = FirebaseFunctions.instanceFor(region: 'us-central1');
      final callable = functions.httpsCallable('verifyGooglePurchase');

      final response = await callable.call(<String, dynamic>{
        'packageName': "com.arzucoder.prolab",
        'productId': purchaseDetails.productID,
        'purchaseToken': purchaseDetails.verificationData.serverVerificationData,
        'resultId': resultId,
        'platform': Platform.isAndroid ? 'android' : 'ios',
      });

      return response.data['status'] == 'success';
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> close() {
    _iapSubscription.cancel();
    _resultSubscription?.cancel();
    return super.close();
  }
}