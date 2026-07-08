// lib/providers/sleep_provider.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/sleep_log.dart';

class SleepProvider extends ChangeNotifier {
  // Box Hive untuk menyimpan data secara permanen di memori HP
  final String _logBoxName = 'somnia_logs_box';
  final String _settingsBoxName = 'somnia_settings_box';

  List<SleepLog> _logs = [];
  bool _isTracking = false;
  DateTime? _sleepStartTime;

  // State untuk Pengaturan Profil & Goals (Halaman 3)
  double _dailySleepGoal = 8.0;
  String _targetWakeUpTime = "07:00 AM";
  String? _profileImagePath;

  // Getter agar data bisa dibaca oleh UI Screens
  List<SleepLog> get logs => _logs;
  bool get isTracking => _isTracking;
  DateTime? get sleepStartTime => _sleepStartTime;
  double get dailySleepGoal => _dailySleepGoal;
  String get targetWakeUpTime => _targetWakeUpTime;
  String? get profileImagePath => _profileImagePath;

  // Method Inisialisasi: Dipanggil saat aplikasi pertama kali terbuka
  Future<void> initStorage() async {
    // Membuka box Hive
    var logBox = await Hive.openBox(_logBoxName);
    var settingsBox = await Hive.openBox(_settingsBoxName);

    // 1. Ambil data riwayat tidur dari Hive
    if (logBox.isNotEmpty) {
      _logs = logBox.values
          .map((item) => SleepLog.fromMap(Map<dynamic, dynamic>.from(item)))
          .toList();
      // Urutkan dari yang paling baru
      _logs.sort((a, b) => b.wakeTime.compareTo(a.wakeTime));
    }

    // 2. Ambil data status tracking yang menggantung (jika ada)
    if (settingsBox.containsKey('isTracking')) {
      _isTracking = settingsBox.get('isTracking');
      String? startTimeStr = settingsBox.get('sleepStartTime');
      if (startTimeStr != null) {
        _sleepStartTime = DateTime.parse(startTimeStr);
      }
    }

    // 3. Ambil data pengaturan personal goals & foto profil
    _dailySleepGoal = settingsBox.get('dailySleepGoal', defaultValue: 8.0);
    _targetWakeUpTime = settingsBox.get('targetWakeUpTime', defaultValue: "07:00 AM");
    _profileImagePath = settingsBox.get('profileImagePath');

    notifyListeners(); // Perbarui UI setelah data selesai dimuat
  }

  // ==================== LOGIKA SLEEP TRACKER (Halaman 1 & 2) ====================

  // Memulai pencatatan tidur
  Future<void> startSleepTracking() async {
    _isTracking = true;
    _sleepStartTime = DateTime.now();

    var settingsBox = Hive.box(_settingsBoxName);
    await settingsBox.put('isTracking', true);
    await settingsBox.put('sleepStartTime', _sleepStartTime!.toIso8601String());

    notifyListeners();
  }

  // Berhenti tidur, hitung durasi otomatis, dan simpan log beserta foto selfie bangun tidur
  Future<void> stopSleepTracking(String? selfiePath) async {
    if (_sleepStartTime == null) return;

    DateTime wakeTime = DateTime.now();
    // Menghitung selisih waktu tidur dalam satuan menit
    int duration = wakeTime.difference(_sleepStartTime!).inMinutes;

    // Membuat objek log baru
    SleepLog newLog = SleepLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sleepTime: _sleepStartTime!,
      wakeTime: wakeTime,
      durationMinutes: duration,
      selfiePath: selfiePath,
    );

    // Simpan ke memori lokal Hive
    _logs.insert(0, newLog); // Masukkan ke urutan teratas list
    var logBox = Hive.box(_logBoxName);
    await logBox.put(newLog.id, newLog.toMap());

    // Reset status tracking di Hive
    _isTracking = false;
    _sleepStartTime = null;
    var settingsBox = Hive.box(_settingsBoxName);
    await settingsBox.put('isTracking', false);
    await settingsBox.delete('sleepStartTime');

    notifyListeners();
  }

  // ==================== LOGIKA SETTINGS & PROFILE (Halaman 3) ====================

  // Menyimpan perubahan target tidur, jam bangun, dan foto profil
  Future<void> saveProfileSettings({
    required double goal,
    required String wakeTime,
    String? newProfilePath,
  }) async {
    _dailySleepGoal = goal;
    _targetWakeUpTime = wakeTime;
    if (newProfilePath != null) {
      _profileImagePath = newProfilePath;
    }

    var settingsBox = Hive.box(_settingsBoxName);
    await settingsBox.put('dailySleepGoal', _dailySleepGoal);
    await settingsBox.put('targetWakeUpTime', _targetWakeUpTime);
    if (_profileImagePath != null) {
      await settingsBox.put('profileImagePath', _profileImagePath);
    }

    notifyListeners();
  }
}