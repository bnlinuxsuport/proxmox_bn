class ServerConfig {
  final String name;
  final String host;
  final int port;
  final bool useSsl;
  final String username;
  final String password;

  ServerConfig({
    required this.name,
    required this.host,
    required this.port,
    this.useSsl = false,
    this.username = '',
    this.password = '',
  });

  String get baseUrl {
    final scheme = useSsl ? 'https' : 'http';
    return '$scheme://$host:$port';
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'host': host,
      'port': port,
      'useSsl': useSsl,
      'username': username,
      'password': password,
    };
  }

  factory ServerConfig.fromJson(Map<String, dynamic> json) {
    return ServerConfig(
      name: json['name'] ?? '',
      host: json['host'] ?? '',
      port: json['port'] ?? 8000,
      useSsl: json['useSsl'] ?? false,
      username: json['username'] ?? '',
      password: json['password'] ?? '',
    );
  }

  @override
  String toString() {
    return '$name ($baseUrl)';
  }
}
