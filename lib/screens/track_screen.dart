import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:somnia/provider/sleep_provider.dart';

class TrackScreen extends StatefulWidget {
  const TrackScreen({super.key});

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  Timer? _timer;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final provider = context.read<SleepProvider>();
      if (provider.isTracking && provider.sleepStartTime != null) {
        setState(() {
          _elapsed = DateTime.now().difference(provider.sleepStartTime!);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _stopTrackingWithSelfie(SleepProvider provider) async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? photo = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
      );

      if (photo != null) {
        await provider.stopSleepTracking(photo.path);
        _showSuccessSnackbar('Selamat pagi! Log tidur & selfie berhasil disimpan.');
      } else {
        await provider.stopSleepTracking(null);
        _showSuccessSnackbar('Log tidur disimpan tanpa foto selfie.');
      }
    } catch (e) {
      await provider.stopSleepTracking(null);
      _showSuccessSnackbar('Log disimpan (Akses kamera disimulasikan).');
    }
  }

  void _showSuccessSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: const Color(0xFF6366F1)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SleepProvider>();
    final isTracking = provider.isTracking;

    String formatDuration(Duration d) {
      String twoDigits(int n) => n.toString().padLeft(2, '0');
      return "${twoDigits(d.inHours)}:${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}";
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: isTracking
              ? Column(
                  children: [
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildTimeInfo('CURRENT TIME', '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')} PM'),
                        _buildTimeInfo('ESTIMATED WAKE', provider.targetWakeUpTime),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      width: 230,
                      height: 230,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF6366F1).withValues(alpha: 0.2), // Pembaruan Sintaks M3 Terbaru
                          width: 6,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.dark_mode, color: Color(0xFF818CF8), size: 32),
                            const SizedBox(height: 12),
                            Text(
                              formatDuration(_elapsed),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'SLEEP DURATION',
                              style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.auto_awesome, color: Color(0xFF6366F1), size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Drifting towards deep REM... Consistency is key to a healthy circadian rhythm.',
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13), // Pembaruan Sintaks M3 Terbaru
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6366F1),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          elevation: 0,
                        ),
                        onPressed: () => _stopTrackingWithSelfie(provider),
                        child: const Text(
                          'STOP TRACKING',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                )
              : _buildInactiveState(),
        ),
      ),
    );
  }

  Widget _buildTimeInfo(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildInactiveState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.blur_on_rounded, size: 72, color: Colors.white.withValues(alpha: 0.1)), // Pembaruan Sintaks M3 Terbaru
          const SizedBox(height: 16),
          const Text(
            'Tidak ada pelacakan aktif',
            style: TextStyle(color: Colors.white38, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Aktifkan mode tidur melalui halaman Home terlebih dahulu.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.2), fontSize: 13), // Pembaruan Sintaks M3 Terbaru
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}