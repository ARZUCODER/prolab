import 'package:equatable/equatable.dart';

class OptionModel extends Equatable {
  final Map<String, String> text;
  final dynamic value;
  final String? style;

  const OptionModel({
    required this.text,
    required this.value,
    this.style,
  });

  factory OptionModel.fromMap(Map<String, dynamic> map) {
    return OptionModel(
      text: Map<String, String>.from(map['text'] ?? {}),
      value: map['value'],
      style: map['style'],
    );
  }

  String getLocalizedText(String languageCode) {
    return text[languageCode] ?? text['uz'] ?? 'Variant';
  }

  @override
  List<Object?> get props => [text, value, style];
}