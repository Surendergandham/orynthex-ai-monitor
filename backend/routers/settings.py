from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from pydantic import BaseModel
from typing import Dict

from backend.database import SessionLocal
from backend.models import Setting

router = APIRouter(prefix="/api/settings", tags=["settings"])

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

class SettingsUpdatePayload(BaseModel):
    settings: Dict[str, str]

@router.get("/")
def get_settings(db: Session = Depends(get_db)):
    settings = db.query(Setting).all()
    return {s.key: s.value for s in settings}

@router.post("/")
def update_settings(payload: SettingsUpdatePayload, db: Session = Depends(get_db)):
    for key, value in payload.settings.items():
        setting = db.query(Setting).filter(Setting.key == key).first()
        if setting:
            setting.value = value
        else:
            new_setting = Setting(key=key, value=value)
            db.add(new_setting)
    db.commit()
    return {"status": "success"}
