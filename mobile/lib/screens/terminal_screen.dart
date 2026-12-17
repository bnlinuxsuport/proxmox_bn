import 'package:flutter/material.dart';

class TerminalScreen extends StatefulWidget {
  const TerminalScreen({super.key});

  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  final _controller = TextEditingController();
  final List<String> _history = [];
  String _destination = 'Proxmox';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terminal Interativo')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<String>(
              value: _destination,
              decoration: const InputDecoration(
                labelText: 'Destino',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Proxmox', child: Text('Servidor Proxmox')),
                DropdownMenuItem(value: 'LXC', child: Text('Container LXC')),
                DropdownMenuItem(value: 'VM', child: Text('Máquina Virtual')),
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
                    decoration: const InputDecoration(
                      hintText: 'Escreva um comando...',
                      border: OutlineInputBorder(),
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
