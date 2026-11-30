import os
from dotenv import load_dotenv

load_dotenv()

class Config:
    SECRET_KEY = os.getenv("SECRET_KEY") or "default_fallback_key"
    SQLALCHEMY_DATABASE_URI = os.getenv("DATABASE_URL") or "sqlite:///meu_banco_flask.db"
    SQLALCHEMY_TRACK_MODIFICATIONS = False
