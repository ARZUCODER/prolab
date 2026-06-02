import 'package:equatable/equatable.dart';

class MainNavigationState extends Equatable {
  final int index;

  const MainNavigationState({this.index = 0});

  @override
  List<Object> get props => [index];
}