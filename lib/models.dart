enum UserRole { cliente, tecnico, operador }

enum OrderStage { asignado, enCamino, enProceso, cobrado }

class TechnicianItem {
  TechnicianItem({
    required this.initials,
    required this.name,
    required this.specialty,
    required this.ratingSum,
    required this.ratingCount,
    required this.approved,
    required this.baseFee,
    required this.receivedLabel,
    required this.docLabel,
  });

  final String initials;
  final String name;
  final String specialty;
  double ratingSum;
  int ratingCount;
  bool approved;
  final double baseFee;
  final String receivedLabel;
  final String docLabel;

  double get rating => ratingCount == 0 ? 5.0 : ratingSum / ratingCount;

  Map<String, dynamic> toJson() => {
        'initials': initials,
        'name': name,
        'specialty': specialty,
        'ratingSum': ratingSum,
        'ratingCount': ratingCount,
        'approved': approved,
        'baseFee': baseFee,
        'receivedLabel': receivedLabel,
        'docLabel': docLabel,
      };

  factory TechnicianItem.fromJson(Map<String, dynamic> j) => TechnicianItem(
        initials: j['initials'] ?? 'MC',
        name: j['name'] ?? 'Tecnico',
        specialty: j['specialty'] ?? 'Soporte',
        ratingSum: (j['ratingSum'] ?? 24.0).toDouble(),
        ratingCount: j['ratingCount'] ?? 5,
        approved: j['approved'] ?? false,
        baseFee: (j['baseFee'] ?? 50.0).toDouble(),
        receivedLabel: j['receivedLabel'] ?? 'Recibido hace 15 min',
        docLabel: j['docLabel'] ?? 'DNI adjunto',
      );
}

class ClientRequestItem {
  ClientRequestItem({
    required this.id,
    required this.clientName,
    required this.title,
    required this.category,
    required this.district,
    required this.estimatedFee,
    required this.status,
    this.assignedTechName,
    this.assignedTechInitials,
    this.stage = OrderStage.asignado,
  });

  final String id;
  final String clientName;
  final String title;
  final String category;
  final String district;
  final double estimatedFee;
  String status;
  String? assignedTechName;
  String? assignedTechInitials;
  OrderStage stage;

  Map<String, dynamic> toJson() => {
        'id': id,
        'clientName': clientName,
        'title': title,
        'category': category,
        'district': district,
        'estimatedFee': estimatedFee,
        'status': status,
        'assignedTechName': assignedTechName,
        'assignedTechInitials': assignedTechInitials,
        'stage': stage.index,
      };

  factory ClientRequestItem.fromJson(Map<String, dynamic> j) => ClientRequestItem(
        id: j['id'] ?? '#MC-019',
        clientName: j['clientName'] ?? 'Elena Quispe',
        title: j['title'] ?? 'Solicitud',
        category: j['category'] ?? 'Redes',
        district: j['district'] ?? 'Azangaro, Puno',
        estimatedFee: (j['estimatedFee'] ?? 50.0).toDouble(),
        status: j['status'] ?? 'Buscando tecnico',
        assignedTechName: j['assignedTechName'],
        assignedTechInitials: j['assignedTechInitials'],
        stage: OrderStage.values[(j['stage'] ?? 0).clamp(0, 3)],
      );
}

class ActivityLog {
  ActivityLog({required this.time, required this.title, required this.detail});
  final String time;
  final String title;
  final String detail;

  Map<String, dynamic> toJson() => {'time': time, 'title': title, 'detail': detail};

  factory ActivityLog.fromJson(Map<String, dynamic> j) => ActivityLog(
        time: j['time'] ?? '',
        title: j['title'] ?? '',
        detail: j['detail'] ?? '',
      );
}
