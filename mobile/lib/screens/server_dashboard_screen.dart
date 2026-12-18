import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';
import '../services/translation_service.dart';
import '../models/node.dart';
import 'vms_screen.dart';
import 'containers_screen.dart';
import 'services_screen.dart';
import 'terminal_screen.dart';
import 'servers_list_screen.dart';

class ServerDashboardScreen extends StatefulWidget {
  const ServerDashboardScreen({super.key});

  @override
  State<ServerDashboardScreen> createState() => _ServerDashboardScreenState();
}

class _ServerDashboardScreenState extends State<ServerDashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const _DashboardOverview(),
    const VmsScreen(),
    const ContainersScreen(),
    const ServicesScreen(),
    const TerminalScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final api = context.watch<ApiService>();
    final tr = context.watch<TranslationService>();

    // Se não há servidor ativo, volta para a lista
    if (!api.hasServer) {
      return ServersListScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${tr.t('app.title')} - ${api.server!.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              api.logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => ServersListScreen()),
              );
            },
            tooltip: 'Sair do servidor',
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard),
            label: tr.t('dashboard.title'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.desktop_windows),
            label: tr.t('vms.title'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.smartphone),
            label: tr.t('containers.title'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.tune),
            label: tr.t('services.title'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.terminal),
            label: tr.t('terminal.title'),
          ),
        ],
      ),
    );
  }
}

class _DashboardOverview extends StatefulWidget {
  const _DashboardOverview();

  @override
  State<_DashboardOverview> createState() => _DashboardOverviewState();
}

class _DashboardOverviewState extends State<_DashboardOverview> {
  List<ProxmoxNode> _nodes = [];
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
        _nodes = [];
        _loading = false;
      });
      return;
    }
    try {
      final nodes = await api.getNodes();
      setState(() {
        _nodes = nodes;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        final tr = context.read<TranslationService>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr.tr('error.nodes', {'error': e.toString()})),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.watch<TranslationService>();
    return RefreshIndicator(
      onRefresh: _load,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _nodes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.cloud_off,
                        size: 80,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        tr.t('dashboard.no_nodes'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Servidor: ${context.read<ApiService>().server?.name ?? ''}',
                        style: TextStyle(color: Colors.grey.shade600),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _nodes.length,
                  itemBuilder: (context, index) {
                    final node = _nodes[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  node.node,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Chip(
                                  label: Text(node.status.toUpperCase()),
                                  backgroundColor:
                                      node.status == 'online'
                                          ? Colors.green.shade100
                                          : Colors.red.shade100,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _stat(
                                    tr.t('dashboard.cpu'),
                                    '${node.cpuUsagePercent.toStringAsFixed(1)}%',
                                  ),
                                ),
                                Expanded(
                                  child: _stat(
                                    tr.t('dashboard.ram'),
                                    '${node.memoryUsagePercent.toStringAsFixed(1)}%',
                                  ),
                                ),
                                Expanded(
                                  child: _stat(
                                    tr.t('dashboard.disk'),
                                    '${node.diskUsagePercent.toStringAsFixed(1)}%',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
      ],
    );
  }
}
