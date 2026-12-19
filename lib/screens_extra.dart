import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state.dart';

class RecordsHistoryScreen extends StatelessWidget {
  const RecordsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ManosCercaState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registros guardados'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: st.clearLogs,
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: st.logs.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final l = st.logs[i];
          return ListTile(
            leading: const Icon(Icons.verified_user),
            title: Text(l.title),
            subtitle: Text(l.detail),
            trailing: Text(l.time),
          );
        },
      ),
    );
  }
}

class ReceiptAndChatScreen extends StatefulWidget {
  const ReceiptAndChatScreen({super.key});

  @override
  State<ReceiptAndChatScreen> createState() => _ReceiptAndChatScreenState();
}

class _ReceiptAndChatScreenState extends State<ReceiptAndChatScreen> {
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
      appBar: AppBar(title: const Text('Comprobante #MC-018 & Chat')),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: ListTile(
              title: Text('Total S/ ${st.serviceTotal.toStringAsFixed(2)} · Neto S/ ${st.netTechnician.toStringAsFixed(2)}'),
              subtitle: Text('Comisión 5%: S/ ${st.commission.toStringAsFixed(2)} · ${st.userName}'),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: st.chatMessages.length,
              itemBuilder: (_, i) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(st.chatMessages[i]),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: const InputDecoration(
                      hintText: 'Mensaje...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    st.sendChatMessage(_ctrl.text);
                    _ctrl.clear();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
