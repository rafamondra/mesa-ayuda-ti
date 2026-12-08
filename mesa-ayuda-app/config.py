"""Configuración de la aplicación Mesa de Ayuda TI.

Soporta MySQL/MariaDB en producción (servidor institucional o XAMPP) y
respaldo automático en SQLite local para pruebas sin servidor MySQL.
"""
import os


class Config:
    SECRET_KEY = os.environ.get("SECRET_KEY", "cambia-esta-clave-en-produccion")

    # 'auto' intenta MySQL primero y si no hay servidor disponible usa SQLite local.
    # En producción institucional define DB_ENGINE=mysql.
    DB_ENGINE = os.environ.get("DB_ENGINE", "auto").lower()
    DB_HOST = os.environ.get("DB_HOST", "localhost")
    DB_PORT = int(os.environ.get("DB_PORT", "3306"))
    DB_USER = os.environ.get("DB_USER", "root")
    DB_PASSWORD = os.environ.get("DB_PASSWORD", "")
    DB_NAME = os.environ.get("DB_NAME", "mesa_ayuda")

    BASE_DIR = os.path.dirname(os.path.abspath(__file__))
    SQLITE_PATH = os.environ.get(
        "SQLITE_PATH",
        os.path.join(BASE_DIR, "sql", "mesa_ayuda_local.db"),
    )

    UPLOAD_FOLDER = os.environ.get(
        "UPLOAD_FOLDER",
        os.path.join(BASE_DIR, "uploads"),
    )
    MAX_CONTENT_LENGTH = 5 * 1024 * 1024  # 5 MB por petición

    SESSION_COOKIE_HTTPONLY = True
    SESSION_COOKIE_SAMESITE = "Lax"

    # Seguridad adicional (CSRF + Límite de intentos de login)
    CSRF_ENABLED = os.environ.get("CSRF_ENABLED", "1") == "1"
    LOGIN_MAX_INTENTOS = int(os.environ.get("LOGIN_MAX_INTENTOS", "5"))
    LOGIN_VENTANA_SEGUNDOS = int(os.environ.get("LOGIN_VENTANA_SEGUNDOS", "300"))
    WHATSAPP_WEBHOOK_TOKEN = os.environ.get("WHATSAPP_WEBHOOK_TOKEN", "")
    DEMO_LOGIN = os.environ.get("DEMO_LOGIN", "auto")
