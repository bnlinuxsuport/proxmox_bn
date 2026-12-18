from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session

from .config import settings
from .database import Base, engine, SessionLocal
from .auth import get_password_hash, authenticate_user
from .models import User
from . import auth_router, nodes, vms, containers, services, terminal, assistant

# Criar tabelas na base de dados SQLite
Base.metadata.create_all(bind=engine)

# Criar utilizador padrão se não existir nenhum
def create_default_user():
    db = SessionLocal()
    try:
        existing = db.query(User).first()
        if not existing:
            default_user = User(
                username="admin",
                hashed_password=get_password_hash("admin123"),
                is_active=True,
            )
            db.add(default_user)
            db.commit()
            print("Utilizador padrão criado: admin / admin123")
    finally:
        db.close()

create_default_user()

app = FastAPI(title=settings.APP_NAME, debug=settings.DEBUG)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth_router.router)
app.include_router(nodes.router)
app.include_router(vms.router)
app.include_router(containers.router)
app.include_router(services.router)
app.include_router(terminal.router)
app.include_router(assistant.router)


@app.get("/")
async def root():
    return {"message": "Proxmox Homelab Manager API", "status": "running"}
