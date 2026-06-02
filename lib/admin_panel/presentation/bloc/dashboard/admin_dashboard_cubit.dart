import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:prolab/admin_panel/data/repositories/admin_stats_repository.dart';
import 'admin_dashboard_state.dart'; // Ayni papkadagi faylga to'g'ridan-to'g'ri murojaat

class AdminDashboardCubit extends Cubit<AdminDashboardState> {
  final AdminStatsRepository _repository = AdminStatsRepository();

  AdminDashboardCubit() : super(AdminDashboardState()) {
    _init();
  }

  Future<void> _init() async {
    emit(state.copyWith(isLoading: true));
    try {
      final savedSettings = await _repository.loadSavedSettings();

      DateTime start = DateTime(DateTime.now().year, DateTime.now().month, 1);
      DateTime end = DateTime.now();
      bool isAutoSave = false;

      if (savedSettings != null && savedSettings['isAutoSave'] == true) {
        start = DateTime.parse(savedSettings['startDate']);
        end = DateTime.parse(savedSettings['endDate']);
        isAutoSave = true;
      }

      await _loadData(start, end, isAutoSave);

    } catch (e) {
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> updateDateRange(DateTimeRange range) async {
    emit(state.copyWith(isLoading: true));
    if (state.isAutoSave) {
      await _repository.saveSettings(range.start, range.end, true);
    }
    await _loadData(range.start, range.end, state.isAutoSave);
  }

  Future<void> toggleAutoSave(bool value) async {
    emit(state.copyWith(isAutoSave: value));
    await _repository.saveSettings(state.startDate, state.endDate, value);
  }

  Future<void> _loadData(DateTime start, DateTime end, bool isAutoSave) async {
    final statsFuture = _repository.getStats(start, end);
    final activitiesFuture = _repository.getRecentActivitiesWithUserInfo(start, end);

    final results = await Future.wait([statsFuture, activitiesFuture]);
    final stats = results[0] as Map<String, dynamic>;
    final activities = results[1] as List<Map<String, dynamic>>;

    emit(state.copyWith(
      isLoading: false,
      startDate: start,
      endDate: end,
      isAutoSave: isAutoSave,
      totalUsers: stats['totalUsers'] as int,
      totalTestsTaken: stats['totalTestsTaken'] as int,
      totalRevenue: (stats['totalRevenue'] as num).toDouble(),
      recentActivities: activities,
      activityChartData: stats['activityChartData'] as List<Map<String, dynamic>>,
      testTypeDistribution: stats['testTypeDistribution'] as Map<String, int>,
    ));
  }
}