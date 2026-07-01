import httpx
import asyncio
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel

router = APIRouter(prefix="/api/models", tags=["models"])

# Mocking the models response based on Ollama's API structure
@router.get("/")
async def get_models():
    # In a real scenario, this would proxy to http://localhost:11434/api/tags
    # We'll simulate fetching from Ollama directly or return mock data.
    try:
        async with httpx.AsyncClient() as client:
            response = await client.get("http://localhost:11434/api/tags", timeout=2.0)
            if response.status_code == 200:
                data = response.json()
                return data.get("models", [])
    except Exception as e:
        pass
        
    return []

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
