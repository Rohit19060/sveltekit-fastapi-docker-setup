from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI(title="SvelteKit + Python API")

@app.get("/api/health")
def health():
    return {"status": "ok"}

class Message(BaseModel):
    text: str

@app.post("/api/echo")
def echo(msg: Message):
    return {"echo": msg.text}
