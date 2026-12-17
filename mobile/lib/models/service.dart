class ServiceStatus {
  final String name;
  final String status;
  final String host;
  final String type;

  ServiceStatus({
    required this.name,
    required this.status,
    required this.host,
    required this.type,
  });

  factory ServiceStatus.fromJson(Map<String, dynamic> json) {
    return ServiceStatus(
      name: json['name'] ?? '',
      status: json['status'] ?? 'unknown',
      host: json['host'] ?? '',
      type: json['type'] ?? 'systemd',
    );
  }

  bool get isActive => status == 'active' || status == 'running';
}
