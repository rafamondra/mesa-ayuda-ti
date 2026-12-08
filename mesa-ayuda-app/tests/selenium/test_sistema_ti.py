"""Pruebas de SISTEMA (caja negra) con Selenium de la Fase 3: consola del Jefe de TI.
Incluye el flujo completo entre roles: el solicitante reporta, el Jefe de TI
aprueba y asigna, y el solicitante ve quién lo atiende."""
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

from ayudas_selenium import elegir_opcion, iniciar_sesion


def reportar(driver, url_base, titulo, categoria="cat1", prioridad="prio-media"):
    """Arrange: un solicitante levanta un ticket y regresa su id."""
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    driver.get(url_base + "/tickets/nuevo")
    driver.find_element(By.ID, "txtTitulo").send_keys(titulo)
    elegir_opcion(driver, categoria)
    elegir_opcion(driver, prioridad)
    driver.find_element(By.ID, "txtDescripcion").send_keys("Descripción de prueba del sistema.")
    driver.find_element(By.ID, "btnEnviarTicket").click()
    WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, "folioTicket")))
    id_ticket = int(driver.current_url.rstrip("/").split("/")[-1])
    driver.find_element(By.ID, "btnSalir").click()
    return id_ticket


def test_cp013_jefe_ti_aprueba_y_asigna_al_sugerido(driver, url_base):
    id_ticket = reportar(driver, url_base, "Sin red en Laboratorio 2", "cat1", "prio-alta")
    # Act
    iniciar_sesion(driver, url_base, "jefe.ti@escuela.test")
    driver.find_element(By.ID, "vistaPorAprobar").click()
    driver.find_element(By.ID, f"asignar{id_ticket}").click()
    recomendado = driver.find_element(By.CSS_SELECTOR, ".sugerencia--recomendada")
    assert "Carlos Ruiz" in recomendado.text  # especialista en Redes
    assert recomendado.find_element(By.TAG_NAME, "input").is_selected()  # preseleccionado
    driver.find_element(By.ID, "btnAsignar").click()
    # Assert
    mensaje = WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, "mensaje")))
    assert "asignado a Carlos Ruiz" in mensaje.text
    assert not driver.find_elements(By.CSS_SELECTOR, f".ticket-fila[data-id='{id_ticket}']")


def test_cp014_flujo_completo_solicitante_ve_al_tecnico(driver, url_base):
    id_ticket = reportar(driver, url_base, "La impresora de Control Escolar no imprime", "cat2")
    iniciar_sesion(driver, url_base, "jefe.ti@escuela.test")
    driver.get(f"{url_base}/ti/tickets/{id_ticket}/asignar")
    driver.find_element(By.CSS_SELECTOR, "label:has(#tec3) .sugerencia__caja").click()  # Ana Torres
    driver.find_element(By.ID, "txtComentario").send_keys("Llevar kit de limpieza")
    driver.find_element(By.ID, "btnAsignar").click()
    WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, "mensaje")))
    driver.find_element(By.ID, "btnSalir").click()
    # El solicitante ve el avance sin llamar a nadie
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    driver.get(f"{url_base}/tickets/{id_ticket}")
    actual = driver.find_element(By.CSS_SELECTOR, "#lineaTiempo [data-situacion='actual']")
    assert actual.get_attribute("data-estado") == "en_proceso"
    assert driver.find_element(By.ID, "tecnico").text == "Ana Torres"
    assert "Llevar kit de limpieza" in driver.find_element(By.ID, "historial").text


def test_cp015_alerta_y_recordatorio_de_rezago(driver, url_base, sql):
    id_ticket = reportar(driver, url_base, "Antivirus de la biblioteca sin actualizar", "cat3", "prio-alta")
    sql("UPDATE tickets SET fecha_ultima_actualizacion = NOW() - INTERVAL 3 DAY WHERE id_ticket = %s", (id_ticket,))
    iniciar_sesion(driver, url_base, "jefe.ti@escuela.test")
    assert driver.find_element(By.ID, "avisoRezago").is_displayed()
    driver.find_element(By.ID, "vistaRezago").click()
    fila = driver.find_element(By.CSS_SELECTOR, f".ticket-fila[data-id='{id_ticket}']")
    assert "Rezago · 3 días" in fila.text
    driver.find_element(By.ID, "btnRecordatorios").click()
    mensaje = WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, "mensaje")))
    assert "recordatorio" in mensaje.text.lower()
    enviados = sql("SELECT COUNT(*) AS n FROM notificaciones WHERE id_ticket = %s AND tipo_notificacion = 'rezago'", (id_ticket,))
    assert enviados["n"] >= 1


def test_cp016_marcar_tecnico_no_disponible(driver, url_base, sql):
    antes = sql("SELECT disponible FROM tecnicos WHERE id_usuario = 4")["disponible"]
    try:
        iniciar_sesion(driver, url_base, "jefe.ti@escuela.test")
        driver.find_element(By.ID, "menuTecnicos").click()
        texto_antes = driver.find_element(By.ID, "disp4").text
        driver.find_element(By.ID, "btnDisp4").click()
        WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, "mensaje")))
        assert driver.find_element(By.ID, "disp4").text != texto_antes
    finally:
        sql("UPDATE tecnicos SET disponible = %s WHERE id_usuario = 4", (antes,))


def test_cp017_solicitante_no_entra_a_la_consola(driver, url_base):
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    driver.get(url_base + "/ti")
    assert driver.find_element(By.ID, "paginaError").text.startswith("Sin permiso")


def test_cp018_consola_en_celular(driver, url_base):
    driver.set_window_size(390, 844)
    iniciar_sesion(driver, url_base, "jefe.ti@escuela.test")
    assert driver.find_element(By.ID, "vistaBandeja").is_displayed()
    assert driver.execute_script("return document.documentElement.scrollWidth <= window.innerWidth")
