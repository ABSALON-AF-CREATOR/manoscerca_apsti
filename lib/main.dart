import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'hands_logo.dart';
import 'models.dart';
import 'screens_extra.dart';
import 'state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ManosCercaState()..loadFromStorage(),
      child: const ManosCercaApp(),
    ),
  );
}

class ManosCercaApp extends StatelessWidget {
  const ManosCercaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const brandBlue = Color(0xFF0A58CA);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ManosCerca',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: brandBlue,
          primary: brandBlue,
          surface: const Color(0xFFF6F8FB),
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F8FB),
      ),
      home: const RootGate(),
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    if (!st.loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!st.seenWelcome) {
      return const WelcomeSplashScreen();
    }
    return st.isLoggedIn ? const RoleShell() : const AuthGatewayScreen();
  }
}

class WelcomeSplashScreen extends StatelessWidget {
  const WelcomeSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.read<ManosCercaState>();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              const HandsBrandLogo(size: 88),
              const SizedBox(height: 20),
              const Text(
                'ManosCerca',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              const Text(
                'Bienvenido a ManosCerca: ayuda confiable cerca de ti.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Color(0xFF475569), height: 1.35),
              ),
              const SizedBox(height: 10),
              const Text(
                'Explora como funciona antes de registrarte o inicia sesion con tu rol.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: st.completeWelcome,
                child: const Text('Continuar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthGatewayScreen extends StatefulWidget {
  const AuthGatewayScreen({super.key});

  @override
  State<AuthGatewayScreen> createState() => _AuthGatewayScreenState();
}

class _AuthGatewayScreenState extends State<AuthGatewayScreen> {
  UserRole _selectedRole = UserRole.cliente;
  bool _registerMode = false;

  late final TextEditingController _name = TextEditingController(text: context.read<ManosCercaState>().userName);
  late final TextEditingController _phone = TextEditingController(text: context.read<ManosCercaState>().phone);
  late final TextEditingController _loc = TextEditingController(text: context.read<ManosCercaState>().location);
  final TextEditingController _opCode = TextEditingController(text: 'OP-Q10-01');

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _loc.dispose();
    _opCode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    final isRegistered = st.isRoleRegistered(_selectedRole);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          TextButton(
            onPressed: st.reopenWelcome,
            child: const Text('Bienvenida'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          children: [
            Row(
              children: [
                const HandsBrandLogo(size: 42),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ManosCerca', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    Text('Servicios locales verificados · Azangaro', style: TextStyle(color: Color(0xFF64748B), fontSize: 12.5)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Vista previa antes de entrar', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0A58CA))),
                  SizedBox(height: 4),
                  Text(
                    '• Cliente: publica fallas y elige que tecnico aprobado lo atiende.\n'
                    '• Tecnico: ve solicitudes publicadas por clientes y toma el servicio.\n'
                    '• Operador: aprueba tecnicos, atiende tickets urgentes y supervisa ordenes.',
                    style: TextStyle(fontSize: 12.5, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('Selecciona tu rol para iniciar sesion o registrarte', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 10),
            _RoleChoice(
              title: 'Cliente',
              subtitle: isRegistered && _selectedRole == UserRole.cliente ? 'Cuenta registrada' : 'Requiere registro si es tu primera vez',
              icon: Icons.home_outlined,
              selected: _selectedRole == UserRole.cliente,
              onTap: () => setState(() {
                _selectedRole = UserRole.cliente;
                _registerMode = !st.isRoleRegistered(UserRole.cliente);
              }),
            ),
            const SizedBox(height: 8),
            _RoleChoice(
              title: 'Tecnico / Especialista',
              subtitle: st.isRoleRegistered(UserRole.tecnico) ? 'Cuenta registrada' : 'Requiere registro para tomar trabajos',
              icon: Icons.build_outlined,
              selected: _selectedRole == UserRole.tecnico,
              onTap: () => setState(() {
                _selectedRole = UserRole.tecnico;
                _registerMode = !st.isRoleRegistered(UserRole.tecnico);
              }),
            ),
            const SizedBox(height: 8),
            _RoleChoice(
              title: 'Operador',
              subtitle: 'Acceso con codigo institucional (OP-Q10-01)',
              icon: Icons.shield_outlined,
              selected: _selectedRole == UserRole.operador,
              onTap: () => setState(() {
                _selectedRole = UserRole.operador;
                _registerMode = false;
              }),
            ),
            const SizedBox(height: 14),
            if (_selectedRole == UserRole.operador) ...[
              TextField(
                controller: _opCode,
                decoration: const InputDecoration(
                  labelText: 'Codigo de operador',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () {
                  final ok = st.loginRole(targetRole: UserRole.operador, code: _opCode.text);
                  if (!ok) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Codigo invalido. Usa OP-Q10-01')));
                  }
                },
                child: const Text('Iniciar sesion como Operador'),
              ),
            ] else ...[
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Iniciar sesion')),
                  ButtonSegment(value: true, label: Text('Registrarme')),
                ],
                selected: {_registerMode},
                onSelectionChanged: (s) => setState(() => _registerMode = s.first),
              ),
              const SizedBox(height: 12),
              if (_registerMode) ...[
                TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nombre completo', filled: true, fillColor: Colors.white, border: OutlineInputBorder())),
                const SizedBox(height: 8),
                TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Telefono', filled: true, fillColor: Colors.white, border: OutlineInputBorder())),
                const SizedBox(height: 8),
                TextField(controller: _loc, decoration: const InputDecoration(labelText: 'Ubicacion', filled: true, fillColor: Colors.white, border: OutlineInputBorder())),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: () => st.registerRole(
                    targetRole: _selectedRole,
                    name: _name.text,
                    phoneValue: _phone.text,
                    locationValue: _loc.text,
                  ),
                  child: Text('Registrar y entrar como \${_selectedRole == UserRole.cliente ? "Cliente" : "Tecnico"}'),
                ),
              ] else ...[
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: () {
                    final ok = st.loginRole(targetRole: _selectedRole);
                    if (!ok) {
                      setState(() => _registerMode = true);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Aun no estas registrado en este rol. Completa tu registro.')),
                      );
                    }
                  },
                  child: Text('Iniciar sesion como \${_selectedRole == UserRole.cliente ? "Cliente" : "Tecnico"}'),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _RoleChoice extends StatelessWidget {
  const _RoleChoice({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF0F6FF) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? const Color(0xFF0A58CA) : const Color(0xFFE2E8F0), width: selected ? 1.6 : 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF0A58CA)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(subtitle, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                ],
              ),
            ),
            Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked, color: selected ? const Color(0xFF0A58CA) : const Color(0xFFCBD5E1)),
          ],
        ),
      ),
    );
  }
}

