#!/bin/bash
# Script de instalação rápida do backend Proxmox Homelab Manager
set -e

echo "==> A criar ambiente virtual Python..."
python3 -m venv .venv
source .venv/bin/activate

echo "==> A instalar dependências..."
pip install --upgrade pip
pip install -r requirements.txt

echo "==> A configurar ficheiro de ambiente..."
if [ ! -f .env ]; then
  cp .env.example .env
  echo "==> Edite o ficheiro .env com as credenciais do Proxmox antes de iniciar o backend."
fi

echo "==> Instalação concluída."
echo "==> Para iniciar: uvicorn app.main:app --reload --host 0.0.0.0 --port 8000"
