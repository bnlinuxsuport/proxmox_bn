import os
from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    # Backend
    APP_NAME: str = "Proxmox Homelab Manager"
    DEBUG: bool = False
    SECRET_KEY: str = "change-me-in-production"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60

    # Base de dados SQLite
    DATABASE_URL: str = "sqlite:///./proxmox_homelab.db"

    # Proxmox VE
    PROXMOX_HOST: str = "https://proxmox:8006"
    PROXMOX_USERNAME: str = "homelab@pve"
    PROXMOX_PASSWORD: str = ""
    PROXMOX_TOKEN_NAME: str = "homelab-backend"
    PROXMOX_TOKEN_VALUE: str = ""
    PROXMOX_REALM: str = "pve"
    PROXMOX_VERIFY_SSL: bool = False

    # SSH / PTY para terminal
    SSH_HOST: str = "localhost"
    SSH_PORT: int = 22
    SSH_USERNAME: str = "homelab"
    SSH_PASSWORD: str = ""
    SSH_KEY_PATH: str = ""

    class Config:
        env_file = ".env"


settings = Settings()
