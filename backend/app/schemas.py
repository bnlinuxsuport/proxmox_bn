from pydantic import BaseModel
from typing import Optional, List, Any
from datetime import datetime


# Auth
class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"


class TokenData(BaseModel):
    username: Optional[str] = None


class UserLogin(BaseModel):
    username: str
    password: str


class UserOut(BaseModel):
    id: int
    username: str
    is_active: bool

    class Config:
        from_attributes = True


# Nodes
class NodeOut(BaseModel):
    node: str
    status: str
    cpu: int
    mem: int
    maxmem: int
    disk: int
    maxdisk: int
    uptime: int
    level: str

    class Config:
        from_attributes = True


# VMs
class VmOut(BaseModel):
    vmid: int
    name: str
    node: str
    status: str
    cpu: int
    mem: int
    maxmem: int
    disk: int
    maxdisk: int
    uptime: int
    type: str

    class Config:
        from_attributes = True


class VmAction(BaseModel):
    action: str  # start | stop | reset | shutdown


# Containers
class ContainerOut(BaseModel):
    vmid: int
    name: str
    node: str
    status: str
    cpu: int
    mem: int
    maxmem: int
    disk: int
    maxdisk: int
    uptime: int
    template: str

    class Config:
        from_attributes = True


class ContainerAction(BaseModel):
    action: str  # start | stop | reset | shutdown


# Services
class ServiceOut(BaseModel):
    name: str
    status: str
    host: str
    type: str

    class Config:
        from_attributes = True


# Terminal
class TerminalSessionCreate(BaseModel):
    destination: str  # proxmox | lxc | vm
    target: Optional[str] = None


class TerminalSessionOut(BaseModel):
    id: int
    user_id: int
    destination: str
    target: Optional[str]
    status: str
    created_at: datetime

    class Config:
        from_attributes = True


class TerminalCommand(BaseModel):
    session_id: int
    command: str


class TerminalOutput(BaseModel):
    session_id: int
    output: str


# Assistant
class CommandRequest(BaseModel):
    instruction: str


class CommandResponse(BaseModel):
    instruction: str
    operation: Optional[str] = None
    result: Any = None
    message: str
