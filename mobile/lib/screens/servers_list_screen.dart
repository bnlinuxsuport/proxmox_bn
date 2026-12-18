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
  bool _isTesting = false;
  String? _testMessage;
  bool _testSuccess = false;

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

  Future<void> _testConnection() async {
    final name = _nameController.text.trim();
    final host = _hostController.text.trim();
    final port = int.tryParse(_portController.text.trim()) ?? 8000;
    final user = _userController.text.trim();
    final pass = _passController.text.trim();

    if (name.isEmpty || host.isEmpty || user.isEmpty) {
      setState(() {
        _testMessage = tr.t('settings.fill_name_host_user');
        _testSuccess = false;
        _testMessage = _testMessage;
      });
      return;
    }

    setState(() {
      _isTesting = true;
      _testMessage = null;
      _testSuccess = false;
    });

    try {
      final testConfig = ServerConfig(
        name: name,
        host: host,
        port: port,
        useSsl: _sslEnabled,
        username: user,
        password: pass,
      );
      final ok = await api.setServer(testConfig);
      if (ok) {
        setState(() {
          _testMessage = tr.t('settings.connection_ok', defaultValue: 'Ligação bem-sucedida!');
          _testSuccess = true;
        });
      } else {
        setState(() {
          _testMessage = api.error ?? 'Falha na autenticação.';
          _testSuccess = false;
        });
      }
    } catch (e) {
      setState(() {
        _testMessage = 'Erro: $e';
        _testSuccess = false;
      });
    } finally {
      setState(() {
        _isTesting = false;
      });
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
            duration: const Duration(seconds: 4),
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
    setState(() {
      _isTesting = false;
      _testMessage = null;
      _testSuccess = false;
    });

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                width: double.maxFinite,
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Cabeçalho
                      Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: Colors.deepPurple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.device_hub,
                              color: Colors.deepPurple,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEdit ? tr.t('settings.edit') : tr.t('settings.add'),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isEdit
                                      ? 'Modifique os dados do servidor'
                                      : 'Configure um novo servidor Proxmox',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Nome do servidor
                      Text(
                        tr.t('settings.name'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          hintText: 'Ex: Meu Proxmox',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.device_hub, size: 18),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Host e porta lado a lado
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr.t('settings.host'),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _hostController,
                                  decoration: InputDecoration(
                                    hintText: '192.168.1.100',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    prefixIcon: const Icon(Icons.cloud, size: 18),
                                    filled: true,
                                    fillColor: Colors.grey.shade50,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    isDense: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr.t('settings.port'),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _portController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    hintText: '8006',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    prefixIcon: const Icon(Icons.tune, size: 18),
                                    filled: true,
                                    fillColor: Colors.grey.shade50,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    isDense: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // HTTPS toggle
                      Row(
                        children: [
                          Switch.adaptive(
                            value: _sslEnabled,
                            onChanged: (val) =>
                                setDialogState(() => _sslEnabled = val),
                            activeColor: Colors.deepPurple,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            tr.t('settings.use_https'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Utilizador
                      Text(
                        tr.t('settings.username'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _userController,
                        decoration: InputDecoration(
                          hintText: 'admin',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.person, size: 18),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Senha
                      Text(
                        tr.t('settings.password'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _passController,
                        obscureText: true,
                        decoration: InputDecoration(
                          hintText: '••••••••',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.lock, size: 18),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Resultado do teste de conexão
                      if (_testMessage != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _testSuccess!
                                ? Colors.green.withOpacity(0.1)
                                : Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _testSuccess!
                                  ? Colors.green.withOpacity(0.3)
                                  : Colors.red.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _testSuccess! ? Icons.check_circle : Icons.error,
                                color: _testSuccess!
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _testMessage!,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: _testSuccess!
                                        ? Colors.green.shade700
                                        : Colors.red.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (_isTesting)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text('A testar conexão...'),
                            ],
                          ),
                        ),
                      const SizedBox(height: 28),
                      // Botões de ação
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                foregroundColor: Colors.grey.shade700,
                              ),
                              child: Text(
                                tr.t('common.cancel'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.network_check, color: Colors.deepPurple),
                              onPressed: _isTesting ? null : _testConnection,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                foregroundColor: Colors.deepPurple,
                                side: const BorderSide(color: Colors.deepPurple),
                              ),
                              label: Text(
                                tr.t('settings.test_connection'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.save, color: Colors.white),
                              onPressed: () async {
                                final name = _nameController.text.trim();
                                final host = _hostController.text.trim();
                                final port =
                                    int.tryParse(_portController.text.trim()) ??
                                        8000;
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
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              label: Text(
                                isEdit ? tr.t('settings.save') : tr.t('settings.add'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _removeServer(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(tr.t('settings.remove_server', defaultValue: 'Remover servidor')),
        content: Text(
          tr.t('settings.remove_confirm', defaultValue: 'Tem a certeza que pretende remover este servidor?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.t('common.cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.t('common.ok')),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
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
  }

  void _changeLanguage(String code) {
    context.read<TranslationService>().setLanguage(code);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.deepPurple.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cloud_off,
              size: 56,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            tr.t('settings.no_servers_title', defaultValue: 'Sem servidores configurados'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            tr.t('settings.no_servers_subtitle', defaultValue: 'Adicione um servidor Proxmox para começar a gerir o seu homelab.'),
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildServerCard(ServerConfig s, int index) {
    final tr = context.watch<TranslationService>();
    final isActive = _activeIndex == index;
    final authStatus = api.isAuthenticated;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: isActive ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isActive
            ? BorderSide(color: Colors.deepPurple, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _selectServer(index),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.deepPurple.withOpacity(0.15)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.device_hub,
                  color: isActive ? Colors.deepPurple : Colors.grey,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.name,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: isActive ? Colors.deepPurple : Colors.black87,
                            ),
                          ),
                        ),
                        if (isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 16,
                                  color: Colors.green.shade700,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  tr.t('settings.server_active'),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.cloud,
                          size: 14,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          s.baseUrl,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                    if (s.username.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.person,
                            size: 14,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${tr.t('settings.username')}: ${s.username}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (authStatus && isActive) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.lock_open,
                              size: 14,
                              color: Colors.green.shade700,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              tr.t('settings.auth_ok'),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      isActive ? Icons.check : Icons.play_arrow,
                      color: isActive ? Colors.green : Colors.deepPurple,
                    ),
                    onPressed: () => _selectServer(index),
                    tooltip: isActive
                        ? tr.t('settings.server_active')
                        : 'Entrar',
                  ),
                  const SizedBox(height: 8),
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _addOrEditServer(index: index),
                    tooltip: tr.t('settings.edit'),
                  ),
                  const SizedBox(height: 8),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _removeServer(index),
                    tooltip: 'Remover',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.watch<TranslationService>();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.monitor_heart, color: Colors.deepPurple),
            const SizedBox(width: 8),
            Text(
              tr.t('app.title'),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 1) _exportConfigs();
              if (value == 2) _importConfigs();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 1,
                child: Row(
                  children: [
                    const Icon(Icons.file_download, size: 18),
                    const SizedBox(width: 8),
                    Text(tr.t('settings.export')),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 2,
                child: Row(
                  children: [
                    const Icon(Icons.file_upload, size: 18),
                    const SizedBox(width: 8),
                    Text(tr.t('settings.import')),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadConfigs,
        child: _servers.isEmpty ? _buildEmptyState() : ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: _servers.length,
          itemBuilder: (context, index) {
            return _buildServerCard(_servers[index], index);
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addOrEditServer(),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          tr.t('settings.add'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.deepPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.language, color: Colors.deepPurple),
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
      ),
    );
  }
}
