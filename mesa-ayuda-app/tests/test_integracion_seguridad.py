"""Pruebas de integración de la Fase 7 (versión unificada): DB dual SQLite/MySQL, CSRF, rate limit, API REST y PDF fallback."""
import re
import pytest

from app import create_app
from app.seguridad import limitador_login


@pytest.fixture()
def app_sqlite(tmp_path):
    limitador_login.reiniciar_todo()
    return create_app({
        "TESTING": True,
        "DB_ENGINE": "sqlite",
        "SQLITE_PATH": str(tmp_path / "pro_test.db"),
        "UPLOAD_FOLDER": str(tmp_path / "uploads"),
        "CSRF_ENABLED": True,
        "LOGIN_MAX_INTENTOS": 3,
        "LOGIN_VENTANA_SEGUNDOS": 60,
    })


def _extraer_csrf(html_bytes):
    m = re.search(rb'name="csrf_token"\s+value="([^"]+)"', html_bytes)
    assert m, "No se encontró csrf_token en el formulario"
    return m.group(1).decode("utf-8")


def test_ci077_csrf_bloquea_sin_token_y_acepta_con_token(app_sqlite):
    client = app_sqlite.test_client()
    # Sin token CSRF -> 403
    r_bad = client.post("/login", data={"correo": "usuario@escuela.test", "contrasena": "demo1234"})
    assert r_bad.status_code == 403

    # Con token CSRF válido -> redirige al portal solicitante
    r_get = client.get("/login")
    assert r_get.status_code == 200
    token = _extraer_csrf(r_get.data)
    r_ok = client.post(
        "/login",
        data={"csrf_token": token, "correo": "usuario@escuela.test", "contrasena": "demo1234"},
        follow_redirects=False,
    )
    assert r_ok.status_code == 302
    assert "/solicitante" in r_ok.location


def test_ci078_rate_limit_bloquea_tras_max_intentos(app_sqlite):
    client = app_sqlite.test_client()
    token = _extraer_csrf(client.get("/login").data)
    for _ in range(3):
        r = client.post("/login", data={"csrf_token": token, "correo": "usuario@escuela.test", "contrasena": "mal"})
        assert r.status_code == 401
    r_block = client.post("/login", data={"csrf_token": token, "correo": "usuario@escuela.test", "contrasena": "demo1234"})
    assert r_block.status_code == 429


def test_ci079_api_rest_y_pdf_en_sqlite_local(app_sqlite):
    client = app_sqlite.test_client()
    token = _extraer_csrf(client.get("/login").data)
    client.post("/login", data={"csrf_token": token, "correo": "jefe.ti@escuela.test", "contrasena": "demo1234"})

    salud = client.get("/api/salud").get_json()
    assert salud["estado"] == "ok"
    assert "SQLite" in salud["motor_bd"]

    tickets = client.get("/api/tickets").get_json()
    assert len(tickets) >= 2

    # Crear un ticket en el mes actual para verificar KPIs del dashboard
    client.post(
        "/api/whatsapp/webhook",
        headers={"X-Webhook-Token": ""},
        json={"telefono": "5500000006", "mensaje": "No abre el sistema de control escolar"},
    )
    dash = client.get("/api/dashboard").get_json()
    assert dash["datos"]["kpis"]["recibidos"] >= 2

    pdf_resp = client.get("/directivo/exportar.pdf")
    assert pdf_resp.status_code == 200
    assert pdf_resp.data.startswith(b"%PDF")

    csv_resp = client.get("/directivo/exportar.csv")
    assert csv_resp.status_code == 200
    assert "Folio" in csv_resp.data.decode("utf-8")


def test_ci080_webhook_whatsapp_api_con_token(tmp_path):
    app = create_app({
        "TESTING": True,
        "DB_ENGINE": "sqlite",
        "SQLITE_PATH": str(tmp_path / "wa.db"),
        "UPLOAD_FOLDER": str(tmp_path / "uploads"),
        "WHATSAPP_WEBHOOK_TOKEN": "secreto-wa-123",
    })
    c = app.test_client()
    r_unauth = c.post("/api/whatsapp/webhook", json={"telefono": "5500000006", "mensaje": "Mi impresora no imprime hojas"})
    assert r_unauth.status_code == 403

    r_ok = c.post(
        "/api/whatsapp/webhook",
        headers={"X-Webhook-Token": "secreto-wa-123"},
        json={"telefono": "5500000006", "mensaje": "Mi impresora no imprime hojas"},
    )
    assert r_ok.status_code == 201
    assert r_ok.get_json()["id_ticket"] > 0
