# Proxmox Homelab Manager

Aplicação mobile para administração remota de um servidor Proxmox VE, permitindo
gerir máquinas virtuais (VMs), containers LXC e serviços instalados no homelab.

## Tecnologias

| Componente | Tecnologia | Responsabilidade |
|---|---|---|
| Mobile | Flutter / Dart | Interface gráfica e interação com o utilizador |
| Backend | Python / FastAPI | Lógica de negócio, API REST, WebSockets, automação |
| Infraestrutura | Proxmox VE REST API | Comunicação e gestão da infraestrutura Proxmox |
| Base de dados | SQLite | Base de dados inicial |
| Servidor | Uvicorn | Servidor de execução do FastAPI |
| Acesso remoto | ZeroTier | Acesso remoto privado à infraestrutura |
| Terminal | SSH / PTY | Sessões de terminal interativas |

## Arquitetura

O projeto segue uma arquitectura dividida em três componentes:

### A. Aplicação Mobile (`mobile/`)
Interface gráfica (Flutter/Dart) com dashboard, listagem e gestão de VMs/LXC,
gestão de serviços, assistente de comandos e interface de terminal interativo.

### B. Backend (`backend/`)
API FastAPI (Python) responsável pela integração com a API REST do Proxmox,
autenticação, operações administrativas, sessões de terminal (SSH/PTY),
WebSockets em tempo real e interpretação de instruções simples.

### C. Infraestrutura (Proxmox)
Servidor Proxmox VE, VMs, containers LXC, serviços instalados e containers Docker.

## Estrutura de pastas

```
proxmox_bn/
├── mobile/              # Aplicação Flutter (Android/iOS)
│   ├── lib/             # Código fonte Dart
│   └── pubspec.yaml     # Dependências Flutter
├── backend/             # API FastAPI (Python)
│   ├── app/             # Código fonte Python
│   ├── requirements.txt # Dependências Python
│   └── .env.example     # Exemplo de variáveis de ambiente
├── docs/                # Documentação de arquitectura e configuração
├── scripts/             # Scripts de instalação e utilitários
├── docker-compose.yml   # Orquestração de serviços locais
└── README.md            # Este ficheiro
```

## Plano de desenvolvimento

1. Criar a estrutura inicial do projeto Flutter.
2. Criar o backend Python com FastAPI.
3. Implementar autenticação e ligação à API do Proxmox.
4. Implementar consulta de nós, VMs e containers LXC.
5. Implementar operações de controlo das máquinas.
6. Desenvolver o dashboard mobile.
7. Implementar gestão de serviços e containers Docker.
8. Implementar o módulo de terminal interativo (Proxmox, LXC e VM).
9. Implementar execução de scripts autorizados.
10. Criar o assistente de comandos.
11. Implementar notificações, monitorização e melhorias de segurança.

## Segurança

- Autenticação obrigatória na aplicação.
- Comunicação HTTPS.
- Utilizador dedicado no Proxmox com API Token e permissões mínimas.
- Sem credenciais root para comunicação normal com o Proxmox.
- Separação entre operações de consulta e operações administrativas.
- Validação de comandos e parâmetros.
- Confirmação explícita para operações potencialmente destrutivas.
- Proxmox não exposto diretamente à Internet (acesso via ZeroTier).
- Autenticação e autorização obrigatórias para abrir sessões de terminal.
- Isolamento das sessões de terminal por utilizador e destino.
- Registo de abertura e encerramento de sessões.

## Instalação rápida

### Backend (FastAPI)

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
# Editar o .env com as credenciais do Proxmox
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### Mobile (Flutter)

```bash
cd mobile
flutter pub get
flutter run
```

## Licença

Este projeto é de uso privado para gestão do homelab Proxmox.
