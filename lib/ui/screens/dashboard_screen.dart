import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/step_entry.dart';
import '../../data/repositories/steps_repository.dart';
import '../../domain/services/step_counter_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final StepsRepository _stepsRepository = StepsRepository();
  final StepCounterService _stepCounterService = StepCounterService();
  StreamSubscription<StepEntry>? _subscription;

  StepEntry? _entry;
  late String _todayKey;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _todayKey = formatDateKey(DateTime.now());
    _loadToday();
    const bool isTest = bool.fromEnvironment('FLUTTER_TEST', defaultValue: false);
    if (!isTest) {
      _stepCounterService.start();
      _subscription = _stepCounterService.stream.listen((entry) {
        if (entry.date != _todayKey) {
          _todayKey = entry.date;
        }
        setState(() {
          _entry = entry;
        });
      }, onError: (_) {});
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _stepCounterService.dispose();
    super.dispose();
  }

  Future<void> _loadToday() async {
    final StepEntry? entry = await _stepsRepository.fetchByDate(_todayKey);
    if (!mounted) return;
    setState(() {
      _entry = entry ?? StepEntry(date: _todayKey, count: 0);
      _loading = false;
    });
  }

  String _greeting() {
    final int hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  String _quoteForToday() {
    const List<String> quotes = [
      'Small steps build strong days.',
      'Momentum beats motivation.',
      'Move a little, feel a lot.',
      'Every step is a vote for health.',
      'Consistency makes the difference.',
    ];
    final int index = DateTime.now().day % quotes.length;
    return quotes[index];
  }

  @override
  Widget build(BuildContext context) {
    final StepEntry entry = _entry ?? StepEntry(date: _todayKey, count: 0);
    final int goal = entry.goal == 0 ? 10000 : entry.goal;
    final double percent = (entry.count / goal).clamp(0, 1).toDouble();
    final NumberFormat numberFormat = NumberFormat.decimalPattern();
    final String formattedSteps = numberFormat.format(entry.count);
    final String formattedGoal = numberFormat.format(goal);
    final String dateText = DateFormat('d MMMM yyyy').format(DateTime.now());

    final double distanceKm = entry.count * 0.00078;
    final int calories = (entry.count * 0.04).round();
    final int activeMinutes = (entry.count / 120).round();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF3F7F3), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_greeting()}, Alex',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                dateText,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppColors.text.withOpacity(0.6),
                                    ),
                              ),
                            ],
                          ),
                          const CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.surface,
                            child: Icon(Icons.person, color: AppColors.text),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Center(
                        child: CircularPercentIndicator(
                          radius: 120,
                          lineWidth: 16,
                          animation: true,
                          percent: percent,
                          circularStrokeCap: CircularStrokeCap.round,
                          backgroundColor: AppColors.surface,
                          progressColor: AppColors.primary,
                          center: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                formattedSteps,
                                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'of $formattedGoal steps',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppColors.text.withOpacity(0.6),
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${(percent * 100).round()}% done',
                                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Quick stats',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _StatCard(
                            title: 'Distance',
                            value: '${distanceKm.toStringAsFixed(1)} km',
                            icon: Icons.map,
                          ),
                          const SizedBox(width: 12),
                          _StatCard(
                            title: 'Calories',
                            value: '$calories kcal',
                            icon: Icons.local_fire_department,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _StatCard(
                        title: 'Active time',
                        value: '$activeMinutes min',
                        icon: Icons.timer,
                        wide: true,
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.sync, color: AppColors.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Sync your progress',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                            TextButton(
                              onPressed: _loadToday,
                              child: const Text('Refresh'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Remaining: ${numberFormat.format((goal - entry.count).clamp(0, goal))} steps',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _quoteForToday(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.text.withOpacity(0.6),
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    this.wide = false,
  });

  final String title;
  final String value;
  final IconData icon;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.text.withOpacity(0.6),
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ],
      ),
    );

    if (wide) return content;
    return Expanded(child: content);
  }
}
