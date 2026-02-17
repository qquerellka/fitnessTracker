import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF7F8F6), Color(0xFFFFFFFF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Statistics',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today, size: 16, color: AppColors.text.withOpacity(0.6)),
                            const SizedBox(width: 6),
                            Text(
                              'This week',
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: AppColors.text.withOpacity(0.6),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TabBar(
                    labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                    unselectedLabelColor: AppColors.text.withOpacity(0.5),
                    indicatorColor: AppColors.primary,
                    tabs: const [
                      Tab(icon: Icon(Icons.today), text: 'Day'),
                      Tab(icon: Icon(Icons.view_week), text: 'Week'),
                      Tab(icon: Icon(Icons.calendar_month), text: 'Month'),
                      Tab(icon: Icon(Icons.event), text: 'Year'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: TabBarView(
                    children: [
                      StatsContent(data: StatsData.day()),
                      StatsContent(data: StatsData.week()),
                      StatsContent(data: StatsData.month()),
                      StatsContent(data: StatsData.year()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StatsContent extends StatelessWidget {
  const StatsContent({super.key, required this.data});

  final StatsData data;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ChartCard(
            title: 'Steps trend',
            child: SizedBox(
              height: 180,
              child: LineChart(_lineChartData()),
            ),
          ),
          const SizedBox(height: 16),
          _ChartCard(
            title: 'Comparison',
            child: SizedBox(
              height: 160,
              child: BarChart(_barChartData()),
            ),
          ),
          const SizedBox(height: 16),
          _ChartCard(
            title: 'Activity balance',
            child: SizedBox(
              height: 160,
              child: PieChart(_pieChartData()),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Metrics',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _MetricCard(
                label: 'Average',
                value: '${data.averageSteps} steps',
              ),
              const SizedBox(width: 12),
              _MetricCard(
                label: 'Max',
                value: '${data.maxSteps} steps',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _MetricCard(
                label: 'Best day',
                value: data.bestDay,
              ),
              const SizedBox(width: 12),
              _MetricCard(
                label: 'Trend',
                value: data.trend,
              ),
            ],
          ),
        ],
      ),
    );
  }

  LineChartData _lineChartData() {
    return LineChartData(
      gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 2000),
      titlesData: FlTitlesData(show: false),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: data.lineSpots,
          isCurved: true,
          color: AppColors.primary,
          barWidth: 3,
          dotData: FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: AppColors.primary.withOpacity(0.12),
          ),
        ),
      ],
    );
  }

  BarChartData _barChartData() {
    return BarChartData(
      gridData: FlGridData(show: false),
      titlesData: FlTitlesData(show: false),
      borderData: FlBorderData(show: false),
      barGroups: data.barGroups,
    );
  }

  PieChartData _pieChartData() {
    return PieChartData(
      sectionsSpace: 4,
      centerSpaceRadius: 32,
      sections: [
        PieChartSectionData(
          value: data.activityShare,
          color: AppColors.primary,
          radius: 50,
          title: '${data.activityShare.round()}%',
          titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        PieChartSectionData(
          value: 100 - data.activityShare,
          color: AppColors.accent.withOpacity(0.7),
          radius: 44,
          title: '${(100 - data.activityShare).round()}%',
          titleStyle: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.text.withOpacity(0.6),
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class StatsData {
  const StatsData({
    required this.lineSpots,
    required this.barGroups,
    required this.activityShare,
    required this.averageSteps,
    required this.maxSteps,
    required this.bestDay,
    required this.trend,
  });

  final List<FlSpot> lineSpots;
  final List<BarChartGroupData> barGroups;
  final double activityShare;
  final int averageSteps;
  final int maxSteps;
  final String bestDay;
  final String trend;

  factory StatsData.day() {
    final List<double> hourly = [300, 700, 1200, 900, 1500, 800, 1000, 942];
    return StatsData(
      lineSpots: _spotsFrom(hourly),
      barGroups: _barsFrom(hourly.take(6).toList()),
      activityShare: 62,
      averageSteps: 980,
      maxSteps: 1500,
      bestDay: '2 PM',
      trend: '+8% ↑',
    );
  }

  factory StatsData.week() {
    final List<double> daily = [6200, 7400, 8100, 5600, 9100, 10200, 8600];
    return StatsData(
      lineSpots: _spotsFrom(daily),
      barGroups: _barsFrom(daily),
      activityShare: 58,
      averageSteps: 7885,
      maxSteps: 10200,
      bestDay: 'Sat',
      trend: '+12% ↑',
    );
  }

  factory StatsData.month() {
    final List<double> weekly = [42000, 46500, 51200, 48000];
    return StatsData(
      lineSpots: _spotsFrom(weekly),
      barGroups: _barsFrom(weekly),
      activityShare: 54,
      averageSteps: 46925,
      maxSteps: 51200,
      bestDay: 'Week 3',
      trend: '+5% ↑',
    );
  }

  factory StatsData.year() {
    final List<double> monthly = [180000, 195000, 210000, 205000, 230000, 220000];
    return StatsData(
      lineSpots: _spotsFrom(monthly),
      barGroups: _barsFrom(monthly),
      activityShare: 60,
      averageSteps: 206666,
      maxSteps: 230000,
      bestDay: 'May',
      trend: '+9% ↑',
    );
  }

  static List<FlSpot> _spotsFrom(List<double> values) {
    return values.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value);
    }).toList(growable: false);
  }

  static List<BarChartGroupData> _barsFrom(List<double> values) {
    return values.asMap().entries.map((entry) {
      return BarChartGroupData(
        x: entry.key,
        barRods: [
          BarChartRodData(
            toY: entry.value,
            width: 14,
            borderRadius: BorderRadius.circular(6),
            color: AppColors.primary.withOpacity(0.9),
          ),
        ],
      );
    }).toList(growable: false);
  }
}
