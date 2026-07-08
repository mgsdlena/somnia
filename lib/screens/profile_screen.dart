import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:somnia/provider/sleep_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _goalController;
  String _selectedTime = "07:00 AM";
  String? _localProfilePath;

  // State simulasi switch akses sistem/sensor dari mockup
  bool _snoreAnalysisEnabled = true;
  bool _motionSenseEnabled = false;

  @override
  void initState() {
    super.initState();
    // Ambil data awal dari provider untuk dimasukkan ke form input
    final provider = context.read<SleepProvider>();
    _goalController = TextEditingController(text: provider.dailySleepGoal.toString());
    _selectedTime = provider.targetWakeUpTime;
    _localProfilePath = provider.profileImagePath;
  }

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  // --- 1. FITUR MEDIA: GANTI FOTO PROFIL ---
  Future<void> _pickProfileImage() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _localProfilePath = image.path;
        });
      }
    } catch (e) {
         if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil foto dari galeri: $e')),
      );
    }
  }

  // --- 2. FITUR INPUT TIME PICKER ---
  Future<void> _selectWakeUpTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 7, minute: 0),
    );
    if (picked != null) {
      setState(() {
        if (!mounted) return;
        _selectedTime = picked.format(context);
      });
    }
  }

  // --- 3. PROSES SIMPAN & VALIDASI FORM ---
  void _submitData() async {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<SleepProvider>();
      double parsedGoal = double.tryParse(_goalController.text) ?? 8.0;

      await provider.saveProfileSettings(
        goal: parsedGoal,
        wakeTime: _selectedTime,
        newProfilePath: _localProfilePath,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pengaturan profil berhasil disimpan ke Hive!'),
            backgroundColor: Color(0xFF6366F1),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text('Profile & Goals', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // --- SEKSI AVATAR PROFIL DENGAN TOMBOL KAMERA ---
              Stack(
                children: [
                  CircleAvatar(
                    radius: 55,
                    backgroundColor: const Color(0xFF1E293B),
                    backgroundImage: _localProfilePath != null && File(_localProfilePath!).existsSync()
                        ? FileImage(File(_localProfilePath!))
                        : null,
                    child: _localProfilePath == null
                        ? const Icon(Icons.person, size: 55, color: Colors.white24)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _pickProfileImage,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFF6366F1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Magdalena Kino', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const Text('mgsdlena@somnia.io', style: TextStyle(color: Colors.white38, fontSize: 13)),
              const SizedBox(height: 32),

              // --- KARTU UTAMA: PERSONAL GOALS INPUT ---
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('PERSONAL GOALS', style: TextStyle(color: Color(0xFF818CF8), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    const SizedBox(height: 20),
                    
                    // Input Batasan Jam Tidur (Validasi Angka 4 - 12 Jam)
                    const Text('DAILY SLEEP GOAL (HOURS)', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _goalController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        hintText: '8.0',
                        helperText: 'Enter a value between 4 and 12 hours',
                        helperStyle: const TextStyle(color: Colors.white38, fontSize: 11),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      // Validasi input form sesuai instruksi rancangan
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Target tidak boleh kosong';
                        final numValue = double.tryParse(value);
                        if (numValue == null) return 'Masukkan angka yang valid';
                        if (numValue < 4 || numValue > 12) return 'Harus di antara 4 sampai 12 jam';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Input Seleksi Jam Bangun Tidur (Time Picker)
                    const Text('WAKE UP TIME', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _selectWakeUpTime,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_selectedTime, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
                            const Icon(Icons.access_time_rounded, color: Colors.white38, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // --- KARTU KEDUA: SYSTEM ACCESS (SIMULASI SENSOR) ---
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('SYSTEM ACCESS', style: TextStyle(color: Color(0xFF818CF8), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      title: const Text('Sleep Snore Analysis', style: TextStyle(color: Colors.white, fontSize: 14)),
                      subtitle: const Text('Requires Microphone access', style: TextStyle(color: Colors.white38, fontSize: 11)),
                      value: _snoreAnalysisEnabled,
                      activeThumbColor: const Color(0xFF6366F1), 
activeTrackColor: const Color(0xFF6366F1).withValues(alpha: 0.5),
                      contentPadding: EdgeInsets.zero,
                      onChanged: (bool value) {
                        setState(() { _snoreAnalysisEnabled = value; });
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Motion Sense Tracker', style: TextStyle(color: Colors.white, fontSize: 14)),
                      subtitle: const Text('Requires Accelerometer sensor access', style: TextStyle(color: Colors.white38, fontSize: 11)),
                      value: _motionSenseEnabled,
                      activeThumbColor: const Color(0xFF6366F1), 
activeTrackColor: const Color(0xFF6366F1).withValues(alpha: 0.5),
                      contentPadding: EdgeInsets.zero,
                      onChanged: (bool value) {
                        setState(() { _motionSenseEnabled = value; });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // --- TOMBOL SAVE CHANGES ---
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  onPressed: _submitData,
                  child: const Text('SAVE CHANGES', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}