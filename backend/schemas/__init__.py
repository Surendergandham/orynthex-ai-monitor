from pydantic import BaseModel, ConfigDict
from typing import Optional, List
from datetime import datetime

class ServerBase(BaseModel):
    name: str
    ip_address: str
    api_key: Optional[str] = None

class ServerCreate(ServerBase):
    pass

class Server(ServerBase):
    model_config = ConfigDict(from_attributes=True)
    id: int

class MetricSnapshotBase(BaseModel):
    cpu_percent: float
    ram_percent: float
    ram_used_gb: float = 0.0
    ram_total_gb: float = 0.0
    gpu_percent: float
    vram_percent: float
    vram_used_gb: float = 0.0
    vram_total_gb: float = 0.0
    temperature: float
    power_draw_watts: float

class MetricSnapshotCreate(MetricSnapshotBase):
    server_id: Optional[int] = None

class MetricSnapshot(MetricSnapshotBase):
    model_config = ConfigDict(from_attributes=True)
    id: int
    timestamp: datetime
    server_id: Optional[int]

class TelemetryReport(BaseModel):
    client_ip: str
    device_name: str
    source_app: str
    endpoint: str
    model_name: str
    duration_ms: float
    prompt_tokens: Optional[int] = None
    completion_tokens: Optional[int] = None
    total_tokens: Optional[int] = None
    tokens_per_second: Optional[float] = None
    status_code: int

class DeviceBase(BaseModel):
    device_name: str
    ip_address: str
    client_id: Optional[str] = None
    favorite_model: Optional[str] = None
    app_version: Optional[str] = None
    ollama_endpoint: Optional[str] = None
    current_model: Optional[str] = None
    operating_system: Optional[str] = None
    source_apps_json: Optional[str] = None

class Device(DeviceBase):
    model_config = ConfigDict(from_attributes=True)
    id: int
    last_seen: datetime

class ClientHeartbeat(BaseModel):
    client_id: str
    app_name: str
    app_version: str
    device_name: str
    platform: str
    ip_address: str
    ollama_endpoint: str
    current_model: str
