import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:prolab/admin_panel/data/repositories/admin_content_repository.dart';
import 'package:prolab/data/models/news_model.dart';

abstract class AdminNewsState extends Equatable {
  const AdminNewsState();
  @override
  List<Object?> get props => [];
}
class AdminNewsLoading extends AdminNewsState {}
class AdminNewsLoaded extends AdminNewsState {
  final List<NewsModel> news;
  const AdminNewsLoaded(this.news);
  @override
  List<Object?> get props => [news];
}
class AdminNewsError extends AdminNewsState {
  final String message;
  const AdminNewsError(this.message);
}

class AdminNewsCubit extends Cubit<AdminNewsState> {
  final AdminContentRepository _repository;
  StreamSubscription? _subscription;

  AdminNewsCubit(this._repository) : super(AdminNewsLoading()) {
    _loadNews();
  }

  void _loadNews() {
    _subscription?.cancel();
    _subscription = _repository.getNews().listen(
          (data) => emit(AdminNewsLoaded(data)),
      onError: (e) => emit(AdminNewsError(e.toString())),
    );
  }

  Future<void> deleteNews(String id) async {
    try {
      await _repository.deleteNews(id);
    } catch (e) {
      emit(AdminNewsError(e.toString()));
      _loadNews();
    }
  }

  Future<void> importJson(List<dynamic> data) async {
    try {
      await _repository.bulkCreateNews(data);
    } catch (e) {
      emit(AdminNewsError("Import xatosi: $e"));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}