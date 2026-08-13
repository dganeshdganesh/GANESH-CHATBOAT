from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
import requests
router = APIRouter()

class WebRequest(BaseModel):
    url: str

@router.get('/list')
def list_plugins():
    return {"plugins": ["web", "code", "calculator"]}

@router.post('/web')
def web_plugin(req: WebRequest):
    # Simple fetcher plugin — returns text content (truncated)
    try:
        r = requests.get(req.url, timeout=5)
        text = r.text[:4000]
        return {"url": req.url, "content": text}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post('/code')
def code_plugin(payload: dict):
    # Stub: code execution disabled in this environment
    return {"error": "code execution plugin not enabled in this deployment"}
