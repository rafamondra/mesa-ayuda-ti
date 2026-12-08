"""Pruebas de SISTEMA (caja negra) con Selenium de la Fase 6: dashboard directivo.
Los tickets se preparan en marzo de 2020 para no mezclarse con otros datos."""
import urllib.request

from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.select import Select
from selenium.webdriver.support.ui import WebDriverWait

from ayudas_selenium import iniciar_sesion


def preparar_marzo(sql):
    """Arrange: 3 fallas de impresora (Control Escolar) y 1 de red (Recursos Humanos)."""
    for dia, categoria, area, edificio, equipo in [(2, 2, 2, "Edificio B", 2), (9, 2, 2, "Edificio B", 2),
                                                   (16, 2, 2, "Edificio B", 2), (20, 1, 3, "Edificio C", None)]:
        sql("""INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area,
                   edificio, id_categoria, id_equipo, estado, id_tecnico_asignado, solucion,
                   fecha_creacion, fecha_resolucion)
               VALUES ('Falla para el dashboard', 'Prueba', 6, 6, %s, %s, %s, %s, 'resuelto', 3,
                       'Se resolvió en la prueba del dashboard.', %s, %s)""",
            (area, edificio, categoria, equipo, f"2020-03-{dia:02d} 09:00", f"2020-03-{dia:02d} 13:00"))


def valor(driver, id_kpi):
    return driver.find_element(By.CSS_SELECTOR, f"#{id_kpi} .kpi__valor").text


def test_cp031_directivo_consulta_metricas_del_mes(driver, url_base, sql):
    preparar_marzo(sql)
    iniciar_sesion(driver, url_base, "directora@escuela.test")
    assert driver.find_element(By.ID, "tituloPanel").text == "Métricas operativas"
    driver.get(url_base + "/directivo?periodo=mes&mes=2020-03")
    assert driver.find_element(By.ID, "etiquetaPeriodo").text == "Marzo 2020"
    assert (valor(driver, "kpiResueltos"), valor(driver, "kpiRecibidos"), valor(driver, "kpiPromedio")) == ("4", "4", "4.0 h")
    assert "3 tickets (75%)" in driver.find_element(By.ID, "graficaCategorias").text
    assert "Control Escolar (Edificio B)" in driver.find_element(By.ID, "graficaAreas").text


def test_cp032_filtrar_por_area(driver, url_base, sql):
    preparar_marzo(sql)
    iniciar_sesion(driver, url_base, "directora@escuela.test")
    driver.get(url_base + "/directivo?periodo=mes&mes=2020-03")
    Select(driver.find_element(By.ID, "selArea")).select_by_visible_text("Recursos Humanos")
    driver.find_element(By.ID, "btnFiltrar").click()
    WebDriverWait(driver, 10).until(EC.url_contains("area=3"))
    assert valor(driver, "kpiRecibidos") == "1"
    assert "Impresoras" not in driver.find_element(By.ID, "graficaCategorias").text


def test_cp033_filtrar_por_rango_de_fechas(driver, url_base, sql):
    preparar_marzo(sql)
    iniciar_sesion(driver, url_base, "jefe.ti@escuela.test")
    driver.find_element(By.ID, "menuMetricas").click()
    WebDriverWait(driver, 10).until(EC.url_contains("/directivo"))
    Select(driver.find_element(By.ID, "selPeriodo")).select_by_value("rango")
    assert driver.find_element(By.ID, "txtDesde").is_displayed() and not driver.find_element(By.ID, "txtMes").is_displayed()
    # Los campos de fecha dependen del idioma del navegador: se llenan con JavaScript
    driver.execute_script("document.getElementById('txtDesde').value='2020-03-01';"
                          "document.getElementById('txtHasta').value='2020-03-10';")
    driver.find_element(By.ID, "btnFiltrar").click()
    WebDriverWait(driver, 5).until(EC.text_to_be_present_in_element((By.ID, "etiquetaPeriodo"), "01/03/2020 al 10/03/2020"))
    assert valor(driver, "kpiRecibidos") == "2"


def test_cp034_historial_de_equipo_y_renovacion(driver, url_base, sql):
    preparar_marzo(sql)
    iniciar_sesion(driver, url_base, "directora@escuela.test")
    driver.get(url_base + "/directivo?periodo=mes&mes=2020-03")
    equipo = driver.find_element(By.ID, "equipo2")
    assert equipo.get_attribute("data-evaluacion") == "vigilar"            # 3 fallas en 6 meses
    equipo.find_element(By.TAG_NAME, "summary").click()
    assert "Se resolvió en la prueba del dashboard." in equipo.find_element(By.CSS_SELECTOR, ".historial").text


def test_cp035_exportar_csv_y_pdf(driver, url_base, sql):
    preparar_marzo(sql)
    iniciar_sesion(driver, url_base, "directora@escuela.test")
    driver.get(url_base + "/directivo?periodo=mes&mes=2020-03")
    galleta = "; ".join(f"{c['name']}={c['value']}" for c in driver.get_cookies())
    descargas = {}
    for boton in ("btnExportarCsv", "btnExportarPdf"):
        enlace = driver.find_element(By.ID, boton).get_attribute("href")
        assert "mes=2020-03" in enlace                                       # el reporte respeta los filtros
        with urllib.request.urlopen(urllib.request.Request(enlace, headers={"Cookie": galleta})) as r:
            descargas[boton] = (r.headers["Content-Type"], r.read())
    tipo, csv = descargas["btnExportarCsv"]
    assert tipo.startswith("text/csv") and csv.decode("utf-8-sig").count("\n") == 5
    tipo, pdf = descargas["btnExportarPdf"]
    assert tipo == "application/pdf" and pdf.startswith(b"%PDF")


def test_cp036_solicitante_no_ve_metricas_y_dashboard_en_celular(driver, url_base):
    iniciar_sesion(driver, url_base, "usuario@escuela.test")
    driver.get(url_base + "/directivo")
    assert driver.find_element(By.ID, "paginaError").text.strip().startswith("Sin permiso")
    driver.delete_all_cookies()                     # la página de error no tiene menú: se cierra la sesión así
    driver.set_window_size(390, 844)
    iniciar_sesion(driver, url_base, "directora@escuela.test")
    assert driver.execute_script("return document.documentElement.scrollWidth <= window.innerWidth")
    assert driver.find_element(By.ID, "btnExportarPdf").is_displayed()
