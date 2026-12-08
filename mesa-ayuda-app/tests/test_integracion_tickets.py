"""Pruebas de INTEGRACIÓN de la Fase 2: crear tickets y darles seguimiento.

Cada prueba borra al final los tickets que creó (fixture limpiar_tickets).
"""
import io

import pytest

from app.db import consultar_todos, consultar_uno
from ayudas import datos_ticket, iniciar_sesion

# 1x1 píxel PNG válido
PNG = bytes.fromhex(
    "89504e470d0a1a0a0000000d4948445200000001000000010806000000"
    "1f15c4890000000d49444154789c63f8cfc0f01f0005000201a5f5e0b0"
    "0000000049454e44ae426082")


def crear_ticket(client, **cambios):
    return client.post("/tickets/nuevo", data=datos_ticket(**cambios),
                       content_type="multipart/form-data")


def ultimo_ticket(app):
    with app.app_context():
        return consultar_uno("SELECT * FROM tickets ORDER BY id_ticket DESC LIMIT 1")


def test_ci11_formulario_de_reporte_carga(client):
    iniciar_sesion(client, "usuario@escuela.test")
    html = client.get("/tickets/nuevo").get_data(as_text=True)
    assert "Nuevo reporte de falla técnica" in html
    # Las 4 categorías del SQL aparecen como opciones
    for categoria in ("Redes", "Impresoras", "Software", "Hardware"):
        assert categoria in html
    # Datos obligatorios del solicitante: nombre, área y edificio
    assert "Jorge Luna" in html and "Control Escolar" in html and "Edificio B" in html


def test_ci12_crear_ticket_guarda_todo_en_la_bd(app, client, limpiar_tickets):
    iniciar_sesion(client, "usuario@escuela.test")
    r = crear_ticket(client, prioridad="alta", id_equipo="2")
    assert r.status_code == 302
    t = ultimo_ticket(app)
    assert t["id_ticket"] > limpiar_tickets
    assert r.headers["Location"] == f"/tickets/{t['id_ticket']}"
    assert t["titulo"] == "La impresora no imprime"
    assert t["id_usuario_afectado"] == 6 and t["id_usuario_que_reporta"] == 6
    assert t["id_area"] == 2 and t["edificio"] == "Edificio B"
    assert t["prioridad"] == "alta" and t["id_equipo"] == 2
    assert t["estado"] == "en_espera" and t["canal_recepcion"] == "portal_web"
    assert t["id_tecnico_asignado"] is None


def test_ci13_crear_ticket_registra_historial(app, client, limpiar_tickets):
    iniciar_sesion(client, "usuario@escuela.test")
    crear_ticket(client)
    t = ultimo_ticket(app)
    with app.app_context():
        historial = consultar_todos(
            "SELECT * FROM historial_tickets WHERE id_ticket = %s", (t["id_ticket"],))
    assert len(historial) == 1
    assert historial[0]["estado_nuevo"] == "en_espera"
    assert historial[0]["id_usuario"] == 6


def test_ci14_ticket_con_foto(app, client, limpiar_tickets):
    iniciar_sesion(client, "usuario@escuela.test")
    datos = datos_ticket()
    datos["foto"] = (io.BytesIO(PNG), "pantalla_error.png")
    client.post("/tickets/nuevo", data=datos, content_type="multipart/form-data")
    t = ultimo_ticket(app)
    with app.app_context():
        evidencia = consultar_uno("SELECT * FROM evidencias WHERE id_ticket = %s", (t["id_ticket"],))
    assert evidencia is not None
    # Se guarda con nombre aleatorio, nunca con el nombre original
    assert evidencia["ruta_archivo"].startswith("evidencias/")
    assert "pantalla_error" not in evidencia["ruta_archivo"]
    # La foto se puede descargar desde el detalle
    foto = client.get(f"/tickets/evidencia/{evidencia['id_evidencia']}")
    assert foto.status_code == 200 and foto.data == PNG


def test_ci15_foto_con_extension_peligrosa_se_rechaza(app, client, limpiar_tickets):
    iniciar_sesion(client, "usuario@escuela.test")
    datos = datos_ticket()
    datos["foto"] = (io.BytesIO(b"MZ..."), "programa.exe")
    r = client.post("/tickets/nuevo", data=datos, content_type="multipart/form-data")
    assert r.status_code == 400
    assert "La foto debe ser JPG, PNG, WEBP o GIF" in r.get_data(as_text=True)
    assert ultimo_ticket(app)["id_ticket"] == limpiar_tickets  # no se creó nada


