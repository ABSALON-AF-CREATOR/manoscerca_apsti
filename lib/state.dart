import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class ManosCercaState extends ChangeNotifier {
  static const _key = 'manoscerca_state_v2';

  bool loaded = false;
  UserRole role = UserRole.tecnico;
  String userName = 'Absalon Ferdinan Puma Quispe';
  String phone = '+51 987 654 321';
  String location = 'Azangaro, Puno';
  bool connectedAsTech = true;
  bool documentAttached = true;
  String urgentTicketStatus = 'Pendiente de atencion';

  final List<String> specialties = [
    'Reparacion de Computadoras',
    'Redes',
    'Electricidad',
    'Gasfiteria',
  ];
  final Set<String> selectedSpecialties = {
    'Reparacion de Computadoras',
    'Redes',
  };

  double minTariff = 30.0;
  double serviceTotal = 50.0;
  OrderStage stage = OrderStage.cobrado;

  List<String> stageTimes = ['09:10', '09:20', '09:35', '10:15'];

  double clientRatingSum = 20.0;
  int clientRatingCount = 4;
  int? lastClientStarsForTech = 5;
  int? lastTechStarsForClient;

  List<TechnicianItem> technicians = [
    TechnicianItem(
      initials: 'CM',
      name: 'Carlos Mamani',
      specialty: 'Laptops',
      ratingSum: 24.0,
      ratingCount: 5,
      approved: false,
      baseFee: 50.0,
      receivedLabel: 'Recibido hace 15 min',
      docLabel: 'DNI adjunto',
    ),
    TechnicianItem(
      initials: 'RQ',
      name: 'Rosa Quispe',
      specialty: 'Electricidad',
      ratingSum: 24.0,
      ratingCount: 5,
      approved: false,
      baseFee: 60.0,
      receivedLabel: 'Recibido hace 32 min',
      docLabel: 'Certificado adjunto',
    ),
    TechnicianItem(
      initials: 'JP',
      name: 'Jhonn Puma',
      specialty: 'Redes y CCTV',
      ratingSum: 19.0,
      ratingCount: 4,
      approved: false,
      baseFee: 45.0,
      receivedLabel: 'Recibido hace 1 h',
      docLabel: 'DNI adjunto',
    ),
  ];

  List<ClientRequestItem> clientRequests = [
    ClientRequestItem(
      id: '#MC-018',
      title: 'Reparacion de laptop y limpieza',
      category: 'Reparacion de Computadoras',
      district: 'Azangaro, Puno',
      estimatedFee: 50.0,
      status: 'Completado',
    ),
    ClientRequestItem(
      id: '#MC-021',
      title: 'Configuracion de router Wi-Fi',
      category: 'Redes',
      district: 'Plaza de Armas, Azangaro',
      estimatedFee: 35.0,
      status: 'En espera',
    ),
  ];

  List<ActivityLog> logs = [
    ActivityLog(time: '10:15', title: 'Cobro finalizado', detail: 'Orden #MC-018 · S/ 50.00'),
    ActivityLog(time: '09:35', title: 'Servicio en proceso', detail: 'Elena Quispe <-> Carlos Mamani'),
    ActivityLog(time: '09:20', title: 'En camino', detail: 'Tecnico verificado en ruta'),
    ActivityLog(time: '09:10', title: 'Asignado', detail: 'Orden #MC-018 asignada'),
  ];

  List<String> chatMessages = [
    'Elena Quispe: Gracias por revisar la laptop, quedo excelente.',
    'Carlos Mamani: Listo, comprobante #MC-018 emitido por S/ 50.00.',
  ];

  int get activeTechniciansCount => 21 + technicians.length;
  int get servicesTodayCount => 16 + clientRequests.length;
  int get pendingCount => technicians.where((t) => !t.approved).length;
  double get commission => double.parse((serviceTotal * 0.05).toStringAsFixed(2));
  double get netTechnician => double.parse((serviceTotal - commission).toStringAsFixed(2));
  double get clientRating => clientRatingCount == 0 ? 5.0 : clientRatingSum / clientRatingCount;

  String _now() {
    final n = DateTime.now();
    return '${n.hour.toString().padLeft(2, '0')}:${n.minute.toString().padLeft(2, '0')}';
  }

  Future<void> loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final d = jsonDecode(raw) as Map<String, dynamic>;
        role = UserRole.values[(d['role'] ?? 1).clamp(0, 2)];
        userName = d['userName'] ?? userName;
        phone = d['phone'] ?? phone;
        location = d['location'] ?? location;
        connectedAsTech = d['connectedAsTech'] ?? true;
        documentAttached = d['documentAttached'] ?? true;
        urgentTicketStatus = d['urgentTicketStatus'] ?? urgentTicketStatus;
        minTariff = (d['minTariff'] ?? 30.0).toDouble();
        serviceTotal = (d['serviceTotal'] ?? 50.0).toDouble();
        stage = OrderStage.values[(d['stage'] ?? 3).clamp(0, 3)];
        clientRatingSum = (d['clientRatingSum'] ?? 20.0).toDouble();
        clientRatingCount = d['clientRatingCount'] ?? 4;
        lastClientStarsForTech = d['lastClientStarsForTech'];
        lastTechStarsForClient = d['lastTechStarsForClient'];

        if (d['stageTimes'] is List && (d['stageTimes'] as List).length == 4) {
          stageTimes = List<String>.from(d['stageTimes']);
        }
        if (d['selectedSpecialties'] is List) {
          selectedSpecialties
            ..clear()
            ..addAll(List<String>.from(d['selectedSpecialties']));
          if (selectedSpecialties.isEmpty) selectedSpecialties.add('Redes');
        }
        if (d['technicians'] is List) {
          technicians = (d['technicians'] as List)
              .map((e) => TechnicianItem.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
        if (d['clientRequests'] is List) {
          clientRequests = (d['clientRequests'] as List)
              .map((e) => ClientRequestItem.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
        if (d['logs'] is List) {
          logs = (d['logs'] as List)
              .map((e) => ActivityLog.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
        if (d['chatMessages'] is List) {
          chatMessages = List<String>.from(d['chatMessages']);
        }
      } catch (_) {}
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'role': role.index,
        'userName': userName,
        'phone': phone,
        'location': location,
        'connectedAsTech': connectedAsTech,
        'documentAttached': documentAttached,
        'urgentTicketStatus': urgentTicketStatus,
        'selectedSpecialties': selectedSpecialties.toList(),
        'minTariff': minTariff,
        'serviceTotal': serviceTotal,
        'stage': stage.index,
        'stageTimes': stageTimes,
        'clientRatingSum': clientRatingSum,
        'clientRatingCount': clientRatingCount,
        'lastClientStarsForTech': lastClientStarsForTech,
        'lastTechStarsForClient': lastTechStarsForClient,
        'technicians': technicians.map((t) => t.toJson()).toList(),
        'clientRequests': clientRequests.map((r) => r.toJson()).toList(),
        'logs': logs.map((l) => l.toJson()).toList(),
        'chatMessages': chatMessages,
      }),
    );
  }

  void _log(String title, String detail) {
    logs.insert(0, ActivityLog(time: _now(), title: title, detail: detail));
    if (logs.length > 50) logs = logs.sublist(0, 50);
  }

  void setRole(UserRole r) {
    role = r;
    _log('Cambio de rol', 'Interfaz activa: ${r.name.toUpperCase()}');
    _save();
    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String phoneValue,
    required String locationValue,
  }) {
    userName = name.trim().isEmpty ? userName : name.trim();
    phone = phoneValue.trim().isEmpty ? phone : phoneValue.trim();
    location = locationValue.trim().isEmpty ? location : locationValue.trim();
    _log('Perfil actualizado', '$userName · $location');
    _save();
    notifyListeners();
  }

  void toggleSpecialty(String s) {
    if (selectedSpecialties.contains(s)) {
      if (selectedSpecialties.length > 1) selectedSpecialties.remove(s);
    } else {
      selectedSpecialties.add(s);
    }
    _save();
    notifyListeners();
  }

  void setDocumentAttached(bool v) {
    documentAttached = v;
    _log('Verificacion DNI', v ? 'Adjunto verificado' : 'Pendiente de subir');
    _save();
    notifyListeners();
  }

  void setMinTariff(double v) {
    minTariff = v;
    _save();
    notifyListeners();
  }

  void toggleTechConnected(bool v) {
    connectedAsTech = v;
    _log('Disponibilidad', v ? 'Conectado' : 'Desconectado');
    _save();
    notifyListeners();
  }

  void setApproval(int index, bool approved) {
    if (index < 0 || index >= technicians.length) return;
    technicians[index].approved = approved;
    _log(
      approved ? 'Tecnico aprobado' : 'Tecnico rechazado',
      '${technicians[index].name} (${technicians[index].specialty})',
    );
    _save();
    notifyListeners();
  }

  void attendUrgentTicket() {
    urgentTicketStatus = 'En atencion por Operador';
    _log('Ticket urgente #1042', 'Atendido en tiempo real');
    _save();
    notifyListeners();
  }

  void createClientRequest({
    required String title,
    required String category,
    required double fee,
  }) {
    final cleanTitle = title.trim().isEmpty ? 'Soporte tecnico a domicilio' : title.trim();
    final id = '#MC-${100 + clientRequests.length + 20}';
    clientRequests.insert(
      0,
      ClientRequestItem(
        id: id,
        title: cleanTitle,
        category: category,
        district: location,
        estimatedFee: fee,
        status: 'Asignado',
      ),
    );
    serviceTotal = fee;
    stage = OrderStage.asignado;
    stageTimes[0] = _now();
    _log('Nueva solicitud cliente', '$id · $cleanTitle (S/ ${fee.toStringAsFixed(2)})');
    _save();
    notifyListeners();
  }

  void advanceStage() {
    if (stage.index + 1 < OrderStage.values.length) {
      final next = stage.index + 1;
      stage = OrderStage.values[next];
      stageTimes[next] = _now();
      const labels = ['Asignado', 'En camino', 'Servicio en proceso', 'Cobro finalizado'];
      _log('Orden #MC-018', labels[next]);
      _save();
      notifyListeners();
    }
  }

  void resetOrder() {
    stage = OrderStage.asignado;
    stageTimes[0] = _now();
    _log('Orden reiniciada', '#MC-018 en Asignado');
    _save();
    notifyListeners();
  }

  void rateTechnician(int stars) {
    lastClientStarsForTech = stars;
    technicians.first.ratingSum += stars;
    technicians.first.ratingCount += 1;
    _log('Calificacion Cliente', '$stars estrellas para ${technicians.first.name}');
    _save();
    notifyListeners();
  }

  void sendChatMessage(String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    chatMessages.add('$userName: $clean');
    _log('Mensaje enviado', clean);
    _save();
    notifyListeners();
  }

  Future<void> clearLogs() async {
    logs.clear();
    _log('Historial limpio', 'Sin registros previos');
    await _save();
    notifyListeners();
  }
}
