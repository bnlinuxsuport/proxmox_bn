# Proxmox Homelab Manager - Mobile (Flutter)

Aplicação mobile para administração remota do servidor Proxmox.

## Tecnologias

- Flutter / Dart
- Comunicação com o backend FastAPI via REST API e WebSockets

## Funcionalidades

- Autenticação de utilizador
- Dashboard com estado geral do servidor Proxmox
- Monitorização de CPU, RAM e armazenamento
- Listagem e gestão de VMs e containers LXC
- Iniciar, parar e reiniciar máquinas
- Consulta do estado de serviços
- Interface de terminal interativo (Proxmox, LXC e VM)
- Assistente de comandos em linguagem natural

## Execução

```bash
flutter pub get
flutter run
```

## Estrutura

```
mobile/
├── lib/
│   ├── main.dart            # Ponto de entrada da aplicação
│   ├── models/              # Modelos de dados (Node, VM, LXC, Service)
│   ├── screens/             # Ecrãs da aplicação
│   ├── services/            # Serviços de comunicação com o backend
│   └── widgets/             # Widgets reutilizáveis
└── pubspec.yaml             # Dependências Flutter
```
