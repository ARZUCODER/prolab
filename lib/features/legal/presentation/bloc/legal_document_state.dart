import 'package:equatable/equatable.dart';

enum LegalStatus { loading, success, failure }

class LegalDocumentState extends Equatable {
  final LegalStatus status;
  final String title;
  final String content;
  final String? errorMessage;

  const LegalDocumentState({
    this.status = LegalStatus.loading,
    this.title = '',
    this.content = '',
    this.errorMessage,
  });

  LegalDocumentState copyWith({
    LegalStatus? status,
    String? title,
    String? content,
    String? errorMessage,
  }) {
    return LegalDocumentState(
      status: status ?? this.status,
      title: title ?? this.title,
      content: content ?? this.content,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, title, content, errorMessage];
}