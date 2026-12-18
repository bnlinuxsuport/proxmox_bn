import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/translation_service.dart';

class TerminalScreen extends StatefulWidget {
  const TerminalScreen({super.key});

  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _history = [];
  String _destination = 'proxmox';
  bool _connected = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _history.add('> $text');
      _history.add('Comando executado no destino: $_destination (impl. pendente)');
      _controller.clear();
    });
  }

  String _destinationLabel(String code) {
    switch (code) {
      case 'lxc':
        return 'Container LXC';
      case 'vm':
        return 'Máquina Virtual';
      case 'proxmox':
      default:
        return 'Servidor Proxmox';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.watch<TranslationService>();
    return Scaffold(
      appBar: AppBar(title: Text(tr.t('terminal.title'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<String>(
              value: _destination,
              decoration: InputDecoration(
                labelText: tr.t('terminal.destination'),
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(value: 'proxmox', child: Text(tr.t('terminal.dest_proxmox'))),
                DropdownMenuItem(value: 'lxc', child: Text(tr.t('terminal.dest_lxc'))),
                DropdownMenuItem(value: 'vm', child: Text(tr.t('terminal.dest_vm'))),
              ],
              onChanged: (v) => setState(() => _destination = v!),
            ),
          ),
          Expanded(
            child: ListView.builder(
              reverse: true,
              itemCount: _history.length,
              itemBuilder: (context, index) {
                final item = _history[_history.length - 1 - index];
                return ListTile(
                  title: Text(item, style: const TextStyle(fontFamily: 'monospace')),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: tr.t('terminal.hint'),
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _send,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
