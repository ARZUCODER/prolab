import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class TestResultModel extends Equatable {
  final String id;
  final String userId;
  final String testId;
  final Map<String, dynamic> answers;
  final String status;
  final Timestamp? createdAt;
  final Map<String, dynamic>? scores;
  final String? aiAnalysis;
  final String? debugSentPrompt;
  final String? debugErrorDetails;

  const TestResultModel({
    required this.id,
    required this.userId,
    required this.testId,
    required this.answers,
    required this.status,
    this.createdAt,
    this.scores,
    this.aiAnalysis,
    this.debugSentPrompt,
    this.debugErrorDetails,
  });

  factory TestResultModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;
    return TestResultModel(
      id: snap.id,
      userId: data['userId'] ?? '',
      testId: data['testId'] ?? '',
      answers: data['answers'] != null ? Map<String, dynamic>.from(data['answers']) : {},
      status: data['status'] ?? 'unknown',
      createdAt: data['createdAt'] == null ? null : (data['createdAt'] as Timestamp),
      scores: data['scores'] != null ? Map<String, dynamic>.from(data['scores']) : null,
      aiAnalysis: data['aiAnalysis'],
      debugSentPrompt: data['debug_sentPrompt'],
      debugErrorDetails: data['debug_errorDetails'],
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    testId,
    answers,
    status,
    createdAt,
    scores,
    aiAnalysis,
    debugSentPrompt,
    debugErrorDetails,
  ];
}