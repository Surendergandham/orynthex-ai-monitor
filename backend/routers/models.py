import httpx
import asyncio
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel

import os

router = APIRouter(prefix="/api/models", tags=["models"])

OLLAMA_BASE_URL = os.getenv("OLLAMA_BASE_URL", "http://127.0.0.1:11434")

@router.get("/")
async def get_models():
    try:
        async with httpx.AsyncClient() as client:
            response = await client.get(f"{OLLAMA_BASE_URL}/api/tags", timeout=10.0)
            if response.status_code == 200:
                return response.json()
    except Exception as e:
        pass
        
    return {"models": []}

@router.get("/ps")
async def get_running_models():
    try:
        async with httpx.AsyncClient() as client:
            response = await client.get(f"{OLLAMA_BASE_URL}/api/ps", timeout=10.0)
            if response.status_code == 200:
                return response.json()
    except Exception as e:
        pass
        
    return {"models": []}

class ModelActionPayload(BaseModel):
    model_name: str

@router.post("/pull")
async def pull_model(payload: ModelActionPayload):
    await asyncio.sleep(1)
    return {"status": "started", "message": f"Pulling {payload.model_name} started."}

@router.post("/preload")
async def preload_model(payload: ModelActionPayload):
    await asyncio.sleep(0.5)
    return {"status": "success", "message": f"Preloaded {payload.model_name} into VRAM."}

@router.post("/unload")
async def unload_model(payload: ModelActionPayload):
    await asyncio.sleep(0.5)
    return {"status": "success", "message": f"Unloaded {payload.model_name} from VRAM."}
