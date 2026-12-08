"""Pruebas de INTEGRACIÓN de la Fase 4: el técnico atiende y cierra tickets."""
import pytest

from app.db import consultar_todos, consultar_uno, ejecutar
from ayudas import datos_ticket, iniciar_sesion


def bd(app, consulta, parametros=()):
    with app.app_context():
        if consulta.lstrip().upper().startswith("SELECT"):
            return consultar_todos(consulta, parametros)
        return ejecutar(consulta, parametros)


def ticket_asignado(app, client, id_tecnico=3, **cambios):
    """Arrange: Jorge reporta y Laura (Jefa de TI) lo asigna. Regresa el id."""
    iniciar_sesion(client, "usuario@escuela.test")
    client.post("/tickets/nuevo", data=datos_ticket(**cambios), content_type="multipart/form-data")
    client.post("/logout")
    with app.app_context():
        id_ticket = consultar_uno("SELECT MAX(id_ticket) AS id FROM tickets")["id"]
    iniciar_sesion(client, "jefe.ti@escuela.test")
    client.post(f"/ti/tickets/{id_ticket}/asignar", data={"id_tecnico": str(id_tecnico), "prioridad": "media"})
    client.post("/logout")
    return id_ticket


SOLUCION = "Se limpió el sensor de papel.\nSe cambiaron los rodillos de arrastre.\nSe imprimió una prueba."


def test_ci39_tecnico_ve_sus_asignados(app, client, limpiar_tickets):
    id_ticket = ticket_asignado(app, client, titulo="Impresora de Recursos Humanos falla")
    iniciar_sesion(client, "tecnico@escuela.test")
    html = client.get("/tecnico").get_data(as_text=True)
    assert f'data-id="{id_ticket}"' in html and "Impresora de Recursos Humanos falla" in html


def test_ci40_otro_tecnico_no_ve_ni_atiende_el_ticket(app, client, limpiar_tickets):
    id_ticket = ticket_asignado(app, client, id_tecnico=3)
    iniciar_sesion(client, "becario@escuela.test")  # Miguel (4) no es el asignado
    assert f'data-id="{id_ticket}"' not in client.get("/tecnico").get_data(as_text=True)
    assert client.get(f"/tecnico/tickets/{id_ticket}").status_code == 403
    assert client.post(f"/tecnico/tickets/{id_ticket}", data={"estado": "en_taller"}).status_code == 403


def test_ci41_llevar_equipo_a_taller(app, client, limpiar_tickets):
    id_ticket = ticket_asignado(app, client)
    iniciar_sesion(client, "tecnico@escuela.test")
    r = client.post(f"/tecnico/tickets/{id_ticket}",
                    data={"estado": "en_taller", "comentario": "Se llevó al taller para cambio de fusor"})
    assert r.status_code == 302
    assert bd(app, "SELECT estado FROM tickets WHERE id_ticket = %s", (id_ticket,))[0]["estado"] == "en_taller"
    ultimo = bd(app, "SELECT * FROM historial_tickets WHERE id_ticket = %s ORDER BY id_historial DESC LIMIT 1", (id_ticket,))[0]
    assert ultimo["estado_nuevo"] == "en_taller" and ultimo["id_usuario"] == 3
    assert "cambio de fusor" in ultimo["comentario"]


def test_ci42_cambio_de_estado_notifica_al_usuario(app, client, limpiar_tickets):
    id_ticket = ticket_asignado(app, client)
    iniciar_sesion(client, "tecnico@escuela.test")
    client.post(f"/tecnico/tickets/{id_ticket}", data={"estado": "en_taller"})
    notas = bd(app, """SELECT mensaje FROM notificaciones WHERE id_ticket = %s AND id_usuario = 6
                       AND tipo_notificacion = 'cambio_estado' ORDER BY id_notificacion DESC""", (id_ticket,))
    assert "taller" in notas[0]["mensaje"]


def test_ci43_resolver_guarda_solucion_y_fecha(app, client, limpiar_tickets, limpiar_articulos):
    id_ticket = ticket_asignado(app, client)
    iniciar_sesion(client, "tecnico@escuela.test")
    client.post(f"/tecnico/tickets/{id_ticket}", data={"estado": "resuelto", "solucion": SOLUCION})
    t = bd(app, "SELECT * FROM tickets WHERE id_ticket = %s", (id_ticket,))[0]
    assert t["estado"] == "resuelto" and t["solucion"] == SOLUCION and t["fecha_resolucion"] is not None


