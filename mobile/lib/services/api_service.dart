import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/node.dart';
import '../models/vm.dart';
import '../models/lxc.dart';
import '../models/service.dart';

class ApiService extends ChangeNotifier {
  String _baseUrl = 'http://localhost:8000';
  String? _error;

  String get baseUrl => _baseUrl;
  String? get error => _error;

  /// Define a URL base do backend (ex: http://192.168.1.50:8000).
  void setBaseUrl(String url) {
    _baseUrl = url.replaceAll(RegExp(r'/+$'), '');
    notifyListeners();
  }

  Map<String, String> get _headers => {'Content-Type': 'application/json'};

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
