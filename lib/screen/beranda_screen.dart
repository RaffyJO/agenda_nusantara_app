import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app_theme.dart';
import '../../database/database_helper.dart';
import 'daftar_tugas_screen.dart';
import 'pengaturan_screen.dart';
import 'tambah_tugas_screen.dart';

class BerandaScreen extends StatefulWidget {
  final String username;
  const BerandaScreen({super.key, required this.username});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  int _done = 0;
  int _notDone = 0;
  Map<String, int> _perDay = {};

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stats = await DatabaseHelper.instance.getTaskStats();
    final perDay = await DatabaseHelper.instance.getTasksCompletedPerDay();
    setState(() {
      _done = stats['done'] ?? 0;
      _notDone = stats['notDone'] ?? 0;
      _perDay = perDay;
    });
  }

  String _todayFormatted() {
    final now = DateTime.now();
    // Format: Senin, 4 Mei 2026
    final days = [
      'Minggu',
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu'
    ];
    final months = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    return '${days[now.weekday % 7]}, ${now.day} ${months[now.month]} ${now.year}';
  }

  Future<void> _navigateTo(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    _loadStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text('Halo, ${widget.username}! 🌿',
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary)),
              const SizedBox(height: 2),
              Text(_todayFormatted(),
                  style: const TextStyle(
                      fontSize: 13, color: AppTheme.textSecondary)),
              const SizedBox(height: 20),

              // Stats Cards
              Row(
                children: [
                  _StatCard(
                      label: 'TUGAS SELESAI',
                      value: _done,
                      color: AppTheme.primary),
                  const SizedBox(width: 12),
                  _StatCard(
                      label: 'BELUM SELESAI',
                      value: _notDone,
                      color: AppTheme.danger),
                ],
              ),
              const SizedBox(height: 16),

              // Chart
              _ChartCard(perDay: _perDay),
              const SizedBox(height: 20),

              // Nav Buttons Grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
                children: [
                  _NavButton(
                    icon: Icons.priority_high_rounded,
                    label: 'Tambah Tugas Penting',
                    color: AppTheme.danger,
                    onTap: () => _navigateTo(
                        const TambahTugasScreen(category: 'penting')),
                  ),
                  _NavButton(
                    icon: Icons.add_task_rounded,
                    label: 'Tambah Tugas Biasa',
                    color: AppTheme.success,
                    onTap: () =>
                        _navigateTo(const TambahTugasScreen(category: 'biasa')),
                  ),
                  _NavButton(
                    icon: Icons.list_alt_rounded,
                    label: 'Daftar Tugas',
                    color: AppTheme.primary,
                    onTap: () => _navigateTo(const DaftarTugasScreen()),
                  ),
                  _NavButton(
                    icon: Icons.settings_rounded,
                    label: 'Pengaturan',
                    color: const Color(0xFF7C3AED),
                    onTap: () => _navigateTo(const PengaturanScreen()),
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

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _StatCard(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                    letterSpacing: 0.5)),
            const SizedBox(height: 6),
            Text('$value',
                style: TextStyle(
                    fontSize: 32, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final Map<String, int> perDay;
  const _ChartCard({required this.perDay});

  @override
  Widget build(BuildContext context) {
    // Build last 7 days
    final today = DateTime.now();
    final days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
    final dayLabels = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];

    final maxVal = perDay.values.isEmpty
        ? 1
        : perDay.values.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('TUGAS SELESAI / HARI',
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.5)),
          const SizedBox(height: 16),
          SizedBox(
            height: 80,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((day) {
                final key = DateFormat('yyyy-MM-dd').format(day);
                final count = perDay[key] ?? 0;
                final ratio = maxVal > 0 ? count / maxVal : 0.0;
                final isToday =
                    day.day == today.day && day.month == today.month;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (count > 0)
                          Text('$count',
                              style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primary)),
                        const SizedBox(height: 2),
                        Flexible(
                          child: LayoutBuilder(builder: (ctx, constraints) {
                            final barH = (ratio * 56).clamp(4.0, 56.0);
                            return Align(
                              alignment: Alignment.bottomCenter,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 600),
                                curve: Curves.easeOutCubic,
                                height: count > 0 ? barH : 4,
                                decoration: BoxDecoration(
                                  color: isToday
                                      ? AppTheme.primary
                                      : AppTheme.primary.withOpacity(0.35),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 4),
                        Text(dayLabels[day.weekday % 7],
                            style: TextStyle(
                              fontSize: 9,
                              color: isToday
                                  ? AppTheme.primary
                                  : AppTheme.textSecondary,
                              fontWeight:
                                  isToday ? FontWeight.w700 : FontWeight.normal,
                            )),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _NavButton(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary)),
            ),
          ],
        ),
      ),
    );
  }
}
