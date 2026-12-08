"""Pruebas UNITARIAS de la Fase 5: clasificación de mensajes de WhatsApp y guías."""
import pytest

from app.autoayuda import (ID_HARDWARE, clasificar_mensaje, normalizar_telefono,
                           pasos_desde_texto, titulo_desde_mensaje)


@pytest.mark.parametrize("mensaje, categoria", [
    ("Mi computadora no tiene internet desde la mañana", 1),
    ("No hay WiFi en la sala de juntas", 1),
    ("La impresora no imprime, marca atasco", 2),
    ("Se acabó el tóner de la impresora", 2),
    ("Olvidé mi contraseña del correo", 3),
    ("Necesito instalar Office en mi equipo", 3),
])
def test_cu36_clasifica_el_mensaje_por_palabras_clave(mensaje, categoria):
    assert clasificar_mensaje(mensaje) == categoria


@pytest.mark.parametrize("mensaje", ["Mi PC no enciende", "La pantalla se ve negra", "", None])
def test_cu37_sin_palabras_clave_se_clasifica_como_hardware(mensaje):
    assert clasificar_mensaje(mensaje) == ID_HARDWARE


def test_cu38_no_confunde_palabras_que_contienen_la_clave():
    # "equipo" contiene "ip" y "redondo" contiene "red", pero no son esas palabras
    assert clasificar_mensaje("El equipo hace un ruido redondo") == ID_HARDWARE


@pytest.mark.parametrize("mensaje, esperado", [
    ("Sin internet", "Sin internet"),
    ("Primer renglón\nsegundo renglón", "Primer renglón"),
    ("", ""),
    (None, ""),
])
def test_cu39_titulo_desde_mensaje(mensaje, esperado):
    assert titulo_desde_mensaje(mensaje) == esperado


def test_cu40_titulo_largo_se_recorta_sin_partir_palabras():
    titulo = titulo_desde_mensaje("La computadora de recepción se reinicia sola cada cinco minutos desde ayer")
    assert len(titulo) <= 61 and titulo.endswith("…")
    assert titulo == "La computadora de recepción se reinicia sola cada cinco…"


@pytest.mark.parametrize("telefono, esperado", [
    ("5500000006", "5500000006"),
    ("+52 55-0000-0006", "5500000006"),
    ("(55) 0000 0006", "5500000006"),
    ("12345", "12345"),
    (None, ""),
])
def test_cu41_normalizar_telefono(telefono, esperado):
    assert normalizar_telefono(telefono) == esperado


def test_cu42_pasos_de_guia_uno_por_renglon():
    texto = "Revisa el cable.\n\n   Reinicia la PC.  \n" + "x" * 600
    pasos = pasos_desde_texto(texto)
    assert pasos[:2] == ["Revisa el cable.", "Reinicia la PC."]
    assert len(pasos) == 3 and len(pasos[2]) == 500
    assert pasos_desde_texto(None) == []