def test_ci44_resolver_sin_solucion_no_cierra(app, client, limpiar_tickets):
    id_ticket = ticket_asignado(app, client)
    iniciar_sesion(client, "tecnico@escuela.test")
    r = client.post(f"/tecnico/tickets/{id_ticket}", data={"estado": "resuelto", "solucion": "listo"})
    assert r.status_code == 400 and "documenta la solución" in r.get_data(as_text=True)
    assert bd(app, "SELECT estado FROM tickets WHERE id_ticket = %s", (id_ticket,))[0]["estado"] == "en_proceso"


def test_ci45_solucion_se_guarda_en_repositorio_interno(app, client, limpiar_tickets, limpiar_articulos):
    id_ticket = ticket_asignado(app, client, titulo="Atasco falso en impresora HP")
    iniciar_sesion(client, "tecnico@escuela.test")
    client.post(f"/tecnico/tickets/{id_ticket}",
                data={"estado": "resuelto", "solucion": SOLUCION, "guardar_repositorio": "1"})
    articulo = bd(app, "SELECT * FROM articulos_conocimiento ORDER BY id_articulo DESC LIMIT 1")[0]
    assert articulo["titulo"] == "Atasco falso en impresora HP"
    assert articulo["tipo_articulo"] == "interno" and articulo["id_categoria"] == 2 and articulo["id_usuario_autor"] == 3
    pasos = bd(app, "SELECT instruccion FROM pasos_articulo WHERE id_articulo = %s ORDER BY numero_paso", (articulo["id_articulo"],))
    assert [p["instruccion"] for p in pasos] == SOLUCION.splitlines()
    html = client.get("/tecnico/repositorio?q=rodillos").get_data(as_text=True)
    assert "Atasco falso en impresora HP" in html


def test_ci46_sin_marcar_la_casilla_no_se_crea_articulo(app, client, limpiar_tickets, limpiar_articulos):
    antes = bd(app, "SELECT COUNT(*) AS n FROM articulos_conocimiento")[0]["n"]
    id_ticket = ticket_asignado(app, client)
    iniciar_sesion(client, "tecnico@escuela.test")
    client.post(f"/tecnico/tickets/{id_ticket}", data={"estado": "resuelto", "solucion": SOLUCION})
    assert bd(app, "SELECT COUNT(*) AS n FROM articulos_conocimiento")[0]["n"] == antes


def test_ci47_ticket_resuelto_ya_no_cambia(app, client, limpiar_tickets, limpiar_articulos):
    id_ticket = ticket_asignado(app, client)
    iniciar_sesion(client, "tecnico@escuela.test")
    client.post(f"/tecnico/tickets/{id_ticket}", data={"estado": "resuelto", "solucion": SOLUCION})
    r = client.post(f"/tecnico/tickets/{id_ticket}", data={"estado": "en_proceso"})
    assert r.status_code == 400
    assert bd(app, "SELECT estado FROM tickets WHERE id_ticket = %s", (id_ticket,))[0]["estado"] == "resuelto"


def test_ci48_solicitante_ve_la_solucion(app, client, limpiar_tickets, limpiar_articulos):
    id_ticket = ticket_asignado(app, client)
    iniciar_sesion(client, "tecnico@escuela.test")
    client.post(f"/tecnico/tickets/{id_ticket}", data={"estado": "resuelto", "solucion": SOLUCION})
    client.post("/logout")
    iniciar_sesion(client, "usuario@escuela.test")
    html = client.get(f"/tickets/{id_ticket}").get_data(as_text=True)
    assert "Se cambiaron los rodillos de arrastre." in html
    assert 'data-estado="resuelto" data-situacion="hecho"' in html


@pytest.mark.parametrize("correo, codigo", [
    ("tecnico@escuela.test", 200), ("jefe.ti@escuela.test", 200), ("lider.redes@escuela.test", 200),
    ("usuario@escuela.test", 403), ("jefa.escolar@escuela.test", 403), ("directora@escuela.test", 403),
])
def test_ci49_repositorio_es_privado_para_ti(client, correo, codigo):
    iniciar_sesion(client, correo)
    assert client.get("/tecnico/repositorio").status_code == codigo


def test_ci50_repositorio_filtra_por_categoria(client):
    iniciar_sesion(client, "tecnico@escuela.test")
    impresoras = client.get("/tecnico/repositorio?categoria=2").get_data(as_text=True)
    redes = client.get("/tecnico/repositorio?categoria=1").get_data(as_text=True)
    # Artículo interno de ejemplo del SQL: "Atasco falso en impresora láser" (Impresoras)
    assert "Atasco falso en impresora láser" in impresoras
    assert "Atasco falso en impresora láser" not in redes
    # Los artículos de autoayuda no son del repositorio interno
    assert "No tengo internet" not in redes
