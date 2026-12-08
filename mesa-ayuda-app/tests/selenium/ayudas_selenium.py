"""Acciones repetidas en las pruebas de Selenium."""
from selenium.webdriver.common.by import By


def escribir_credenciales(driver, correo, contrasena):
    driver.find_element(By.ID, "txtCorreo").send_keys(correo)
    driver.find_element(By.ID, "txtContrasena").send_keys(contrasena)
    driver.find_element(By.ID, "btnIngresar").click()


def iniciar_sesion(driver, url_base, correo, contrasena="demo1234"):
    from selenium.webdriver.support import expected_conditions as EC
    from selenium.webdriver.support.ui import WebDriverWait
    driver.get(url_base + "/login")
    escribir_credenciales(driver, correo, contrasena)
    WebDriverWait(driver, 5).until(EC.presence_of_element_located((By.ID, "btnSalir")))


def elegir_opcion(driver, id_input):
    """Los radio botones están ocultos y se eligen haciendo clic en su tarjeta."""
    driver.find_element(By.CSS_SELECTOR, f"label:has(#{id_input}) .opcion__caja").click()
