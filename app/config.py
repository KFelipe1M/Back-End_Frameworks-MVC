import os
from dotenv import load_dotenv

# Carrega as variáveis do arquivo .env
load_dotenv()

class Config:
    SECRET_KEY = os.getenv('grupopysql', 'default_fallback_key')
    SQLALCHEMY_DATABASE_URI = os.getenv('mysql+pymysql://root:senha123@localhost:3306/meu_banco_flask')
    SQLALCHEMY_TRACK_MODIFICATIONS = False
