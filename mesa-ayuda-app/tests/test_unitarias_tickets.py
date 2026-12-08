"""Pruebas UNITARIAS de las reglas de negocio de tickets (Fase 2)."""
import datetime

import pytest

from app.tickets import (extension_permitida, folio, linea_de_tiempo,
                         puede_ver_ticket, validar_ticket)
from ayudas import datos_ticket

CATEGORIAS = {1, 2, 3, 4}


def validar(rol="solicitante", **cambios):
    return validar_ticket(datos_ticket(**cambios), CATEGORIAS, rol,
                          companeros_validos={6}, equipos_validos={1, 2})


def test_cu08_ticket_valido_no_tiene_errores():
    assert validar() == {}


@pytest.mark.parametrize("campo, valor", [
    ("titulo", ""),
    ("titulo", "   "),
    ("titulo", "x" * 151),
    ("descripcion", "corta"),
    ("id_categoria", ""),
    ("id_categoria", "99"),
    ("id_categoria", "abc"),
    ("prioridad", ""),
    ("prioridad", "urgentisima"),
    ("id_equipo", "77"),
])
def test_cu09_campos_invalidos_se_rechazan(campo, valor):
    assert campo in validar(**{campo: valor})


def test_cu10_titulo_de_150_caracteres_es_el_limite_valido():
    assert validar(titulo="x" * 150) == {}


def test_cu11_solo_jefe_de_area_reporta_por_terceros():
    assert "por_terceros" in validar(rol="solicitante", por_terceros="1", id_afectado="6")
    assert validar(rol="jefe_area", por_terceros="1", id_afectado="6") == {}


def test_cu12_terceros_exige_persona_de_su_area():
    assert "id_afectado" in validar(rol="jefe_area", por_terceros="1", id_afectado="")
    assert "id_afectado" in validar(rol="jefe_area", por_terceros="1", id_afectado="1")


@pytest.mark.parametrize("nombre, esperado", [
    ("foto.jpg", True), ("FOTO.PNG", True), ("captura.webp", True),
    ("virus.exe", False), ("script.php", False), ("sin_extension", False),
    ("", False), (None, False), ("foto.jpg.exe", False),
])
def test_cu13_extensiones_de_foto(nombre, esperado):
    assert extension_permitida(nombre) is esperado


TICKET = {"id_usuario_afectado": 6, "id_usuario_que_reporta": 5}


@pytest.mark.parametrize("id_usuario, rol, esperado", [
    (6, "solicitante", True),    # la persona afectada
    (5, "jefe_area", True),      # quien reportó por terceros
    (9, "solicitante", False),   # otro solicitante
    (9, "jefe_area", False),     # otro jefe de área
    (1, "jefe_ti", True),
    (3, "tecnico", True),
    (2, "lider_tecnico", True),
    (7, "directivo", True),
])
def test_cu14_quien_puede_ver_un_ticket(id_usuario, rol, esperado):
    assert puede_ver_ticket(id_usuario, rol, TICKET) is esperado


def test_cu15_folio_con_formato_del_diseno():
    assert folio(7) == "TI-0007"
    assert folio(1048) == "TI-1048"


AYER = datetime.datetime(2026, 12, 1, 9, 15)


def situaciones(estado, estados_historial):
    historial = [{"estado_nuevo": e, "fecha_cambio": AYER} for e in estados_historial]
    return [p["situacion"] for p in linea_de_tiempo(estado, historial)]


def test_cu16_linea_de_tiempo_ticket_nuevo():
    assert situaciones("en_espera", ["en_espera"]) == ["actual", "pendiente", "pendiente", "pendiente"]


def test_cu17_linea_de_tiempo_en_proceso():
    assert situaciones("en_proceso", ["en_espera", "en_proceso"]) == ["hecho", "actual", "pendiente", "pendiente"]


def test_cu18_linea_de_tiempo_resuelto_sin_taller():
    assert situaciones("resuelto", ["en_espera", "en_proceso", "resuelto"]) == ["hecho", "hecho", "omitido", "hecho"]


def test_cu19_linea_de_tiempo_resuelto_pasando_por_taller():
    assert situaciones("resuelto", ["en_espera", "en_proceso", "en_taller", "resuelto"]) == ["hecho"] * 4
