from fastapi import APIRouter, Depends, HTTPException
from typing import List

from .proxmox import ProxmoxClient
from .auth import get_current_user
from .schemas import ContainerOut, ContainerAction

router = APIRouter(prefix="/containers", tags=["containers"])


@router.get("", response_model=List[ContainerOut])
async def list_containers(current_user=Depends(get_current_user)):
    client = ProxmoxClient()
    nodes = await client.get_nodes()
    result = []
    for n in nodes:
        containers = await client.get_containers(n["node"])
        for c in containers:
            result.append(ContainerOut(
                vmid=c["vmid"],
                name=c.get("name", f"ct{c['vmid']}"),
                node=n["node"],
                status=c.get("status", "unknown"),
                cpu=int(c.get("cpu", 0) * 100),
                mem=int(c.get("mem", 0)),
                maxmem=int(c.get("maxmem", 0)),
                disk=int(c.get("disk", 0)),
                maxdisk=int(c.get("maxdisk", 0)),
                uptime=int(c.get("uptime", 0)),
                template=c.get("template", ""),
            ))
    return result


@router.post("/{vmid}/{action}")
async def control_container(vmid: int, action: ContainerAction, current_user=Depends(get_current_user)):
    allowed = {"start", "stop", "reset", "shutdown"}
    if action.action not in allowed:
        raise HTTPException(status_code=400, detail="Ação não permitida")
    client = ProxmoxClient()
    nodes = await client.get_nodes()
    for n in nodes:
        containers = await client.get_containers(n["node"])
        if any(c["vmid"] == vmid for c in containers):
            result = await client.container_action(n["node"], vmid, action.action)
            return {"vmid": vmid, "action": action.action, "result": result}
    raise HTTPException(status_code=404, detail="Container não encontrado")
