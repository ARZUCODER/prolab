import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class TestModel extends Equatable {
  final String id;
  final Map<String, String> title;
  final Map<String, String> description;
  final int durationMinutes;
  final double price;
  final bool isFree;
  final String tag;
  final String testType;
  final String? productId;
  final int order;
  final Map<String, dynamic>? aiConfig;

  const TestModel({
    required this.id,
    required this.title,
    required this.description,
    required this.durationMinutes,
    required this.price,
    required this.isFree,
    required this.tag,
    required this.testType,
    this.productId,
    this.order = 999,
    this.aiConfig,
  });

  factory TestModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;
    return TestModel(
      id: snap.id,
      title: Map<String, String>.from(data['title'] ?? {}),
      description: Map<String, String>.from(data['description'] ?? {}),
      durationMinutes: data['durationMinutes'] ?? 0,
      price: (data['price'] ?? 0.0).toDouble(),
      isFree: data['isFree'] ?? false,
      tag: data['tag'] ?? 'YANGI',
      testType: data['testType'] ?? 'riasec',
      productId: data['productId'] as String?,
      order: data['order'] ?? 999,
      aiConfig: data['aiConfig'] != null ? Map<String, dynamic>.from(data['aiConfig']) : null,
    );
  }

  String getLocalizedTitle(String languageCode) {
    return title[languageCode] ?? title['uz'] ?? 'Noma\'lum Test';
  }

  String getLocalizedDescription(String languageCode) {
    return description[languageCode] ??
        description['uz'] ??
        'Test tavsifi mavjud emas.';
  }

  @override
  List<Object?> get props => [
    id, title, description, durationMinutes, price, isFree, tag, testType, productId, order, aiConfig
  ];
}