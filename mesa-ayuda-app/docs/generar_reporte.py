"""Genera el reporte de pruebas en Word a partir de los resultados de pytest.

Uso (desde la carpeta del proyecto, con el venv activado):

    pytest tests -v --junitxml=evidencias_pruebas/resultados.xml
    python docs/generar_reporte.py

Lee:
  - evidencias_pruebas/resultados.xml   (resultados de pytest)
  - docs/matriz_pruebas.md              (descripción de cada caso)
  - evidencias_pruebas/*.png            (capturas de Selenium)
Escribe:
  - docs/Reporte_de_pruebas.docx

Se puede volver a correr en cada fase: así el reporte sirve también como
prueba de regresión.
"""
import datetime
import json
import os
import platform
import re
import sys
import xml.etree.ElementTree as ET

from docx import Document
from docx.enum.section import WD_ORIENT
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EVIDENCIAS = os.path.join(RAIZ, "evidencias_pruebas")
XML_RESULTADOS = os.path.join(EVIDENCIAS, "resultados.xml")
MATRIZ = os.path.join(RAIZ, "docs", "matriz_pruebas.md")
SALIDA = os.path.join(RAIZ, "docs", "Reporte_de_pruebas.docx")

MARCA = RGBColor(0x70, 0x69, 0x99)
GRIS = RGBColor(0x6E, 0x6D, 0x7A)
UMBRAL_APROBACION = 95.0

# ---- Se actualiza al cerrar cada fase -------------------------------------
SUBTITULO = ("Sistema de Mesa de Ayuda TI · Fases 1 a 7: sistema completo (acceso por rol, "
             "tickets, consola de TI, técnico, autoayuda, notificaciones, WhatsApp simulado, "
             "dashboard directivo con exportación y refuerzo de seguridad: CSRF, límite de intentos y API)")
OBJETIVO = (
    "Verificar que los módulos construidos cumplen lo especificado y validar que resuelven "
    "los requerimientos del levantamiento: (a) cada perfil de usuario (solicitante, jefe de "
    "área, técnico, líder técnico, jefe de TI y directivo) solo accede a lo que le corresponde; "
    "(b) el solicitante puede reportar una falla con sus datos obligatorios, prioridad y foto, "
    "un jefe de área puede reportar a nombre de un colaborador, y ambos pueden seguir el estado "
    "del ticket (requerimientos 3.1 y 3.2); (c) el Jefe de TI recibe todas las solicitudes, "
    "aprueba y asigna con una sugerencia de técnico según especialidad, disponibilidad, nivel "
    "y carga, y recibe alertas de rezago balanceadas (3.2); (d) el técnico actualiza el estado "
    "en vivo, documenta la solución para cerrar y la guarda en el repositorio interno privado "
    "(3.2 y 3.3); (e) el usuario resuelve fallas comunes con guías visuales paso a paso y, si no "
    "funcionan, levanta el reporte con los datos precargados; recibe avisos de avance y cierre "
    "en un centro de notificaciones; y un mensaje de WhatsApp de un número registrado crea un "
    "ticket automático (canal simulado, porque el sistema opera solo en red local); (f) el "
    "directivo consulta en un dashboard los tickets atendidos, las fallas más comunes, la demanda "
    "por área y el historial por equipo, filtra por día, mes, rango, área y edificio, ve cómo se "
    "resolvió cada caso y descarga el reporte en PDF y en Excel/CSV (3.4). "
    "Se incluyen pruebas de tres niveles del modelo V:")
QUE_SE_PRUEBA = {
    "unitarias": "contraseñas, pantalla por rol, validación del formulario de tickets, "
                 "permisos para ver un ticket, extensiones de foto, línea de tiempo, "
                 "sugerencia de técnico, alertas balanceadas, cambios de estado permitidos, "
                 "conversión de la solución en pasos, clasificación de mensajes de WhatsApp, "
                 "títulos automáticos, teléfonos, pasos de guías, filtros de periodo, "
                 "variaciones y porcentajes del dashboard y evaluación de renovación de equipos.",
}
FUERA_DE_ALCANCE = ("conexión real con WhatsApp Business (requiere internet y cuenta de Meta), "
                    "pruebas de carga y pruebas de penetración.")
