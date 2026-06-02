import 'package:bloc/bloc.dart';
import 'package:prolab/features/splash/presentation/bloc/splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(const SplashState()) {
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Har qanday holatda ham 2 soniyadan keyin login/home ga o'tkazish
    // Internet tekshiruvi bloklamasligi kerak
    await Future.delayed(const Duration(seconds: 1));
    if (!isClosed) {
      emit(state.copyWith(status: SplashStatus.authentication));
    }
  }
}