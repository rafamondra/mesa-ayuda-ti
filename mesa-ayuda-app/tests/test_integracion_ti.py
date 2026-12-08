"""Pruebas de INTEGRACIÓN de la Fase 3: consola del Jefe de TI."""
import pytest

from app.db import consultar_todos, consultar_uno, ejecutar
from ayudas import datos_ticket, iniciar_sesion


def nuevo_ticket(app, client, correo="usuario@escuela.test", **cambios):
    """Crea un ticket como solicitante y regresa su id (cierra la sesión)."""
    iniciar_sesion(client, correo)
    client.post("/tickets/nuevo", data=datos_ticket(**cambios), content_type="multipart/form-data")
    client.post("/logout")
    with app.app_context():
        return consultar_uno("SELECT MAX(id_ticket) AS id FROM tickets")["id"]


def bd(app, consulta, parametros=()):
    with app.app_context():
        if consulta.lstrip().upper().startswith("SELECT"):
            return consultar_todos(consulta, parametros)
        return ejecutar(consulta, parametros)


@pytest.fixture
def restaurar_tecnicos(app):
    antes = bd(app, "SELECT id_usuario, disponible FROM tecnicos")
    yield
    for t in antes:
        bd(app, "UPDATE tecnicos SET disponible = %s WHERE id_usuario = %s",
           (t["disponible"], t["id_usuario"]))


@pytest.mark.parametrize("correo, codigo", [
    ("jefe.ti@escuela.test", 200), ("lider.redes@escuela.test", 200),
    ("tecnico@escuela.test", 403), ("usuario@escuela.test", 403), ("directora@escuela.test", 403),
])
def test_ci25_solo_jefe_ti_y_lideres_entran_a_la_consola(client, correo, codigo):
    iniciar_sesion(client, correo)
    assert client.get("/ti").status_code == codigo
    assert client.get("/ti/tecnicos").status_code == codigo


def test_ci26_ticket_nuevo_aparece_por_aprobar(app, client, limpiar_tickets):
    id_ticket = nuevo_ticket(app, client, titulo="Proyector del aula 3 no enciende")
    iniciar_sesion(client, "jefe.ti@escuela.test")
    for vista in ("bandeja", "por_aprobar"):
        html = client.get(f"/ti?vista={vista}").get_data(as_text=True)
        assert f'data-id="{id_ticket}"' in html and "Proyector del aula 3 no enciende" in html


def test_ci27_pagina_de_asignacion_sugiere_especialista(app, client, limpiar_tickets):
    id_ticket = nuevo_ticket(app, client, id_categoria="1")  # Redes
    iniciar_sesion(client, "jefe.ti@escuela.test")
    html = client.get(f"/ti/tickets/{id_ticket}/asignar").get_data(as_text=True)
    # Carlos Ruiz (id 2) es el especialista en Redes del SQL de ejemplo
    primera = html.index('class="sugerencia')
    assert 'data-id="2"' in html[primera:primera + 120]
    assert "Recomendado" in html


def test_ci28_aprobar_y_asignar_actualiza_todo(app, client, limpiar_tickets):
    id_ticket = nuevo_ticket(app, client)
    iniciar_sesion(client, "jefe.ti@escuela.test")
    r = client.post(f"/ti/tickets/{id_ticket}/asignar",
                    data={"id_tecnico": "3", "prioridad": "alta", "comentario": "Llevar tóner"})
    assert r.status_code == 302
    t = bd(app, "SELECT * FROM tickets WHERE id_ticket = %s", (id_ticket,))[0]
    assert t["id_tecnico_asignado"] == 3 and t["id_usuario_que_aprobo"] == 1
    assert t["estado"] == "en_proceso" and t["prioridad"] == "alta"
    assert t["fecha_asignacion"] is not None
    historial = bd(app, "SELECT * FROM historial_tickets WHERE id_ticket = %s ORDER BY id_historial", (id_ticket,))
    assert historial[-1]["estado_nuevo"] == "en_proceso"
    assert "Aprobado por Laura Méndez" in historial[-1]["comentario"]
    assert "Prioridad ajustada a Alta" in historial[-1]["comentario"]
    assert "Llevar tóner" in historial[-1]["comentario"]


