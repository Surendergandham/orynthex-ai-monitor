from sqlalchemy import Column, Integer, String, Float, Boolean, DateTime, ForeignKey, Index
from sqlalchemy.orm import relationship
import datetime

from backend.database import Base

class Server(Base):
    __tablename__ = "servers"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, index=True)
    ip_address = Column(String)
    api_key = Column(String, nullable=True)

class MetricSnapshot(Base):
    __tablename__ = "metric_snapshots"
    id = Column(Integer, primary_key=True, index=True)
    server_id = Column(Integer, ForeignKey("servers.id"), nullable=True)
    timestamp = Column(DateTime, default=datetime.datetime.utcnow, index=True)
    cpu_percent = Column(Float)
    ram_percent = Column(Float)
    gpu_percent = Column(Float)
    vram_percent = Column(Float)
    ram_used_gb = Column(Float, default=0.0)
    ram_total_gb = Column(Float, default=0.0)
    vram_used_gb = Column(Float, default=0.0)
    vram_total_gb = Column(Float, default=0.0)
    temperature = Column(Float)
    power_draw_watts = Column(Float)
    network_rx_kbps = Column(Float, default=0.0)
    network_tx_kbps = Column(Float, default=0.0)
    total_bytes_received = Column(Integer, default=0)
    total_bytes_sent = Column(Integer, default=0)
    
    server = relationship("Server")

class Device(Base):
    __tablename__ = "devices"
    id = Column(Integer, primary_key=True, index=True)
    client_id = Column(String, unique=True, index=True)
    device_name = Column(String)
    device_type = Column(String, default="unknown")
    operating_system = Column(String, default="unknown")
    manufacturer = Column(String, nullable=True)
    model_name = Column(String, nullable=True)
    ip_address = Column(String, index=True)
    last_ip_address = Column(String, nullable=True)
    first_seen = Column(DateTime, default=datetime.datetime.utcnow)
    last_seen = Column(DateTime, default=datetime.datetime.utcnow)
    total_requests = Column(Integer, default=0)
    total_tokens_generated = Column(Integer, default=0)
    favorite_model = Column(String, nullable=True)
    source_apps_json = Column(String, default="[]")
    app_version = Column(String, nullable=True)
    ollama_endpoint = Column(String, nullable=True)
    current_model = Column(String, nullable=True)
    
    requests = relationship("RequestLog", back_populates="device")

class RequestLog(Base):
    __tablename__ = "requests"
    id = Column(Integer, primary_key=True, index=True)
    server_id = Column(Integer, ForeignKey("servers.id"), nullable=True)
    device_id = Column(Integer, ForeignKey("devices.id"), nullable=True, index=True)
    timestamp = Column(DateTime, default=datetime.datetime.utcnow, index=True)
    client_ip = Column(String)
    device_name = Column(String)
    source_app = Column(String, index=True)
    endpoint = Column(String)
    model_name = Column(String, index=True)
    duration_ms = Column(Float)
    prompt_tokens = Column(Integer, nullable=True)
    completion_tokens = Column(Integer, nullable=True)
    total_tokens = Column(Integer, nullable=True)
    tokens_per_second = Column(Float, nullable=True)
    status_code = Column(Integer, index=True)
    
    __table_args__ = (
        Index('idx_requests_timestamp_device', 'timestamp', 'device_id'),
        Index('idx_requests_timestamp_app', 'timestamp', 'source_app'),
    )
    
    device = relationship("Device", back_populates="requests")

class Alert(Base):
    __tablename__ = "alerts"
    id = Column(Integer, primary_key=True, index=True)
    server_id = Column(Integer, ForeignKey("servers.id"), nullable=True)
    timestamp = Column(DateTime, default=datetime.datetime.utcnow)
    level = Column(String) # warning, critical
    message = Column(String)
    is_read = Column(Boolean, default=False)

class SystemLog(Base):
    __tablename__ = "system_logs"
    id = Column(Integer, primary_key=True, index=True)
    timestamp = Column(DateTime, default=datetime.datetime.utcnow, index=True)
    level = Column(String, index=True) # INFO, WARNING, ERROR, DEBUG, SUCCESS
    source = Column(String, index=True) # Ollama, System, App, Request, Model Pull, Alerts
    message = Column(String)
    metadata_json = Column(String, nullable=True)
    
    __table_args__ = (
        Index('idx_logs_timestamp_level', 'timestamp', 'level'),
        Index('idx_logs_timestamp_source', 'timestamp', 'source'),
    )

class Setting(Base):
    __tablename__ = "settings"
    id = Column(Integer, primary_key=True, index=True)
    key = Column(String, unique=True, index=True)
    value = Column(String)
