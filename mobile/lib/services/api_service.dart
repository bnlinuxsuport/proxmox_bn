import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../models/node.dart';
import '../models/vm.dart';
import '../models/lxc.dart';
import '../models/service.dart';
import '../models/server_config.dart';

class ApiService extends ChangeNotifier {
  ServerConfig? _server;
  String? _token;
  String? _error;
  bool _isAuthenticated = false;

  late http.Client _client;

  ServerConfig? get server => _server;
  String? get token => _token;
  String? get error => _error;
  bool get isAuthenticated => _isAuthenticated;
  bool get hasServer => _server != null;

  ApiService() {
    // Cliente HTTP que aceita certificados auto-assinados (essencial para Proxmox/homelab)
    final httpClient = HttpClient()
      ..badCertificateCallback = ((cert, host, port) => true);
    _client = IOClient(httpClient);
  }

  /// Define o servidor ativo e tenta autenticar.
  Future<bool> setServer(ServerConfig config) async {
    _server = config;
    _token = null;
    _isAuthenticated = false;
    _error = null;
    notifyListeners();
    return await login(config.username, config.password);
  }

  /// Faz login no backend com usuário e senha.
  Future<bool> login(String username, String password) async {
    if (_server == null) {
      _error = 'Nenhum servidor configurado.';
      notifyListeners();
      return false;
    }
    try {
      final response = await _client.post(
        Uri.parse('${_server!.baseUrl}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _token = data['access_token'];
        _isAuthenticated = true;
        _error = null;
        notifyListeners();
        return true;
      } else {
        _error = 'Falha na autenticação: verifique utilizador e senha.';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erro de ligação ao servidor: $e';
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _token = null;
    _isAuthenticated = false;
    _error = null;
    notifyListeners();
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<List<ProxmoxNode>> getNodes() async {
    if (_server == null) {
      throw Exception('Nenhum servidor configurado.');
    }
    final response = await _client.get(
      Uri.parse('${_server!.baseUrl}/nodes'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ProxmoxNode.fromJson(e)).toList();
    }
    if (response.statusCode == 401) {
      _isAuthenticated = false;
      _error = 'Sessão expirada. Faça login novamente.';
      notifyListeners();
      throw Exception(_error);
    }
    throw Exception('Falha ao carregar nós: ${response.statusCode}');
  }

  Future<List<ProxmoxVm>> getVms() async {
    if (_server == null) {
      throw Exception('Nenhum servidor configurado.');
    }
    final response = await _client.get(
      Uri.parse('${_server!.baseUrl}/vms'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ProxmoxVm.fromJson(e)).toList();
    }
    if (response.statusCode == 401) {
      _isAuthenticated = false;
      _error = 'Sessão expirada. Faça login novamente.';
      notifyListeners();
      throw Exception(_error);
    }
    throw Exception('Falha ao carregar VMs: ${response.statusCode}');
  }

  Future<List<ProxmoxContainer>> getContainers() async {
    if (_server == null) {
      throw Exception('Nenhum servidor configurado.');
    }
    final response = await _client.get(
      Uri.parse('${_server!.baseUrl}/containers'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ProxmoxContainer.fromJson(e)).toList();
    }
    if (response.statusCode == 401) {
      _isAuthenticated = false;
      _error = 'Sessão expirada. Faça login novamente.';
      notifyListeners();
      throw Exception(_error);
    }
    throw Exception('Falha ao carregar containers: ${response.statusCode}');
  }

  Future<List<ServiceStatus>> getServices() async {
    if (_server == null) {
      throw Exception('Nenhum servidor configurado.');
    }
    final response = await _client.get(
      Uri.parse('${_server!.baseUrl}/services'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ServiceStatus.fromJson(e)).toList();
    }
    if (response.statusCode == 401) {
      _isAuthenticated = false;
      _error = 'Sessão expirada. Faça login novamente.';
      notifyListeners();
      throw Exception(_error);
    }
    throw Exception('Falha ao carregar serviços: ${response.statusCode}');
  }

  Future<Map<String, dynamic>> controlVm(int vmid, String action) async {
    if (_server == null) {
      throw Exception('Nenhum servidor configurado.');
    }
    final response = await _client.post(
      Uri.parse('${_server!.baseUrl}/vms/$vmid/$action'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      _isAuthenticated = false;
      _error = 'Sessão expirada. Faça login novamente.';
      notifyListeners();
      throw Exception(_error);
    }
    throw Exception('Falha ao executar ação no VM $vmid: ${response.statusCode}');
  }

  Future<Map<String, dynamic>> controlContainer(int vmid, String action) async {
    if (_server == null) {
      throw Exception('Nenhum servidor configurado.');
    }
    final response = await _client.post(
      Uri.parse('${_server!.baseUrl}/containers/$vmid/$action'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      _isAuthenticated = false;
      _error = 'Sessão expirada. Faça login novamente.';
      notifyListeners();
      throw Exception(_error);
    }
    throw Exception(
      'Falha ao executar ação no container $vmid: ${response.statusCode}',
    );
  }

  Future<Map<String, dynamic>> sendCommand(String instruction) async {
    if (_server == null) {
      throw Exception('Nenhum servidor configurado.');
    }
    final response = await _client.post(
      Uri.parse('${_server!.baseUrl}/assistant/command'),
      headers: _headers,
      body: jsonEncode({'instruction': instruction}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      _isAuthenticated = false;
      _error = 'Sessão expirada. Faça login novamente.';
      notifyListeners();
      throw Exception(_error);
    }
    throw Exception('Falha ao processar instrução: ${response.statusCode}');
  }
}
