import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class TestSessionModel extends Equatable {
  final String id;
  final String userId;
  final String testId;
  final String status;
  final Map<String, dynamic> answers;
  final int currentQuestionIndex;
  final Timestamp updatedAt;

  const TestSessionModel({
    required this.id,
    required this.userId,
    required this.testId,
    required this.status,
    required this.answers,
    required this.currentQuestionIndex,
    required this.updatedAt,
  });

  factory TestSessionModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;
    return TestSessionModel(
      id: snap.id,
      userId: data['userId'],
      testId: data['testId'],
      status: data['status'],
      answers: Map<String, dynamic>.from(data['answers']),
      currentQuestionIndex: data['currentQuestionIndex'] ?? 0,
      updatedAt: data['updatedAt'] == null ? Timestamp.now() : (data['updatedAt'] as Timestamp),
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    testId,
    status,
    answers,
    currentQuestionIndex,
    updatedAt,
  ];
}