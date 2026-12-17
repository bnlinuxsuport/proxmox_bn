class ProxmoxContainer {
  final int vmid;
  final String name;
  final String node;
  final String status;
  final int cpu;
  final int mem;
  final int maxmem;
  final int disk;
  final int maxdisk;
  final int uptime;
  final String template;

  ProxmoxContainer({
    required this.vmid,
    required this.name,
    required this.node,
    required this.status,
    required this.cpu,
    required this.mem,
    required this.maxmem,
    required this.disk,
    required this.maxdisk,
    required this.uptime,
    required this.template,
  });

  factory ProxmoxContainer.fromJson(Map<String, dynamic> json) {
    return ProxmoxContainer(
      vmid: json['vmid'] ?? 0,
      name: json['name'] ?? '',
      node: json['node'] ?? '',
      status: json['status'] ?? 'unknown',
      cpu: json['cpu'] ?? 0,
      mem: json['mem'] ?? 0,
      maxmem: json['maxmem'] ?? 0,
      disk: json['disk'] ?? 0,
      maxdisk: json['maxdisk'] ?? 0,
      uptime: json['uptime'] ?? 0,
      template: json['template'] ?? '',
    );
  }

  bool get isRunning => status == 'running';
  bool get isStopped => status == 'stopped';
}
