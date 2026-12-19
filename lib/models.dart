enum UserRole { cliente, tecnico, operador }

enum OrderStage { asignado, enCamino, enProceso, cobrado }

class TechnicianItem {
  TechnicianItem({
    required this.name,
    required this.specialty,
    required this.ratingSum,
    required this.ratingCount,
    required this.approved,
    required this.baseFee,
  });

  final String name;
  final String specialty;
  double ratingSum;
  int ratingCount;
  bool approved;
  final double baseFee;

  double get rating => ratingCount == 0 ? 5.0 : ratingSum / ratingCount;

  Map<String, dynamic> toJson() => {
        'name': name,
        'specialty': specialty,
        'ratingSum': ratingSum,
        'ratingCount': ratingCount,
        'approved': approved,
        'baseFee': baseFee,
      };

  factory TechnicianItem.fromJson(Map<String, dynamic> j) => TechnicianItem(
        name: j['name'] ?? 'Técnico',
        specialty: j['specialty'] ?? 'Soporte',
        ratingSum: (j['ratingSum'] ?? 20.0).toDouble(),
        ratingCount: j['ratingCount'] ?? 4,
        approved: j['approved'] ?? false,
        baseFee: (j['baseFee'] ?? 50.0).toDouble(),
      );
}

class ActivityLog {
  ActivityLog({required this.time, required this.title, required this.detail});
  final String time;
  final String title;
  final String detail;

  Map<String, dynamic> toJson() => {
        'time': time,
        'title': title,
        'detail': detail,
      };

  factory ActivityLog.fromJson(Map<String, dynamic> j) => ActivityLog(
        time: j['time'] ?? '',
        title: j['title'] ?? '',
        detail: j['detail'] ?? '',
      );
}
