"""Pruebas de INTEGRACIÓN de la Fase 6: dashboard directivo y exportación.

Los tickets de prueba se crean en marzo de 2020 para no mezclarse con los datos
de ejemplo ni con los de demostración, y se borran al terminar."""
import csv
import io

import pytest

from app.db import consultar_todos, ejecutar
from ayudas import iniciar_sesion

MARZO = "/directivo?periodo=mes&mes=2020-03"


def bd(app, consulta, parametros=()):
    with app.app_context():
        if consulta.lstrip().upper().startswith("SELECT"):
            return consultar_todos(consulta, parametros)
        return ejecutar(consulta, parametros)


def ticket(app, creado, categoria, area=2, equipo=None, resuelto=None, solucion=None, taller=False,
           titulo="Falla de prueba del dashboard"):
    edificio = {2: "Edificio B", 3: "Edificio C"}[area]
    id_ticket = bd(app, """INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta,
                               id_area, edificio, id_categoria, id_equipo, estado, id_tecnico_asignado,
                               solucion, fecha_creacion, fecha_resolucion, canal_recepcion)
                           VALUES (%s, 'Prueba', 6, 6, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)""",
                   (titulo, area, edificio, categoria, equipo, "resuelto" if resuelto else "en_proceso",
                    3 if resuelto else None, solucion, creado, resuelto,
                    "whatsapp" if categoria == 1 else "portal_web"))
    if taller:
        bd(app, "INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, fecha_cambio) "
                "VALUES (%s, 3, 'en_taller', %s)", (id_ticket, creado))
    return id_ticket


@pytest.fixture
def marzo_2020(app, limpiar_tickets):
    """Arrange: 6 tickets en marzo de 2020 (y 1 en febrero para comparar)."""
    ids = [
        ticket(app, "2020-03-02 09:00", 2, equipo=2, resuelto="2020-03-02 15:00",
               solucion="Se limpió el fusor de la impresora.", taller=True, titulo="Impresora con atasco"),
        ticket(app, "2020-03-05 09:00", 2, equipo=2, resuelto="2020-03-06 09:00", solucion="Se cambió el tóner."),
        ticket(app, "2020-03-10 09:00", 2, equipo=2, resuelto="2020-03-10 12:00", solucion="Se cambiaron rodillos."),
        ticket(app, "2020-03-12 09:00", 2, equipo=2, resuelto="2020-03-12 10:00", solucion="Se reinició la cola."),
        ticket(app, "2020-03-15 09:00", 1, area=3, resuelto="2020-03-15 11:00", solucion="Se cambió el cable."),
        ticket(app, "2020-03-31 23:30", 4, area=3, equipo=3),                       # último minuto del mes
        ticket(app, "2020-02-20 09:00", 1, resuelto="2020-02-21 09:00", solucion="Se cambió el switch."),
    ]
    return ids


def test_ci66_directivo_ve_kpis_del_periodo(client, marzo_2020):
    iniciar_sesion(client, "directora@escuela.test")
    html = " ".join(client.get(MARZO).get_data(as_text=True).split())
    assert 'id="etiquetaPeriodo">Marzo 2020<' in html
    assert 'id="kpiResueltos"> <span class="kpi__titulo">Tickets atendidos (resueltos)</span> <strong class="kpi__valor">5<' in html
    assert '<strong class="kpi__valor">6<' in html                         # recibidos (incluye 31/03 23:30)
    assert "+400%" in html                                                  # 5 resueltos vs 1 en febrero
    assert '<strong class="kpi__valor">7.2 h<' in html                      # (6 + 24 + 3 + 1 + 2) / 5


def test_ci67_fallas_por_categoria_y_demanda_por_area(client, marzo_2020):
    iniciar_sesion(client, "jefe.ti@escuela.test")   # el Jefe de TI también ve métricas
    html = " ".join(client.get(MARZO).get_data(as_text=True).split())
    assert "<span>Impresoras</span><strong>4 tickets (67%)</strong>" in html
    assert "<span>Redes</span><strong>1 ticket (17%)</strong>" in html
    assert "<span>Control Escolar (Edificio B)</span><strong>4 solicitudes</strong>" in html
    assert "<span>Recursos Humanos (Edificio C)</span><strong>2 solicitudes</strong>" in html