def test_ci29_asignar_notifica_al_tecnico_y_al_usuario(app, client, limpiar_tickets):
    id_ticket = nuevo_ticket(app, client)
    iniciar_sesion(client, "jefe.ti@escuela.test")
    client.post(f"/ti/tickets/{id_ticket}/asignar", data={"id_tecnico": "3", "prioridad": "media"})
    notas = bd(app, "SELECT id_usuario, tipo_notificacion FROM notificaciones WHERE id_ticket = %s", (id_ticket,))
    assert {(n["id_usuario"], n["tipo_notificacion"]) for n in notas} == {(3, "asignacion"), (6, "cambio_estado")}


def test_ci30_solicitante_ve_quien_lo_atiende(app, client, limpiar_tickets):
    id_ticket = nuevo_ticket(app, client)
    iniciar_sesion(client, "jefe.ti@escuela.test")
    client.post(f"/ti/tickets/{id_ticket}/asignar", data={"id_tecnico": "3", "prioridad": "media"})
    client.post("/logout")
    iniciar_sesion(client, "usuario@escuela.test")
    html = client.get(f"/tickets/{id_ticket}").get_data(as_text=True)
    assert "En proceso (actual)" in html and "Ana Torres" in html


@pytest.mark.parametrize("datos", [
    {"id_tecnico": "", "prioridad": "media"},      # sin técnico
    {"id_tecnico": "6", "prioridad": "media"},     # Jorge no es técnico
    {"id_tecnico": "3", "prioridad": "urgente"},   # prioridad inexistente
])
def test_ci31_asignacion_invalida_no_cambia_nada(app, client, limpiar_tickets, datos):
    id_ticket = nuevo_ticket(app, client)
    iniciar_sesion(client, "jefe.ti@escuela.test")
    r = client.post(f"/ti/tickets/{id_ticket}/asignar", data=datos)
    assert r.status_code == 200 and "Elige un técnico de la lista" in r.get_data(as_text=True)
    t = bd(app, "SELECT estado, id_tecnico_asignado FROM tickets WHERE id_ticket = %s", (id_ticket,))[0]
    assert t["estado"] == "en_espera" and t["id_tecnico_asignado"] is None


def test_ci32_reasignar_conserva_el_estado(app, client, limpiar_tickets):
    id_ticket = nuevo_ticket(app, client)
    iniciar_sesion(client, "jefe.ti@escuela.test")
    client.post(f"/ti/tickets/{id_ticket}/asignar", data={"id_tecnico": "3", "prioridad": "media"})
    bd(app, "UPDATE tickets SET estado = 'en_taller' WHERE id_ticket = %s", (id_ticket,))
    client.post(f"/ti/tickets/{id_ticket}/asignar", data={"id_tecnico": "4", "prioridad": "media"})
    t = bd(app, "SELECT estado, id_tecnico_asignado FROM tickets WHERE id_ticket = %s", (id_ticket,))[0]
    assert t["estado"] == "en_taller" and t["id_tecnico_asignado"] == 4
    ultimo = bd(app, "SELECT comentario FROM historial_tickets WHERE id_ticket = %s ORDER BY id_historial DESC LIMIT 1", (id_ticket,))[0]
    assert ultimo["comentario"].startswith("Reasignado")


def test_ci33_ticket_resuelto_no_se_reasigna(app, client, limpiar_tickets):
    id_ticket = nuevo_ticket(app, client)
    bd(app, "UPDATE tickets SET estado = 'resuelto' WHERE id_ticket = %s", (id_ticket,))
    iniciar_sesion(client, "jefe.ti@escuela.test")
    r = client.post(f"/ti/tickets/{id_ticket}/asignar", data={"id_tecnico": "3", "prioridad": "media"})
    assert r.status_code == 302 and r.headers["Location"] == f"/tickets/{id_ticket}"
    assert bd(app, "SELECT id_tecnico_asignado FROM tickets WHERE id_ticket = %s", (id_ticket,))[0]["id_tecnico_asignado"] is None


