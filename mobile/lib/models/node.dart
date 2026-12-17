class ProxmoxNode {
  final String node;
  final String status;
  final int cpu;
  final int mem;
  final int maxmem;
  final int disk;
  final int maxdisk;
  final int uptime;
  final String level;

  ProxmoxNode({
    required this.node,
    required this.status,
    required this.cpu,
    required this.mem,
    required this.maxmem,
    required this.disk,
    required this.maxdisk,
    required this.uptime,
    required this.level,
  });

  factory ProxmoxNode.fromJson(Map<String, dynamic> json) {
    return ProxmoxNode(
      node: json['node'] ?? '',
      status: json['status'] ?? 'unknown',
      cpu: json['cpu'] ?? 0,
      mem: json['mem'] ?? 0,
      maxmem: json['maxmem'] ?? 0,
      disk: json['disk'] ?? 0,
      maxdisk: json['maxdisk'] ?? 0,
      uptime: json['uptime'] ?? 0,
      level: json['level'] ?? 'ok',
    );
  }

  double get memoryUsagePercent {
    if (maxmem == 0) return 0;
    return (mem / maxmem) * 100;
  }

  double get cpuUsagePercent {
    return cpu * 100;
  }

  double get diskUsagePercent {
    if (maxdisk == 0) return 0;
    return (disk / maxdisk) * 100;
  }
}
