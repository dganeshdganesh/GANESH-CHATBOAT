from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
import json
from pathlib import Path

router = APIRouter()
DATA_FILE = Path(__file__).resolve().parents[1] / 'data' / 'profile.json'
DATA_FILE.parent.mkdir(parents=True, exist_ok=True)
if not DATA_FILE.exists():
    DATA_FILE.write_text('{}')

class Profile(BaseModel):
    name: str
    education: str | None = None
    skills: list[str] | None = None

@router.get('/')
def get_profile():
    try:
        return json.loads(DATA_FILE.read_text())
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post('/')
def save_profile(p: Profile):
    try:
        DATA_FILE.write_text(json.dumps(p.dict()))
        return {"status": "ok"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
