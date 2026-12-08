"""Pruebas de SISTEMA (caja negra) con Selenium del inicio de sesión,
siguiendo el patrón AAA de las diapositivas: Arrange, Act, Assert + Teardown.
Las fixtures (servidor y navegador) están en tests/selenium/conftest.py.
"""
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

from ayudas_selenium import escribir_credenciales


def test_cp001_pagina_de_login_carga(driver, url_base):
    # Act
    driver.get(url_base + "/login")
    # Assert
    assert "Iniciar sesión" in driver.title
    assert driver.find_element(By.ID, "btnIngresar").is_displayed()


def test_cp002_login_valido_jefe_ti(driver, url_base):
    driver.get(url_base + "/login")
    escribir_credenciales(driver, "jefe.ti@escuela.test", "demo1234")
    WebDriverWait(driver, 5).until(EC.url_contains("/ti"))
    assert driver.find_element(By.ID, "tituloPanel").text == "Consola del Jefe de TI"
    assert driver.find_element(By.ID, "nombreUsuario").text == "Laura Méndez"


def test_cp003_login_con_credenciales_invalidas(driver, url_base):
    driver.get(url_base + "/login")
    escribir_credenciales(driver, "no_existo@mail.com", "contrasena_mala")
    mensaje = WebDriverWait(driver, 5).until(
        EC.visibility_of_element_located((By.ID, "mensaje")))
    assert "Credenciales incorrectas" in mensaje.text
    assert "/login" in driver.current_url


def test_cp004_login_con_campos_vacios(driver, url_base):
    driver.get(url_base + "/login")
    driver.find_element(By.ID, "btnIngresar").click()
    mensaje = WebDriverWait(driver, 5).until(
        EC.visibility_of_element_located((By.ID, "mensaje")))
    assert "Escribe tu correo y tu contraseña" in mensaje.text


def test_cp005_cerrar_sesion(driver, url_base):
    driver.get(url_base + "/login")
    escribir_credenciales(driver, "usuario@escuela.test", "demo1234")
    WebDriverWait(driver, 5).until(EC.url_contains("/solicitante"))
    driver.find_element(By.ID, "btnSalir").click()
    mensaje = WebDriverWait(driver, 5).until(
        EC.visibility_of_element_located((By.ID, "mensaje")))
    assert "Cerraste sesión" in mensaje.text
    # Regresar a una página protegida ya no debe funcionar
    driver.get(url_base + "/solicitante")
    assert "/login" in driver.current_url


def test_cp006_login_en_celular(driver, url_base):
    """El requerimiento pide que funcione en celulares (390 px como en el diseño)."""
    driver.set_window_size(390, 844)
    driver.get(url_base + "/login")
    escribir_credenciales(driver, "usuario@escuela.test", "demo1234")
    WebDriverWait(driver, 5).until(EC.url_contains("/solicitante"))
    ancho_pagina = driver.execute_script("return document.documentElement.scrollWidth")
    ancho_ventana = driver.execute_script("return window.innerWidth")
    assert ancho_pagina <= ancho_ventana, "La página no debe tener scroll horizontal"
