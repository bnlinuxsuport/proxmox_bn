import 'package:flutter/material.dart';

class TranslationService extends ChangeNotifier {
  static const List<String> supportedLanguages = ['pt', 'en'];
  static const String defaultLanguage = 'pt';

  String _languageCode = '';
  bool _initialized = false;

  String get languageCode => _languageCode.isNotEmpty ? _languageCode : defaultLanguage;
  bool get isInitialized => _initialized;
  bool get isEnglish => languageCode == 'en';

  /// Detecta a língua do sistema do telemóvel (pt ou en).
  Future<void> init() async {
    if (_initialized) return;
    final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;
    final deviceCode = deviceLocale.languageCode;
    _languageCode = supportedLanguages.contains(deviceCode) ? deviceCode : defaultLanguage;
    _initialized = true;
  }

  /// Alterna a língua manualmente.
  Future<void> setLanguage(String code) async {
    if (!supportedLanguages.contains(code)) return;
    _languageCode = code;
    notifyListeners();
  }

  String t(String key, {String? defaultValue}) {
    final map = _strings[languageCode];
    return map?[key] ?? defaultValue ?? map?[defaultLanguage] ?? key;
  }

  static final Map<String, Map<String, String>> _strings = {
    'pt': {
      // App
      'app.title': 'Proxmox Homelab Manager',
      // Dashboard
      'dashboard.title': 'Dashboard',
      'dashboard.no_nodes': 'Nenhum nó encontrado.',
      'dashboard.configure_server': 'Configure um servidor em Configurações para começar.',
      'dashboard.cpu': 'CPU',
      'dashboard.ram': 'RAM',
      'dashboard.disk': 'Disco',
      // VMs
      'vms.title': 'Máquinas Virtuais',
      'vms.start': 'Iniciar',
      'vms.stop': 'Parar',
      'vms.reset': 'Reiniciar',
      'vms.confirm_action': 'Tem a certeza que pretende {action} esta VM?',
      'vms.action_success': 'Ação {action} executada na VM {vmid}.',
      // Containers
      'containers.title': 'Containers LXC',
      'containers.start': 'Iniciar',
      'containers.stop': 'Parar',
      'containers.reset': 'Reiniciar',
      'containers.confirm_action': 'Tem a certeza que pretende {action} este container?',
      'containers.action_success': 'Ação {action} executada no container {vmid}.',
      // Services
      'services.title': 'Serviços',
      // Terminal
      'terminal.title': 'Terminal Interativo',
      'terminal.destination': 'Destino',
      'terminal.dest_proxmox': 'Servidor Proxmox',
      'terminal.dest_lxc': 'Container LXC',
      'terminal.dest_vm': 'Máquina Virtual',
      'terminal.hint': 'Escreva um comando...',
      'terminal.send': 'Enviar',
      // Settings
      'settings.title': 'Configurações de Servidores',
      'settings.add': 'Adicionar servidor',
      'settings.edit': 'Editar servidor',
      'settings.save': 'Guardar',
      'settings.cancel': 'Cancelar',
      'settings.name': 'Nome',
      'settings.host': 'Host / IP',
      'settings.port': 'Porta',
      'settings.import_hint': 'Insira o caminho do ficheiro JSON (ex: /storage/emulated/0/Download/proxmox_servers.json):',
      'settings.username': 'Utilizador',
      'settings.password': 'Palavra-passe',
      'settings.fill_name_host_user': 'Preencha nome, host e utilizador.',
      'settings.use_https': 'Usar HTTPS',
      'settings.test_connection': 'Testar conexão',
      'settings.connection_ok': 'Ligação bem-sucedida!',
      'settings.remove_server': 'Remover servidor',
      'settings.remove_confirm': 'Tem a certeza que pretende remover este servidor?',
      'settings.no_servers_title': 'Sem servidores configurados',
      'settings.no_servers_subtitle': 'Adicione um servidor Proxmox para começar a gerir o seu homelab.',
      'settings.add_server': 'Adicionar primeiro servidor',
      'settings.auth_ok': 'Autenticado',
      'settings.auth_failed': 'Não autenticado',
      'settings.export': 'Exportar JSON',
      'settings.import': 'Importar JSON',
      'settings.no_servers': 'Nenhum servidor configurado.\nAdicione um servidor para começar.',
      'settings.server_active': 'Ativo',
      'settings.fill_name_host': 'Preencha nome e host.',
      'settings.exported_to': 'Configurações exportadas para:\n{path}',
      'settings.imported': '{count} servidor(es) importado(s).',
      'settings.error_load': 'Erro ao carregar configurações: {error}',
      'settings.error_save': 'Erro ao guardar configurações: {error}',
      'settings.error_export': 'Erro ao exportar configurações: {error}',
      'settings.error_import': 'Erro ao importar configurações: {error}',
      'settings.error_file_not_found': 'Ficheiro não encontrado: {path}',
      'settings.language': 'Idioma',
      'settings.language_pt': 'Português',
      'settings.language_en': 'English',
      // Errors
      'error.no_servers': 'Não há servidores para exportar.',
      'error.connection': 'Erro de ligação ao servidor: {error}',
      'error.nodes': 'Erro ao carregar nós: {error}',
      // Common
      'common.ok': 'OK',
      'common.confirm': 'Confirmar',
    },
    'en': {
      // App
      'app.title': 'Proxmox Homelab Manager',
      // Dashboard
      'dashboard.title': 'Dashboard',
      'dashboard.no_nodes': 'No nodes found.',
      'dashboard.configure_server': 'Configure a server in Settings to get started.',
      'dashboard.cpu': 'CPU',
      'dashboard.ram': 'RAM',
      'dashboard.disk': 'Disk',
      // VMs
      'vms.title': 'Virtual Machines',
      'vms.start': 'Start',
      'vms.stop': 'Stop',
      'vms.reset': 'Reset',
      'vms.confirm_action': 'Are you sure you want to {action} this VM?',
      'vms.action_success': 'Action {action} executed on VM {vmid}.',
      // Containers
      'containers.title': 'LXC Containers',
      'containers.start': 'Start',
      'containers.stop': 'Stop',
      'containers.reset': 'Reset',
      'containers.confirm_action': 'Are you sure you want to {action} this container?',
      'containers.action_success': 'Action {action} executed on container {vmid}.',
      // Services
      'services.title': 'Services',
      // Terminal
      'terminal.title': 'Interactive Terminal',
      'terminal.destination': 'Destination',
      'terminal.dest_proxmox': 'Proxmox Server',
      'terminal.dest_lxc': 'LXC Container',
      'terminal.dest_vm': 'Virtual Machine',
      'terminal.hint': 'Type a command...',
      'terminal.send': 'Send',
      // Settings
      'settings.title': 'Server Settings',
      'settings.add': 'Add server',
      'settings.edit': 'Edit server',
      'settings.save': 'Save',
      'settings.cancel': 'Cancel',
      'settings.name': 'Name',
      'settings.host': 'Host / IP',
      'settings.port': 'Port',
      'settings.import_hint': 'Enter the JSON file path (e.g. /storage/emulated/0/Download/proxmox_servers.json):',
      'settings.username': 'Username',
      'settings.password': 'Password',
      'settings.fill_name_host_user': 'Fill in name, host and username.',
      'settings.use_https': 'Use HTTPS',
      'settings.test_connection': 'Test connection',
      'settings.connection_ok': 'Connection successful!',
      'settings.remove_server': 'Remove server',
      'settings.remove_confirm': 'Are you sure you want to remove this server?',
      'settings.no_servers_title': 'No servers configured',
      'settings.no_servers_subtitle': 'Add a Proxmox server to start managing your homelab.',
      'settings.add_server': 'Add first server',
      'settings.auth_ok': 'Authenticated',
      'settings.auth_failed': 'Not authenticated',
      'settings.export': 'Export JSON',
      'settings.import': 'Import JSON',
      'settings.no_servers': 'No servers configured.\nAdd a server to get started.',
      'settings.server_active': 'Active',
      'settings.fill_name_host': 'Fill in name and host.',
      'settings.exported_to': 'Settings exported to:\n{path}',
      'settings.imported': '{count} server(s) imported.',
      'settings.error_load': 'Error loading settings: {error}',
      'settings.error_save': 'Error saving settings: {error}',
      'settings.error_export': 'Error exporting settings: {error}',
      'settings.error_import': 'Error importing settings: {error}',
      'settings.error_file_not_found': 'File not found: {path}',
      'settings.language': 'Language',
      'settings.language_pt': 'Português',
      'settings.language_en': 'English',
      // Errors
      'error.no_servers': 'No servers to export.',
      'error.connection': 'Error connecting to server: {error}',
      'error.nodes': 'Error loading nodes: {error}',
      // Common
      'common.ok': 'OK',
      'common.confirm': 'Confirm',
    },
  };

  /// Substitui placeholders como {key} nos textos traduzidos.
  String tr(String key, Map<String, String> args) {
    var text = t(key);
    args.forEach((k, v) => text = text.replaceAll('{$k}', v));
    return text;
  }
}