def test_ci34_ticket_viejo_aparece_en_rezago(app, client, limpiar_tickets):
    id_ticket = nuevo_ticket(app, client, prioridad="alta")  # alta: 2 días permitidos
    bd(app, "UPDATE tickets SET fecha_ultima_actualizacion = NOW() - INTERVAL 3 DAY WHERE id_ticket = %s", (id_ticket,))
    iniciar_sesion(client, "jefe.ti@escuela.test")
    html = client.get("/ti?vista=rezago").get_data(as_text=True)
    assert f'data-id="{id_ticket}"' in html and "Rezago · 3 días" in html
    assert 'id="avisoRezago"' in client.get("/ti").get_data(as_text=True)


def test_ci35_ticket_reciente_no_esta_en_rezago(app, client, limpiar_tickets):
    id_ticket = nuevo_ticket(app, client, prioridad="baja")  # baja: 5 días permitidos
    bd(app, "UPDATE tickets SET fecha_ultima_actualizacion = NOW() - INTERVAL 4 DAY WHERE id_ticket = %s", (id_ticket,))
    iniciar_sesion(client, "jefe.ti@escuela.test")
    assert f'data-id="{id_ticket}"' not in client.get("/ti?vista=rezago").get_data(as_text=True)


def test_ci36_recordatorios_de_rezago_balanceados(app, client, limpiar_tickets):
    sin_tecnico = nuevo_ticket(app, client, prioridad="critica")
    con_tecnico = nuevo_ticket(app, client, prioridad="critica")
    iniciar_sesion(client, "jefe.ti@escuela.test")
    client.post(f"/ti/tickets/{con_tecnico}/asignar", data={"id_tecnico": "3", "prioridad": "critica"})
    bd(app, "UPDATE tickets SET fecha_ultima_actualizacion = NOW() - INTERVAL 2 DAY WHERE id_ticket IN (%s, %s)",
       (sin_tecnico, con_tecnico))
    client.post("/ti/rezago/recordatorios")
    consulta = "SELECT id_usuario FROM notificaciones WHERE id_ticket = %s AND tipo_notificacion = 'rezago'"
    assert [n["id_usuario"] for n in bd(app, consulta, (con_tecnico,))] == [3]  # va al técnico
    assert [n["id_usuario"] for n in bd(app, consulta, (sin_tecnico,))] == [1]  # sin técnico: al Jefe de TI
    # Mismo día, segundo clic: no se repite el aviso (evita saturar al equipo)
    client.post("/ti/rezago/recordatorios")
    assert len(bd(app, consulta, (con_tecnico,))) == 1
    assert len(bd(app, consulta, (sin_tecnico,))) == 1


def test_ci37_cambiar_disponibilidad_de_tecnico(app, client, restaurar_tecnicos):
    iniciar_sesion(client, "jefe.ti@escuela.test")
    antes = bd(app, "SELECT disponible FROM tecnicos WHERE id_usuario = 3")[0]["disponible"]
    r = client.post("/ti/tecnicos/3/disponibilidad")
    assert r.status_code == 302
    assert bd(app, "SELECT disponible FROM tecnicos WHERE id_usuario = 3")[0]["disponible"] != antes
    assert "Ana Torres" in client.get("/ti/tecnicos").get_data(as_text=True)


def test_ci38_tecnico_no_disponible_baja_en_sugerencias(app, client, limpiar_tickets, restaurar_tecnicos):
    id_ticket = nuevo_ticket(app, client, id_categoria="2")  # Impresoras: especialista Ana (3)
    bd(app, "UPDATE tecnicos SET disponible = FALSE WHERE id_usuario = 3")
    iniciar_sesion(client, "jefe.ti@escuela.test")
    html = client.get(f"/ti/tickets/{id_ticket}/asignar").get_data(as_text=True)
    assert "No disponible" in html
    assert html.index('data-id="3"') > html.index('class="sugerencia')  # sigue en la lista
