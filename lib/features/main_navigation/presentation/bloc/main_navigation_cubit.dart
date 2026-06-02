import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prolab/features/main_navigation/presentation/bloc/main_navigation_state.dart';

class MainNavigationCubit extends Cubit<MainNavigationState> {
  MainNavigationCubit() : super(const MainNavigationState());

  void changePage(int index) {
    emit(MainNavigationState(index: index));
  }
}