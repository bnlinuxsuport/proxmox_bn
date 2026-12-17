import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/lxc.dart';

class ContainersScreen extends StatefulWidget {
  const ContainersScreen({super.key});

  @override
  State<ContainersScreen> createState() => _ContainersScreenState();
}

class _ContainersScreenState extends State<ContainersScreen> {
  List<ProxmoxContainer> _containers = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final containers = await context.read<ApiService>().getContainers();
    setState(() {
      _containers = containers;
      _loading = false;
    });
  }

  Future<void> _control(int vmid, String action) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmar $action'),
        content: Text('Tem a certeza que pretende $action este container?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmar')),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      try {
        await context.read<ApiService>().controlContainer(vmid, action);
        _load();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ação $action executada no container $vmid')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Containers LXC')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: _containers.length,
                itemBuilder: (context, index) {
                  final c = _containers[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      leading: Icon(
                        c.isRunning ? Icons.source : Icons.remove,
                        color: c.isRunning ? Colors.green : Colors.grey,
                      ),
                      title: Text('${c.name} (${c.vmid})'),
                      subtitle: Text('${c.node} · ${c.status}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              c.isRunning ? Icons.stop : Icons.play_arrow,
                              color: c.isRunning ? Colors.red : Colors.green,
                            ),
                            onPressed: () => _control(c.vmid, c.isRunning ? 'stop' : 'start'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.restart_alt, color: Colors.orange),
                            onPressed: () => _control(c.vmid, 'reset'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _load,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
