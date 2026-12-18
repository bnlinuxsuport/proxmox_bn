import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/dashboard_screen.dart';
import 'services/api_service.dart';

void main() {
  runApp(const ProxmoxHomelabApp());
}

class ProxmoxHomelabApp extends StatelessWidget {
  const ProxmoxHomelabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ApiService(),
      child: MaterialApp(
        title: 'Proxmox Homelab Manager',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: const DashboardScreen(),
      ),
    );
  }
}
