import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/translation_service.dart';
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
    final api = context.read<ApiService>();
    if (!api.hasServer) {
      setState(() {
        _containers = [];
        _loading = false;
      });
      return;
    }
    try {
      final containers = await api.getContainers();
      setState(() {
        _containers = containers;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        final tr = context.read<TranslationService>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr.tr('error.connection', {'error': e.toString()})),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _control(int vmid, String action) async {
    final tr = context.read<TranslationService>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.t('common.confirm')),
        content: Text(tr.tr('containers.confirm_action', {'action': action})),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.t('common.cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.t('common.ok')),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      try {
        await context.read<ApiService>().controlContainer(vmid, action);
        _load();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr.tr('containers.action_success', {'action': action, 'vmid': vmid.toString()})),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr.tr('error.connection', {'error': e.toString()})),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.watch<TranslationService>();
    return Scaffold(
      appBar: AppBar(title: Text(tr.t('containers.title'))),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _containers.isEmpty
                ? const Center(child: Text('Sem containers LXC.'))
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
