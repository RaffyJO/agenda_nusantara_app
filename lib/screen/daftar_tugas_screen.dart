import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../database/database_helper.dart';
import '../../model/task.dart';

class DaftarTugasScreen extends StatefulWidget {
  const DaftarTugasScreen({super.key});

  @override
  State<DaftarTugasScreen> createState() => _DaftarTugasScreenState();
}

class _DaftarTugasScreenState extends State<DaftarTugasScreen> {
  List<Task> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    final tasks = await DatabaseHelper.instance.getAllTasks();
    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });
  }

  Future<void> _toggleDone(Task task) async {
    await DatabaseHelper.instance.updateTaskDone(task.id!, !task.isDone);
    _loadTasks();
  }

  String _formatDate(String dateStr) {
    // from 'yyyy-MM-dd' to 'dd Mei 2026'
    final months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    try {
      final parts = dateStr.split('-');
      final day = int.parse(parts[2]);
      final month = int.parse(parts[1]);
      final year = parts[0];
      return '$day ${months[month]} $year';
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppTheme.border),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox_rounded,
                          size: 60,
                          color: AppTheme.textSecondary.withOpacity(0.4)),
                      const SizedBox(height: 12),
                      const Text('Belum ada tugas',
                          style: TextStyle(
                              color: AppTheme.textSecondary, fontSize: 15)),
                    ],
                  ),
                )
              : ListView.separated(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: _tasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) {
                    final task = _tasks[i];
                    final isPenting = task.category == 'penting';
                    final arrowColor =
                        isPenting ? AppTheme.danger : AppTheme.success;
                    return GestureDetector(
                      onTap: () => _toggleDone(task),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: task.isDone ? AppTheme.surface : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                task.isDone ? AppTheme.border : AppTheme.border,
                          ),
                          boxShadow: task.isDone
                              ? []
                              : [
                                  BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2))
                                ],
                        ),
                        child: Row(
                          children: [
                            // Checkbox-like indicator
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: task.isDone
                                    ? arrowColor.withOpacity(0.15)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: task.isDone
                                      ? arrowColor
                                      : AppTheme.border,
                                  width: task.isDone ? 0 : 1.5,
                                ),
                              ),
                              child: task.isDone
                                  ? Icon(Icons.check_rounded,
                                      size: 14, color: arrowColor)
                                  : null,
                            ),
                            const SizedBox(width: 12),

                            // Content
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.title,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: task.isDone
                                          ? AppTheme.textSecondary
                                          : AppTheme.textPrimary,
                                      decoration: task.isDone
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                      decorationColor: AppTheme.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${_formatDate(task.dueDate)} · ${isPenting ? "Penting" : "Biasa"}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(Icons.play_arrow_rounded,
                                color: arrowColor, size: 22),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
