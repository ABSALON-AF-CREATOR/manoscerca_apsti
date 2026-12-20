import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class ManosCercaState extends ChangeNotifier {
  static const _key = 'manoscerca_state_v6';

  bool loaded = false;
  bool seenWelcome = false;

  bool isLoggedIn = false;
  final Set<UserRole> registeredRoles = {UserRole.operador};
  UserRole role = UserRole.cliente;

  String userName = 'Absalon Ferdinan Puma Quispe';
  String phone = '+51 987 654 321';
  String location = 'Azángaro, Puno';
  String operatorCode = 'OP-Q10-01';

  bool connectedAsTech = true;
  bool documentAttached = true;
  String urgentTicketStatus = 'Pendiente de atención';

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
  OrderStage stage = OrderStage.cobrado;
  String activeClientName = 'Elena Quispe';
  String activeTechName = 'Carlos Mamani';
  String activeTechInitials = 'CM';
  String activeOrderId = '#MC-018';
  String activeOrderTitle = 'Reparación de laptop';

  List<String> stageTimes = ['09:10', '09:20', '09:35', '10:15'];

  int? lastClientStarsForTech = 5;

  List<TechnicianItem> technicians = [
    TechnicianItem(
      initials: 'CM',
      name: 'Carlos Mamani',
      specialty: 'Laptops',
      ratingSum: 24.0,
      ratingCount: 5,
      approved: true,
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
      clientName: 'Elena Quispe',
      title: 'Reparación de laptop y limpieza',
      category: 'Reparación de Computadoras',
      district: 'Azángaro, Puno',
      estimatedFee: 50.0,
      status: 'Completado',
      assignedTechName: 'Carlos Mamani',
      assignedTechInitials: 'CM',
      stage: OrderStage.cobrado,
    ),
    ClientRequestItem(
      id: '#MC-021',
      clientName: 'Elena Quispe',
      title: 'Configuración de router Wi-Fi',
      category: 'Redes',
      district: 'Plaza de Armas, Azángaro',
      estimatedFee: 35.0,
      status: 'Buscando técnico',
      stage: OrderStage.asignado,
    ),
  ];

  List<ActivityLog> logs = [
    ActivityLog(time: '10:15', title: 'Cobro finalizado', detail: 'Orden #MC-018 · S/ 50.00'),
    ActivityLog(time: '09:35', title: 'Servicio en proceso', detail: 'Elena Quispe ↔ Carlos Mamani'),
    ActivityLog(time: '09:20', title: 'En camino', detail: 'Carlos Mamani en ruta'),
    ActivityLog(time: '09:10', title: 'Asignado', detail: 'Orden #MC-018 asignada'),
  ];

  List<String> chatMessages = [
    'Elena Quispe: Gracias por revisar la laptop, quedó excelente.',
    'Carlos Mamani: Listo, comprobante #MC-018 emitido por S/ 50.00.',
  ];

  int get activeTechniciansCount => 21 + technicians.length;
  int get servicesTodayCount => 16 + clientRequests.length;
  int get pendingCount => technicians.where((t) => !t.approved).length;
  int get openRequestsCount => clientRequests.where((r) => r.assignedTechName == null).length;
  double get commission => double.parse((serviceTotal * 0.05).toStringAsFixed(2));
  double get netTechnician => double.parse((serviceTotal - commission).toStringAsFixed(2));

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
        seenWelcome = d['seenWelcome'] ?? false;
        isLoggedIn = d['isLoggedIn'] ?? false;
        role = UserRole.values[(d['role'] ?? 0).clamp(0, 2)];
        userName = d['userName'] ?? userName;
        phone = d['phone'] ?? phone;
        location = d['location'] ?? location;
        operatorCode = d['operatorCode'] ?? operatorCode;
        connectedAsTech = d['connectedAsTech'] ?? true;
        documentAttached = d['documentAttached'] ?? true;
        urgentTicketStatus = d['urgentTicketStatus'] ?? urgentTicketStatus;
        minTariff = (d['minTariff'] ?? 30.0).toDouble();
        serviceTotal = (d['serviceTotal'] ?? 50.0).toDouble();
        stage = OrderStage.values[(d['stage'] ?? 3).clamp(0, 3)];
        activeClientName = d['activeClientName'] ?? activeClientName;
        activeTechName = d['activeTechName'] ?? activeTechName;
        activeTechInitials = d['activeTechInitials'] ?? activeTechInitials;
        activeOrderId = d['activeOrderId'] ?? activeOrderId;
        activeOrderTitle = d['activeOrderTitle'] ?? activeOrderTitle;
        lastClientStarsForTech = d['lastClientStarsForTech'];

        if (d['registeredRoles'] is List) {
          registeredRoles
            ..clear()
            ..addAll((d['registeredRoles'] as List)
                .map((e) => UserRole.values[(e as int).clamp(0, 2)]));
          registeredRoles.add(UserRole.operador);
        }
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
        'seenWelcome': seenWelcome,
        'isLoggedIn': isLoggedIn,
        'registeredRoles': registeredRoles.map((e) => e.index).toList(),
        'role': role.index,
        'userName': userName,
        'phone': phone,
        'location': location,
        'operatorCode': operatorCode,
        'connectedAsTech': connectedAsTech,
        'documentAttached': documentAttached,
        'urgentTicketStatus': urgentTicketStatus,
        'selectedSpecialties': selectedSpecialties.toList(),
        'minTariff': minTariff,
        'serviceTotal': serviceTotal,
        'stage': stage.index,
        'activeClientName': activeClientName,
        'activeTechName': activeTechName,
        'activeTechInitials': activeTechInitials,
        'activeOrderId': activeOrderId,
        'activeOrderTitle': activeOrderTitle,
        'stageTimes': stageTimes,
        'lastClientStarsForTech': lastClientStarsForTech,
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

  void completeWelcome() {
    seenWelcome = true;
    _save();
    notifyListeners();
  }

  void reopenWelcome() {
    seenWelcome = false;
    isLoggedIn = false;
    _save();
    notifyListeners();
  }

  bool isRoleRegistered(UserRole r) => registeredRoles.contains(r);

  bool loginRole({required UserRole targetRole, String? code}) {
    if (targetRole == UserRole.operador) {
      final clean = (code ?? '').trim().toUpperCase();
      if (clean != operatorCode && clean != 'OP-Q10') {
        return false;
      }
      registeredRoles.add(UserRole.operador);
    } else if (!registeredRoles.contains(targetRole)) {
      return false;
    }
    role = targetRole;
    isLoggedIn = true;
    _log('Inicio de sesión', 'Rol activo: ${targetRole.name.toUpperCase()}');
    _save();
    notifyListeners();
    return true;
  }

  void registerRole({
    required UserRole targetRole,
    required String name,
    required String phoneValue,
    required String locationValue,
  }) {
    userName = name.trim().isEmpty ? userName : name.trim();
    phone = phoneValue.trim().isEmpty ? phone : phoneValue.trim();
    location = locationValue.trim().isEmpty ? location : locationValue.trim();
    registeredRoles.add(targetRole);
    role = targetRole;
    isLoggedIn = true;

    if (targetRole == UserRole.tecnico) {
      final exists = technicians.any((t) => t.name.toLowerCase() == userName.toLowerCase());
      if (!exists) {
        final parts = userName.split(' ').where((p) => p.isNotEmpty).toList();
        final initials = parts.length >= 2
            ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
            : userName.substring(0, userName.length.clamp(1, 2)).toUpperCase();
        technicians.insert(
          0,
          TechnicianItem(
            initials: initials,
            name: userName,
            specialty: selectedSpecialties.first,
            ratingSum: 25.0,
            ratingCount: 5,
            approved: false,
            baseFee: minTariff,
            receivedLabel: 'Registrado hace 1 min',
            docLabel: documentAttached ? 'DNI adjunto' : 'Sin DNI',
          ),
        );
      }
    }

    _log('Registro completado', '\$userName como ${targetRole.name.toUpperCase()}');
    _save();
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    _log('Cerrar sesión', 'Volvió a iniciar sesión por rol');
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
    _log('Perfil actualizado', '\$userName · \$location');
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
    _log('Verificación DNI', v ? 'Adjunto verificado' : 'Pendiente de subir');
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
      approved ? 'Técnico aprobado' : 'Técnico rechazado',
      '${technicians[index].name} (${technicians[index].specialty})',
    );
    _save();
    notifyListeners();
  }

  void attendUrgentTicket() {
    urgentTicketStatus = 'En atención por Operador';
    _log('Ticket urgente #1042', 'Atendido en tiempo real');
    _save();
    notifyListeners();
  }

  void createClientRequest({
    required String title,
    required String category,
    required double fee,
  }) {
    final cleanTitle = title.trim().isEmpty ? 'Soporte técnico a domicilio' : title.trim();
    final id = '#MC-${100 + clientRequests.length + 20}';
    final req = ClientRequestItem(
      id: id,
      clientName: userName,
      title: cleanTitle,
      category: category,
      district: location,
      estimatedFee: fee,
      status: 'Buscando técnico',
      stage: OrderStage.asignado,
    );
    clientRequests.insert(0, req);
    activeOrderId = id;
    activeOrderTitle = cleanTitle;
    activeClientName = userName;
    activeTechName = 'Sin asignar';
    activeTechInitials = '--';
    serviceTotal = fee;
    stage = OrderStage.asignado;
    stageTimes[0] = _now();
    _log('Nueva solicitud cliente', '\$id · \$userName · \$cleanTitle');
    _save();
    notifyListeners();
  }

  void takeRequestAsTech(String requestId) {
    final idx = clientRequests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final req = clientRequests[idx];
    final techName = role == UserRole.tecnico ? userName : 'Carlos Mamani';
    final parts = techName.split(' ').where((p) => p.isNotEmpty).toList();
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : 'CM';

    req.assignedTechName = techName;
    req.assignedTechInitials = initials;
    req.status = 'En camino';
    req.stage = OrderStage.enCamino;

    activeOrderId = req.id;
    activeOrderTitle = req.title;
    activeClientName = req.clientName;
    activeTechName = techName;
    activeTechInitials = initials;
    serviceTotal = req.estimatedFee;
    stage = OrderStage.enCamino;
    stageTimes[1] = _now();

    _log('Servicio tomado', '${req.id}: \$techName atenderá a ${req.clientName}');
    _save();
    notifyListeners();
  }

  void assignTechnicianToRequest(String requestId, TechnicianItem tech) {
    final idx = clientRequests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final req = clientRequests[idx];
    req.assignedTechName = tech.name;
    req.assignedTechInitials = tech.initials;
    req.status = 'Asignado';
    req.stage = OrderStage.asignado;

    activeOrderId = req.id;
    activeOrderTitle = req.title;
    activeClientName = req.clientName;
    activeTechName = tech.name;
    activeTechInitials = tech.initials;
    serviceTotal = req.estimatedFee;
    stage = OrderStage.asignado;
    stageTimes[0] = _now();

    _log('Técnico asignado', '${req.id} → ${tech.name}');
    _save();
    notifyListeners();
  }

  void advanceStage() {
    if (stage.index + 1 < OrderStage.values.length) {
      final next = stage.index + 1;
      stage = OrderStage.values[next];
      stageTimes[next] = _now();
      const labels = ['Asignado', 'En camino', 'Servicio en proceso', 'Cobro finalizado'];
      for (final r in clientRequests) {
        if (r.id == activeOrderId) {
          r.stage = stage;
          r.status = stage == OrderStage.cobrado ? 'Completado' : labels[next];
        }
      }
      _log('Orden \$activeOrderId', labels[next]);
      _save();
      notifyListeners();
    }
  }

  void resetOrder() {
    stage = OrderStage.asignado;
    stageTimes[0] = _now();
    for (final r in clientRequests) {
      if (r.id == activeOrderId) {
        r.stage = OrderStage.asignado;
        r.status = 'Asignado';
      }
    }
    _log('Orden reiniciada', '\$activeOrderId en Asignado');
    _save();
    notifyListeners();
  }

  void rateTechnician(int stars) {
    lastClientStarsForTech = stars;
    technicians.first.ratingSum += stars;
    technicians.first.ratingCount += 1;
    _log('Calificación Cliente', '\$stars estrellas para \$activeTechName');
    _save();
    notifyListeners();
  }

  void sendChatMessage(String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    chatMessages.add('\$userName: \$clean');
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
