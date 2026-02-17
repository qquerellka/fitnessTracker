import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../data/models/achievement.dart';
import '../../data/repositories/achievements_repository.dart';
import '../../domain/services/achievements_service.dart';
import '../../domain/services/export_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AchievementsRepository _achievementsRepository = AchievementsRepository();
  final AchievementsService _achievementsService = AchievementsService();
  final ExportService _exportService = ExportService();

  List<Achievement> _achievements = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAchievements();
  }

  Future<void> _loadAchievements() async {
    final List<Achievement> achievements = await _achievementsRepository.fetchAll();
    if (!mounted) return;
    setState(() {
      _achievements = achievements;
      _loading = false;
    });
  }

  Future<void> _refreshAchievements() async {
    await _achievementsService.evaluate();
    await _loadAchievements();
  }

  Future<void> _exportCsv() async {
    try {
      final file = await _exportService.exportStepsToCsv();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('CSV saved to ${file.path}')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to export CSV')),
      );
    }
  }

  Future<void> _exportJson() async {
    try {
      final file = await _exportService.exportAllToJson();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('JSON saved to ${file.path}')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to export JSON')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF6F6F6), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            children: [
              Text(
                'Settings',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Profile',
                children: const [
                  _SettingRow(label: 'Name', value: 'Alex Johnson'),
                  _SettingRow(label: 'Weight', value: '72 kg'),
                  _SettingRow(label: 'Height', value: '178 cm'),
                  _SettingRow(label: 'Birth date', value: '12 Feb 1997'),
                ],
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Goals',
                children: [
                  const _SettingRow(label: 'Daily goal', value: '10,000 steps'),
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Slider(
                      value: 10000,
                      min: 2000,
                      max: 20000,
                      divisions: 18,
                      onChanged: (_) {},
                      activeColor: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const _SettingRow(label: 'Weekly target', value: '70,000 steps'),
                  const _SettingRow(label: 'Activity reminders', value: 'Enabled'),
                ],
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Preferences',
                children: const [
                  _SettingRow(label: 'Theme', value: 'Light'),
                  _SettingRow(label: 'Units', value: 'Kilometers'),
                  _SettingRow(label: 'Language', value: 'English'),
                ],
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Notifications',
                children: const [
                  _SettingRow(label: 'Notifications', value: 'On'),
                  _SettingRow(label: 'Morning reminder', value: '08:30'),
                  _SettingRow(label: 'Goal milestones', value: '50% / 75% / 100%'),
                  _SettingRow(label: 'Night mode', value: '22:00 - 07:00'),
                ],
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Achievements',
                trailing: TextButton(
                  onPressed: _refreshAchievements,
                  child: const Text('Refresh'),
                ),
                children: [
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_achievements.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'No achievements yet. Start moving to unlock badges.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.text.withOpacity(0.6),
                            ),
                      ),
                    )
                  else
                    ..._achievements.map((achievement) {
                      return _SettingRow(
                        label: achievement.name,
                        value: achievement.unlockedDate ?? 'Unlocked',
                      );
                    }),
                ],
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Export data',
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _exportCsv,
                          icon: const Icon(Icons.table_chart),
                          label: const Text('CSV'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _exportJson,
                          icon: const Icon(Icons.code),
                          label: const Text('JSON'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children, this.trailing});

  final String title;
  final List<Widget> children;
  final Widget? trailing;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.text.withOpacity(0.6),
                ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
