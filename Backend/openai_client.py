from openai import OpenAI
from dotenv import load_dotenv
import os

# Load environment variables
load_dotenv()

# OpenAI client
client = OpenAI(
    api_key=os.getenv("OPENAI_API_KEY")
)

# Read assistant id from env (may be None)
ASSISTANT_ID = os.getenv("ASSISTANT_ID")


def get_or_create_assistant():
    """
    Returns existing assistant ID if available,
    otherwise creates a new assistant automatically.
    """
    global ASSISTANT_ID

    # If assistant already exists
    if ASSISTANT_ID:
        print("✅ Using existing assistant:", ASSISTANT_ID)
        return ASSISTANT_ID

    # Otherwise create a new one
    print("⚠️ ASSISTANT_ID not found. Creating new assistant...")

    assistant = client.beta.assistants.create(
        name="Support Assistant",
        instructions="""
        You are a polite and helpful support assistant.
        Answer user queries clearly and concisely.
        """,
        model="gpt-4o-mini"
    )

    ASSISTANT_ID = assistant.id

    print("🎉 New assistant created!")
    print("👉 ASSISTANT ID:", ASSISTANT_ID)
    print("⚠️ Copy this ID into your .env file for future use")

    return ASSISTANT_ID
