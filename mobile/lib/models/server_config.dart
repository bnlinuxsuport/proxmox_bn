class ServerConfig {
  final String name;
  final String host;
  final int port;
  final bool useSsl;

  ServerConfig({
    required this.name,
    required this.host,
    required this.port,
    this.useSsl = false,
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
    };
  }

  factory ServerConfig.fromJson(Map<String, dynamic> json) {
    return ServerConfig(
      name: json['name'] ?? '',
      host: json['host'] ?? '',
      port: json['port'] ?? 8000,
      useSsl: json['useSsl'] ?? false,
    );
  }

  @override
  String toString() {
    return '$name ($baseUrl)';
  }
}
