"""Pruebas de SISTEMA (caja negra) con Selenium de la Fase 4: vista del técnico.
CP-022 recorre el ciclo de vida completo del ticket con los tres roles."""
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

from ayudas_selenium import elegir_opcion, iniciar_sesion

SOLUCION = "Se limpió el sensor de papel.\nSe cambiaron los rodillos.\nSe imprimió una hoja de prueba."


def ticket_asignado(sql, titulo, id_tecnico=3):
    """Arrange directo en la BD: ticket de Jorge (6) asignado y en proceso."""
    id_ticket = sql(
        """INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta,
               id_area, edificio, id_categoria, prioridad, estado, id_tecnico_asignado,
               id_usuario_que_aprobo, fecha_asignacion)
           VALUES (%s, 'Ticket preparado para la prueba', 6, 6, 2, 'Edificio B', 2, 'media',
                   'en_proceso', %s, 1, NOW())""", (titulo, id_tecnico))
    sql("INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario) VALUES (%s, 6, 'en_espera', 'Ticket creado')", (id_ticket,))
    sql("INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario) VALUES (%s, 1, 'en_proceso', 'Aprobado')", (id_ticket,))
    return id_ticket


def mensaje(driver):
    return WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, "mensaje"))).text


def test_cp019_tecnico_lleva_equipo_a_taller(driver, url_base, sql):
    id_ticket = ticket_asignado(sql, "Laptop Dell con disco dañado")
    iniciar_sesion(driver, url_base, "tecnico@escuela.test")
    driver.find_element(By.CSS_SELECTOR, f".ticket-fila[data-id='{id_ticket}']").click()
    elegir_opcion(driver, "estado-en_taller")
    driver.find_element(By.ID, "txtComentario").send_keys("Cambio de SSD en el taller")
    driver.find_element(By.ID, "btnActualizar").click()
    assert "Equipo en taller" in mensaje(driver)
    assert "Equipo en taller" in driver.find_element(By.ID, "insignias").text
    assert "Cambio de SSD en el taller" in driver.find_element(By.ID, "historial").text


def test_cp020_resolver_y_guardar_en_repositorio(driver, url_base, sql):
    id_ticket = ticket_asignado(sql, "Impresora HP con atasco fantasma")
    maximo = sql("SELECT COALESCE(MAX(id_articulo), 0) AS m FROM articulos_conocimiento")["m"]
    try:
        iniciar_sesion(driver, url_base, "tecnico@escuela.test")
        driver.get(f"{url_base}/tecnico/tickets/{id_ticket}")
        elegir_opcion(driver, "estado-resuelto")
        driver.find_element(By.ID, "txtSolucion").send_keys(SOLUCION)
        assert driver.find_element(By.ID, "chkRepositorio").is_selected()
        driver.find_element(By.ID, "btnActualizar").click()
        assert "repositorio interno" in mensaje(driver)
        assert "Se cambiaron los rodillos." in driver.find_element(By.ID, "solucion").text
        driver.find_element(By.ID, "menuRepositorio").click()
        driver.find_element(By.ID, "txtBuscar").send_keys("rodillos")
        driver.find_element(By.ID, "btnBuscar").click()
        WebDriverWait(driver, 10).until(EC.url_contains("q=rodillos"))
        articulo = WebDriverWait(driver, 10).until(EC.presence_of_element_located(
            (By.XPATH, "//article[.//h3[text()='Impresora HP con atasco fantasma']]")))
        assert len(articulo.find_elements(By.CSS_SELECTOR, "ol li")) == 3
    finally:
        sql("DELETE FROM articulos_conocimiento WHERE id_articulo > %s", (maximo,))


def test_cp021_no_se_cierra_sin_documentar(driver, url_base, sql):
    id_ticket = ticket_asignado(sql, "Monitor sin señal")
    iniciar_sesion(driver, url_base, "tecnico@escuela.test")
    driver.get(f"{url_base}/tecnico/tickets/{id_ticket}")
    elegir_opcion(driver, "estado-resuelto")
    driver.find_element(By.ID, "txtSolucion").send_keys("Listo")
    driver.find_element(By.ID, "btnActualizar").click()
    assert "documenta la solución" in mensaje(driver)
    assert "En proceso" in driver.find_element(By.ID, "insignias").text


def test_cp022_ciclo_completo_del_ticket(driver, url_base, sql):
    """Solicitante reporta -> Jefe de TI asigna -> Técnico resuelve -> Solicitante ve la solución."""
    # 1. Solicitante
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    driver.get(url_base + "/tickets/nuevo")
    driver.find_element(By.ID, "txtTitulo").send_keys("Ciclo completo: no imprime")
    elegir_opcion(driver, "cat2")
    elegir_opcion(driver, "prio-media")
    driver.find_element(By.ID, "txtDescripcion").send_keys("La impresora marca error de atasco.")
    driver.find_element(By.ID, "btnEnviarTicket").click()
    WebDriverWait(driver, 5).until(EC.visibility_of_element_located((By.ID, "folioTicket")))
    id_ticket = int(driver.current_url.rstrip("/").split("/")[-1])
    driver.find_element(By.ID, "btnSalir").click()
    # 2. Jefe de TI asigna a Ana (especialista en impresoras, sugerida)
    iniciar_sesion(driver, url_base, "jefe.ti@escuela.test")
    driver.get(f"{url_base}/ti/tickets/{id_ticket}/asignar")
    assert "Ana Torres" in driver.find_element(By.CSS_SELECTOR, ".sugerencia--recomendada").text
    driver.find_element(By.ID, "btnAsignar").click()
    mensaje(driver)
    driver.find_element(By.ID, "btnSalir").click()
    # 3. Técnico resuelve
    maximo = sql("SELECT COALESCE(MAX(id_articulo), 0) AS m FROM articulos_conocimiento")["m"]
    try:
        iniciar_sesion(driver, url_base, "tecnico@escuela.test")
        driver.find_element(By.CSS_SELECTOR, f".ticket-fila[data-id='{id_ticket}']").click()
        elegir_opcion(driver, "estado-resuelto")
        driver.find_element(By.ID, "txtSolucion").send_keys(SOLUCION)
        driver.find_element(By.ID, "btnActualizar").click()
        mensaje(driver)
        driver.find_element(By.ID, "btnSalir").click()
    finally:
        sql("DELETE FROM articulos_conocimiento WHERE id_articulo > %s", (maximo,))
    # 4. Solicitante ve el ticket resuelto y la solución
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    driver.get(f"{url_base}/tickets/{id_ticket}")
    pasos = driver.find_elements(By.CSS_SELECTOR, "#lineaTiempo .paso")
    assert [p.get_attribute("data-situacion") for p in pasos] == ["hecho", "hecho", "omitido", "hecho"]
    assert "Se limpió el sensor de papel." in driver.find_element(By.ID, "solucion").text


def test_cp023_solicitante_no_ve_el_repositorio(driver, url_base):
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    driver.get(url_base + "/tecnico/repositorio")
    assert driver.find_element(By.ID, "paginaError").text.startswith("Sin permiso")


def test_cp024_tecnico_en_celular(driver, url_base, sql):
    id_ticket = ticket_asignado(sql, "Switch del laboratorio sin enlace")
    driver.set_window_size(390, 844)
    iniciar_sesion(driver, url_base, "tecnico@escuela.test")
    driver.get(f"{url_base}/tecnico/tickets/{id_ticket}")
    assert driver.find_element(By.ID, "btnActualizar").is_displayed()
    assert driver.execute_script("return document.documentElement.scrollWidth <= window.innerWidth")
