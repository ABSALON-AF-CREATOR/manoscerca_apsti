import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class ManosCercaState extends ChangeNotifier {
  static const _key = 'manoscerca_state_v1';

  bool loaded = false;
  UserRole role = UserRole.tecnico;
  String userName = 'Absalon Ferdinan Puma Quispe';
  String phone = '+51 987 654 321';
  String location = 'Azángaro, Puno';
  bool connectedAsTech = true;
  bool documentAttached = true;

  final List<String> specialties = [
    'Reparación de Computadoras',
    'Redes',
    'Electricidad',
    'Gasfitería',
  ];
  final Set<String> selectedSpecialties = {
    'Reparación de Computadoras',
    'Redes',
  };

  double minTariff = 30.0;
  double serviceTotal = 50.0;
  OrderStage stage = OrderStage.asignado;

  double clientRatingSum = 19.0;
  int clientRatingCount = 4;
  int? lastClientStarsForTech;
  int? lastTechStarsForClient;

  List<TechnicianItem> technicians = [
    TechnicianItem(
      name: 'Carlos Mamani',
      specialty: 'Laptops y Redes',
      ratingSum: 24.0,
      ratingCount: 5,
      approved: false,
      baseFee: 50.0,
    ),
    TechnicianItem(
      name: 'Rosa Quispe',
      specialty: 'Electricidad',
      ratingSum: 19.0,
      ratingCount: 4,
      approved: true,
      baseFee: 50.0,
    ),
  ];

  List<ActivityLog> logs = [
    ActivityLog(
      time: '09:10',
      title: 'Orden #MC-018 asignada',
      detail: 'Elena Quispe ↔ Carlos Mamani',
    ),
  ];

  List<String> chatMessages = [
    'Elena Quispe: ¿A qué hora llegan?',
    'Carlos Mamani: En camino, 15 min.',
  ];

  double get commission => double.parse((serviceTotal * 0.05).toStringAsFixed(2));
  double get netTechnician => double.parse((serviceTotal - commission).toStringAsFixed(2));
  double get clientRating => clientRatingCount == 0 ? 5.0 : clientRatingSum / clientRatingCount;
  int get pendingCount => technicians.where((t) => !t.approved).length;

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
        minTariff = (d['minTariff'] ?? 30.0).toDouble();
        serviceTotal = (d['serviceTotal'] ?? 50.0).toDouble();
        stage = OrderStage.values[(d['stage'] ?? 0).clamp(0, 3)];
        clientRatingSum = (d['clientRatingSum'] ?? 19.0).toDouble();
        clientRatingCount = d['clientRatingCount'] ?? 4;
        lastClientStarsForTech = d['lastClientStarsForTech'];
        lastTechStarsForClient = d['lastTechStarsForClient'];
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
        'selectedSpecialties': selectedSpecialties.toList(),
        'minTariff': minTariff,
        'serviceTotal': serviceTotal,
        'stage': stage.index,
        'clientRatingSum': clientRatingSum,
        'clientRatingCount': clientRatingCount,
        'lastClientStarsForTech': lastClientStarsForTech,
        'lastTechStarsForClient': lastTechStarsForClient,
        'technicians': technicians.map((t) => t.toJson()).toList(),
        'logs': logs.map((l) => l.toJson()).toList(),
        'chatMessages': chatMessages,
      }),
    );
  }

  void _log(String title, String detail) {
    logs.insert(0, ActivityLog(time: _now(), title: title, detail: detail));
    if (logs.length > 40) logs = logs.sublist(0, 40);
  }

  void setRole(UserRole r) {
    role = r;
    _log('Rol', r.name.toUpperCase());
    _save();
    notifyListeners();
  }

  void updateProfile({required String name, required String phoneValue, required String locationValue}) {
    userName = name.trim().isEmpty ? userName : name.trim();
    phone = phoneValue.trim().isEmpty ? phone : phoneValue.trim();
    location = locationValue.trim().isEmpty ? location : locationValue.trim();
    _log('Registro guardado', '$userName · $location');
    _save();
    notifyListeners();
  }

  void toggleSpecialty(String s) {
    if (selectedSpecialties.contains(s)) {
      if (selectedSpecialties.length > 1) selectedSpecialties.remove(s);
    } else {
      selectedSpecialties.add(s);
    }
    _log('Especialidades', selectedSpecialties.join(', '));
    _save();
    notifyListeners();
  }

  void setDocumentAttached(bool v) {
    documentAttached = v;
    _log('Documento', v ? 'Adjunto' : 'Pendiente');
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
    _log('Modo Técnico', v ? 'Activo' : 'Inactivo');
    _save();
    notifyListeners();
  }

  void setApproval(int i, bool ok) {
    technicians[i].approved = ok;
    _log(ok ? 'Aprobado' : 'Rechazado', technicians[i].name);
    _save();
    notifyListeners();
  }

  void addTechnician(String name, String spec, double fee) {
    technicians.insert(
      0,
      TechnicianItem(
        name: name.trim().isEmpty ? 'Técnico' : name.trim(),
        specialty: spec.trim().isEmpty ? 'Soporte' : spec.trim(),
        ratingSum: 25,
        ratingCount: 5,
        approved: false,
        baseFee: fee,
      ),
    );
    _log('Nuevo técnico', '$name · $spec');
    _save();
    notifyListeners();
  }

  void advanceStage() {
    if (stage.index + 1 < OrderStage.values.length) {
      stage = OrderStage.values[stage.index + 1];
      _log('Orden #MC-018', 'Estado: ${stage.name}');
      _save();
      notifyListeners();
    }
  }

  void resetOrder() {
    stage = OrderStage.asignado;
    lastClientStarsForTech = null;
    lastTechStarsForClient = null;
    _log('Orden reiniciada', '#MC-018');
    _save();
    notifyListeners();
  }

  void rateTechnician(int s) {
    lastClientStarsForTech = s;
    technicians.first.ratingSum += s;
    technicians.first.ratingCount += 1;
    _log('Calif. Cliente→Téc', '$s★');
    _save();
    notifyListeners();
  }

  void rateClient(int s) {
    lastTechStarsForClient = s;
    clientRatingSum += s;
    clientRatingCount += 1;
    _log('Calif. Téc→Cliente', '$s★');
    _save();
    notifyListeners();
  }

  void sendChatMessage(String t) {
    if (t.trim().isEmpty) return;
    chatMessages.add('$userName: ${t.trim()}');
    _log('Chat', t.trim());
    _save();
    notifyListeners();
  }

  Future<void> clearLogs() async {
    logs.clear();
    _log('Historial', 'Limpio');
    await _save();
    notifyListeners();
  }
}
