from fastapi import APIRouter, Depends
from typing import List

from .auth import get_current_user
from .schemas import ServiceOut

router = APIRouter(prefix="/services", tags=["services"])


@router.get("", response_model=List[ServiceOut])
async def list_services(current_user=Depends(get_current_user)):
    """Lista serviços monitorizados (placeholder a ser preenchido via SSH/agente)."""
    return []
