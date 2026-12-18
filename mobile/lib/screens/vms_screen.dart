import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/translation_service.dart';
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
    final api = context.read<ApiService>();
    if (!api.hasServer) {
      setState(() {
        _vms = [];
        _loading = false;
      });
      return;
    }
    try {
      final vms = await api.getVms();
      setState(() {
        _vms = vms;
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
        content: Text(tr.tr('vms.confirm_action', {'action': action})),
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
        await context.read<ApiService>().controlVm(vmid, action);
        _load();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr.tr('vms.action_success', {'action': action, 'vmid': vmid.toString()})),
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
      appBar: AppBar(title: Text(tr.t('vms.title'))),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _vms.isEmpty
                ? const Center(child: Text('Sem máquinas virtuais.'))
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
