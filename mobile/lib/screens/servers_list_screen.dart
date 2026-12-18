import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../models/server_config.dart';
import '../services/api_service.dart';
import '../services/translation_service.dart';
import 'server_dashboard_screen.dart';

class ServersListScreen extends StatefulWidget {
  const ServersListScreen({super.key});

  @override
  State<ServersListScreen> createState() => _ServersListScreenState();
}

class _ServersListScreenState extends State<ServersListScreen> {
  final List<ServerConfig> _servers = [];
  int? _activeIndex;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _hostController = TextEditingController();
  final TextEditingController _portController =
      TextEditingController(text: '8000');
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  bool _sslEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadConfigs();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hostController.dispose();
    _portController.dispose();
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  TranslationService get tr => context.read<TranslationService>();
  ApiService get api => context.read<ApiService>();

  Future<String> _getConfigFilePath() async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/proxmox_servers.json';
  }

  Future<void> _loadConfigs() async {
    try {
      final path = await _getConfigFilePath();
      final file = File(path);
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final List<dynamic> data = jsonDecode(jsonString);
        setState(() {
          _servers
            ..clear()
            ..addAll(data.map((e) => ServerConfig.fromJson(e)));
          _activeIndex = _servers.indexWhere((s) => s.name == api.server?.name);
          if (_activeIndex == null && _servers.isNotEmpty) {
            _activeIndex = 0;
          }
        });
      }
    } catch (e) {
      _showError(tr.tr('settings.error_load', {'error': e.toString()}));
    }
  }

  Future<void> _saveConfigs() async {
    try {
      final path = await _getConfigFilePath();
      final file = File(path);
      final jsonString = jsonEncode(
        _servers.map((e) => e.toJson()).toList(),
      );
      await file.writeAsString(jsonString);
    } catch (e) {
      _showError(tr.tr('settings.error_save', {'error': e.toString()}));
    }
  }

  Future<void> _selectServer(int index) async {
    final server = _servers[index];
    setState(() => _activeIndex = index);
    final ok = await api.setServer(server);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(api.error ?? 'Falha ao conectar ao servidor'),
          backgroundColor: Colors.red,
        ),
      );
    } else if (ok && mounted) {
      // Navega para o menu do servidor
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ServerDashboardScreen()),
      );
    }
  }

  Future<void> _exportConfigs() async {
    if (_servers.isEmpty) {
      _showError(tr.t('error.no_servers'));
      return;
    }
    try {
      final path = await _getConfigFilePath();
      final file = File(path);
      final jsonString = jsonEncode(
        _servers.map((e) => e.toJson()).toList(),
      );
      await file.writeAsString(jsonString);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr.tr('settings.exported_to', {'path': path})),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: tr.t('common.ok'),
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      _showError(tr.tr('settings.error_export', {'error': e.toString()}));
    }
  }

  Future<void> _importConfigs() async {
    final controller = TextEditingController();
    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(tr.t('settings.import')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(tr.t('settings.import_hint')),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    labelText: 'Caminho do ficheiro',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(tr.t('common.cancel')),
              ),
              ElevatedButton(
                onPressed: () =>
                    Navigator.pop(dialogContext, controller.text.trim()),
                child: Text(tr.t('settings.import')),
              ),
            ],
          );
        },
      ).then((path) async {
        if (path == null || path.isEmpty) return;
        final file = File(path);
        if (!await file.exists()) {
          _showError(tr.tr('settings.error_file_not_found', {'path': path}));
          return;
        }
        final jsonString = await file.readAsString();
        final List<dynamic> data = jsonDecode(jsonString);
        final imported = data.map((e) => ServerConfig.fromJson(e)).toList();

        setState(() {
          _servers
            ..clear()
            ..addAll(imported);
          _activeIndex = _servers.isNotEmpty ? 0 : null;
          if (_activeIndex != null) {
            final server = _servers[_activeIndex!];
            api.setServer(server);
          }
        });

        await _saveConfigs();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(tr.tr('settings.imported', {
                'count': imported.length.toString()
              })),
              backgroundColor: Colors.green,
            ),
          );
        }
      });
    } catch (e) {
      _showError(tr.tr('settings.error_import', {'error': e.toString()}));
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _addOrEditServer({int? index}) {
    final isEdit = index != null;
    if (isEdit) {
      final s = _servers[index];
      _nameController.text = s.name;
      _hostController.text = s.host;
      _portController.text = s.port.toString();
      _userController.text = s.username;
      _passController.text = s.password;
      _sslEnabled = s.useSsl;
    } else {
      _nameController.clear();
      _hostController.clear();
      _portController.text = '8000';
      _userController.clear();
      _passController.clear();
      _sslEnabled = false;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? tr.t('settings.edit') : tr.t('settings.add')),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: tr.t('settings.name'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _hostController,
                      decoration: InputDecoration(
                        labelText: tr.t('settings.host'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _portController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: tr.t('settings.port'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _userController,
                      decoration: InputDecoration(
                        labelText: tr.t('settings.username'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: tr.t('settings.password'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: Text(tr.t('settings.use_https')),
                      value: _sslEnabled,
                      onChanged: (val) =>
                          setDialogState(() => _sslEnabled = val),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(tr.t('common.cancel')),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final name = _nameController.text.trim();
                    final host = _hostController.text.trim();
                    final port =
                        int.tryParse(_portController.text.trim()) ?? 8000;
                    final user = _userController.text.trim();
                    final pass = _passController.text.trim();
                    if (name.isEmpty || host.isEmpty || user.isEmpty) {
                      _showError(tr.t('settings.fill_name_host_user'));
                      return;
                    }
                    final config = ServerConfig(
                      name: name,
                      host: host,
                      port: port,
                      useSsl: _sslEnabled,
                      username: user,
                      password: pass,
                    );
                    setState(() {
                      if (isEdit) {
                        _servers[index!] = config;
                      } else {
                        _servers.add(config);
                        _activeIndex = _servers.length - 1;
                      }
                    });
                    _saveConfigs();
                    Navigator.pop(dialogContext);
                  },
                  child: Text(isEdit ? tr.t('settings.save') : tr.t('settings.add')),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _removeServer(int index) {
    setState(() {
      _servers.removeAt(index);
      if (_servers.isEmpty) {
        _activeIndex = null;
        api.logout();
      } else if (_activeIndex == index) {
        _activeIndex = 0;
      } else if (_activeIndex != null && _activeIndex! > index) {
        _activeIndex = _activeIndex! - 1;
      }
    });
    _saveConfigs();
  }

  void _changeLanguage(String code) {
    context.read<TranslationService>().setLanguage(code);
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.watch<TranslationService>();
    return Scaffold(
      appBar: AppBar(
        title: Text(tr.t('app.title')),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: Text(tr.t('settings.add')),
                    onPressed: () => _addOrEditServer(),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.file_download),
                  label: Text(tr.t('settings.export')),
                  onPressed: _exportConfigs,
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.file_upload),
                  label: Text(tr.t('settings.import')),
                  onPressed: _importConfigs,
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: _servers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.cloud_off,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          tr.t('settings.no_servers'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _servers.length,
                    itemBuilder: (context, index) {
                      final s = _servers[index];
                      final isActive = _activeIndex == index;
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: Icon(
                            isActive
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: isActive ? Colors.deepPurple : null,
                          ),
                          title: Text(s.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.baseUrl),
                              if (s.username.isNotEmpty)
                                Text(
                                  '${tr.t('settings.username')}: ${s.username}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                            ],
                          ),
                          trailing: Wrap(
                            spacing: 8,
                            children: [
                              IconButton(
                                icon: Icon(
                                  isActive ? Icons.check : Icons.play_arrow,
                                  color: isActive ? Colors.green : null,
                                ),
                                onPressed: () => _selectServer(index),
                                tooltip: isActive
                                    ? tr.t('settings.server_active')
                                    : 'Entrar',
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _addOrEditServer(index: index),
                                tooltip: tr.t('settings.edit'),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _removeServer(index),
                                tooltip: 'Remover',
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(tr.t('settings.language')),
            trailing: DropdownButton<String>(
              value: tr.languageCode,
              items: [
                DropdownMenuItem(
                  value: 'pt',
                  child: Text(tr.t('settings.language_pt')),
                ),
                DropdownMenuItem(
                  value: 'en',
                  child: Text(tr.t('settings.language_en')),
                ),
              ],
              onChanged: (code) {
                if (code != null) _changeLanguage(code);
              },
            ),
          ),
        ],
      ),
    );
  }
}
