"""Pruebas de INTEGRACIÓN de la Fase 5: autoayuda, notificaciones y WhatsApp simulado."""
import io
from urllib.parse import parse_qs, urlparse

import pytest

from app.db import consultar_todos, ejecutar
from ayudas import datos_ticket, iniciar_sesion


def bd(app, consulta, parametros=()):
    with app.app_context():
        if consulta.lstrip().upper().startswith("SELECT"):
            return consultar_todos(consulta, parametros)
        return ejecutar(consulta, parametros)


def ultimo_ticket(app):
    return bd(app, "SELECT * FROM tickets ORDER BY id_ticket DESC LIMIT 1")[0]


def ticket_asignado(app, client):
    """Arrange: Jorge (6) reporta y Laura (Jefa de TI) lo asigna a Ana (3)."""
    iniciar_sesion(client, "usuario@escuela.test")
    client.post("/tickets/nuevo", data=datos_ticket(), content_type="multipart/form-data")
    client.post("/logout")
    id_ticket = ultimo_ticket(app)["id_ticket"]
    iniciar_sesion(client, "jefe.ti@escuela.test")
    client.post(f"/ti/tickets/{id_ticket}/asignar", data={"id_tecnico": "3", "prioridad": "media"})
    client.post("/logout")
    return id_ticket


# ---------------------------- Autoayuda ----------------------------------
def test_ci51_solicitante_ve_guias_pero_no_articulos_internos(client):
    iniciar_sesion(client, "usuario@escuela.test")
    html = client.get("/autoayuda").get_data(as_text=True)
    assert "No tengo internet" in html                 # artículo 1: autoayuda
    assert "Atasco falso en impresora" not in html     # artículo 2: interno
    assert client.get("/autoayuda/2").status_code == 404
    guia = client.get("/autoayuda/1").get_data(as_text=True)
    assert 'id="paso1"' in guia and 'id="paso2"' in guia and "Reinicia tu computadora." in guia


def test_ci52_buscar_y_filtrar_guias(client):
    iniciar_sesion(client, "usuario@escuela.test")
    assert 'id="guia1"' in client.get("/autoayuda?q=cable").get_data(as_text=True)    # busca en los pasos
    assert 'id="sinGuias"' in client.get("/autoayuda?q=zzzxyz").get_data(as_text=True)
    assert 'id="guia1"' not in client.get("/autoayuda?categoria=2").get_data(as_text=True)


def test_ci53_guia_que_no_funciono_precarga_el_reporte(app, client, limpiar_tickets):
    iniciar_sesion(client, "usuario@escuela.test")
    r = client.post("/autoayuda/1/resultado", data={"resuelto": "no"})
    destino = urlparse(r.headers["Location"])
    assert r.status_code == 302 and destino.path == "/tickets/nuevo"
    assert parse_qs(destino.query) == {"categoria": ["1"], "titulo": ["No tengo internet"]}
    html = client.get(r.headers["Location"]).get_data(as_text=True)
    assert 'value="No tengo internet"' in html
    assert 'value="1" id="cat1" checked' in " ".join(html.split())
    assert ultimo_ticket(app)["id_ticket"] == limpiar_tickets   # todavía no se crea ningún ticket


def test_ci54_guia_que_si_funciono_no_crea_ticket(app, client, limpiar_tickets):
    iniciar_sesion(client, "usuario@escuela.test")
    r = client.post("/autoayuda/1/resultado", data={"resuelto": "si"}, follow_redirects=True)
    assert "Te ahorraste un ticket" in r.get_data(as_text=True)
    assert ultimo_ticket(app)["id_ticket"] == limpiar_tickets


def test_ci55_tecnico_publica_guia_con_imagen(app, client, limpiar_articulos):
    iniciar_sesion(client, "tecnico@escuela.test")
    r = client.post("/autoayuda/nueva", content_type="multipart/form-data", data={
        "titulo": "La impresora no imprime", "id_categoria": "2",
        "pasos": "Revisa que esté encendida.\nApágala y préndela.\nImprime de nuevo.",
        "imagen": (io.BytesIO(b"\x89PNG\r\n\x1a\nfalso"), "impresora.png")})
    assert r.status_code == 302
    articulo = bd(app, "SELECT * FROM articulos_conocimiento ORDER BY id_articulo DESC LIMIT 1")[0]
    assert articulo["tipo_articulo"] == "autoayuda" and articulo["id_usuario_autor"] == 3
    pasos = bd(app, "SELECT * FROM pasos_articulo WHERE id_articulo = %s ORDER BY numero_paso",
               (articulo["id_articulo"],))
    assert [p["instruccion"] for p in pasos][1] == "Apágala y préndela."
    assert pasos[0]["ruta_imagen"].startswith("guias/") and pasos[1]["ruta_imagen"] is None
    client.post("/logout")
    iniciar_sesion(client, "usuario@escuela.test")  # el solicitante ya la ve, con su imagen
    assert client.get(f"/autoayuda/imagen/{articulo['id_articulo']}/1").status_code == 200


@pytest.mark.parametrize("cambios, campo", [
    ({"titulo": ""}, "titulo"),
    ({"id_categoria": "99"}, "id_categoria"),
    ({"pasos": ""}, "pasos"),
    ({"pasos": "\n".join(f"Paso {n}" for n in range(9))}, "pasos"),
])
def test_ci56_guia_invalida_no_se_publica(app, client, limpiar_articulos, cambios, campo):
    iniciar_sesion(client, "tecnico@escuela.test")
    datos = {"titulo": "Sin sonido", "id_categoria": "4", "pasos": "Sube el volumen."}
    datos.update(cambios)
    r = client.post("/autoayuda/nueva", data=datos)
    assert r.status_code == 400 and f'id="error-{campo}"' in r.get_data(as_text=True)
    assert bd(app, "SELECT COUNT(*) AS n FROM articulos_conocimiento")[0]["n"] == limpiar_articulos


