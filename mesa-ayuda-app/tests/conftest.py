"""Configuración compartida de pytest.

Las pruebas de integración y de sistema necesitan la base mesa_ayuda cargada
con los datos de ejemplo de mesa_ayuda.sql (contraseña de todos: demo1234).
"""
import os
import sys

import pytest

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app import create_app  # noqa: E402

@pytest.fixture
def app(tmp_path):
    from app.seguridad import limitador_login
    limitador_login.reiniciar_todo()
    # Las fotos de prueba se guardan en una carpeta temporal; en ausencia de MySQL usa SQLite temporal
    return create_app({
        "TESTING": True,
        "UPLOAD_FOLDER": str(tmp_path / "uploads"),
        "SQLITE_PATH": str(tmp_path / "test_mesa.db"),
    })


@pytest.fixture
def limpiar_tickets(app):
    """Borra al final de la prueba los tickets que ésta haya creado,
    para que la base quede igual que antes (y las pruebas se puedan repetir)."""
    from app.db import consultar_uno, ejecutar
    with app.app_context():
        maximo = consultar_uno("SELECT COALESCE(MAX(id_ticket), 0) AS m FROM tickets")["m"]
    yield maximo
    with app.app_context():
        ejecutar("DELETE FROM notificaciones WHERE id_ticket > %s", (maximo,))
        ejecutar("DELETE FROM tickets WHERE id_ticket > %s", (maximo,))
        ejecutar(f"ALTER TABLE tickets AUTO_INCREMENT = {int(maximo) + 1}")


@pytest.fixture
def limpiar_articulos(app):
    """Igual que limpiar_tickets, para guías y artículos del repositorio."""
    from app.db import consultar_uno, ejecutar
    with app.app_context():
        maximo = consultar_uno("SELECT COALESCE(MAX(id_articulo), 0) AS m FROM articulos_conocimiento")["m"]
    yield maximo
    with app.app_context():
        ejecutar("DELETE FROM articulos_conocimiento WHERE id_articulo > %s", (maximo,))
        ejecutar(f"ALTER TABLE articulos_conocimiento AUTO_INCREMENT = {int(maximo) + 1}")


@pytest.fixture
def client(app):
    return app.test_client()
