"""Pruebas UNITARIAS (caja blanca): funciones aisladas, sin base de datos."""
import pytest

from app.roles import endpoint_inicio, nombre_rol
from app.seguridad import hash_contrasena, verificar_contrasena

# Valor tal cual viene en mesa_ayuda.sql para todos los usuarios de ejemplo
HASH_DEL_SQL = ("a1b2c3d4e5f60718:"
                "f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81")


def test_cu01_hash_del_sql_acepta_demo1234():
    assert verificar_contrasena("demo1234", HASH_DEL_SQL)


def test_cu02_hash_del_sql_rechaza_otra_contrasena():
    assert not verificar_contrasena("Demo1234", HASH_DEL_SQL)


def test_cu03_hash_nuevo_se_puede_verificar():
    guardado = hash_contrasena("Secreta#2026")
    assert verificar_contrasena("Secreta#2026", guardado)
    assert not verificar_contrasena("secreta#2026", guardado)


def test_cu04_dos_hashes_de_la_misma_contrasena_son_distintos():
    # Cada hash lleva una sal aleatoria diferente
    assert hash_contrasena("igual") != hash_contrasena("igual")


@pytest.mark.parametrize("contrasena, guardado", [
    ("", HASH_DEL_SQL),           # contraseña vacía
    (None, HASH_DEL_SQL),         # sin contraseña
    ("demo1234", ""),             # usuario sin hash
    ("demo1234", "sin-dos-puntos"),  # formato inválido
])
def test_cu05_entradas_invalidas_regresan_false(contrasena, guardado):
    assert verificar_contrasena(contrasena, guardado) is False


@pytest.mark.parametrize("rol, esperado", [
    ("solicitante", "principal.inicio_solicitante"),
    ("jefe_area", "principal.inicio_solicitante"),
    ("tecnico", "tecnico.inicio"),
    ("lider_tecnico", "ti.consola"),
    ("jefe_ti", "ti.consola"),
    ("directivo", "principal.inicio_directivo"),
])
def test_cu06_cada_rol_tiene_pantalla_de_inicio(rol, esperado):
    assert endpoint_inicio(rol) == esperado


def test_cu07_nombre_legible_del_rol():
    assert nombre_rol("jefe_ti") == "Jefe de TI"
