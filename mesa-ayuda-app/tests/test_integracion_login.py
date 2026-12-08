"""Pruebas de INTEGRACIÓN: Flask + base de datos MySQL trabajando juntas.

Requieren la base mesa_ayuda con los datos de ejemplo.
"""
import pytest

from app.db import get_db
from ayudas import USUARIOS_DEMO, iniciar_sesion


def test_ci01_pagina_de_login_carga(client):
    r = client.get("/login")
    assert r.status_code == 200
    assert "Iniciar sesión" in r.get_data(as_text=True)


@pytest.mark.parametrize("correo, ruta", USUARIOS_DEMO.items())
def test_ci02_login_valido_redirige_segun_rol(client, correo, ruta):
    r = iniciar_sesion(client, correo)
    assert r.status_code == 302
    assert r.headers["Location"] == ruta
    # Y la pantalla de destino sí abre con la sesión iniciada
    assert client.get(ruta).status_code == 200


def test_ci02b_acentos_se_muestran_bien(client):
    """Detecta el error de codificación (MÃ©ndez en vez de Méndez)."""
    iniciar_sesion(client, "jefe.ti@escuela.test")
    html = client.get("/ti").get_data(as_text=True)
    assert "Laura Méndez" in html
    assert "Tecnologías de la Información" in html


def test_ci03_correo_en_mayusculas_tambien_entra(client):
    r = iniciar_sesion(client, "  USUARIO@Escuela.TEST ")
    assert r.headers["Location"] == "/solicitante"


def test_ci04_contrasena_incorrecta(client):
    r = iniciar_sesion(client, "usuario@escuela.test", "contrasena_mala")
    assert r.status_code == 401
    assert "Credenciales incorrectas" in r.get_data(as_text=True)


def test_ci05_correo_inexistente_da_el_mismo_mensaje(client):
    r = iniciar_sesion(client, "no_existo@mail.com", "lo_que_sea")
    assert r.status_code == 401
    assert "Credenciales incorrectas" in r.get_data(as_text=True)


def test_ci06_campos_vacios(client):
    r = client.post("/login", data={"correo": "", "contrasena": ""})
    assert r.status_code == 400
    assert "Escribe tu correo y tu contraseña" in r.get_data(as_text=True)


def test_ci07_usuario_inactivo_no_puede_entrar(app, client):
    with app.app_context():
        cur = get_db().cursor()
        cur.execute("UPDATE usuarios SET activo = FALSE WHERE correo = 'usuario@escuela.test'")
    try:
        r = iniciar_sesion(client, "usuario@escuela.test")
        assert r.status_code == 401
    finally:
        with app.app_context():
            cur = get_db().cursor()
            cur.execute("UPDATE usuarios SET activo = TRUE WHERE correo = 'usuario@escuela.test'")


@pytest.mark.parametrize("ruta", ["/", "/solicitante", "/ti", "/tecnico", "/directivo"])
def test_ci08_sin_sesion_redirige_al_login(client, ruta):
    r = client.get(ruta)
    assert r.status_code == 302
    assert r.headers["Location"] == "/login"


def test_ci09_solicitante_no_puede_abrir_la_consola_de_ti(client):
    iniciar_sesion(client, "usuario@escuela.test")
    assert client.get("/ti").status_code == 403


def test_ci10_cerrar_sesion(client):
    iniciar_sesion(client, "jefe.ti@escuela.test")
    r = client.post("/logout")
    assert r.headers["Location"] == "/login"
    assert client.get("/ti").status_code == 302  # ya no hay sesión