def test_ci57_solicitante_no_puede_publicar_guias(client):
    iniciar_sesion(client, "usuario@escuela.test")
    assert client.get("/autoayuda/nueva").status_code == 403


# ------------------------- Notificaciones --------------------------------
def test_ci58_campana_y_centro_de_notificaciones(app, client, limpiar_tickets):
    id_ticket = ticket_asignado(app, client)
    iniciar_sesion(client, "usuario@escuela.test")
    html = client.get("/solicitante").get_data(as_text=True)
    assert 'id="contadorAvisos">1<' in html
    lista = client.get("/notificaciones").get_data(as_text=True)
    assert 'data-leida="0"' in lista and f"#TI-{id_ticket:04d}" in lista


def test_ci59_abrir_notificacion_la_marca_leida_y_lleva_al_ticket(app, client, limpiar_tickets):
    id_ticket = ticket_asignado(app, client)
    nota = bd(app, "SELECT id_notificacion FROM notificaciones WHERE id_usuario = 6 AND id_ticket = %s",
              (id_ticket,))[0]["id_notificacion"]
    iniciar_sesion(client, "usuario@escuela.test")
    r = client.post(f"/notificaciones/{nota}/abrir")
    assert r.status_code == 302 and r.headers["Location"].endswith(f"/tickets/{id_ticket}")
    assert bd(app, "SELECT leida FROM notificaciones WHERE id_notificacion = %s", (nota,))[0]["leida"] == 1
    assert 'id="contadorAvisos"' not in client.get("/solicitante").get_data(as_text=True)


def test_ci60_tecnico_abre_aviso_de_asignacion_en_su_vista(app, client, limpiar_tickets):
    id_ticket = ticket_asignado(app, client)
    nota = bd(app, "SELECT id_notificacion FROM notificaciones WHERE id_usuario = 3 AND id_ticket = %s",
              (id_ticket,))[0]["id_notificacion"]
    iniciar_sesion(client, "tecnico@escuela.test")
    r = client.post(f"/notificaciones/{nota}/abrir")
    assert r.headers["Location"].endswith(f"/tecnico/tickets/{id_ticket}")


def test_ci61_nadie_abre_avisos_de_otra_persona(app, client, limpiar_tickets):
    id_ticket = ticket_asignado(app, client)
    nota = bd(app, "SELECT id_notificacion FROM notificaciones WHERE id_usuario = 6 AND id_ticket = %s",
              (id_ticket,))[0]["id_notificacion"]
    iniciar_sesion(client, "jefa.escolar@escuela.test")
    assert client.post(f"/notificaciones/{nota}/abrir").status_code == 404
    assert bd(app, "SELECT leida FROM notificaciones WHERE id_notificacion = %s", (nota,))[0]["leida"] == 0


def test_ci62_marcar_todas_como_leidas(app, client, limpiar_tickets):
    ticket_asignado(app, client)
    ticket_asignado(app, client)
    iniciar_sesion(client, "usuario@escuela.test")
    client.post("/notificaciones/leer-todas")
    assert bd(app, "SELECT COUNT(*) AS n FROM notificaciones WHERE id_usuario = 6 AND leida = FALSE")[0]["n"] == 0
    assert bd(app, "SELECT COUNT(*) AS n FROM notificaciones WHERE id_usuario = 3 AND leida = FALSE")[0]["n"] >= 2


# ------------------------- WhatsApp simulado -----------------------------
def test_ci63_mensaje_de_whatsapp_crea_ticket_automatico(app, client, limpiar_tickets):
    iniciar_sesion(client, "jefe.ti@escuela.test")
    r = client.post("/whatsapp", content_type="multipart/form-data", data={
        "telefono": "+52 55 0000 0006", "mensaje": "Mi computadora no tiene internet desde la mañana",
        "foto": (io.BytesIO(b"\x89PNG\r\n\x1a\nfalso"), "pantalla.png")})
    ticket = ultimo_ticket(app)
    assert ticket["id_ticket"] == limpiar_tickets + 1
    assert (ticket["canal_recepcion"], ticket["id_usuario_afectado"], ticket["id_categoria"],
            ticket["estado"], ticket["edificio"]) == ("whatsapp", 6, 1, "en_espera", "Edificio B")
    assert f"TI-{ticket['id_ticket']:04d}" in r.get_data(as_text=True)
    assert "WhatsApp" in bd(app, "SELECT comentario FROM historial_tickets WHERE id_ticket = %s",
                            (ticket["id_ticket"],))[0]["comentario"]
    assert len(bd(app, "SELECT * FROM evidencias WHERE id_ticket = %s", (ticket["id_ticket"],))) == 1


@pytest.mark.parametrize("telefono, mensaje, texto", [
    ("5599999999", "Mi computadora no tiene internet", "no está registrado"),
    ("5500000006", "ayuda", "más de detalle"),
])
def test_ci64_whatsapp_rechaza_numero_desconocido_o_mensaje_corto(app, client, limpiar_tickets,
                                                                  telefono, mensaje, texto):
    iniciar_sesion(client, "jefe.ti@escuela.test")
    r = client.post("/whatsapp", data={"telefono": telefono, "mensaje": mensaje})
    assert texto in r.get_data(as_text=True)
    assert ultimo_ticket(app)["id_ticket"] == limpiar_tickets


@pytest.mark.parametrize("correo", ["usuario@escuela.test", "tecnico@escuela.test", "directora@escuela.test"])
def test_ci65_solo_ti_usa_el_simulador(client, correo):
    iniciar_sesion(client, correo)
    assert client.get("/whatsapp").status_code == 403
