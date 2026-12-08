"""Fixtures compartidas por las pruebas de sistema con Selenium.

La propia prueba levanta el servidor Flask en segundo plano, así que solo
hace falta tener MySQL encendido con la base mesa_ayuda y Google Chrome.

Sin ventana: set HEADLESS=1 (Windows)  o  HEADLESS=1 pytest ... (Mac/Linux)
Con Edge:    set NAVEGADOR=edge
Las capturas de evidencia se guardan en evidencias_pruebas/
"""
import json
import os
import tempfile
import threading

import pytest
from selenium import webdriver
from werkzeug.serving import make_server

from app import create_app
from app.db import consultar_uno, ejecutar

CARPETA_EVIDENCIAS = os.path.join(
    os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))),
    "evidencias_pruebas")


@pytest.fixture(scope="session")
def app_pruebas():
    return create_app({"UPLOAD_FOLDER": tempfile.mkdtemp(prefix="mesa_uploads_")})


@pytest.fixture
def sql(app_pruebas):
    """Permite preparar datos directo en la BD (parte Arrange de una prueba)."""
    def ejecutar_sql(consulta, parametros=()):
        with app_pruebas.app_context():
            if consulta.lstrip().upper().startswith("SELECT"):
                return consultar_uno(consulta, parametros)
            return ejecutar(consulta, parametros)
    return ejecutar_sql


@pytest.fixture(scope="session")
def url_base(app_pruebas):
    """Arrange: arranca la app en http://127.0.0.1:5055 mientras duran las pruebas."""
    app = app_pruebas
    with app.app_context():
        maximo = consultar_uno("SELECT COALESCE(MAX(id_ticket), 0) AS m FROM tickets")["m"]
        max_articulo = consultar_uno("SELECT COALESCE(MAX(id_articulo), 0) AS m FROM articulos_conocimiento")["m"]
    # threaded=True: Chrome abre conexiones de reserva sin mandar nada; con un servidor
    # de un solo hilo, esas conexiones lo bloquean y la prueba se queda esperando.
    servidor = make_server("127.0.0.1", 5055, app, threaded=True)
    hilo = threading.Thread(target=servidor.serve_forever, daemon=True)
    hilo.start()
    yield "http://127.0.0.1:5055"
    servidor.shutdown()
    # Deja la base como estaba: borra los tickets y artículos creados por estas pruebas
    with app.app_context():
        ejecutar("DELETE FROM notificaciones WHERE id_ticket > %s", (maximo,))
        ejecutar("DELETE FROM tickets WHERE id_ticket > %s", (maximo,))
        ejecutar(f"ALTER TABLE tickets AUTO_INCREMENT = {int(maximo) + 1}")
        ejecutar("DELETE FROM articulos_conocimiento WHERE id_articulo > %s", (max_articulo,))
        ejecutar(f"ALTER TABLE articulos_conocimiento AUTO_INCREMENT = {int(max_articulo) + 1}")


@pytest.fixture(autouse=True)
def limpiar_despues_de_cada_prueba(app_pruebas):
    """Borra lo que creó cada prueba (tickets, avisos y artículos) en cuanto termina,
    para que no afecte a las pruebas que corren después."""
    with app_pruebas.app_context():
        max_ticket = consultar_uno("SELECT COALESCE(MAX(id_ticket), 0) AS m FROM tickets")["m"]
        max_articulo = consultar_uno("SELECT COALESCE(MAX(id_articulo), 0) AS m FROM articulos_conocimiento")["m"]
        max_aviso = consultar_uno("SELECT COALESCE(MAX(id_notificacion), 0) AS m FROM notificaciones")["m"]
    yield
    with app_pruebas.app_context():
        ejecutar("DELETE FROM notificaciones WHERE id_notificacion > %s OR id_ticket > %s", (max_aviso, max_ticket))
        ejecutar("DELETE FROM tickets WHERE id_ticket > %s", (max_ticket,))
        ejecutar("DELETE FROM articulos_conocimiento WHERE id_articulo > %s", (max_articulo,))


@pytest.fixture
def driver(request):
    # NAVEGADOR=edge usa Microsoft Edge en lugar de Google Chrome
    usar_edge = os.environ.get("NAVEGADOR", "chrome").lower() == "edge"
    opciones = webdriver.EdgeOptions() if usar_edge else webdriver.ChromeOptions()
    if os.environ.get("HEADLESS"):
        opciones.add_argument("--headless=new")
    if os.environ.get("CHROME_BIN"):
        opciones.binary_location = os.environ["CHROME_BIN"]
    opciones.add_argument("--window-size=1366,900")
    d = webdriver.Edge(options=opciones) if usar_edge else webdriver.Chrome(options=opciones)
    # Guarda la versión del navegador para el reporte de pruebas
    os.makedirs(CARPETA_EVIDENCIAS, exist_ok=True)
    with open(os.path.join(CARPETA_EVIDENCIAS, "navegador.json"), "w", encoding="utf-8") as f:
        json.dump({"navegador": d.capabilities.get("browserName", "chrome"),
                   "version": d.capabilities.get("browserVersion", "")}, f)
    yield d
    # Teardown: guarda evidencia de cada caso y cierra el navegador
    d.save_screenshot(os.path.join(CARPETA_EVIDENCIAS, f"{request.node.name}.png"))
    d.quit()
