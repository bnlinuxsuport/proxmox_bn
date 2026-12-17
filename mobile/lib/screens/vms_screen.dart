import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/vm.dart';

class VmsScreen extends StatefulWidget {
  const VmsScreen({super.key});

  @override
  State<VmsScreen> createState() => _VmsScreenState();
}

class _VmsScreenState extends State<VmsScreen> {
  List<ProxmoxVm> _vms = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final vms = await context.read<ApiService>().getVms();
    setState(() {
      _vms = vms;
      _loading = false;
    });
  }

  Future<void> _control(int vmid, String action) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmar $action'),
        content: Text('Tem a certeza que pretende $action esta VM?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmar')),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      try {
        await context.read<ApiService>().controlVm(vmid, action);
        _load();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ação $action executada na VM $vmid')),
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
      appBar: AppBar(title: const Text('Máquinas Virtuais')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: _vms.length,
                itemBuilder: (context, index) {
                  final vm = _vms[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      leading: Icon(
                        vm.isRunning ? Icons.computer : Icons.power_off,
                        color: vm.isRunning ? Colors.green : Colors.grey,
                      ),
                      title: Text('${vm.name} (${vm.vmid})'),
                      subtitle: Text('${vm.node} · ${vm.status}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              vm.isRunning ? Icons.stop : Icons.play_arrow,
                              color: vm.isRunning ? Colors.red : Colors.green,
                            ),
                            onPressed: () => _control(vm.vmid, vm.isRunning ? 'stop' : 'start'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.restart_alt, color: Colors.orange),
                            onPressed: () => _control(vm.vmid, 'reset'),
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
