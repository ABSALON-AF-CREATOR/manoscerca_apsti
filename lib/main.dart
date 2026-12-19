import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
    const primary = Color(0xFF005FB0);
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      primaryContainer: const Color(0xFFD6E3FF),
      surface: const Color(0xFFFDFBFF),
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ManosCerca',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFFFDFBFF),
      ),
      home: const MainShell(),
    );
  }
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 32});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.28),
      child: Image.asset(
        'assets/logo_manoscerca.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: size,
          height: size,
          color: const Color(0xFF005FB0),
          child: const Icon(Icons.handyman, color: Colors.white, size: 18),
        ),
      ),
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
    final st = context.watch<ManosCercaState>();
    if (!st.loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final pages = [
      _RoleTab(onNext: () => setState(() => _tab = 1)),
      _ProfileTab(onNext: () => setState(() => _tab = 2)),
      _PanelTab(onNext: () => setState(() => _tab = 3)),
      _OrderTab(onHome: () => setState(() => _tab = 0)),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [BrandLogo(), SizedBox(width: 8), Text('ManosCerca')]),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RecordsHistoryScreen()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Chip(label: Text('${st.role.name.toUpperCase()} · ${st.pendingCount} pend.')),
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

class _RoleTab extends StatefulWidget {
  const _RoleTab({required this.onNext});
  final VoidCallback onNext;
  @override
  State<_RoleTab> createState() => _RoleTabState();
}

class _RoleTabState extends State<_RoleTab> {
  late final TextEditingController _n = TextEditingController(text: context.read<ManosCercaState>().userName);
  late final TextEditingController _p = TextEditingController(text: context.read<ManosCercaState>().phone);
  late final TextEditingController _l = TextEditingController(text: context.read<ManosCercaState>().location);

  @override
  void dispose() {
    _n.dispose();
    _p.dispose();
    _l.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<UserRole>(
          segments: const [
            ButtonSegment(value: UserRole.cliente, label: Text('Cliente')),
            ButtonSegment(value: UserRole.tecnico, label: Text('Técnico')),
            ButtonSegment(value: UserRole.operador, label: Text('Operador')),
          ],
          selected: {st.role},
          onSelectionChanged: (s) => st.setRole(s.first),
        ),
        const SizedBox(height: 12),
        TextField(controller: _n, decoration: const InputDecoration(labelText: 'Nombre', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _p, decoration: const InputDecoration(labelText: 'Teléfono', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _l, decoration: const InputDecoration(labelText: 'Ubicación', border: OutlineInputBorder())),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () {
            st.updateProfile(name: _n.text, phoneValue: _p.text, locationValue: _l.text);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Guardado localmente')));
            widget.onNext();
          },
          child: const Text('Guardar y continuar'),
        ),
        OutlinedButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecordsHistoryScreen())),
          child: Text('Ver registros (${st.logs.length})'),
        ),
      ],
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.onNext});
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(title: const Text('Modo Técnico conectado'), value: st.connectedAsTech, onChanged: st.toggleTechConnected),
        ...st.specialties.map(
          (s) => CheckboxListTile(
            title: Text(s),
            value: st.selectedSpecialties.contains(s),
            onChanged: (_) => st.toggleSpecialty(s),
          ),
        ),
        ListTile(
          title: const Text('DNI / Certificado'),
          subtitle: Text(st.documentAttached ? 'Adjunto' : 'Pendiente'),
          trailing: TextButton(
            onPressed: () => st.setDocumentAttached(!st.documentAttached),
            child: const Text('Cambiar'),
          ),
        ),
        Text('Tarifa mínima: S/ ${st.minTariff.toStringAsFixed(0)}'),
        Slider(value: st.minTariff, min: 20, max: 120, divisions: 20, onChanged: st.setMinTariff),
        FilledButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perfil guardado')));
            onNext();
          },
          child: const Text('Guardar y ver panel'),
        ),
      ],
    );
  }
}

class _PanelTab extends StatelessWidget {
  const _PanelTab({required this.onNext});
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(12), child: Text('Técnicos: ${22 + st.technicians.length}')))),
            const SizedBox(width: 8),
            const Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(12), child: Text('Hoy: 18')))),
          ],
        ),
        const SizedBox(height: 8),
        ...List.generate(st.technicians.length, (i) {
          final t = st.technicians[i];
          return Card(
            child: ListTile(
              title: Text('${t.name} (${t.rating.toStringAsFixed(1)}★)'),
              subtitle: Text('${t.specialty} · ${t.approved ? "Aprobado" : "Pendiente"}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.check_circle, color: Colors.green), onPressed: () => st.setApproval(i, true)),
                  IconButton(icon: const Icon(Icons.cancel, color: Colors.red), onPressed: () => st.setApproval(i, false)),
                ],
              ),
            ),
          );
        }),
        FilledButton(onPressed: onNext, child: const Text('Abrir orden y liquidación')),
      ],
    );
  }
}

class _OrderTab extends StatelessWidget {
  const _OrderTab({required this.onHome});
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    const steps = ['Asignado', 'En camino', 'En proceso', 'Cobrado'];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          title: const Text('Elena Quispe ↔ Carlos Mamani'),
          subtitle: Text('Total S/ ${st.serviceTotal} · Comisión S/ ${st.commission} · Neto S/ ${st.netTechnician}'),
          trailing: TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReceiptAndChatScreen())),
            child: const Text('Chat/Recibo'),
          ),
        ),
        ...List.generate(
          steps.length,
          (i) => ListTile(
            leading: Icon(i <= st.stage.index ? Icons.check_circle : Icons.radio_button_unchecked),
            title: Text(steps[i]),
          ),
        ),
        st.stage != OrderStage.cobrado
            ? FilledButton(onPressed: st.advanceStage, child: const Text('Avanzar estado'))
            : OutlinedButton(onPressed: st.resetOrder, child: const Text('Reiniciar orden')),
        const SizedBox(height: 12),
        Row(
          children: List.generate(
            5,
            (i) => IconButton(
              icon: Icon(i < (st.lastClientStarsForTech ?? 0) ? Icons.star : Icons.star_border, color: Colors.amber),
              onPressed: () => st.rateTechnician(i + 1),
            ),
          ),
        ),
        TextButton(onPressed: onHome, child: const Text('Volver al inicio')),
      ],
    );
  }
}
