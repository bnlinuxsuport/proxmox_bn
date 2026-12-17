from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .config import settings
from .database import Base, engine
from . import nodes, vms, containers, services, terminal, assistant

# Criar tabelas na base de dados SQLite
Base.metadata.create_all(bind=engine)

app = FastAPI(title=settings.APP_NAME, debug=settings.DEBUG)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(nodes.router)
app.include_router(vms.router)
app.include_router(containers.router)
app.include_router(services.router)
app.include_router(terminal.router)
app.include_router(assistant.router)


@app.get("/")
async def root():
    return {"message": "Proxmox Homelab Manager API", "status": "running"}
