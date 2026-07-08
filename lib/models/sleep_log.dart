// lib/models/sleep_log.dart

class SleepLog {
  final String id;
  final DateTime sleepTime; // Jam mulai tidur
  final DateTime wakeTime;  // Jam bangun tidur
  final int durationMinutes; // Durasi otomatis dalam satuan menit
  final String? selfiePath; // Menyimpan lokasi file foto selfie bangun tidur

  SleepLog({
    required this.id,
    required this.sleepTime,
    required this.wakeTime,
    required this.durationMinutes,
    this.selfiePath,
  });

  // Konversi ke Map untuk mempermudah penyimpanan lokal di Hive
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sleepTime': sleepTime.toIso8601String(),
      'wakeTime': wakeTime.toIso8601String(),
      'durationMinutes': durationMinutes,
      'selfiePath': selfiePath,
    };
  }

  // Konversi balik dari Map Hive menjadi Objek Dart siap pakai di UI
  factory SleepLog.fromMap(Map<dynamic, dynamic> map) {
    return SleepLog(
      id: map['id'] as String,
      sleepTime: DateTime.parse(map['sleepTime'] as String),
      wakeTime: DateTime.parse(map['wakeTime'] as String),
      durationMinutes: map['durationMinutes'] as int,
      selfiePath: map['selfiePath'] as String?,
    );
  }
}