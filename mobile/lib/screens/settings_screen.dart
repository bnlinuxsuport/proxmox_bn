import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../models/server_config.dart';
import '../services/api_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final List<ServerConfig> _servers = [];
  int? _activeIndex;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _hostController = TextEditingController();
  final TextEditingController _portController =
      TextEditingController(text: '8000');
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
    super.dispose();
  }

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
          if (_servers.isNotEmpty) {
            _activeIndex = 0;
            _applyActiveServer();
          }
        });
      }
    } catch (e) {
      _showError('Erro ao carregar configurações: $e');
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
      _showError('Erro ao guardar configurações: $e');
    }
  }

  void _applyActiveServer() {
    if (_activeIndex == null || _activeIndex! >= _servers.length) return;
    final server = _servers[_activeIndex!];
    context.read<ApiService>().setBaseUrl(server.baseUrl);
  }

  Future<void> _exportConfigs() async {
    if (_servers.isEmpty) {
      _showError('Não há servidores para exportar.');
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
            content: Text('Configurações exportadas para:\n$path'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      _showError('Erro ao exportar configurações: $e');
    }
  }

  Future<void> _importConfigs() async {
    final controller = TextEditingController();
    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Importar configurações'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Insira o caminho do ficheiro JSON (ex: /storage/emulated/0/Download/proxmox_servers.json):',
                ),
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
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () =>
                    Navigator.pop(dialogContext, controller.text.trim()),
                child: const Text('Importar'),
              ),
            ],
          );
        },
      ).then((path) async {
        if (path == null || path.isEmpty) return;
        final file = File(path);
        if (!await file.exists()) {
          _showError('Ficheiro não encontrado: $path');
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
          if (_activeIndex != null) _applyActiveServer();
        });

        await _saveConfigs();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${imported.length} servidor(es) importado(s).'),
              backgroundColor: Colors.green,
            ),
          );
        }
      });
    } catch (e) {
      _showError('Erro ao importar configurações: $e');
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
      _sslEnabled = s.useSsl;
    } else {
      _nameController.clear();
      _hostController.clear();
      _portController.text = '8000';
      _sslEnabled = false;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? 'Editar servidor' : 'Adicionar servidor'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nome',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _hostController,
                      decoration: const InputDecoration(
                        labelText: 'Host / IP',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _portController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Porta',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('Usar HTTPS'),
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
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = _nameController.text.trim();
                    final host = _hostController.text.trim();
                    final port =
                        int.tryParse(_portController.text.trim()) ?? 8000;
                    if (name.isEmpty || host.isEmpty) {
                      _showError('Preencha nome e host.');
                      return;
                    }
                    final config = ServerConfig(
                      name: name,
                      host: host,
                      port: port,
                      useSsl: _sslEnabled,
                    );
                    setState(() {
                      if (isEdit) {
                        _servers[index!] = config;
                      } else {
                        _servers.add(config);
                        if (_activeIndex == null) _activeIndex = 0;
                      }
                      _applyActiveServer();
                    });
                    _saveConfigs();
                    Navigator.pop(dialogContext);
                  },
                  child: Text(isEdit ? 'Guardar' : 'Adicionar'),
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
      } else if (_activeIndex == index) {
        _activeIndex = 0;
        _applyActiveServer();
      } else if (_activeIndex != null && _activeIndex! > index) {
        _activeIndex = _activeIndex! - 1;
        _applyActiveServer();
      }
    });
    _saveConfigs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações de Servidores'),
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
                    label: const Text('Adicionar servidor'),
                    onPressed: _addOrEditServer,
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.file_download),
                  label: const Text('Exportar JSON'),
                  onPressed: _exportConfigs,
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.file_upload),
                  label: const Text('Importar JSON'),
                  onPressed: _importConfigs,
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: _servers.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhum servidor configurado.\nAdicione um servidor para começar.',
                      textAlign: TextAlign.center,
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
                          subtitle: Text(s.baseUrl),
                          trailing: Wrap(
                            spacing: 8,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _addOrEditServer(index: index),
                                tooltip: 'Editar',
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _removeServer(index),
                                tooltip: 'Remover',
                              ),
                              IconButton(
                                icon: Icon(
                                  isActive ? Icons.check : Icons.radio_button_unchecked,
                                  color: isActive ? Colors.green : null,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _activeIndex = index;
                                    _applyActiveServer();
                                  });
                                  _saveConfigs();
                                },
                                tooltip: 'Definir como ativo',
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
