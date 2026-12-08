"""Pruebas UNITARIAS de la Fase 4: reglas para cambiar el estado y cerrar tickets."""
import pytest

from app.tecnico import puede_atender, solucion_a_pasos, validar_cambio_estado

SOLUCION = "Se reinició el módulo PoE del switch y se comprobó la conexión."


@pytest.mark.parametrize("actual, nuevo", [
    ("en_proceso", "en_taller"), ("en_proceso", "resuelto"),
    ("en_taller", "en_proceso"), ("en_taller", "resuelto"),
])
def test_cu28_transiciones_permitidas(actual, nuevo):
    assert validar_cambio_estado(actual, nuevo, SOLUCION) is None


@pytest.mark.parametrize("actual, nuevo", [
    ("en_espera", "en_proceso"),   # primero lo aprueba y asigna TI
    ("en_espera", "resuelto"),
    ("en_proceso", "en_proceso"),  # mismo estado
    ("en_proceso", "en_espera"),   # no se regresa a la bandeja
    ("resuelto", "en_proceso"),    # un ticket cerrado no cambia
    ("en_proceso", "cancelado"),   # estado inexistente
])
def test_cu29_transiciones_no_permitidas(actual, nuevo):
    assert validar_cambio_estado(actual, nuevo, SOLUCION) is not None


@pytest.mark.parametrize("solucion, valida", [
    ("", False), (None, False), ("Ya quedó", False),
    ("x" * 19, False), ("x" * 20, True), (SOLUCION, True),
])
def test_cu30_cerrar_exige_documentar_la_solucion(solucion, valida):
    assert (validar_cambio_estado("en_proceso", "resuelto", solucion) is None) is valida


def test_cu31_llevar_a_taller_no_exige_solucion():
    assert validar_cambio_estado("en_proceso", "en_taller", "") is None


TICKET = {"id_tecnico_asignado": 3}


@pytest.mark.parametrize("id_usuario, rol, esperado", [
    (3, "tecnico", True),          # el técnico asignado
    (4, "tecnico", False),         # otro técnico
    (2, "lider_tecnico", True),
    (1, "jefe_ti", True),
    (6, "solicitante", False),
    (7, "directivo", False),
])
def test_cu32_quien_puede_atender(id_usuario, rol, esperado):
    assert puede_atender(id_usuario, rol, TICKET) is esperado


def test_cu33_solucion_en_renglones_se_vuelve_pasos():
    texto = "1. Apagar la impresora.\n- Limpiar el sensor\n\n• Encender y probar"
    assert solucion_a_pasos(texto) == ["Apagar la impresora.", "Limpiar el sensor", "Encender y probar"]


def test_cu34_solucion_en_un_renglon_se_separa_por_oraciones():
    texto = "Se reinició el switch. Se verificó la VLAN 20; todo quedó bien."
    assert solucion_a_pasos(texto) == ["Se reinició el switch.", "Se verificó la VLAN 20;", "todo quedó bien."]


def test_cu35_pasos_respetan_el_largo_maximo_de_la_bd():
    assert len(solucion_a_pasos("a" * 900)[0]) == 500
