import os
import httpx
from fastapi import APIRouter

router = APIRouter(prefix="/api/health", tags=["health"])

OLLAMA_BASE_URL = os.getenv("OLLAMA_BASE_URL", "http://127.0.0.1:11434")

@router.get("/")
async def get_health():
    # Backend is running if this code executes
    backend_status = True
    ollama_status = False

    try:
        async with httpx.AsyncClient(timeout=2.0) as client:
            response = await client.get(f"{OLLAMA_BASE_URL}/")
            if response.status_code == 200:
                ollama_status = True
    except Exception:
        pass

    overall_status = "healthy" if backend_status and ollama_status else "degraded"

    return {
        "backend": backend_status,
        "ollama": ollama_status,
        "overall_status": overall_status
    }