def test_ci16_formulario_incompleto_no_crea_ticket(app, client, limpiar_tickets):
    iniciar_sesion(client, "usuario@escuela.test")
    r = crear_ticket(client, titulo="", id_categoria="", descripcion="")
    html = r.get_data(as_text=True)
    assert r.status_code == 400
    assert "Revisa los campos marcados en rojo" in html
    assert "Elige el tipo de falla" in html
    assert ultimo_ticket(app)["id_ticket"] == limpiar_tickets


def test_ci17_jefe_de_area_reporta_por_terceros(app, client, limpiar_tickets):
    iniciar_sesion(client, "jefa.escolar@escuela.test")  # Patricia, jefa de Control Escolar
    assert "Reporte por terceros" in client.get("/tickets/nuevo").get_data(as_text=True)
    crear_ticket(client, por_terceros="1", id_afectado="6")  # a nombre de Jorge Luna
    t = ultimo_ticket(app)
    assert t["id_usuario_que_reporta"] == 5 and t["id_usuario_afectado"] == 6
    # El afectado ve el ticket en "Mis tickets" aunque no lo haya levantado él
    client.post("/logout")
    iniciar_sesion(client, "usuario@escuela.test")
    assert f"TI-{t['id_ticket']:04d}" in client.get("/tickets/mis-tickets").get_data(as_text=True)


def test_ci18_solicitante_no_puede_reportar_por_terceros(app, client, limpiar_tickets):
    iniciar_sesion(client, "usuario@escuela.test")
    assert "Reporte por terceros" not in client.get("/tickets/nuevo").get_data(as_text=True)
    r = crear_ticket(client, por_terceros="1", id_afectado="5")
    assert r.status_code == 400
    assert ultimo_ticket(app)["id_ticket"] == limpiar_tickets


def test_ci19_mis_tickets_y_pantalla_de_inicio(app, client, limpiar_tickets):
    iniciar_sesion(client, "usuario@escuela.test")
    crear_ticket(client, titulo="Monitor parpadea sin parar")
    for ruta in ("/tickets/mis-tickets", "/solicitante"):
        assert "Monitor parpadea sin parar" in client.get(ruta).get_data(as_text=True)


def test_ci20_detalle_muestra_seguimiento(app, client, limpiar_tickets):
    iniciar_sesion(client, "usuario@escuela.test")
    crear_ticket(client)
    t = ultimo_ticket(app)
    html = client.get(f"/tickets/{t['id_ticket']}").get_data(as_text=True)
    assert f"#TI-{t['id_ticket']:04d}" in html
    assert 'data-situacion="actual"' in html and "En espera (actual)" in html
    assert "Pendiente de asignar" in html


@pytest.mark.parametrize("correo, codigo", [
    ("tecnico@escuela.test", 200),     # personal de TI sí
    ("directora@escuela.test", 200),   # directivo sí
    ("jefa.escolar@escuela.test", 403),  # otra persona que no participó: no
])
def test_ci21_permisos_para_ver_un_ticket_ajeno(app, client, limpiar_tickets, correo, codigo):
    iniciar_sesion(client, "usuario@escuela.test")
    crear_ticket(client)
    t = ultimo_ticket(app)
    client.post("/logout")
    iniciar_sesion(client, correo)
    assert client.get(f"/tickets/{t['id_ticket']}").status_code == codigo


def test_ci22_foto_ajena_no_se_puede_descargar(app, client, limpiar_tickets):
    iniciar_sesion(client, "usuario@escuela.test")
    datos = datos_ticket()
    datos["foto"] = (io.BytesIO(PNG), "foto.png")
    client.post("/tickets/nuevo", data=datos, content_type="multipart/form-data")
    with app.app_context():
        ev = consultar_uno("SELECT id_evidencia FROM evidencias ORDER BY id_evidencia DESC LIMIT 1")
    client.post("/logout")
    iniciar_sesion(client, "jefa.escolar@escuela.test")
    assert client.get(f"/tickets/evidencia/{ev['id_evidencia']}").status_code == 403


def test_ci23_ticket_inexistente(client):
    iniciar_sesion(client, "usuario@escuela.test")
    assert client.get("/tickets/999999").status_code == 404


@pytest.mark.parametrize("correo", ["tecnico@escuela.test", "jefe.ti@escuela.test", "directora@escuela.test"])
def test_ci24_personal_no_solicitante_no_ve_el_formulario(client, correo):
    iniciar_sesion(client, correo)
    assert client.get("/tickets/nuevo").status_code == 403
