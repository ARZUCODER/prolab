import 'package:equatable/equatable.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

enum PaymentStatus { initial, loading, success, failure, pending, verified }

class PaymentState extends Equatable {
  final PaymentStatus status;
  final ProductDetails? product;
  final String? errorMessage;

  const PaymentState({
    this.status = PaymentStatus.initial,
    this.product,
    this.errorMessage,
  });

  PaymentState copyWith({
    PaymentStatus? status,
    ProductDetails? product,
    String? errorMessage,
  }) {
    return PaymentState(
      status: status ?? this.status,
      product: product ?? this.product,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, product, errorMessage];
}