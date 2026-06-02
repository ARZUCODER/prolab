import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class RiasecRadarChart extends StatelessWidget {
  final Map<String, dynamic> scores;
  const RiasecRadarChart({super.key, required this.scores});

  @override
  Widget build(BuildContext context) {
    final scoresData = [
      scores['R']?.toDouble() ?? 0.0,
      scores['I']?.toDouble() ?? 0.0,
      scores['A']?.toDouble() ?? 0.0,
      scores['S']?.toDouble() ?? 0.0,
      scores['E']?.toDouble() ?? 0.0,
      scores['C']?.toDouble() ?? 0.0,
    ];
    final titles = ['R', 'I', 'A', 'S', 'E', 'C'];

    return AspectRatio(
      aspectRatio: 1.3,
      child: RadarChart(
        RadarChartData(
          dataSets: [
            RadarDataSet(
              dataEntries:
              scoresData.map((e) => RadarEntry(value: e)).toList(),
              borderColor: Theme.of(context).primaryColor,
              fillColor: Theme.of(context).primaryColor.withOpacity(0.3),
            ),
          ],
          radarBackgroundColor: Colors.transparent,
          borderData: FlBorderData(show: false),
          radarBorderData: const BorderSide(color: Colors.grey),
          tickCount: 5,
          ticksTextStyle: const TextStyle(color: Colors.transparent, fontSize: 10),
          tickBorderData: const BorderSide(color: Colors.grey),
          gridBorderData: const BorderSide(color: Colors.grey, width: 0.5),
          getTitle: (index, angle) {
            return RadarChartTitle(
              text: titles[index],
              angle: angle,
              positionPercentageOffset: 0.15,
            );
          },
        ),
      ),
    );
  }
}