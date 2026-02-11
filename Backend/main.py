from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import google.generativeai as genai
from dotenv import load_dotenv
import os
import base64

# ------------------ SETUP ------------------

load_dotenv()

genai.configure(api_key=os.getenv("GEMINI_API_KEY"))
model = genai.GenerativeModel("gemini-1.5-flash")

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ------------------ MODEL ------------------

class ChatRequest(BaseModel):
    type: str  # "text" or "image"
    message: str | None = None
    image: str | None = None


# ------------------ ROUTE ------------------

@app.post("/chat")
def chat(req: ChatRequest):
    try:
        if req.type == "text":
            response = model.generate_content(
                f"You are a helpful assistant.\nUser: {req.message}"
            )
            return {"reply": response.text}

        elif req.type == "image":
            image_bytes = base64.b64decode(req.image)

            response = model.generate_content(
                [
                    "Describe this image clearly:",
                    {
                        "mime_type": "image/jpeg",
                        "data": image_bytes,
                    },
                ]
            )

            return {"reply": response.text}

        else:
            raise HTTPException(status_code=400, detail="Invalid type")

    except Exception as e:
        print("❌ BACKEND ERROR:", repr(e))
        raise HTTPException(status_code=500, detail=str(e))
