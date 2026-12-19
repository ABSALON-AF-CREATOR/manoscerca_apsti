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
      home: const RoleShell(),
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
    if (!st.loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Cada rol tiene una interfaz y funciones distintas:
    // - Operador: Panel de supervision, Servicios/Ordenes, Mi perfil (verificacion)
    // - Tecnico: Verificacion/Perfil paso 2, Ordenes activas, Cuenta/Rol
    // - Cliente: Solicitar servicio, Mis ordenes, Cuenta/Rol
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
                Text(
                  st.role == UserRole.operador
                      ? 'Operador · ${st.location}'
                      : st.role == UserRole.tecnico
                          ? 'Tecnico · ${st.connectedAsTech ? "Conectado" : "Offline"}'
                          : 'Cliente · ${st.location}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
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
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: PopupMenuButton<UserRole>(
              initialValue: st.role,
              onSelected: (r) {
                st.setRole(r);
                setState(() => _navIndex = 0);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: UserRole.operador, child: Text('Interfaz Operador')),
                PopupMenuItem(value: UserRole.tecnico, child: Text('Interfaz Tecnico')),
                PopupMenuItem(value: UserRole.cliente, child: Text('Interfaz Cliente')),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFBFD7FF)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      st.role.name.toUpperCase(),
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF0A58CA)),
                    ),
                    const Icon(Icons.arrow_drop_down, size: 16, color: Color(0xFF0A58CA)),
                  ],
                ),
              ),
            ),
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
          NavigationDestination(icon: Icon(Icons.work_outline), label: 'Servicios'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Cuenta'),
        ];
      case UserRole.tecnico:
        return const [
          NavigationDestination(icon: Icon(Icons.verified_user_outlined), label: 'Perfil Téc'),
          NavigationDestination(icon: Icon(Icons.assignment_turned_in_outlined), label: 'Orden'),
          NavigationDestination(icon: Icon(Icons.switch_account_outlined), label: 'Cuenta'),
        ];
      case UserRole.cliente:
        return const [
          NavigationDestination(icon: Icon(Icons.home_repair_service_outlined), label: 'Solicitar'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Mi Orden'),
          NavigationDestination(icon: Icon(Icons.switch_account_outlined), label: 'Cuenta'),
        ];
    }
  }

  List<Widget> _pagesForRole(UserRole role) {
    switch (role) {
      case UserRole.operador:
        return [
          OperatorPanelView(onOpenServices: () => setState(() => _navIndex = 1)),
          const OrderTrackingView(showRoleBanner: false),
          const AccountRoleView(stepLabel: 'CONFIGURACION DE CUENTA'),
        ];
      case UserRole.tecnico:
        return [
          TechVerificationView(onSavedGoOrder: () => setState(() => _navIndex = 1)),
          const OrderTrackingView(showRoleBanner: true),
          const AccountRoleView(stepLabel: 'CREA TU CUENTA · PASO 1 DE 2'),
        ];
      case UserRole.cliente:
        return [
          ClientRequestView(onCreatedGoOrder: () => setState(() => _navIndex = 1)),
          const OrderTrackingView(showRoleBanner: true),
          const AccountRoleView(stepLabel: 'CREA TU CUENTA · PASO 1 DE 2'),
        ];
    }
  }
}

class AccountRoleView extends StatefulWidget {
  const AccountRoleView({super.key, required this.stepLabel});
  final String stepLabel;

  @override
  State<AccountRoleView> createState() => _AccountRoleViewState();
}

class _AccountRoleViewState extends State<AccountRoleView> {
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(widget.stepLabel, style: const TextStyle(color: Color(0xFF0A58CA), fontWeight: FontWeight.w800, fontSize: 12)),
            const Text('Paso 1 de 2', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
          ],
        ),
        const SizedBox(height: 6),
        const Text('La ayuda que necesitas, más cerca.', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.15)),
        const SizedBox(height: 6),
        const Text('Conectamos hogares y especialistas de tu comunidad.', style: TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 16),
        const Text('¿Como deseas ingresar?', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        _RoleCard(
          title: 'Soy Cliente',
          subtitle: 'Busco ayuda para mi hogar o tecnologia',
          icon: Icons.home_outlined,
          selected: st.role == UserRole.cliente,
          onTap: () => st.setRole(UserRole.cliente),
        ),
        const SizedBox(height: 8),
        _RoleCard(
          title: 'Soy Tecnico / Especialista',
          subtitle: 'Quiero ofrecer mis servicios',
          icon: Icons.build_outlined,
          selected: st.role == UserRole.tecnico,
          onTap: () => st.setRole(UserRole.tecnico),
        ),
        const SizedBox(height: 8),
        _RoleCard(
          title: 'Soy Operador',
          subtitle: 'Superviso tickets, aprobaciones y ordenes',
          icon: Icons.shield_outlined,
          selected: st.role == UserRole.operador,
          onTap: () => st.setRole(UserRole.operador),
        ),
        const SizedBox(height: 16),
        _InputBox(controller: _name, label: 'Nombre completo', icon: Icons.person_outline),
        const SizedBox(height: 10),
        _InputBox(controller: _phone, label: 'Telefono', icon: Icons.phone_outlined),
        const SizedBox(height: 10),
        _InputBox(controller: _loc, label: 'Ubicacion (Azangaro / Puno)', icon: Icons.location_on_outlined),
        const SizedBox(height: 16),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          onPressed: () {
            st.updateProfile(name: _name.text, phoneValue: _phone.text, locationValue: _loc.text);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Datos guardados en el dispositivo')));
          },
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Continuar registro'),
        ),
      ],
    );
  }
}