class RoleShell extends StatefulWidget {
  const RoleShell({super.key});

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    final pages = _pagesForRole(st.role);
    final navItems = _navForRole(st.role);
    final safeIndex = _navIndex.clamp(0, pages.length - 1);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0.5,
        title: Row(
          children: [
            const HandsBrandLogo(size: 32),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ManosCerca', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                Text('\${st.role.name.toUpperCase()} · \${st.userName.split(" ").first}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Historial',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecordsHistoryScreen())),
          ),
          IconButton(
            tooltip: 'Cerrar sesion',
            icon: const Icon(Icons.logout),
            onPressed: st.logout,
          ),
        ],
      ),
      body: pages[safeIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFEAF2FF),
        selectedIndex: safeIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: navItems,
      ),
    );
  }

  List<NavigationDestination> _navForRole(UserRole role) {
    switch (role) {
      case UserRole.operador:
        return const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Panel'),
          NavigationDestination(icon: Icon(Icons.work_outline), label: 'Ordenes'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Cuenta'),
        ];
      case UserRole.tecnico:
        return const [
          NavigationDestination(icon: Icon(Icons.campaign_outlined), label: 'Solicitudes'),
          NavigationDestination(icon: Icon(Icons.verified_user_outlined), label: 'Mi Perfil'),
          NavigationDestination(icon: Icon(Icons.assignment_turned_in_outlined), label: 'Mi Orden'),
        ];
      case UserRole.cliente:
        return const [
          NavigationDestination(icon: Icon(Icons.home_repair_service_outlined), label: 'Solicitar'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Mi Orden'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Cuenta'),
        ];
    }
  }

  List<Widget> _pagesForRole(UserRole role) {
    switch (role) {
      case UserRole.operador:
        return [
          OperatorPanelView(onOpenServices: () => setState(() => _navIndex = 1)),
          const OrderTrackingView(),
          const ProfileSettingsView(),
        ];
      case UserRole.tecnico:
        return [
          TechRequestsFeedView(onTakenGoOrder: () => setState(() => _navIndex = 2)),
          const TechVerificationView(),
          const OrderTrackingView(),
        ];
      case UserRole.cliente:
        return [
          ClientRequestView(onCreatedGoOrder: () => setState(() => _navIndex = 1)),
          const OrderTrackingView(),
          const ProfileSettingsView(),
        ];
    }
  }
}

