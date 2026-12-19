import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'hands_logo.dart';
import 'state.dart';

class RecordsHistoryScreen extends StatelessWidget {
  const RecordsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Row(
          children: [
            HandsBrandLogo(size: 28),
            SizedBox(width: 10),
            Text('Historial de actividad'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Limpiar historial',
            icon: const Icon(Icons.delete_outline),
            onPressed: st.clearLogs,
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: st.logs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, i) {
          final l = st.logs[i];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Color(0xFF0A58CA), size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(l.detail, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5)),
                    ],
                  ),
                ),
                Text(l.time, style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ReceiptAndChatScreen extends StatefulWidget {
  const ReceiptAndChatScreen({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  State<ReceiptAndChatScreen> createState() => _ReceiptAndChatScreenState();
}

class _ReceiptAndChatScreenState extends State<ReceiptAndChatScreen> {
  late int _section = widget.initialTab;
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text('ORDEN #MC-018'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Comprobante'), icon: Icon(Icons.receipt_long)),
                ButtonSegment(value: 1, label: Text('Conversacion'), icon: Icon(Icons.chat_bubble_outline)),
              ],
              selected: {_section},
              onSelectionChanged: (s) => setState(() => _section = s.first),
            ),
          ),
          if (_section == 0)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Comprobante electronico', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE6F4EA),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text('Completado', style: TextStyle(color: Color(0xFF137333), fontWeight: FontWeight.w600, fontSize: 12)),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        _row('Cliente', 'Elena Quispe (EQ)'),
                        _row('Tecnico verificado', 'Carlos Mamani (CM)'),
                        _row('Ubicacion', st.location),
                        _row('Total del servicio', 'S/ ${st.serviceTotal.toStringAsFixed(2)}'),
                        _row('Comision app (5%)', 'S/ ${st.commission.toStringAsFixed(2)}'),
                        _row('Tecnico recibe', 'S/ ${st.netTechnician.toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else ...[
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: st.chatMessages.length,
                itemBuilder: (_, i) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Text(st.chatMessages[i]),
                ),
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: InputDecoration(
                        hintText: 'Escribir mensaje...',
                        filled: true,
                        fillColor: const Color(0xFFF6F8FB),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      st.sendChatMessage(_ctrl.text);
                      _ctrl.clear();
                    },
                    child: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(color: Color(0xFF64748B))),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
