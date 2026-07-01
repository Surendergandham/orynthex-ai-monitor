from fastapi import APIRouter, Depends, Request
from sqlalchemy.orm import Session
import datetime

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
