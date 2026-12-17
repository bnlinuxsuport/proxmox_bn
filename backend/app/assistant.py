from fastapi import APIRouter, Depends
from typing import Any

from .auth import get_current_user
from .schemas import CommandRequest, CommandResponse

router = APIRouter(prefix="/assistant", tags=["assistant"])


KNOWN_COMMANDS = {
    "reinicia o jellyfin": {"operation": "restart_service", "target": "jellyfin"},
    "quanto espaço livre tenho no servidor": {"operation": "disk_free"},
    "inicia a vm do windows": {"operation": "start_vm", "target": "windows"},
    "mostra os containers parados": {"operation": "list_stopped_containers"},
    "verifica se o home assistant está online": {"operation": "check_service", "target": "home-assistant"},
}


@router.post("/command", response_model=CommandResponse)
async def interpret_command(request: CommandRequest, current_user=Depends(get_current_user)):
    instruction = request.instruction.strip().lower()
    match = KNOWN_COMMANDS.get(instruction)
    if not match:
        return CommandResponse(
            instruction=request.instruction,
            operation=None,
            result=None,
            message="Instrução não reconhecida. Tente: 'Reinicia o Jellyfin.'",
        )
    return CommandResponse(
        instruction=request.instruction,
        operation=match["operation"],
        result=None,
        message=f"Operação '{match['operation']}' reconhecida (execução a ser implementada).",
    )
