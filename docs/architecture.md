# Arquitetura - Proxmox Homelab Manager

## Componentes

### Aplicação Mobile (Flutter / Dart)
Interface gráfica que consome a API REST do backend e comunica em tempo real
via WebSockets para o terminal interativo.

### Backend (Python / FastAPI)
Centraliza toda a comunicação com o Proxmox VE, autenticação JWT, operações
administrativas, sessões de terminal (SSH/PTY) e o assistente de comandos.

### Infraestrutura (Proxmox)
Servidor Proxmox VE acedido através da API REST e SSH.

## Fluxo de comunicação

Mobile (HTTPS/WSS) <-> Backend (FastAPI) <-> Proxmox VE (REST API / SSH)

## Segurança

- Utilizador dedicado no Proxmox com API Token e permissões mínimas.
- Sem credenciais root.
- Autenticação JWT obrigatória na app mobile.
- Sessões de terminal isoladas por utilizador e destino.
- Proxmox não exposto à Internet (aceso via ZeroTier).