FLUJOS_PRINCIPALES = ("CI-02", "CI-09", "CI-10", "CI-12", "CI-17", "CP-002", "CP-005",
                      "CP-007", "CP-009", "CI-28", "CP-013", "CP-014",
                      "CI-43", "CP-022", "CI-53", "CI-63", "CP-026", "CP-028", "CP-029",
                      "CI-66", "CI-73", "CI-74", "CP-031", "CP-035", "CI-77", "CI-78")
NOMBRE_ENTREGA = "el sistema completo (fases 1 a 7)"
SIGUIENTE = "la entrega final del proyecto"
ESTADOS = {
    "pasa": ("✅ Pasa", "E3F5F7"),
    "falla": ("❌ Falla", "FEE2E2"),
    "omitida": ("⚠ No ejecutada", "FEF3C7"),
    "bloqueada": ("⚠ Bloqueada", "FEF3C7"),
}


# ---------------------------------------------------------------- datos

def leer_matriz():
    """Regresa {ID: {nivel, descripcion, entrada, esperado}} desde el .md."""
    casos = {}
    with open(MATRIZ, encoding="utf-8") as f:
        for linea in f:
            celdas = [c.strip() for c in linea.strip().strip("|").split("|")]
            if len(celdas) >= 6 and re.match(r"^C[UIP]-\w+$", celdas[0]):
                casos[celdas[0]] = {
                    "nivel": celdas[1], "descripcion": celdas[2],
                    "entrada": celdas[3], "esperado": celdas[4],
                }
    return casos


def id_desde_nombre(nombre):
    """test_ci02b_algo[param] -> CI-02b ; test_cp001_algo -> CP-001"""
    m = re.match(r"test_(c[uip])(\d+[a-z]?)_", nombre)
    if not m:
        return None
    return f"{m.group(1).upper()}-{m.group(2)}"


def leer_resultados():
    """Agrupa los resultados de pytest por ID de caso."""
    arbol = ET.parse(XML_RESULTADOS)
    por_caso = {}
    for tc in arbol.iter("testcase"):
        nombre = tc.get("name", "")
        id_caso = id_desde_nombre(nombre)
        if id_caso is None:
            continue
        if tc.find("failure") is not None or tc.find("error") is not None:
            nodo = tc.find("failure") if tc.find("failure") is not None else tc.find("error")
            mensaje = (nodo.get("message") or nodo.text or "").strip()
            # Un error al preparar la prueba (p. ej. no abrió el navegador) no es
            # un defecto del sistema: el caso queda bloqueado.
            estado = "bloqueada" if mensaje.startswith("failed on setup") else "falla"
            detalle = mensaje.splitlines()[0][:160] if mensaje else "Error sin mensaje"
        elif tc.find("skipped") is not None:
            estado, detalle = "omitida", (tc.find("skipped").get("message") or "")[:300]
        else:
            estado, detalle = "pasa", ""
        caso = por_caso.setdefault(id_caso, {"variantes": [], "tiempo": 0.0,
                                             "funcion": nombre.split("[")[0]})
        caso["variantes"].append((nombre, estado, detalle))
        caso["tiempo"] += float(tc.get("time", 0) or 0)

    for caso in por_caso.values():
        estados = [v[1] for v in caso["variantes"]]
        total = len(estados)
        pasan = estados.count("pasa")
        if "falla" in estados:
            caso["estado"] = "falla"
        elif "bloqueada" in estados:
            caso["estado"] = "bloqueada"
        elif pasan == total:
            caso["estado"] = "pasa"
        else:
            caso["estado"] = "omitida"
        fallos = [v for v in caso["variantes"] if v[1] != "pasa"]
        if caso["estado"] == "pasa":
            caso["real"] = ("Coincide con lo esperado" if total == 1
                            else f"Coincide con lo esperado en las {total} variantes")
        else:
            prefijo = "" if total == 1 else f"{pasan} de {total} variantes pasaron. "
            caso["real"] = prefijo + (fallos[0][2][:110] if fallos and fallos[0][2] else "")
    return por_caso


