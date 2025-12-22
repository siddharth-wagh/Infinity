import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class SparklineKPI extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final List<double> points;

  const SparklineKPI({
    super.key,
    required this.title,
    required this.value,
    required this.color,
    required this.points,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: [color.withOpacity(0.08), color.withOpacity(0.02)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54)),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    color: color.withOpacity(0.9),
                    barWidth: 2,
                    isCurved: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: true, color: color.withOpacity(0.12)),
                    spots: [
                      for (int i = 0; i < points.length; i++) FlSpot(i.toDouble(), points[i])
                    ],
                  ),
                ],
                minY: points.reduce((a, b) => a < b ? a : b) * 0.98,
                maxY: points.reduce((a, b) => a > b ? a : b) * 1.02,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


