from fastapi import APIRouter, Depends, HTTPException
from typing import List

from .proxmox import ProxmoxClient
from .auth import get_current_user
from .schemas import VmOut, VmAction

router = APIRouter(prefix="/vms", tags=["vms"])


@router.get("", response_model=List[VmOut])
async def list_vms(current_user=Depends(get_current_user)):
    client = ProxmoxClient()
    nodes = await client.get_nodes()
    result = []
    for n in nodes:
        vms = await client.get_vms(n["node"])
        for v in vms:
            result.append(VmOut(
                vmid=v["vmid"],
                name=v.get("name", f"vm{v['vmid']}"),
                node=n["node"],
                status=v.get("status", "unknown"),
                cpu=int(v.get("cpu", 0) * 100),
                mem=int(v.get("mem", 0)),
                maxmem=int(v.get("maxmem", 0)),
                disk=int(v.get("disk", 0)),
                maxdisk=int(v.get("maxdisk", 0)),
                uptime=int(v.get("uptime", 0)),
                type=v.get("type", "qemu"),
            ))
    return result


@router.post("/{vmid}/{action}")
async def control_vm(vmid: int, action: VmAction, current_user=Depends(get_current_user)):
    allowed = {"start", "stop", "reset", "shutdown", "suspend", "resume"}
    if action.action not in allowed:
        raise HTTPException(status_code=400, detail="Ação não permitida")
    client = ProxmoxClient()
    nodes = await client.get_nodes()
    for n in nodes:
        vms = await client.get_vms(n["node"])
        if any(v["vmid"] == vmid for v in vms):
            result = await client.vm_action(n["node"], vmid, action.action)
            return {"vmid": vmid, "action": action.action, "result": result}
    raise HTTPException(status_code=404, detail="VM não encontrada")
