"""Cliente para comunicação com a API REST do Proxmox VE."""

from typing import Any, Dict, List, Optional
import httpx

from .config import settings


class ProxmoxClient:
    def __init__(self) -> None:
        self.base_url = settings.PROXMOX_HOST.rstrip("/")
        self.username = settings.PROXMOX_USERNAME
        self.password = settings.PROXMOX_PASSWORD
        self.token_name = settings.PROXMOX_TOKEN_NAME
        self.token_value = settings.PROXMOX_TOKEN_VALUE
        self.realm = settings.PROXMOX_REALM
        self.verify_ssl = settings.PROXMOX_VERIFY_SSL
        self._ticket: Optional[str] = None
        self._csrf_prevention_token: Optional[str] = None

    @property
    def headers(self) -> Dict[str, str]:
        headers: Dict[str, str] = {}
        if self._ticket and self._csrf_prevention_token:
            headers["CSRFPreventionToken"] = self._csrf_prevention_token
            headers["Cookie"] = f"PVEAuthCookie={self._ticket}"
        elif self.token_value:
            headers["Authorization"] = f"PVEAPIToken={self.username}!{self.token_name}={self.token_value}"
        return headers

    async def authenticate(self) -> None:
        """Obtém ticket de autenticação (fallback se não houver API Token)."""
        if self.token_value:
            return
        async with httpx.AsyncClient(verify=self.verify_ssl) as client:
            resp = await client.post(
                f"{self.base_url}/api2/json/access/ticket",
                data={
                    "username": self.username,
                    "password": self.password,
                    "realm": self.realm,
                },
            )
            resp.raise_for_status()
            data = resp.json()["data"]
            self._ticket = data["ticket"]
            self._csrf_prevention_token = data["CSRFPreventionToken"]

    async def _request(self, method: str, path: str, **kwargs: Any) -> Any:
        await self.authenticate()
        async with httpx.AsyncClient(verify=self.verify_ssl) as client:
            resp = await client.request(
                method, f"{self.base_url}{path}", headers=self.headers, **kwargs
            )
            resp.raise_for_status()
            return resp.json()["data"]

    async def get_nodes(self) -> List[Dict[str, Any]]:
        return await self._request("GET", "/nodes")

    async def get_node_status(self, node: str) -> Dict[str, Any]:
        return await self._request("GET", f"/nodes/{node}/status")

    async def get_vms(self, node: str) -> List[Dict[str, Any]]:
        return await self._request("GET", f"/nodes/{node}/qemu")

    async def get_containers(self, node: str) -> List[Dict[str, Any]]:
        return await self._request("GET", f"/nodes/{node}/lxc")

    async def vm_action(self, node: str, vmid: int, action: str) -> Dict[str, Any]:
        return await self._request(
            "POST", f"/nodes/{node}/qemu/{vmid}/status/{action}"
        )

    async def container_action(self, node: str, vmid: int, action: str) -> Dict[str, Any]:
        return await self._request(
            "POST", f"/nodes/{node}/lxc/{vmid}/status/{action}"
        )

    async def get_services(self) -> List[Dict[str, Any]]:
        """Placeholder: serviços são consultados via backend/SSH nos destinos."""
        return []
