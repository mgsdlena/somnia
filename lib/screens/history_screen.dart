import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:somnia/provider/sleep_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sleepProvider = context.watch<SleepProvider>();
    final logs = sleepProvider.logs;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), 
      appBar: AppBar(
        title: const Text(
          'Sleep History',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 0.8,
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.white60),
            onPressed: () {},
          ),
        ],
      ),
      body: logs.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              itemCount: logs.length,
              itemBuilder: (context, index) {
                final log = logs[index];
                final hours = log.durationMinutes ~/ 60;
                final minutes = log.durationMinutes % 60;
                final dateLabel = "${log.wakeTime.year}-${log.wakeTime.month.toString().padLeft(2, '0')}-${log.wakeTime.day.toString().padLeft(2, '0')}";

                return Container(
                  margin: const EdgeInsets.only(bottom: 14.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05), // Pembaruan Sintaks M3 Terbaru
                      width: 1.0,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12.0),
                          child: log.selfiePath != null &&
                                  log.selfiePath!.isNotEmpty &&
                                  File(log.selfiePath!).existsSync()
                              ? Image.file(
                                  File(log.selfiePath!),
                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 70,
                                  height: 70,
                                  color: Colors.white.withValues(alpha: 0.05), // Pembaruan Sintaks M3 Terbaru
                                  child: Icon(
                                    Icons.add_a_photo_outlined,
                                    color: Colors.indigo.shade300,
                                    size: 24,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 16.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                dateLabel,
                                style: const TextStyle(
                                  color: Colors.white38,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                '${hours}h ${minutes}m',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6.0),
                              Row(
                                children: [
                                  Icon(Icons.bedtime_outlined, size: 14, color: Colors.indigo.shade200),
                                  const SizedBox(width: 4),
                                  Text(
                                    'In: ${_formatTime(log.sleepTime)}',
                                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(Icons.wb_sunny_outlined, size: 14, color: Colors.amber.shade200),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Out: ${_formatTime(log.wakeTime)}',
                                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6366F1).withValues(alpha: 0.15), // Pembaruan Sintaks M3 Terbaru
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Great',
                            style: TextStyle(
                              color: Color(0xFF818CF8),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.dark_mode_outlined,
            size: 64,
            color: Colors.white.withValues(alpha: 0.2), // Pembaruan Sintaks M3 Terbaru
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum ada rekaman riwayat tidur.',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}