import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/node.dart';
import '../models/vm.dart';
import '../models/lxc.dart';
import '../models/service.dart';

class ApiService extends ChangeNotifier {
  static const String _baseUrl = 'http://localhost:8000';
  final _storage = const FlutterSecureStorage();

  bool _isAuthenticated = false;
  String? _token;
  String? _error;

  bool get isAuthenticated => _isAuthenticated;
  String? get token => _token;
  String? get error => _error;

  Future<bool> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _token = data['access_token'];
        await _storage.write(key: 'auth_token', value: _token);
        _isAuthenticated = true;
        _error = null;
        notifyListeners();
        return true;
      } else {
        _error = 'Falha na autenticação: verifique as credenciais.';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erro de ligação ao backend: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    _token = null;
    await _storage.delete(key: 'auth_token');
    _error = null;
    notifyListeners();
  }

  Future<bool> loadToken() async {
    final saved = await _storage.read(key: 'auth_token');
    if (saved != null) {
      _token = saved;
      _isAuthenticated = true;
      return true;
    }
    return false;
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<List<ProxmoxNode>> getNodes() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/nodes'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ProxmoxNode.fromJson(e)).toList();
    }
    throw Exception('Falha ao carregar nós: ${response.statusCode}');
  }

  Future<List<ProxmoxVm>> getVms() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/vms'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ProxmoxVm.fromJson(e)).toList();
    }
    throw Exception('Falha ao carregar VMs: ${response.statusCode}');
  }

  Future<List<ProxmoxContainer>> getContainers() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/containers'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ProxmoxContainer.fromJson(e)).toList();
    }
    throw Exception('Falha ao carregar containers: ${response.statusCode}');
  }

  Future<List<ServiceStatus>> getServices() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/services'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ServiceStatus.fromJson(e)).toList();
    }
    throw Exception('Falha ao carregar serviços: ${response.statusCode}');
  }

  Future<Map<String, dynamic>> controlVm(int vmid, String action) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/vms/$vmid/$action'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Falha ao executar ação no VM $vmid: ${response.statusCode}');
  }

  Future<Map<String, dynamic>> controlContainer(int vmid, String action) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/containers/$vmid/$action'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception(
      'Falha ao executar ação no container $vmid: ${response.statusCode}',
    );
  }

  Future<Map<String, dynamic>> sendCommand(String instruction) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/assistant/command'),
      headers: _headers,
      body: jsonEncode({'instruction': instruction}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Falha ao processar instrução: ${response.statusCode}');
  }
}
