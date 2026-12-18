import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens/servers_list_screen.dart';
import 'screens/server_dashboard_screen.dart';
import 'services/api_service.dart';
import 'services/translation_service.dart';

void main() {
  runApp(const ProxmoxHomelabApp());
}

class ProxmoxHomelabApp extends StatelessWidget {
  const ProxmoxHomelabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TranslationService()..init()),
        ChangeNotifierProvider(create: (_) => ApiService()),
      ],
      child: Consumer<TranslationService>(
        builder: (context, translation, child) {
          return Consumer<ApiService>(
            builder: (context, api, child) {
              return MaterialApp(
                title: 'Proxmox Homelab Manager',
                theme: ThemeData(
                  useMaterial3: true,
                  colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
                ),
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: const [Locale('pt'), Locale('en')],
                locale: Locale(translation.languageCode),
                home: api.hasServer
                    ? ServerDashboardScreen()
                    : ServersListScreen(),
              );
            },
          );
        },
      ),
    );
  }
}
