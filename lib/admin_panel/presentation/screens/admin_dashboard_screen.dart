import 'package:data_table_2/data_table_2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart'; // Bu yerda ham intl kerak bo'lishi mumkin
import 'package:prolab/admin_panel/presentation/bloc/dashboard/admin_dashboard_cubit.dart';
import 'package:prolab/admin_panel/presentation/bloc/dashboard/admin_dashboard_state.dart'; // State alohida import qilindi

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AdminDashboardCubit(),
      child: const DashboardView(),
    );
  }
}

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  void _setQuickRange(BuildContext context, int days) {
    final now = DateTime.now();
    DateTime start;
    if (days == 0) {
      start = now;
    } else if (days == -1) {
      start = DateTime(2024, 1, 1);
    } else {
      start = now.subtract(Duration(days: days));
    }

    context.read<AdminDashboardCubit>().updateDateRange(
        DateTimeRange(start: start, end: now)
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BlocBuilder<AdminDashboardCubit, AdminDashboardState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF00F0FF)));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("dashboard_title".tr(), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                          state.dateLabel.toUpperCase(),
                          style: TextStyle(
                              color: const Color(0xFF00F0FF).withOpacity(0.8),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2
                          ),
                        ),
                      ],
                    ),

                    Row(
                      children: [
                        Container(
                          margin: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Row(
                            children: [
                              _quickFilterBtn(context, "1D", 0),
                              _quickFilterBtn(context, "1W", 7),
                              _quickFilterBtn(context, "1M", 30),
                              _quickFilterBtn(context, "ALL", -1),
                            ],
                          ),
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Row(
                            children: [
                              Text("admin_auto_save".tr(), style: TextStyle(color: state.isAutoSave ? const Color(0xFF00F0FF) : Colors.grey, fontSize: 12)),
                              const SizedBox(width: 8),
                              Switch(
                                value: state.isAutoSave,
                                activeColor: const Color(0xFF00F0FF),
                                onChanged: (val) => context.read<AdminDashboardCubit>().toggleAutoSave(val),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),

                        InkWell(
                          onTap: () async {
                            final picked = await showDateRangePicker(
                                context: context,
                                firstDate: DateTime(2023),
                                lastDate: DateTime(2030),
                                initialDateRange: DateTimeRange(start: state.startDate, end: state.endDate),
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: const ColorScheme.dark(
                                        primary: Color(0xFF00F0FF),
                                        onPrimary: Colors.black,
                                        surface: Color(0xFF1E1E1E),
                                        onSurface: Colors.white,
                                      ),
                                      dialogBackgroundColor: const Color(0xFF1E1E1E),
                                    ),
                                    child: child!,
                                  );
                                }
                            );
                            if (picked != null && context.mounted) {
                              context.read<AdminDashboardCubit>().updateDateRange(picked);
                            }
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00F0FF).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.5)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_month, color: Color(0xFF00F0FF), size: 20),
                                const SizedBox(width: 10),
                                Text("admin_change_date".tr(), style: const TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                Row(
                  children: [
                    Expanded(child: _StatCard(
                      title: "admin_stat_users".tr(),
                      value: state.totalUsers.toString(),
                      icon: Icons.people,
                      color: const Color(0xFF00F0FF),
                    )),
                    const SizedBox(width: 20),
                    Expanded(child: _StatCard(
                      title: "admin_stat_tests".tr(),
                      value: state.totalTestsTaken.toString(),
                      icon: Icons.assignment_turned_in,
                      color: const Color(0xFFD946EF),
                    )),
                    const SizedBox(width: 20),
                    Expanded(child: _StatCard(
                      title: "admin_stat_revenue".tr(),
                      value: NumberFormat.currency(locale: 'uz', symbol: "SUM", decimalDigits: 0).format(state.totalRevenue),
                      icon: Icons.monetization_on,
                      color: const Color(0xFF22C55E),
                    )),
                  ],
                ),

                const SizedBox(height: 30),

                SizedBox(
                  height: 400,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _GlassContainer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("admin_chart_activity".tr(), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 20),
                              Expanded(
                                child: state.activityChartData.isEmpty
                                    ? Center(child: Text("admin_chart_no_data".tr(), style: const TextStyle(color: Colors.grey)))
                                    : _ActivityLineChart(data: state.activityChartData),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 1,
                        child: _GlassContainer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("admin_chart_distribution".tr(), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 20),
                              Expanded(
                                child: state.testTypeDistribution.isEmpty
                                    ? Center(child: Text("admin_chart_no_data".tr(), style: const TextStyle(color: Colors.grey)))
                                    : _TestTypePieChart(data: state.testTypeDistribution),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                Text("live_activity".tr(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Container(
                  height: 500,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: state.recentActivities.isEmpty
                      ? Center(child: Text("more_data_not_found".tr(), style: const TextStyle(color: Colors.grey)))
                      : Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.white10, iconTheme: const IconThemeData(color: Colors.white)),
                    child: DataTable2(
                      columnSpacing: 12,
                      horizontalMargin: 12,
                      minWidth: 900,
                      headingRowColor: WidgetStateProperty.all(Colors.black26),
                      dataRowHeight: 65,
                      columns: [
                        DataColumn2(label: Text('admin_table_time'.tr(), style: const TextStyle(color: Colors.grey)), fixedWidth: 80),
                        DataColumn2(label: Text('admin_table_user'.tr(), style: const TextStyle(color: Colors.grey)), size: ColumnSize.L),
                        DataColumn2(label: Text('admin_table_test'.tr(), style: const TextStyle(color: Colors.grey)), size: ColumnSize.M),
                        DataColumn2(label: Text('admin_table_result'.tr(), style: const TextStyle(color: Colors.grey)), size: ColumnSize.S),
                        DataColumn2(label: Text('admin_table_status'.tr(), style: const TextStyle(color: Colors.grey)), fixedWidth: 120),
                      ],
                      rows: state.recentActivities.map((item) {
                        return DataRow(
                          cells: [
                            DataCell(Center(child: Text(DateFormat('HH:mm\ndd.MM').format(item['time']), style: const TextStyle(color: Colors.grey, fontSize: 12)))),
                            DataCell(
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(item['userName'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  Text(item['userEmail'], style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            ),
                            DataCell(Text(item['testName'], style: const TextStyle(color: Colors.white70), maxLines: 2, overflow: TextOverflow.ellipsis)),
                            DataCell(Text(item['scoreSummary'], style: const TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold))),
                            DataCell(Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(item['status']).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(item['status'].toString().toUpperCase(), style: TextStyle(color: _getStatusColor(item['status']), fontSize: 10, fontWeight: FontWeight.bold)),
                            )),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 50),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _quickFilterBtn(BuildContext context, String text, int days) {
    return InkWell(
      onTap: () => _setQuickRange(context, days),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: Colors.white10)),
        ),
        child: Text(text, style: const TextStyle(color: Colors.white70, fontSize: 13)),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed': return Colors.green;
      case 'pending_payment': return Colors.orange;
      case 'processing': return Colors.blue;
      default: return Colors.grey;
    }
  }
}

class _GlassContainer extends StatelessWidget {
  final Widget child;
  const _GlassContainer({required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E).withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: child,
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.title, required this.value, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) {
    return _GlassContainer(
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 30)),
          const SizedBox(width: 16),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)), const SizedBox(height: 4), Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))]),
        ],
      ),
    );
  }
}

