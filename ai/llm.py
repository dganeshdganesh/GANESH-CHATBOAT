from .models.model_loader import load_model
MODEL = load_model()

def ask(prompt, history=None):
    return {"response": "This is a placeholder response."}
