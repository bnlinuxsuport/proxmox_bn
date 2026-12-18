from fastapi import APIRouter, Depends, HTTPException
from typing import List

from .auth import get_current_user
from .schemas import ServiceOut

router = APIRouter(prefix="/services", tags=["services"])


@router.get("", response_model=List[ServiceOut])
async def list_services(current_user=Depends(get_current_user)):
    """Lista serviços monitorizados (placeholder a ser preenchido via SSH/agente)."""
    try:
        # Placeholder: a listagem real de serviços será implementada via SSH/agente
        return []
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Erro interno: {str(e)}")
