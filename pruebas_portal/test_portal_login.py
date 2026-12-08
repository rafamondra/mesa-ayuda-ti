"""Pruebas automatizadas del login del portal publicado en GitHub Pages (Selenium WebDriver + Python).

Uso (Windows):
    py -m pip install selenium pytest
    set PORTAL_URL=https://USUARIO.github.io/mesa-ayuda-ti/
    set PORTAL_CORREO=correo_registrado@escuela.mx
    set PORTAL_CONTRASENA=su_contrasena
    py -m pytest pruebas_portal -v
"""
import os
import pytest
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC

URL = os.environ.get("PORTAL_URL", "http://127.0.0.1:8000/").rstrip("/") + "/"


@pytest.fixture
def driver():
    d = webdriver.Chrome()
    d.implicitly_wait(2)
    yield d
    d.quit()


def ingresar(driver, correo, contrasena):
    driver.get(URL + "login.html")
    driver.execute_script("localStorage.clear()")
    driver.get(URL + "login.html")
    driver.find_element(By.ID, "txtCorreo").clear()
    driver.find_element(By.ID, "txtCorreo").send_keys(correo)
    driver.find_element(By.ID, "txtContrasena").send_keys(contrasena)
    driver.find_element(By.ID, "btnIngresar").click()


def test_login_carga(driver):
    driver.get(URL + "login.html")
    assert driver.find_element(By.ID, "btnIngresar").is_displayed()
    assert driver.find_element(By.ID, "lnkRegistro").is_displayed()


def test_login_campos_vacios(driver):
    ingresar(driver, "", "")
    msg = WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, "mensaje")))
    assert "correo" in msg.text.lower()


def test_login_credenciales_incorrectas(driver):
    ingresar(driver, "no_existo@escuela.mx", "contrasena_mala")
    msg = WebDriverWait(driver, 10).until(EC.text_to_be_present_in_element((By.ID, "mensaje"), "Credenciales incorrectas"))
    assert msg
    assert "login.html" in driver.current_url


@pytest.mark.skipif(not os.environ.get("PORTAL_CORREO"), reason="Falta PORTAL_CORREO / PORTAL_CONTRASENA")
def test_login_valido_guarda_sesion_en_localstorage(driver):
    ingresar(driver, os.environ["PORTAL_CORREO"], os.environ["PORTAL_CONTRASENA"])
    WebDriverWait(driver, 10).until(EC.url_contains("home.html"))
    assert driver.find_element(By.ID, "saludo").text.startswith("Hola")
    sesion = driver.execute_script("return localStorage.getItem('mesaAyuda.sesion')")
    assert sesion and os.environ["PORTAL_CORREO"].lower() in sesion


def test_home_sin_sesion_redirige_a_login(driver):
    driver.get(URL + "login.html")
    driver.execute_script("localStorage.clear()")
    driver.get(URL + "home.html")
    WebDriverWait(driver, 5).until(EC.url_contains("login.html"))
