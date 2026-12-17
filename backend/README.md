# Proxmox Homelab Manager - Backend (FastAPI)

API responsável pela integração com o Proxmox VE, autenticação, gestão de
VMs/containers LXC, sessões de terminal (SSH/PTY) e WebSockets.

## Instalação

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
# Editar o .env com as credenciais do Proxmox
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

## Endpoints principais

- `GET /nodes` - lista nós Proxmox
- `GET /vms` - lista máquinas virtuais
- `GET /containers` - lista containers LXC
- `POST /vms/{vmid}/{action}` - controlar VM (start|stop|reset|shutdown)
- `POST /containers/{vmid}/{action}` - controlar container LXC
- `GET /services` - lista serviços
- `POST /terminal/sessions` - criar sessão de terminal
- `WS /terminal/ws/{session_id}` - terminal interativo via WebSocket
- `POST /assistant/command` - assistente de comandos

## Segurança

Todos os endpoints (exceto `/`) requerem autenticação via JWT Bearer token.
