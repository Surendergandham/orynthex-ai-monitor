from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from sqlalchemy import or_, desc, asc
from typing import Optional

from backend.database import SessionLocal
from backend.models import RequestLog

router = APIRouter(prefix="/api/requests", tags=["requests"])

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

@router.get("/")
def get_requests(
    db: Session = Depends(get_db),
    limit: int = Query(50, ge=1, le=1000),
    offset: int = Query(0, ge=0),
    device_id: Optional[int] = None,
    app: Optional[str] = None,
    model: Optional[str] = None,
    status_code: Optional[int] = None,
    search: Optional[str] = None,
    sort_by: str = Query("timestamp"),
    sort_direction: str = Query("desc")
):
    query = db.query(RequestLog)
    
    # Exact Match Filters
    if device_id:
        query = query.filter(RequestLog.device_id == device_id)
    if app:
        query = query.filter(RequestLog.source_app == app)
    if model:
        query = query.filter(RequestLog.model_name == model)
    if status_code:
        query = query.filter(RequestLog.status_code == status_code)
        
    # Search Filter (Partial Match)
    if search:
        search_pattern = f"%{search}%"
        query = query.filter(
            or_(
                RequestLog.model_name.ilike(search_pattern),
                RequestLog.device_name.ilike(search_pattern),
                RequestLog.source_app.ilike(search_pattern),
                RequestLog.endpoint.ilike(search_pattern)
            )
        )
        
    # Sorting
    sort_column = getattr(RequestLog, sort_by, RequestLog.timestamp)
    if sort_direction.lower() == "desc":
        query = query.order_by(desc(sort_column))
    else:
        query = query.order_by(asc(sort_column))
        
    # Count Total Matches (before pagination)
    total_count = query.count()
    
    # Pagination
    results = query.limit(limit).offset(offset).all()
    
    return {
        "total_count": total_count,
        "results": [
            {
                "id": r.id,
                "timestamp": r.timestamp.isoformat() if r.timestamp else None,
                "device_name": r.device_name,
                "source_app": r.source_app,
                "model_name": r.model_name,
                "duration_ms": r.duration_ms,
                "total_tokens": r.total_tokens,
                "status_code": r.status_code
            } for r in results
        ]
    }

@router.get("/{req_id}")
def get_request_details(req_id: int, db: Session = Depends(get_db)):
    r = db.query(RequestLog).filter(RequestLog.id == req_id).first()
    if not r:
        return {"error": "not found"}
    return {
        "id": r.id,
        "timestamp": r.timestamp.isoformat() if r.timestamp else None,
        "device_name": r.device_name,
        "source_app": r.source_app,
        "model_name": r.model_name,
        "duration_ms": r.duration_ms,
        "prompt_tokens": r.prompt_tokens,
        "completion_tokens": r.completion_tokens,
        "total_tokens": r.total_tokens,
        "tokens_per_second": r.tokens_per_second,
        "client_ip": r.client_ip,
        "endpoint": r.endpoint,
        "status_code": r.status_code
    }
