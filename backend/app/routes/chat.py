from fastapi import APIRouter
from ai.llm import ask

router = APIRouter()

@router.post('/')
def chat_endpoint(payload: dict):
    text = payload.get('text', '')
    resp = ask(text)
    return resp
