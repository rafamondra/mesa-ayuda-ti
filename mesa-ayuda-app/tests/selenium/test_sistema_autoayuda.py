"""Pruebas de SISTEMA (caja negra) con Selenium de la Fase 5:
Centro de Autoayuda, campana de notificaciones y WhatsApp simulado."""
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

from ayudas_selenium import elegir_opcion, iniciar_sesion


def esperar_url(driver, patron):
    """Espera a que cargue la página nueva antes de leerla (evita leer la anterior)."""
    WebDriverWait(driver, 10).until(EC.url_matches(patron))


def esperar(driver, id_elemento):
    return WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, id_elemento)))


def test_cp025_guia_resuelve_el_problema(driver, url_base):
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    driver.find_element(By.ID, "accesoAutoayuda").click()
    driver.find_element(By.ID, "guia1").click()
    assert esperar(driver, "tituloGuia").text == "No tengo internet"
    assert len(driver.find_elements(By.CSS_SELECTOR, "#pasosGuia .paso-guia")) == 2
    driver.find_element(By.ID, "btnSiResolvio").click()
    esperar_url(driver, r"/autoayuda$")
    assert "Te ahorraste un ticket" in esperar(driver, "mensaje").text


def test_cp026_guia_no_funciono_y_se_reporta_con_datos_precargados(driver, url_base):
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    driver.get(url_base + "/autoayuda/1")
    driver.find_element(By.ID, "btnNoResolvio").click()
    esperar_url(driver, r"/tickets/nuevo\?")
    assert esperar(driver, "txtTitulo").get_attribute("value") == "No tengo internet"
    assert driver.find_element(By.ID, "cat1").is_selected()
    driver.find_element(By.ID, "txtDescripcion").send_keys("Seguí la guía pero sigo sin internet.")
    driver.find_element(By.ID, "btnEnviarTicket").click()
    esperar_url(driver, r"/tickets/\d+$")       # la página del formulario también trae un aviso
    assert "quedó registrado con el folio" in esperar(driver, "mensaje").text
    assert driver.find_element(By.ID, "tituloTicket").text.startswith("No tengo internet")


def test_cp027_tecnico_publica_guia_y_el_usuario_la_encuentra(driver, url_base):
    iniciar_sesion(driver, url_base, "tecnico@escuela.test")
    driver.find_element(By.ID, "menuGuias").click()
    driver.find_element(By.ID, "btnNuevaGuia").click()
    driver.find_element(By.ID, "txtTituloGuia").send_keys("La pantalla se ve negra")
    elegir_opcion(driver, "catGuia4")
    driver.find_element(By.ID, "txtPasos").send_keys("Revisa que el monitor esté encendido.\nMueve el mouse.")
    driver.find_element(By.ID, "btnPublicarGuia").click()
    esperar_url(driver, r"/autoayuda/\d+$")
    assert "publicada" in esperar(driver, "mensaje").text
    driver.find_element(By.ID, "btnSalir").click()

    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    driver.find_element(By.ID, "menuAutoayuda").click()
    driver.find_element(By.ID, "txtBuscarGuia").send_keys("pantalla")
    driver.find_element(By.ID, "btnBuscarGuia").click()
    esperar_url(driver, r"q=pantalla")
    assert "La pantalla se ve negra" in esperar(driver, "listaGuias").text


def test_cp028_campana_avisa_y_lleva_al_ticket(driver, url_base, sql):
    id_ticket = sql(
        """INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta,
               id_area, edificio, id_categoria, prioridad, estado, id_tecnico_asignado)
           VALUES ('Monitor parpadea', 'Ticket preparado para la prueba', 6, 6, 2, 'Edificio B', 4,
                   'media', 'en_proceso', 3)""")
    sql("""INSERT INTO notificaciones (id_usuario, id_ticket, tipo_notificacion, mensaje)
           VALUES (6, %s, 'cambio_estado', 'Tu ticket ya tiene técnico asignado.')""", (id_ticket,))
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    assert esperar(driver, "contadorAvisos").text == "1"
    driver.find_element(By.ID, "campana").click()
    aviso = driver.find_element(By.CSS_SELECTOR, "#listaAvisos .aviso--nuevo")
    assert "Tu ticket ya tiene técnico asignado." in aviso.text
    aviso.find_element(By.CSS_SELECTOR, "button").click()
    esperar_url(driver, r"/tickets/\d+$")
    assert esperar(driver, "tituloTicket").text.startswith("Monitor parpadea")
    assert not driver.find_elements(By.ID, "contadorAvisos")


def test_cp029_whatsapp_crea_ticket_automatico(driver, url_base):
    iniciar_sesion(driver, url_base, "jefe.ti@escuela.test")
    driver.find_element(By.ID, "menuWhatsapp").click()
    driver.find_element(By.CSS_SELECTOR, "#selTelefono option[value='5500000006']").click()
    driver.find_element(By.ID, "txtMensajeWhatsapp").send_keys("La impresora de Control Escolar no imprime")
    driver.find_element(By.ID, "btnEnviarWhatsapp").click()
    respuesta = esperar(driver, "respuestaBot").text
    assert "¡Hola Jorge!" in respuesta and "folio TI-" in respuesta
    driver.find_element(By.ID, "linkTicketCreado").click()
    esperar_url(driver, r"/asignar$")
    assert "La impresora de Control Escolar no imprime" in esperar(driver, "tituloTicket").text


def test_cp030_whatsapp_de_numero_no_registrado(driver, url_base):
    iniciar_sesion(driver, url_base, "lider.redes@escuela.test")
    driver.get(url_base + "/whatsapp")
    driver.find_element(By.CSS_SELECTOR, "#selTelefono option[value='5599999999']").click()
    driver.find_element(By.ID, "txtMensajeWhatsapp").send_keys("No tengo internet en mi oficina")
    driver.find_element(By.ID, "btnEnviarWhatsapp").click()
    assert "no está registrado" in esperar(driver, "respuestaBot").text
    assert not driver.find_elements(By.ID, "linkTicketCreado")