class TechVerificationView extends StatelessWidget {
  const TechVerificationView({super.key, required this.onSavedGoOrder});
  final VoidCallback onSavedGoOrder;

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
        const SizedBox(height: 4),
        Text('${st.userName.split(" ").first}, completa tus especialidades para ofrecer servicios con confianza.', style: const TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 12),
        SwitchListTile(
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFE2E8F0))),
          title: const Text('Estado en linea para recibir ordenes', style: TextStyle(fontWeight: FontWeight.w600)),
          value: st.connectedAsTech,
          onChanged: st.toggleTechConnected,
        ),
        const SizedBox(height: 14),
        const Text('¿En que puedes ayudar?', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        ...st.specialties.map(
          (spec) => Container(
            margin: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: CheckboxListTile(
              title: Text(spec),
              value: st.selectedSpecialties.contains(spec),
              onChanged: (_) => st.toggleSpecialty(spec),
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text('Verificacion de identidad', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => st.setDocumentAttached(!st.documentAttached),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F6FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF6EA8FE), style: BorderStyle.solid),
            ),
            child: Column(
              children: [
                const Icon(Icons.cloud_upload_outlined, color: Color(0xFF0A58CA), size: 32),
                const SizedBox(height: 6),
                Text(
                  st.documentAttached
                      ? 'DNI / Certificado adjunto (toca para cambiar)'
                      : 'Subir foto de DNI / Certificado para verificacion',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF0A58CA), fontWeight: FontWeight.w700),
                ),
                const Text('JPG, PNG o PDF · Maximo 5 MB', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tarifa minima (S/): ${st.minTariff.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
              Slider(value: st.minTariff, min: 20, max: 120, divisions: 20, onChanged: st.setMinTariff),
              const Text('Precio base por diagnostico. El costo final se acuerda con el cliente.', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perfil enviado a revision')));
            onSavedGoOrder();
          },
          child: const Text('Enviar perfil a revision'),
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Chip(label: const Text('Operador'), backgroundColor: const Color(0xFFEAF2FF), side: BorderSide.none),
            const Text('Hoy, 8 de octubre', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
          ],
        ),
        const SizedBox(height: 6),
        const Text('Todo bajo supervision', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        Text('Resumen de actividad · ${st.location}', style: const TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _KpiCard(value: '${st.activeTechniciansCount}', label: 'Tecnicos activos', icon: Icons.people_outline)),
            const SizedBox(width: 10),
            Expanded(child: _KpiCard(value: '${st.servicesTodayCount}', label: 'Servicios hoy', icon: Icons.work_outline)),
          ],
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: onOpenServices,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: const Color(0xFFEAF2FF), borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                Text('${st.pendingCount}', style: const TextStyle(color: Color(0xFF0A58CA), fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(width: 8),
                const Expanded(child: Text('Solicitudes pendientes de validacion', style: TextStyle(fontWeight: FontWeight.w600))),
                const Icon(Icons.chevron_right, color: Color(0xFF0A58CA)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E7),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Color(0xFFB45309), size: 18),
                  const SizedBox(width: 6),
                  const Text('Ticket urgente · #1042', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF92400E))),
                  const Spacer(),
                  Text(st.urgentTicketStatus, style: const TextStyle(fontSize: 11, color: Color(0xFFB45309))),
                ],
              ),
              const SizedBox(height: 4),
              const Text('Falla electrica en un hogar. El cliente necesita atencion inmediata.', style: TextStyle(fontSize: 12.5, color: Color(0xFF78350F))),
              const SizedBox(height: 6),
              TextButton(onPressed: st.attendUrgentTicket, child: const Text('Atender ticket ->')),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text('Por verificar', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 8),
        ...List.generate(st.technicians.length, (i) {
          final t = st.technicians[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: const Color(0xFFEAF2FF),
                      child: Text(t.initials, style: const TextStyle(color: Color(0xFF0A58CA), fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tecnico ${t.approved ? "aprobado" : "pendiente"}: ${t.name}', style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text('Especialidad: ${t.specialty} · ${t.docLabel} · ${t.receivedLabel}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0A58CA)),
                        onPressed: () => st.setApproval(i, true),
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text('Aprobar'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFDC2626), side: const BorderSide(color: Color(0xFFFCA5A5))),
                        onPressed: () => st.setApproval(i, false),
                        child: const Text('Rechazar'),
                      ),
                    ),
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
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('SOLICITAR SERVICIO', style: TextStyle(color: Color(0xFF0A58CA), fontWeight: FontWeight.w800, fontSize: 12)),
        const SizedBox(height: 4),
        const Text('¿Que necesitas resolver hoy?', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
        Text('Solicitudes activas en ${st.location}', style: const TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                value: _category,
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
              Text('Presupuesto estimado: S/ ${_fee.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
              Slider(value: _fee, min: 25, max: 150, divisions: 25, onChanged: (v) => setState(() => _fee = v)),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                onPressed: () {
                  st.createClientRequest(title: _desc.text, category: _category, fee: _fee);
                  _desc.clear();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Solicitud enviada y orden creada')));
                  widget.onCreatedGoOrder();
                },
                icon: const Icon(Icons.send),
                label: const Text('Publicar solicitud'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('Mis solicitudes', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 8),
        ...st.clientRequests.map(
          (r) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
            child: ListTile(
              title: Text('${r.id} · ${r.title}', style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${r.category} · ${r.district}'),
              trailing: Chip(label: Text(r.status)),
            ),
          ),
        ),
      ],
    );
  }
}

