import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:prolab/data/models/option_model.dart';

class QuestionModel extends Equatable {
  final String id;
  final Map<String, String> text;
  final String displayType;
  final List<OptionModel> options;
  final String? scale;
  final String? keyed;
  final String? correctAnswer;

  const QuestionModel({
    required this.id,
    required this.text,
    required this.displayType,
    required this.options,
    this.scale,
    this.keyed,
    this.correctAnswer,
  });

  factory QuestionModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;
    var optionsData = List<Map<String, dynamic>>.from(data['options'] ?? []);

    return QuestionModel(
      id: snap.id,
      text: Map<String, String>.from(data['text'] ?? {}),
      displayType: data['displayType'] ?? 'vertical_buttons',
      options: optionsData.map((map) => OptionModel.fromMap(map)).toList(),
      scale: data['scale'],
      keyed: data['keyed'],
      correctAnswer: data['correctAnswer'],
    );
  }

  String getLocalizedText(String languageCode) {
    return text[languageCode] ?? text['uz'] ?? 'Savol matni topilmadi';
  }

  @override
  List<Object?> get props => [id, text, displayType, options, scale, keyed, correctAnswer];
}