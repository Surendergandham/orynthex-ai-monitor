from fastapi import APIRouter, Depends, Request
from sqlalchemy.orm import Session
import datetime
import json

from backend.database import get_db
from backend import models, schemas

router = APIRouter(prefix="/api/telemetry", tags=["telemetry"])

@router.post("/")
def report_telemetry(report: schemas.TelemetryReport, db: Session = Depends(get_db)):
    # Upsert device
    device = db.query(models.Device).filter(models.Device.ip_address == report.client_ip).first()
    if not device:
        device = models.Device(
            device_name=report.device_name,
            ip_address=report.client_ip,
            last_seen=datetime.datetime.utcnow(),
            request_count=1,
            favorite_model=report.model_name
        )
        db.add(device)
    else:
        device.last_seen = datetime.datetime.utcnow()
        device.request_count += 1
        device.device_name = report.device_name # Update in case it changed
        # We could update favorite_model based on frequency, but for now just update if new
        device.favorite_model = report.model_name

    # Add request log
    req_log = models.RequestLog(
        client_ip=report.client_ip,
        device_name=report.device_name,
        source_app=report.source_app,
        endpoint=report.endpoint,
        model_name=report.model_name,
        duration_ms=report.duration_ms,
        prompt_tokens=report.prompt_tokens,
        completion_tokens=report.completion_tokens,
        total_tokens=report.total_tokens,
        tokens_per_second=report.tokens_per_second,
        status_code=report.status_code
    )
    db.add(req_log)
    
    db.commit()
    return {"status": "ok"}

@router.post("/client")
def client_heartbeat(payload: schemas.ClientHeartbeat, db: Session = Depends(get_db)):
    device = db.query(models.Device).filter(models.Device.client_id == payload.client_id).first()
    
    if not device:
        device = models.Device(
            client_id=payload.client_id,
            device_name=payload.device_name,
            operating_system=payload.platform,
            ip_address=payload.ip_address,
            app_version=payload.app_version,
            ollama_endpoint=payload.ollama_endpoint,
            current_model=payload.current_model,
            source_apps_json=json.dumps([payload.app_name]),
            last_seen=datetime.datetime.utcnow(),
            first_seen=datetime.datetime.utcnow(),
        )
        db.add(device)
    else:
        device.device_name = payload.device_name
        device.operating_system = payload.platform
        device.ip_address = payload.ip_address
        device.app_version = payload.app_version
        device.ollama_endpoint = payload.ollama_endpoint
        device.current_model = payload.current_model
        device.last_seen = datetime.datetime.utcnow()
        
        apps = []
        if device.source_apps_json:
            try:
                apps = json.loads(device.source_apps_json)
            except:
                pass
        if payload.app_name not in apps:
            apps.append(payload.app_name)
            device.source_apps_json = json.dumps(apps)
            
    db.commit()
    return {"status": "ok"}
