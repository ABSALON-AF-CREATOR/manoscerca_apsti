import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ManosCercaState(),
      child: const ManosCercaApp(),
    ),
  );
}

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
}

class ManosCercaState extends ChangeNotifier {
  UserRole role = UserRole.cliente;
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

  final List<TechnicianItem> technicians = [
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

  double get commission => double.parse((serviceTotal * 0.05).toStringAsFixed(2));
  double get netTechnician => double.parse((serviceTotal - commission).toStringAsFixed(2));
  double get clientRating => clientRatingCount == 0 ? 5.0 : clientRatingSum / clientRatingCount;

  void setRole(UserRole newRole) {
    role = newRole;
    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String phoneValue,
    required String locationValue,
  }) {
    userName = name.trim().isEmpty ? 'Usuario ManosCerca' : name.trim();
    phone = phoneValue.trim().isEmpty ? phone : phoneValue.trim();
    location = locationValue.trim().isEmpty ? location : locationValue.trim();
    notifyListeners();
  }

  void toggleSpecialty(String item) {
    if (selectedSpecialties.contains(item)) {
      if (selectedSpecialties.length > 1) selectedSpecialties.remove(item);
    } else {
      selectedSpecialties.add(item);
    }
    notifyListeners();
  }

  void setDocumentAttached(bool value) {
    documentAttached = value;
    notifyListeners();
  }

  void setMinTariff(double value) {
    minTariff = value;
    notifyListeners();
  }

  void toggleTechConnected(bool value) {
    connectedAsTech = value;
    notifyListeners();
  }

  void setApproval(int index, bool approved) {
    technicians[index].approved = approved;
    notifyListeners();
  }

  void advanceStage() {
    final next = stage.index + 1;
    if (next < OrderStage.values.length) {
      stage = OrderStage.values[next];
      notifyListeners();
    }
  }

  void resetOrder() {
    stage = OrderStage.asignado;
    lastClientStarsForTech = null;
    lastTechStarsForClient = null;
    notifyListeners();
  }

  void rateTechnician(int stars) {
    lastClientStarsForTech = stars;
    final tech = technicians.first;
    tech.ratingSum += stars;
    tech.ratingCount += 1;
    notifyListeners();
  }

  void rateClient(int stars) {
    lastTechStarsForClient = stars;
    clientRatingSum += stars;
    clientRatingCount += 1;
    notifyListeners();
  }
}

class ManosCercaApp extends StatelessWidget {
  const ManosCercaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF005FB0);
    const primaryContainer = Color(0xFFD6E3FF);
    const surface = Color(0xFFFDFBFF);

    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      primaryContainer: primaryContainer,
      surface: surface,
      brightness: Brightness.light,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ManosCerca',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: surface,
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ManosCercaState>();
    final pages = [
      OnboardingRoleScreen(onGoNext: () => setState(() => _tab = 1)),
      TechProfileScreen(onGoNext: () => setState(() => _tab = 2)),
      OperatorHubScreen(onGoNext: () => setState(() => _tab = 3)),
      ServiceSettlementScreen(onBackToStart: () => setState(() => _tab = 0)),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('ManosCerca'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              avatar: const Icon(Icons.star, size: 16),
              label: Text(
                state.role == UserRole.cliente
                    ? 'Cliente ${state.clientRating.toStringAsFixed(1)}★'
                    : state.role == UserRole.tecnico
                        ? 'Téc. ${state.technicians.first.rating.toStringAsFixed(1)}★'
                        : 'Operador',
              ),
            ),
          ),
        ],
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.person_add_alt_1), label: 'Rol'),
          NavigationDestination(icon: Icon(Icons.engineering), label: 'Perfil'),
          NavigationDestination(icon: Icon(Icons.admin_panel_settings), label: 'Panel'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Orden'),
        ],
      ),
    );
  }
}

class OnboardingRoleScreen extends StatefulWidget {
  const OnboardingRoleScreen({super.key, required this.onGoNext});
  final VoidCallback onGoNext;

  @override
  State<OnboardingRoleScreen> createState() => _OnboardingRoleScreenState();
}

class _OnboardingRoleScreenState extends State<OnboardingRoleScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _locCtrl;

  @override
  void initState() {
    super.initState();
    final st = context.read<ManosCercaState>();
    _nameCtrl = TextEditingController(text: st.userName);
    _phoneCtrl = TextEditingController(text: st.phone);
    _locCtrl = TextEditingController(text: st.location);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _locCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('La ayuda que necesitas, más cerca.', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        SegmentedButton<UserRole>(
          segments: const [
            ButtonSegment(value: UserRole.cliente, label: Text('Cliente'), icon: Icon(Icons.home_repair_service)),
            ButtonSegment(value: UserRole.tecnico, label: Text('Técnico'), icon: Icon(Icons.build)),
            ButtonSegment(value: UserRole.operador, label: Text('Operador'), icon: Icon(Icons.shield)),
          ],
          selected: {st.role},
          onSelectionChanged: (s) => st.setRole(s.first),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(labelText: 'Nombre completo', prefixIcon: Icon(Icons.person), border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Teléfono', prefixIcon: Icon(Icons.phone), border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _locCtrl,
          decoration: const InputDecoration(labelText: 'Ubicación', prefixIcon: Icon(Icons.location_on), border: OutlineInputBorder()),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () {
            st.updateProfile(name: _nameCtrl.text, phoneValue: _phoneCtrl.text, locationValue: _locCtrl.text);
            widget.onGoNext();
          },
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Continuar registro'),
        ),
      ],
    );
  }
}

