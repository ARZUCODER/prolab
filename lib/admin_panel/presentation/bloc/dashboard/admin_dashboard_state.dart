import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

class AdminDashboardState extends Equatable {
  final bool isLoading;
  final DateTime startDate;
  final DateTime endDate;
  final bool isAutoSave;

  final int totalUsers;
  final int totalTestsTaken;
  final double totalRevenue;

  final List<Map<String, dynamic>> recentActivities;
  final List<Map<String, dynamic>> activityChartData;
  final Map<String, int> testTypeDistribution;

  AdminDashboardState({
    this.isLoading = true,
    DateTime? startDate,
    DateTime? endDate,
    this.isAutoSave = false,
    this.totalUsers = 0,
    this.totalTestsTaken = 0,
    this.totalRevenue = 0,
    this.recentActivities = const [],
    this.activityChartData = const [],
    this.testTypeDistribution = const {},
  }) : startDate = startDate ?? DateTime(DateTime.now().year, DateTime.now().month, 1),
        endDate = endDate ?? DateTime.now();

  AdminDashboardState copyWith({
    bool? isLoading,
    DateTime? startDate,
    DateTime? endDate,
    bool? isAutoSave,
    int? totalUsers,
    int? totalTestsTaken,
    double? totalRevenue,
    List<Map<String, dynamic>>? recentActivities,
    List<Map<String, dynamic>>? activityChartData,
    Map<String, int>? testTypeDistribution,
  }) {
    return AdminDashboardState(
      isLoading: isLoading ?? this.isLoading,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isAutoSave: isAutoSave ?? this.isAutoSave,
      totalUsers: totalUsers ?? this.totalUsers,
      totalTestsTaken: totalTestsTaken ?? this.totalTestsTaken,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      recentActivities: recentActivities ?? this.recentActivities,
      activityChartData: activityChartData ?? this.activityChartData,
      testTypeDistribution: testTypeDistribution ?? this.testTypeDistribution,
    );
  }

  String get dateLabel {
    final f = DateFormat('dd.MM.yyyy');
    return "${f.format(startDate)} - ${f.format(endDate)}";
  }

  @override
  List<Object?> get props => [
    isLoading,
    startDate,
    endDate,
    isAutoSave,
    totalUsers,
    totalTestsTaken,
    totalRevenue,
    recentActivities,
    activityChartData,
    testTypeDistribution
  ];
}