def leer_ambiente():
    ambiente = [
        ("Sistema operativo", platform.platform()),
        ("Python", platform.python_version()),
    ]
    try:
        from importlib.metadata import version
        ambiente.append(("Flask / pytest / Selenium",
                         f"{version('flask')} / {version('pytest')} / {version('selenium')}"))
    except Exception:
        pass
    ruta_nav = os.path.join(EVIDENCIAS, "navegador.json")
    if os.path.exists(ruta_nav):
        with open(ruta_nav, encoding="utf-8") as f:
            nav = json.load(f)
        ambiente.append(("Navegador", f"{nav.get('navegador', '').title()} {nav.get('version', '')}"))
    try:
        sys.path.insert(0, RAIZ)
        import pymysql
        from config import Config
        con = pymysql.connect(host=Config.DB_HOST, port=Config.DB_PORT, user=Config.DB_USER,
                              password=Config.DB_PASSWORD, database=Config.DB_NAME)
        with con.cursor() as c:
            c.execute("SELECT VERSION()")
            ambiente.append(("Base de datos", f"MySQL/MariaDB {c.fetchone()[0]} · base {Config.DB_NAME}"))
        con.close()
    except Exception:
        ambiente.append(("Base de datos", "MySQL/MariaDB · base mesa_ayuda"))
    ambiente.append(("Ambiente", "Desarrollo local (servidor Flask en 127.0.0.1)"))
    return ambiente


# ---------------------------------------------------------- formato Word

def sombrear(celda, color_hex):
    tcPr = celda._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), color_hex)
    tcPr.append(shd)


def repetir_encabezado(fila):
    trPr = fila._tr.get_or_add_trPr()
    el = OxmlElement("w:tblHeader")
    el.set(qn("w:val"), "true")
    trPr.append(el)


def texto_celda(celda, texto, negrita=False, tam=9, color=None):
    celda.text = ""
    p = celda.paragraphs[0]
    p.paragraph_format.space_after = Pt(0)
    run = p.add_run(texto)
    run.bold = negrita
    run.font.size = Pt(tam)
    if color:
        run.font.color.rgb = color


def tabla(doc, encabezados, filas, anchos_cm, colores_fila=None):
    t = doc.add_table(rows=1, cols=len(encabezados))
    t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    t.autofit = False
    tblPr = t._tbl.tblPr
    layout = OxmlElement("w:tblLayout")
    layout.set(qn("w:type"), "fixed")
    tblPr.append(layout)
    for i, enc in enumerate(encabezados):
        c = t.rows[0].cells[i]
        texto_celda(c, enc, negrita=True, color=RGBColor(0xFF, 0xFF, 0xFF))
        sombrear(c, "706999")
    repetir_encabezado(t.rows[0])
    for n, fila in enumerate(filas):
        celdas = t.add_row().cells
        for i, valor in enumerate(fila):
            texto_celda(celdas[i], str(valor))
        if colores_fila and colores_fila[n]:
            sombrear(celdas[colores_fila[n][0]], colores_fila[n][1])
    for i, ancho in enumerate(anchos_cm):
        t.columns[i].width = Cm(ancho)
    for fila in t.rows:
        for i, ancho in enumerate(anchos_cm):
            fila.cells[i].width = Cm(ancho)
    return t


def configurar(doc):
    estilo = doc.styles["Normal"]
    estilo.font.name = "Calibri"
    estilo.font.size = Pt(11)
    estilo.paragraph_format.space_after = Pt(6)
    for nombre, tam in (("Title", 24), ("Heading 1", 16), ("Heading 2", 13)):
        s = doc.styles[nombre]
        s.font.name = "Calibri"
        s.font.size = Pt(tam)
        s.font.bold = True
        s.font.color.rgb = MARCA
        s.paragraph_format.space_before = Pt(14 if nombre != "Title" else 0)
        s.paragraph_format.space_after = Pt(6)
        s.paragraph_format.keep_with_next = True
    sec = doc.sections[0]
    sec.page_width, sec.page_height = Cm(21.59), Cm(27.94)  # carta
    for lado in ("left_margin", "right_margin", "top_margin", "bottom_margin"):
        setattr(sec, lado, Cm(2.2))


# ------------------------------------------------------------- reporte

