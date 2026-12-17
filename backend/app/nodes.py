from fastapi import APIRouter, Depends, HTTPException
from typing import List

from .proxmox import ProxmoxClient
from .auth import get_current_user
from .schemas import NodeOut

router = APIRouter(prefix="/nodes", tags=["nodes"])


@router.get("", response_model=List[NodeOut])
async def list_nodes(current_user=Depends(get_current_user)):
    client = ProxmoxClient()
    nodes = await client.get_nodes()
    result = []
    for n in nodes:
        status = await client.get_node_status(n["node"])
        result.append(NodeOut(
            node=n["node"],
            status=n.get("status", "unknown"),
            cpu=int(status.get("cpu", 0) * 100),
            mem=int(status.get("memory", {}).get("used", 0)),
            maxmem=int(status.get("memory", {}).get("total", 0)),
            disk=int(status.get("rootfs", {}).get("used", 0)),
            maxdisk=int(status.get("rootfs", {}).get("total", 0)),
            uptime=int(status.get("uptime", 0)),
            level=status.get("level", "ok"),
        ))
    return result
