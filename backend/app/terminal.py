from fastapi import APIRouter, Depends, WebSocket, WebSocketDisconnect
from typing import Dict

from .auth import get_current_user, get_db
from .database import SessionLocal
from .models import TerminalSession
from .schemas import TerminalSessionOut

router = APIRouter(prefix="/terminal", tags=["terminal"])

# Sessões activas em memória: session_id -> websocket
active_sessions: Dict[int, WebSocket] = {}


@router.post("/sessions", response_model=TerminalSessionOut)
async def create_session(
    destination: str,
    target: str | None = None,
    current_user=Depends(get_current_user),
    db=Depends(get_db),
):
    if destination not in ("proxmox", "lxc", "vm"):
        from fastapi import HTTPException
        raise HTTPException(status_code=400, detail="Destino inválido")
    session = TerminalSession(
        user_id=current_user.id,
        destination=destination,
        target=target,
        status="active",
    )
    db.add(session)
    db.commit()
    db.refresh(session)
    return session


@router.get("/sessions", response_model=list[TerminalSessionOut])
async def list_sessions(current_user=Depends(get_current_user), db=Depends(get_db)):
    return db.query(TerminalSession).filter(TerminalSession.user_id == current_user.id).all()


@router.websocket("/ws/{session_id}")
async def terminal_ws(websocket: WebSocket, session_id: int):
    await websocket.accept()
    active_sessions[session_id] = websocket
    try:
        while True:
            data = await websocket.receive_text()
            # Eco placeholder: a execução real via SSH/PTY será implementada aqui
            await websocket.send_text(f"[eco] {data}")
    except WebSocketDisconnect:
        active_sessions.pop(session_id, None)
