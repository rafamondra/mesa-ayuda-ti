"""Pruebas de SISTEMA (caja negra) con Selenium de la Fase 2:
reportar una falla y darle seguimiento, como lo haría un usuario real."""
import os
import tempfile

from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

from ayudas_selenium import elegir_opcion, iniciar_sesion

PNG = bytes.fromhex(
    "89504e470d0a1a0a0000000d4948445200000001000000010806000000"
    "1f15c4890000000d49444154789c63f8cfc0f01f0005000201a5f5e0b0"
    "0000000049454e44ae426082")


def llenar_formulario(driver, titulo, descripcion, id_categoria="cat2", prioridad="prio-alta"):
    driver.find_element(By.ID, "txtTitulo").send_keys(titulo)
    elegir_opcion(driver, id_categoria)
    elegir_opcion(driver, prioridad)
    driver.find_element(By.ID, "txtDescripcion").send_keys(descripcion)


def test_cp007_reportar_falla_con_foto(driver, url_base):
    # Arrange
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    foto = os.path.join(tempfile.mkdtemp(), "impresora_error.png")
    with open(foto, "wb") as f:
        f.write(PNG)
    # Act
    driver.find_element(By.ID, "accesoReportar").click()
    llenar_formulario(driver, "Impresora del Aula 104 marca atasco",
                      "Parpadea un foco naranja aunque no tiene papel atorado.")
    driver.find_element(By.ID, "filFoto").send_keys(foto)
    driver.find_element(By.ID, "btnEnviarTicket").click()
    # Assert
    mensaje = WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, "mensaje")))
    assert "quedó registrado con el folio TI-" in mensaje.text
    assert driver.find_element(By.ID, "tituloTicket").text == "Impresora del Aula 104 marca atasco"
    assert "Alta" in driver.find_element(By.ID, "insignias").text
    assert driver.find_element(By.ID, "imgEvidencia1").get_attribute("naturalWidth") == "1"


def test_cp008_formulario_incompleto_muestra_errores(driver, url_base):
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    driver.get(url_base + "/tickets/nuevo")
    driver.find_element(By.ID, "btnEnviarTicket").click()
    mensaje = WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, "mensaje")))
    assert "Revisa los campos marcados en rojo" in mensaje.text
    assert driver.find_element(By.ID, "error-titulo").is_displayed()
    assert driver.find_element(By.ID, "error-id_categoria").is_displayed()
    assert driver.find_element(By.ID, "error-descripcion").is_displayed()


def test_cp009_seguimiento_en_mis_tickets(driver, url_base):
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    driver.get(url_base + "/tickets/nuevo")
    llenar_formulario(driver, "No tengo internet en Control Escolar",
                      "La computadora dice sin conexión desde la mañana.", "cat1", "prio-media")
    driver.find_element(By.ID, "btnEnviarTicket").click()
    folio = WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, "folioTicket"))).text
    # Act: ir a "Mis tickets" y abrir el ticket
    driver.find_element(By.ID, "menuMisTickets").click()
    fila = driver.find_element(By.XPATH, f"//a[contains(@class,'ticket-fila')][contains(., '{folio}')]")
    assert "En espera" in fila.text
    fila.click()
    # Assert: la línea de tiempo marca "En espera" como paso actual
    actual = driver.find_element(By.CSS_SELECTOR, "#lineaTiempo [data-situacion='actual']")
    assert actual.get_attribute("data-estado") == "en_espera"
    assert len(driver.find_elements(By.CSS_SELECTOR, "#lineaTiempo [data-situacion='pendiente']")) == 3


def test_cp010_jefe_de_area_reporta_por_terceros(driver, url_base):
    iniciar_sesion(driver, url_base, "jefa.escolar@escuela.test")
    driver.get(url_base + "/tickets/nuevo")
    # El selector de persona solo aparece al activar "Reporte por terceros"
    assert not driver.find_element(By.ID, "selAfectado").is_displayed()
    driver.find_element(By.ID, "chkTerceros").click()
    from selenium.webdriver.support.ui import Select
    Select(driver.find_element(By.ID, "selAfectado")).select_by_visible_text("Jorge Luna")
    llenar_formulario(driver, "Jorge se quedó sin equipo", "Su computadora no enciende desde ayer.",
                      "cat4", "prio-alta")
    driver.find_element(By.ID, "btnEnviarTicket").click()
    WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, "folioTicket")))
    assert driver.find_element(By.ID, "afectado").text == "Jorge Luna"
    assert driver.find_element(By.ID, "reporto").text == "Patricia Gómez"
    assert "Por terceros" in driver.find_element(By.ID, "insignias").text


def test_cp011_reportar_desde_el_celular(driver, url_base):
    """Requerimiento no funcional: debe funcionar en celular sin instalar nada."""
    driver.set_window_size(390, 844)
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    driver.get(url_base + "/tickets/nuevo")
    llenar_formulario(driver, "Mouse no funciona", "El mouse no responde aunque lo cambié de puerto.",
                      "cat4", "prio-baja")
    sin_scroll = driver.execute_script(
        "return document.documentElement.scrollWidth <= window.innerWidth")
    driver.find_element(By.ID, "btnEnviarTicket").click()
    WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, "folioTicket")))
    assert sin_scroll, "El formulario no debe tener scroll horizontal en el celular"
    assert driver.find_element(By.ID, "tituloTicket").text == "Mouse no funciona"


def test_cp012_otro_usuario_no_ve_tickets_ajenos(driver, url_base):
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    driver.get(url_base + "/tickets/nuevo")
    llenar_formulario(driver, "Ticket privado de Jorge", "Solo Jorge y TI deben poder verlo.")
    driver.find_element(By.ID, "btnEnviarTicket").click()
    WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, "folioTicket")))
    url_ticket = driver.current_url
    driver.find_element(By.ID, "btnSalir").click()
    iniciar_sesion(driver, url_base, "jefa.escolar@escuela.test")
    driver.get(url_ticket)
    assert driver.find_element(By.ID, "paginaError").text.startswith("Sin permiso")
