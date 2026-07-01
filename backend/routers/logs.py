from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from sqlalchemy import or_, desc
from typing import Optional

from backend.database import SessionLocal
from backend.models import SystemLog

router = APIRouter(prefix="/api/logs", tags=["logs"])

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

@router.get("/")
def get_logs(
    db: Session = Depends(get_db),
    limit: int = Query(100, ge=1, le=1000),
    offset: int = Query(0, ge=0),
    level: Optional[str] = None,
    source: Optional[str] = None,
    search: Optional[str] = None,
):
    query = db.query(SystemLog)
    
    if level and level.lower() != "all":
        query = query.filter(SystemLog.level == level.upper())
        
    if source and source.lower() != "all":
        query = query.filter(SystemLog.source == source)
        
    if search:
        search_pattern = f"%{search}%"
        query = query.filter(
            or_(
                SystemLog.message.ilike(search_pattern),
                SystemLog.source.ilike(search_pattern),
                SystemLog.metadata_json.ilike(search_pattern)
            )
        )
        
    # Stats for Hero Section (computed without pagination)
    total_logs = query.count()
    warnings = db.query(SystemLog).filter(SystemLog.level == "WARNING").count()
    errors = db.query(SystemLog).filter(SystemLog.level == "ERROR").count()
    
    # We want to show the newest logs first, usually terminal tail is bottom up,
    # but the API typically returns newest first and UI handles rendering.
    results = query.order_by(desc(SystemLog.timestamp)).limit(limit).offset(offset).all()
    
    last_event = results[0].timestamp.isoformat() if results and results[0].timestamp else None
    
    return {
        "stats": {
            "total_logs": total_logs,
            "warnings": warnings,
            "errors": errors,
            "last_event": last_event
        },
        "results": [
            {
                "id": r.id,
                "timestamp": r.timestamp.isoformat() if r.timestamp else None,
                "level": r.level,
                "source": r.source,
                "message": r.message,
                "metadata_json": r.metadata_json
            } for r in results
        ]
    }