def test_ci68_filtro_por_area_y_edificio(client, marzo_2020):
    iniciar_sesion(client, "directora@escuela.test")
    html = " ".join(client.get(MARZO + "&area=3").get_data(as_text=True).split())
    assert "Impresoras" not in html.split('id="graficaCategorias"')[1].split("</ul>")[0]
    assert "Detalle de tickets y cómo se resolvieron (2)" in html
    html = " ".join(client.get(MARZO + "&edificio=Edificio+B").get_data(as_text=True).split())
    assert "Detalle de tickets y cómo se resolvieron (4)" in html


def test_ci69_filtro_por_dia_y_por_rango(client, marzo_2020):
    iniciar_sesion(client, "directora@escuela.test")
    dia = " ".join(client.get("/directivo?periodo=dia&fecha=2020-03-31").get_data(as_text=True).split())
    assert "Detalle de tickets y cómo se resolvieron (1)" in dia
    rango = " ".join(client.get("/directivo?periodo=rango&desde=2020-02-01&hasta=2020-03-31")
                     .get_data(as_text=True).split())
    assert "Detalle de tickets y cómo se resolvieron (7)" in rango and "01/02/2020 al 31/03/2020" in rango


def test_ci70_rango_invalido_avisa_y_muestra_el_mes_actual(client):
    iniciar_sesion(client, "directora@escuela.test")
    r = client.get("/directivo?periodo=rango&desde=2020-03-31&hasta=2020-03-01")
    assert r.status_code == 400 and "anterior a la inicial" in r.get_data(as_text=True)


def test_ci71_detalle_de_como_se_resolvio_cada_caso(client, marzo_2020):
    iniciar_sesion(client, "directora@escuela.test")
    html = client.get(MARZO).get_data(as_text=True)
    assert "Se limpió el fusor de la impresora." in html and f'data-id="{marzo_2020[0]}"' in html
    assert f'data-id="{marzo_2020[6]}"' not in html                         # febrero no entra


def test_ci72_historial_por_equipo_sugiere_renovar(client, marzo_2020):
    iniciar_sesion(client, "directora@escuela.test")
    html = " ".join(client.get(MARZO).get_data(as_text=True).split())
    equipo = html.split('id="equipo2"')[1].split("</details>")[0]
    assert 'data-evaluacion="renovar"' in html.split('id="equipo2"')[1][:40]
    assert "4 fallas · 1 en taller" in equipo and "Renovar equipo" in equipo
    assert "Impresora con atasco" in equipo                                   # historial de incidencias
    assert 'data-evaluacion="operativo"' in html.split('id="equipo3"')[1][:40]


def test_ci73_exportar_csv_para_excel(client, marzo_2020):
    iniciar_sesion(client, "directora@escuela.test")
    r = client.get("/directivo/exportar.csv?periodo=mes&mes=2020-03&area=2")
    assert r.status_code == 200 and r.mimetype == "text/csv"
    assert 'filename="reporte_tickets_20200301_20200331.csv"' in r.headers["Content-Disposition"]
    texto = r.data.decode("utf-8")
    assert texto.startswith("﻿")                                         # BOM: Excel respeta acentos
    filas = list(csv.reader(io.StringIO(texto[1:])))
    assert filas[0][:3] == ["Folio", "Fecha de reporte", "Área"] and len(filas) == 5
    assert {f[4] for f in filas[1:]} == {"Impresoras"}
    assert "Se limpió el fusor de la impresora." in [f[-1] for f in filas]


def test_ci74_descargar_pdf(client, marzo_2020):
    iniciar_sesion(client, "directora@escuela.test")
    r = client.get("/directivo/exportar.pdf?periodo=mes&mes=2020-03")
    assert r.status_code == 200 and r.mimetype == "application/pdf"
    assert r.data.startswith(b"%PDF") and len(r.data) > 2000
    assert 'filename="reporte_mesa_ayuda_20200301_20200331.pdf"' in r.headers["Content-Disposition"]


def test_ci75_periodo_sin_tickets(client):
    iniciar_sesion(client, "directora@escuela.test")
    html = client.get("/directivo?periodo=mes&mes=2019-01").get_data(as_text=True)
    assert "Sin tickets en este periodo." in html and "No hay tickets en este periodo." in html
    assert client.get("/directivo/exportar.pdf?periodo=mes&mes=2019-01").status_code == 200


@pytest.mark.parametrize("correo", ["usuario@escuela.test", "jefa.escolar@escuela.test",
                                    "tecnico@escuela.test", "lider.redes@escuela.test"])
def test_ci76_solo_directivos_y_jefe_ti_ven_metricas(client, correo):
    iniciar_sesion(client, correo)
    for ruta in ("/directivo", "/directivo/exportar.csv", "/directivo/exportar.pdf"):
        assert client.get(ruta).status_code == 403
