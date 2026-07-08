// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:somnia/provider/sleep_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _wakeUpAndCapture(BuildContext context, SleepProvider provider) async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? photo = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 40,
      );

      if (photo == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Selfie bangun tidur diperlukan untuk verifikasi data!')),
          );
        }
        return;
      }

      await provider.stopSleepTracking(photo.path);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selamat pagi! Log tidurmu sukses disimpan.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuka modul kamera: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SleepProvider>();
    final isTracking = provider.isTracking;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  const Text(
                    'SOMNIA',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 6, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isTracking ? 'Ssshh... Perekaman tidur sedang berjalan.' : 'Evaluasi kualitas tidur malammu.',
                    style: TextStyle(color: Colors.white.withAlpha(153), fontSize: 14),
                  ),
                ],
              ),
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isTracking ? const Color(0xFF312E81) : const Color(0xFF1E1B4B),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4338CA).withAlpha(128),
                      blurRadius: 40,
                      spreadRadius: 2,
                    )
                  ],
                ),
                child: Icon(
                  isTracking ? Icons.nights_stay : Icons.wb_twilight_outlined,
                  size: 80,
                  color: const Color(0xFFC7D2FE),
                ),
              ),
              Column(
                children: [
                  if (isTracking && provider.sleepStartTime != null) ...[
                    const Text('Mulai Tidur Sejak:', style: TextStyle(color: Colors.white54)),
                    const SizedBox(height: 6),
                    Text(
                      '${provider.sleepStartTime!.hour.toString().padLeft(2, '0')}:${provider.sleepStartTime!.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ] else ...[
                    const Text('Siap untuk tidur nyenyak malam ini?', style: TextStyle(color: Colors.white70)),
                  ],
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: () async {
                      if (!isTracking) {
                        await provider.startSleepTracking();
                      } else {
                        await _wakeUpAndCapture(context, provider);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isTracking ? const Color(0xFFDC2626) : const Color(0xFF4F46E5),
                      minimumSize: const Size(double.infinity, 60),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      elevation: 5,
                    ),
                    child: Text(
                      isTracking ? 'BANGUN & SELFIE' : 'MULAI TIDUR',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}