class _ActivityLineChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  const _ActivityLineChart({required this.data});
  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    final spots = data.map((e) => FlSpot(e['day'].toDouble(), e['count'].toDouble())).toList();
    double maxY = 0;
    for (var s in spots) { if (s.y > maxY) maxY = s.y; }
    maxY = maxY == 0 ? 5 : maxY + 2;

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (v) => const FlLine(color: Colors.white10, strokeWidth: 1)),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(),
          topTitles: const AxisTitles(),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, interval: 1, getTitlesWidget: (v, m) => Text(v.toInt().toString(), style: const TextStyle(color: Colors.grey, fontSize: 10)))),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, interval: maxY > 10 ? 5 : 1, reservedSize: 30, getTitlesWidget: (v, m) => Text(v.toInt().toString(), style: const TextStyle(color: Colors.grey, fontSize: 10)))),
        ),
        borderData: FlBorderData(show: false),
        minX: spots.first.x,
        maxX: spots.last.x,
        minY: 0,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(spots: spots, isCurved: true, color: const Color(0xFF00F0FF), barWidth: 3, isStrokeCapRound: true, dotData: const FlDotData(show: true), belowBarData: BarAreaData(show: true, gradient: LinearGradient(colors: [const Color(0xFF00F0FF).withOpacity(0.3), Colors.transparent], begin: Alignment.topCenter, end: Alignment.bottomCenter))),
        ],
      ),
    );
  }
}

class _TestTypePieChart extends StatelessWidget {
  final Map<String, int> data;
  const _TestTypePieChart({required this.data});
  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    final colors = [const Color(0xFF00F0FF), const Color(0xFFD946EF), const Color(0xFF22C55E), Colors.orangeAccent, Colors.redAccent];
    int i = 0;
    return Row(children: [
      Expanded(
        child: PieChart(PieChartData(
          sectionsSpace: 2, centerSpaceRadius: 40,
          sections: data.entries.map((e) {
            final color = colors[i++ % colors.length];
            return PieChartSectionData(color: color, value: e.value.toDouble(), title: '${e.value}', radius: 50, titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white));
          }).toList(),
        )),
      ),
      Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: data.entries.map((e) {
            final index = data.keys.toList().indexOf(e.key);
            return Padding(padding: const EdgeInsets.symmetric(vertical: 4.0), child: Row(children: [Container(width: 10, height: 10, decoration: BoxDecoration(color: colors[index % colors.length], shape: BoxShape.circle)), const SizedBox(width: 8), Text(e.key.toUpperCase(), style: const TextStyle(color: Colors.white70, fontSize: 12))]));
          }).toList()
      )
    ]);
  }
}