class OrderTrackingView extends StatelessWidget {
  const OrderTrackingView({super.key, required this.showRoleBanner});
  final bool showRoleBanner;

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
            const Text('ORDEN #MC-018', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700, fontSize: 12)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isDone ? const Color(0xFFE6F4EA) : const Color(0xFFEAF2FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isDone ? 'Completado' : labels[st.stage.index],
                style: TextStyle(color: isDone ? const Color(0xFF137333) : const Color(0xFF0A58CA), fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text('Tu equipo, listo de nuevo', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
        Text('Reparacion de laptop · ${st.location}', style: const TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: const [
                        CircleAvatar(backgroundColor: Color(0xFFEAF2FF), child: Text('EQ', style: TextStyle(color: Color(0xFF0A58CA), fontWeight: FontWeight.w800))),
                        SizedBox(height: 4),
                        Text('Cliente', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        Text('Elena Quispe', style: TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  const Icon(Icons.link, color: Color(0xFF0A58CA)),
                  Expanded(
                    child: Column(
                      children: const [
                        CircleAvatar(backgroundColor: Color(0xFFEAF2FF), child: Text('CM', style: TextStyle(color: Color(0xFF0A58CA), fontWeight: FontWeight.w800))),
                        SizedBox(height: 4),
                        Text('Tecnico verificado', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        Text('Carlos Mamani', style: TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReceiptAndChatScreen(initialTab: 1))),
                icon: const Icon(Icons.chat_bubble_outline, size: 18),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Estado del servicio', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  Text('En tiempo real', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                ],
              ),
              const SizedBox(height: 10),
              ...List.generate(labels.length, (i) {
                final done = i <= st.stage.index;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(done ? Icons.check_circle : Icons.radio_button_unchecked, color: done ? const Color(0xFF0A58CA) : const Color(0xFFCBD5E1), size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text(labels[i], style: TextStyle(fontWeight: done ? FontWeight.w700 : FontWeight.w400))),
                      Text(st.stageTimes[i], style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total del servicio', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text('S/ ${st.serviceTotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF0A58CA))),
                ],
              ),
              const SizedBox(height: 6),
              Text('Total S/ ${st.serviceTotal.toStringAsFixed(2)} | Comision App S/ ${st.commission.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              Text('Comision del 5% · Tecnico recibe S/ ${st.netTechnician.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReceiptAndChatScreen(initialTab: 0))),
                icon: const Icon(Icons.receipt_long),
                label: const Text('Ver comprobante'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (!isDone)
          OutlinedButton(onPressed: st.advanceStage, child: const Text('Avanzar etapa de la orden'))
        else
          OutlinedButton(onPressed: st.resetOrder, child: const Text('Reiniciar orden #MC-018')),
        const SizedBox(height: 8),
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
        if (showRoleBanner)
          Text(
            'Sesion activa: ${st.userName}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
          ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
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
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: const Color(0xFFEAF2FF), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: const Color(0xFF0A58CA)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(subtitle, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5)),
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

class _InputBox extends StatelessWidget {
  const _InputBox({required this.controller, required this.label, required this.icon});
  final TextEditingController controller;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.value, required this.label, required this.icon});
  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF0A58CA))),
              Icon(icon, color: const Color(0xFF64748B)),
            ],
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5)),
        ],
      ),
    );
  }
}
