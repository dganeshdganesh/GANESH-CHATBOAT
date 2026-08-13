from .llm_service import generate_reply

def handle_message(text):
    return generate_reply(text)