class TechProfileScreen extends StatelessWidget {
  const TechProfileScreen({super.key, required this.onGoNext});
  final VoidCallback onGoNext;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Verificación y perfil técnico', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        SwitchListTile(
          title: const Text('Modo Técnico conectado (recibir órdenes)'),
          subtitle: Text(st.connectedAsTech ? 'Activo en ${st.location}' : 'Desconectado'),
          value: st.connectedAsTech,
          onChanged: st.toggleTechConnected,
        ),
        const Divider(),
        ...st.specialties.map(
          (spec) => CheckboxListTile(
            title: Text(spec),
            value: st.selectedSpecialties.contains(spec),
            onChanged: (_) => st.toggleSpecialty(spec),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: ListTile(
            leading: const Icon(Icons.badge),
            title: const Text('DNI / Certificado de especialidad'),
            subtitle: Text(st.documentAttached ? 'Adjunto verificado (PDF/JPG)' : 'Pendiente de adjuntar'),
            trailing: TextButton(
              onPressed: () => st.setDocumentAttached(!st.documentAttached),
              child: Text(st.documentAttached ? 'Cambiar' : 'Adjuntar'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('Tarifa mínima diagnóstica: S/ ${st.minTariff.toStringAsFixed(0)}'),
        Slider(
          value: st.minTariff,
          min: 20,
          max: 120,
          divisions: 20,
          onChanged: st.setMinTariff,
        ),
        FilledButton(onPressed: onGoNext, child: const Text('Guardar y ver supervisión')),
      ],
    );
  }
}

class OperatorHubScreen extends StatelessWidget {
  const OperatorHubScreen({super.key, required this.onGoNext});
  final VoidCallback onGoNext;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Supervisión y operación · ${st.location}', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _MetricCard(title: 'Técnicos activos', value: '${st.technicians.length}')),
            const SizedBox(width: 12),
            const Expanded(child: _MetricCard(title: 'Servicios hoy', value: '18')),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          color: Colors.amber.shade100,
          child: const ListTile(
            leading: Icon(Icons.warning_amber_rounded),
            title: Text('Ticket urgente #1042'),
            subtitle: Text('Falla eléctrica en hogar · Cliente 4.8★'),
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(st.technicians.length, (i) {
          final t = st.technicians[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(child: Text(t.name.substring(0, 2).toUpperCase())),
              title: Text('${t.name} (${t.rating.toStringAsFixed(1)}★)'),
              subtitle: Text('${t.specialty} · ${t.approved ? "Aprobado" : "Pendiente"}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    onPressed: () => st.setApproval(i, true),
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    onPressed: () => st.setApproval(i, false),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        FilledButton(onPressed: onGoNext, child: const Text('Abrir orden y liquidación')),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            Text(title),
          ],
        ),
      ),
    );
  }
}

class ServiceSettlementScreen extends StatelessWidget {
  const ServiceSettlementScreen({super.key, required this.onBackToStart});
  final VoidCallback onBackToStart;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    final labels = ['Asignado', 'En camino', 'En proceso', 'Cobrado'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Orden #MC-018 · Liquidación', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        ...List.generate(labels.length, (i) {
          final done = i <= st.stage.index;
          return ListTile(
            leading: Icon(done ? Icons.check_circle : Icons.radio_button_unchecked),
            title: Text(labels[i]),
          );
        }),
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total del servicio: S/ ${st.serviceTotal.toStringAsFixed(2)}'),
                Text('Comisión plataforma (5%): S/ ${st.commission.toStringAsFixed(2)}'),
                Text('Monto neto técnico: S/ ${st.netTechnician.toStringAsFixed(2)}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (st.stage != OrderStage.cobrado)
          FilledButton(onPressed: st.advanceStage, child: const Text('Avanzar estado de orden'))
        else
          OutlinedButton(onPressed: st.resetOrder, child: const Text('Reiniciar orden de prueba')),
        const SizedBox(height: 16),
        _StarRatingBox(
          title: 'Calificación del Cliente al Técnico (1-5★)',
          selected: st.lastClientStarsForTech,
          onSelect: st.rateTechnician,
        ),
        const SizedBox(height: 10),
        _StarRatingBox(
          title: 'Calificación del Técnico al Cliente (1-5★)',
          selected: st.lastTechStarsForClient,
          onSelect: st.rateClient,
        ),
        const SizedBox(height: 12),
        TextButton(onPressed: onBackToStart, child: const Text('Volver al inicio')),
      ],
    );
  }
}

class _StarRatingBox extends StatelessWidget {
  const _StarRatingBox({required this.title, required this.selected, required this.onSelect});
  final String title;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            Row(
              children: List.generate(5, (i) {
                final star = i + 1;
                final active = selected != null && star <= selected!;
                return IconButton(
                  onPressed: () => onSelect(star),
                  icon: Icon(active ? Icons.star : Icons.star_border, color: Colors.amber.shade700),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
