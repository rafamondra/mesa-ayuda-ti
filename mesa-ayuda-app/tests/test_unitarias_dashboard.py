"""Pruebas UNITARIAS de la Fase 6: filtros de periodo, indicadores y reporte PDF."""
from datetime import date

import pytest

from app.dashboard import (evaluar_equipo, formato_duracion, periodo_anterior,
                           periodo_desde_filtros, porcentajes, variacion)
from app.reporte_pdf import texto_pdf

HOY = date(2026, 12, 3)


def test_cu43_por_omision_se_muestra_el_mes_actual():
    assert periodo_desde_filtros({}, HOY) == (date(2026, 12, 1), date(2026, 12, 31), "Diciembre 2026", None)


@pytest.mark.parametrize("mes, desde, hasta, etiqueta", [
    ("2026-11", date(2026, 11, 1), date(2026, 11, 30), "Noviembre 2026"),
    ("2028-02", date(2028, 2, 1), date(2028, 2, 29), "Febrero 2028"),   # año bisiesto
    ("2027-02", date(2027, 2, 1), date(2027, 2, 28), "Febrero 2027"),
])
def test_cu44_filtro_por_mes(mes, desde, hasta, etiqueta):
    assert periodo_desde_filtros({"periodo": "mes", "mes": mes}, HOY) == (desde, hasta, etiqueta, None)


def test_cu45_filtro_por_dia():
    assert periodo_desde_filtros({"periodo": "dia", "fecha": "2026-11-15"}, HOY) == \
        (date(2026, 11, 15), date(2026, 11, 15), "15/11/2026", None)
    assert periodo_desde_filtros({"periodo": "dia"}, HOY)[:2] == (HOY, HOY)   # sin fecha: hoy


def test_cu46_filtro_por_rango():
    desde, hasta, etiqueta, error = periodo_desde_filtros(
        {"periodo": "rango", "desde": "2026-09-01", "hasta": "2026-11-30"}, HOY)
    assert (desde, hasta, error) == (date(2026, 9, 1), date(2026, 11, 30), None)
    assert etiqueta == "01/09/2026 al 30/11/2026"


@pytest.mark.parametrize("filtros, mensaje", [
    ({"periodo": "rango", "desde": "2026-11-30", "hasta": "2026-11-01"}, "anterior a la inicial"),
    ({"periodo": "rango", "desde": "2026-11-01"}, "las dos fechas"),
    ({"periodo": "rango", "desde": "2024-01-01", "hasta": "2026-01-01"}, "366"),
    ({"periodo": "mes", "mes": "2026-13"}, "Mes no válido"),
    ({"periodo": "semana"}, "Periodo no válido"),
])
def test_cu47_filtros_invalidos_regresan_error_y_el_mes_actual(filtros, mensaje):
    desde, hasta, _, error = periodo_desde_filtros(filtros, HOY)
    assert mensaje in error
    assert (desde, hasta) == (date(2026, 12, 1), date(2026, 12, 31))


def test_cu48_rango_de_366_dias_es_el_limite():
    assert periodo_desde_filtros({"periodo": "rango", "desde": "2025-01-01", "hasta": "2026-01-01"}, HOY)[3] is None
    assert periodo_desde_filtros({"periodo": "rango", "desde": "2025-01-01", "hasta": "2026-01-02"}, HOY)[3]


def test_cu49_periodo_anterior_de_la_misma_duracion():
    assert periodo_anterior(date(2026, 11, 1), date(2026, 11, 30)) == (date(2026, 10, 2), date(2026, 10, 31))
    assert periodo_anterior(date(2026, 12, 3), date(2026, 12, 3)) == (date(2026, 12, 2), date(2026, 12, 2))


@pytest.mark.parametrize("actual, anterior, esperado", [(114, 100, 14), (50, 100, -50), (7, 0, None), (0, 3, -100)])
def test_cu50_variacion_porcentual(actual, anterior, esperado):
    assert variacion(actual, anterior) == esperado


def test_cu51_porcentajes_y_ancho_de_barras():
    filas = porcentajes([{"total": 130}, {"total": 99}, {"total": 72}, {"total": 41}])
    assert [f["porcentaje"] for f in filas] == [38, 29, 21, 12]
    assert filas[0]["ancho"] == 100 and filas[3]["ancho"] == 32
    assert porcentajes([]) == []


@pytest.mark.parametrize("fallas, evaluacion", [(0, "operativo"), (1, "operativo"), (2, "vigilar"),
                                                 (3, "vigilar"), (4, "renovar"), (9, "renovar")])
def test_cu52_evaluacion_de_renovacion_de_equipo(fallas, evaluacion):
    assert evaluar_equipo(fallas) == evaluacion


@pytest.mark.parametrize("horas, texto", [(None, "—"), (5.25, "5.2 h"), (23.9, "23.9 h"), (36, "1.5 días")])
def test_cu53_formato_de_tiempo_de_solucion(horas, texto):
    assert formato_duracion(horas) == texto


def test_cu54_texto_compatible_con_el_pdf():
    assert texto_pdf("Atasco — fusor… «ñandú»") == "Atasco - fusor... «ñandú»"
    assert texto_pdf("a" * 50, largo=10) == "aaaaaaa..."
    assert texto_pdf("emoji 🖨") == "emoji ?"
    assert texto_pdf(None) == ""