def generar():
    if not os.path.exists(XML_RESULTADOS):
        sys.exit("No encuentro evidencias_pruebas/resultados.xml. Corre primero:\n"
                 "  pytest tests -v --junitxml=evidencias_pruebas/resultados.xml")
    matriz = leer_matriz()
    resultados = leer_resultados()
    ids = [i for i in matriz if i in resultados] + sorted(set(resultados) - set(matriz))

    total = len(ids)
    pasan = sum(1 for i in ids if resultados[i]["estado"] == "pasa")
    fallan = sum(1 for i in ids if resultados[i]["estado"] == "falla")
    bloqueadas = sum(1 for i in ids if resultados[i]["estado"] == "bloqueada")
    omitidas = total - pasan - fallan - bloqueadas
    porcentaje = (pasan / total * 100) if total else 0
    ejecuciones = sum(len(resultados[i]["variantes"]) for i in ids)
    hoy = datetime.datetime.now()

    doc = Document()
    configurar(doc)

    doc.add_paragraph("Reporte de pruebas", style="Title")
    p = doc.add_paragraph()
    r = p.add_run(SUBTITULO)
    r.font.size = Pt(12)
    r.font.color.rgb = GRIS
    doc.add_paragraph(f"Fecha de ejecución: {hoy:%d/%m/%Y %H:%M}")

    # 1. Objetivo y alcance
    doc.add_heading("1. Objetivo y alcance", level=1)
    doc.add_paragraph(OBJETIVO)
    for nivel, texto in (
        ("Unitarias (caja blanca): ", "funciones aisladas, sin base de datos: " + QUE_SE_PRUEBA["unitarias"]),
        ("Integración: ", "aplicación Flask y base de datos MySQL trabajando juntas, mediante el cliente de pruebas."),
        ("Sistema (caja negra, Selenium): ", "flujos completos en el navegador como lo haría un usuario real, con captura de evidencia."),
    ):
        par = doc.add_paragraph(style="List Bullet")
        par.add_run(nivel).bold = True
        par.add_run(texto)
    doc.add_paragraph("Fuera de alcance en esta entrega: " + FUERA_DE_ALCANCE)

    # 2. Ambiente
    doc.add_heading("2. Ambiente de pruebas", level=1)
    tabla(doc, ["Elemento", "Detalle"], leer_ambiente(), [5, 12.2])
    doc.add_paragraph()
    doc.add_paragraph("Datos de prueba: usuarios de ejemplo de mesa_ayuda.sql (contraseña demo1234).")

    # 3. Resumen
    doc.add_heading("3. Resumen de resultados", level=1)
    tabla(doc, ["Casos totales", "Pasan", "Fallan", "Bloqueados / no ejecutados", "% de aprobación"],
          [[total, pasan, fallan, bloqueadas + omitidas, f"{porcentaje:.1f} %"]], [3.2, 2.6, 2.6, 4.8, 4])
    doc.add_paragraph()
    doc.add_paragraph(
        f"Los {total} casos se ejecutaron como {ejecuciones} pruebas automatizadas "
        "(algunos casos se prueban con varias entradas, por ejemplo uno por cada rol).")

    por_nivel = {}
    for i in ids:
        nivel = matriz.get(i, {}).get("nivel", "Otro").split(" (")[0]
        d = por_nivel.setdefault(nivel, [0, 0, 0])
        d[0] += 1
        d[1] += resultados[i]["estado"] == "pasa"
        d[2] += resultados[i]["estado"] == "falla"
    tabla(doc, ["Nivel de prueba", "Casos", "Pasan", "Fallan"],
          [[k, v[0], v[1], v[2]] for k, v in por_nivel.items()], [6.2, 3.6, 3.6, 3.6])

    # 4. Matriz de casos
    doc.add_heading("4. Matriz de casos de prueba (ISO/IEC/IEEE 29119)", level=1)
    filas, colores = [], []
    for i in ids:
        m = matriz.get(i, {})
        r = resultados[i]
        texto, color = ESTADOS[r["estado"]]
        filas.append([i, m.get("nivel", ""), m.get("descripcion", r["funcion"]),
                      m.get("entrada", ""), m.get("esperado", ""), r["real"], texto])
        colores.append((6, color))
    tabla(doc, ["ID", "Nivel", "Descripción", "Entrada", "Resultado esperado",
                "Resultado real", "Estado"],
          filas, [1.5, 2.1, 3.1, 2.9, 2.9, 2.8, 2.0], colores)

    # 5. Defectos
    doc.add_heading("5. Defectos encontrados", level=1)
    defectos = [i for i in ids if resultados[i]["estado"] == "falla"]
    if defectos:
        filas = []
        for n, i in enumerate(defectos, 1):
            r = resultados[i]
            detalle = "; ".join(v[2] for v in r["variantes"] if v[1] == "falla")[:400]
            severidad = "Crítica" if i.startswith("CP") or "login_valido" in r["funcion"] else "Media"
            filas.append([f"DEF-{n:02d}", i, detalle, severidad, "Abierto"])
        tabla(doc, ["ID", "Caso", "Descripción del defecto", "Severidad", "Estado"],
              filas, [1.8, 1.8, 9.4, 2.2, 2])
    else:
        doc.add_paragraph("No se encontraron defectos en esta ejecución.")
    bloq = [i for i in ids if resultados[i]["estado"] == "bloqueada"]
    if bloq:
        doc.add_paragraph(
            f"Casos bloqueados ({', '.join(bloq)}): no se pudieron ejecutar por un problema del "
            "ambiente de pruebas (el navegador no inició), no por un defecto del sistema. "
            "Deben repetirse en un equipo con Google Chrome instalado.")
    doc.add_paragraph(
        "Defecto detectado durante el desarrollo (ya corregido): al importar mesa_ayuda.sql "
        "desde la consola, los acentos se guardaban mal (\"MÃ©ndez\" en lugar de \"Méndez\"). "
        "Se agregó SET NAMES utf8mb4 al script y el caso CI-02b para detectarlo si vuelve a pasar.")

    # 6. Evidencias
    capturas = [(i, resultados[i]) for i in ids if i.startswith("CP")]
    capturas = [(i, r, os.path.join(EVIDENCIAS, r["funcion"] + ".png")) for i, r in capturas]
    capturas = [c for c in capturas if os.path.exists(c[2])]
    if capturas:
        doc.add_heading("6. Evidencias (capturas de Selenium)", level=1)
        doc.add_paragraph("Captura tomada por Selenium al terminar cada caso de prueba de sistema.")
        for i, r, ruta in capturas:
            doc.add_heading(f"{i} · {matriz.get(i, {}).get('descripcion', '')}", level=2)
            ancho = Cm(6.5) if "celular" in r["funcion"] else Cm(15)
            doc.add_picture(ruta, width=ancho)
            doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
            p = doc.add_paragraph(f"Estado: {ESTADOS[r['estado']][0]}")
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            p.runs[0].font.size = Pt(9)
            p.runs[0].font.color.rgb = GRIS

    # 7. Análisis
    doc.add_heading(f"{7 if capturas else 6}. Análisis de resultados y decisión", level=1)
    criterios = [
        ("Cero defectos críticos abiertos", fallan == 0),
        (f"Porcentaje de casos aprobados ≥ {UMBRAL_APROBACION:.0f} %", porcentaje >= UMBRAL_APROBACION),
        ("Flujos principales funcionando (" + ", ".join(FLUJOS_PRINCIPALES) + ")",
         all(resultados[i]["estado"] == "pasa" for i in ids if i in FLUJOS_PRINCIPALES)),
        ("Pruebas de sistema ejecutadas en navegador real",
         any(i.startswith("CP") for i in ids)
         and all(resultados[i]["estado"] in ("pasa", "falla") for i in ids if i.startswith("CP"))),
    ]
    tabla(doc, ["Criterio de salida", "¿Se cumple?"],
          [[c, "Sí" if ok else "No"] for c, ok in criterios], [13.2, 4],
          [(1, "E3F5F7" if ok else "FEE2E2") for _, ok in criterios])
    doc.add_paragraph()
    if all(ok for _, ok in criterios):
        doc.add_paragraph(
            f"Decisión: se aceptan {NOMBRE_ENTREGA}. Se cumplen todos los criterios de "
            f"salida, por lo que se puede avanzar a {SIGUIENTE}. Todas estas pruebas "
            "se vuelven a ejecutar en cada fase como pruebas de regresión.")
    elif fallan == 0:
        doc.add_paragraph(
            "Decisión: pendiente. No hay defectos abiertos, pero hay casos bloqueados que deben "
            "ejecutarse antes de aceptar la entrega.")
    else:
        doc.add_paragraph(
            "Decisión: la entrega todavía no se acepta. Hay que corregir los defectos listados en la "
            "sección 5 y repetir la ejecución antes de avanzar a la siguiente fase.")

    doc.save(SALIDA)
    print(f"Reporte generado: {SALIDA}")
    print(f"{total} casos · {pasan} pasan · {fallan} fallan · {bloqueadas + omitidas} bloqueados/no ejecutados")


if __name__ == "__main__":
    generar()