class TechRequestsFeedView extends StatelessWidget {
  const TechRequestsFeedView({super.key, required this.onTakenGoOrder});
  final VoidCallback onTakenGoOrder;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('SOLICITUDES DE CLIENTES', style: TextStyle(color: Color(0xFF0A58CA), fontWeight: FontWeight.w800, fontSize: 12)),
        const SizedBox(height: 4),
        const Text('Clientes buscando tecnico', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
        Text('Disponibles en \${st.location} · \${st.openRequestsCount} sin asignar', style: const TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 14),
        ...st.clientRequests.map(
          (req) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('\${req.id} · \${req.clientName}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    Chip(label: Text(req.status)),
                  ],
                ),
                Text(req.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                Text('\${req.category} · \${req.district} · S/ \${req.estimatedFee.toStringAsFixed(2)}', style: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5)),
                const SizedBox(height: 10),
                if (req.assignedTechName == null)
                  FilledButton.icon(
                    onPressed: () {
                      st.takeRequestAsTech(req.id);
                      onTakenGoOrder();
                    },
                    icon: const Icon(Icons.handshake_outlined),
                    label: const Text('Tomar servicio'),
                  )
                else
                  Text('Asignado a: \${req.assignedTechName}', style: const TextStyle(color: Color(0xFF0A58CA), fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ClientRequestView extends StatefulWidget {
  const ClientRequestView({super.key, required this.onCreatedGoOrder});
  final VoidCallback onCreatedGoOrder;

  @override
  State<ClientRequestView> createState() => _ClientRequestViewState();
}

class _ClientRequestViewState extends State<ClientRequestView> {
  final _desc = TextEditingController();
  String _category = 'Reparacion de Computadoras';
  double _fee = 50.0;

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    final approvedTechs = st.technicians.where((t) => t.approved).toList();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('SOLICITAR SERVICIO', style: TextStyle(color: Color(0xFF0A58CA), fontWeight: FontWeight.w800, fontSize: 12)),
        const SizedBox(height: 4),
        const Text('¿Que necesitas resolver hoy?', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Especialidad requerida', border: OutlineInputBorder()),
                items: st.specialties.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _category = v ?? _category),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _desc,
                decoration: const InputDecoration(labelText: 'Describe el problema', hintText: 'Ej. Formateo de laptop o cableado', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              Text('Presupuesto estimado: S/ \${_fee.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
              Slider(value: _fee, min: 25, max: 150, divisions: 25, onChanged: (v) => setState(() => _fee = v)),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                onPressed: () {
                  st.createClientRequest(title: _desc.text, category: _category, fee: _fee);
                  _desc.clear();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Solicitud publicada. Ya es visible para los tecnicos.')));
                },
                icon: const Icon(Icons.send),
                label: const Text('Publicar solicitud'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('Mis solicitudes y asignacion de tecnico', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 8),
        ...st.clientRequests.map(
          (r) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('\${r.id} · \${r.title}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    Chip(label: Text(r.status)),
                  ],
                ),
                Text('Cliente: \${r.clientName} · S/ \${r.estimatedFee.toStringAsFixed(2)}', style: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5)),
                const SizedBox(height: 8),
                if (r.assignedTechName == null && approvedTechs.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    children: approvedTechs
                        .map(
                          (t) => OutlinedButton(
                            onPressed: () {
                              st.assignTechnicianToRequest(r.id, t);
                              widget.onCreatedGoOrder();
                            },
                            child: Text('Asignar a \${t.name}'),
                          ),
                        )
                        .toList(),
                  )
                else if (r.assignedTechName != null)
                  Text('Tecnico asignado: \${r.assignedTechName}', style: const TextStyle(color: Color(0xFF0A58CA), fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class TechVerificationView extends StatelessWidget {
  const TechVerificationView({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('VERIFICA TU PERFIL', style: TextStyle(color: Color(0xFF0A58CA), fontWeight: FontWeight.w800, fontSize: 12)),
            Text('Paso 2 de 2', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
          ],
        ),
        const SizedBox(height: 6),
        const Text('Comparte tu experiencia', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        SwitchListTile(
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFE2E8F0))),
          title: const Text('Estado en linea para recibir ordenes', style: TextStyle(fontWeight: FontWeight.w600)),
          value: st.connectedAsTech,
          onChanged: st.toggleTechConnected,
        ),
        const SizedBox(height: 12),
        ...st.specialties.map(
          (spec) => Container(
            margin: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
            child: CheckboxListTile(
              title: Text(spec),
              value: st.selectedSpecialties.contains(spec),
              onChanged: (_) => st.toggleSpecialty(spec),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tarifa minima (S/): \${st.minTariff.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
              Slider(value: st.minTariff, min: 20, max: 120, divisions: 20, onChanged: st.setMinTariff),
            ],
          ),
        ),
      ],
    );
  }
}

class OperatorPanelView extends StatelessWidget {
  const OperatorPanelView({super.key, required this.onOpenServices});
  final VoidCallback onOpenServices;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('Todo bajo supervision', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        Text('Resumen de actividad · \${st.location}', style: const TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _Kpi(value: '\${st.activeTechniciansCount}', label: 'Tecnicos activos')),
            const SizedBox(width: 10),
            Expanded(child: _Kpi(value: '\${st.servicesTodayCount}', label: 'Servicios hoy')),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFFFFF8E7), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFFDE68A))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ticket urgente · #1042 (\${st.urgentTicketStatus})', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF92400E))),
              TextButton(onPressed: st.attendUrgentTicket, child: const Text('Atender ticket ->')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text('Por verificar', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 8),
        ...List.generate(st.technicians.length, (i) {
          final t = st.technicians[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('\${t.initials} · \${t.name} (\${t.approved ? "Aprobado" : "Pendiente"})', style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('\${t.specialty} · \${t.docLabel} · \${t.receivedLabel}', style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: FilledButton(onPressed: () => st.setApproval(i, true), child: const Text('Aprobar'))),
                    const SizedBox(width: 8),
                    Expanded(child: OutlinedButton(onPressed: () => st.setApproval(i, false), child: const Text('Rechazar'))),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class OrderTrackingView extends StatelessWidget {
  const OrderTrackingView({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    const labels = ['Asignado', 'En camino', 'Servicio en proceso', 'Cobro finalizado'];
    final isDone = st.stage == OrderStage.cobrado;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('ORDEN \${st.activeOrderId}', style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700, fontSize: 12)),
            Chip(label: Text(isDone ? 'Completado' : labels[st.stage.index])),
          ],
        ),
        const Text('Tu equipo, listo de nuevo', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
        Text('\${st.activeOrderTitle} · \${st.location}', style: const TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: Column(children: [const CircleAvatar(child: Text('CL')), Text(st.activeClientName, style: const TextStyle(fontWeight: FontWeight.w700))])),
                  const Icon(Icons.link, color: Color(0xFF0A58CA)),
                  Expanded(child: Column(children: [CircleAvatar(child: Text(st.activeTechInitials)), Text(st.activeTechName, style: const TextStyle(fontWeight: FontWeight.w700))])),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReceiptAndChatScreen(initialTab: 1))),
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('Ver conversacion'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
          child: Column(
            children: List.generate(labels.length, (i) {
              final done = i <= st.stage.index;
              return ListTile(
                dense: true,
                leading: Icon(done ? Icons.check_circle : Icons.radio_button_unchecked, color: done ? const Color(0xFF0A58CA) : Colors.grey),
                title: Text(labels[i]),
                trailing: Text(st.stageTimes[i]),
              );
            }),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total S/ \${st.serviceTotal.toStringAsFixed(2)} | Comision S/ \${st.commission.toStringAsFixed(2)} | Neto S/ \${st.netTechnician.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReceiptAndChatScreen(initialTab: 0))),
                icon: const Icon(Icons.receipt_long),
                label: const Text('Ver comprobante'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (!isDone) OutlinedButton(onPressed: st.advanceStage, child: const Text('Avanzar etapa de la orden')) else OutlinedButton(onPressed: st.resetOrder, child: const Text('Reiniciar orden')),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            5,
            (i) => IconButton(
              icon: Icon(i < (st.lastClientStarsForTech ?? 0) ? Icons.star : Icons.star_border, color: Colors.amber),
              onPressed: () => st.rateTechnician(i + 1),
            ),
          ),
        ),
      ],
    );
  }
}

class ProfileSettingsView extends StatefulWidget {
  const ProfileSettingsView({super.key});

  @override
  State<ProfileSettingsView> createState() => _ProfileSettingsViewState();
}

class _ProfileSettingsViewState extends State<ProfileSettingsView> {
  late final TextEditingController _name = TextEditingController(text: context.read<ManosCercaState>().userName);
  late final TextEditingController _phone = TextEditingController(text: context.read<ManosCercaState>().phone);
  late final TextEditingController _loc = TextEditingController(text: context.read<ManosCercaState>().location);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _loc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('Cuenta y datos', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nombre completo', filled: true, fillColor: Colors.white, border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Telefono', filled: true, fillColor: Colors.white, border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _loc, decoration: const InputDecoration(labelText: 'Ubicacion', filled: true, fillColor: Colors.white, border: OutlineInputBorder())),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () {
            st.updateProfile(name: _name.text, phoneValue: _phone.text, locationValue: _loc.text);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Datos guardados')));
          },
          child: const Text('Guardar cambios'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: st.logout, icon: const Icon(Icons.logout), label: const Text('Cerrar sesion / Cambiar rol')),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF0A58CA))),
          Text(label, style: const TextStyle(color: Color(0xFF64748B))),
        ],
      ),
    );
  }
}
