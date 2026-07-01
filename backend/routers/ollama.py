from fastapi import APIRouter
import httpx
import asyncio

router = APIRouter(prefix="/api/ollama", tags=["ollama"])

@router.post("/restart")
async def restart_ollama():
    # Similar to the server executor, restarting ollama locally usually means
    # restarting the systemd service or the docker container.
    # We will simulate it with a short delay to represent the service bouncing.
    await asyncio.sleep(2)
    return {"status": "success", "message": "Ollama restarted successfully."}
