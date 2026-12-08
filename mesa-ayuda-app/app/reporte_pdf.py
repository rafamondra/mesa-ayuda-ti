"""Reporte PDF del dashboard directivo (Fase 6).

Usa fpdf2 cuando está instalado; si no, genera un PDF 1.4 válido en Python puro.
"""

from .tickets import ETIQUETA_CANAL, ETIQUETA_ESTADO, folio

MARCA = (112, 105, 153)
MARCA_SUAVE = (234, 231, 249)
GRIS = (110, 109, 122)
REEMPLAZOS = {"—": "-", "–": "-", "…": "...", "“": '"', "”": '"', "‘": "'", "’": "'", "•": "-", "→": "->"}


def texto_pdf(valor, largo=None):
    """Deja el texto listo para las fuentes base del PDF (latin-1)."""
    texto = "" if valor is None else str(valor)
    for original, cambio in REEMPLAZOS.items():
        texto = texto.replace(original, cambio)
    texto = " ".join(texto.split())
    if largo and len(texto) > largo:
        texto = texto[:largo - 3].rstrip() + "..."
    return texto.encode("latin-1", "replace").decode("latin-1")


def _variacion(valor):
    return "" if valor is None else f" ({valor:+d}% vs periodo anterior)"


def _generar_pdf_puro(datos, filtros, generado):
    """Generador PDF 1.4 sin dependencias externas (respaldo si falta fpdf2)."""
    from .dashboard import ETIQUETA_EVALUACION, formato_duracion
    cmds = []

    def esc(t):
        return texto_pdf(t).replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)").encode("latin-1", "replace")

    def txt(x, y, sz, s, bold=False):
        f = b"/F2" if bold else b"/F1"
        cmds.append(b"BT " + f + f" {sz} Tf {x} {y} Td (".encode() + esc(s) + b") Tj ET")

    cmds.append(b"0.439 0.412 0.600 rg 40 735 515 48 re f 1 1 1 rg")
    txt(54, 760, 14, "Mesa de Ayuda TI - Reporte de operación", True)
    txt(54, 744, 9, f"Generado: {generado:%d/%m/%Y %H:%M} | " + " | ".join(f"{k}: {v}" for k, v in filtros.items()))
    cmds.append(b"0 0 0 rg")
    k = datos["kpis"]
    y = 706
    txt(40, y, 11, "Indicadores", True)
    y -= 16
    txt(46, y, 9, f"Atendidos: {k['resueltos']}{_variacion(k['variacion_resueltos'])} | Recibidos: {k['recibidos']} | Promedio: {formato_duracion(k['promedio_horas'])} | Pendientes: {k['pendientes']} ({k['rezagados']} rezago)")
    y -= 22
    txt(40, y, 11, f"Detalle ({len(datos['detalle'])})", True)
    y -= 16
    for t in datos["detalle"][:28]:
        if y < 55:
            break
        linea = f"{folio(t['id_ticket'])} | {t['fecha_creacion']:%d/%m/%Y} | {t['nombre_area']} | {ETIQUETA_ESTADO[t['estado']]} | {t['titulo']}"
        txt(46, y, 8, linea[:95])
        y -= 14

    stream = b"\n".join(cmds)
    objs = [
        b"1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj",
        b"2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj",
        b"3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 4 0 R /F2 5 0 R >> >> /Contents 6 0 R >> endobj",
        b"4 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >> endobj",
        b"5 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >> endobj",
        b"6 0 obj << /Length " + str(len(stream)).encode() + b" >> stream\n" + stream + b"\nendstream endobj",
    ]
    out = bytearray(b"%PDF-1.4\n%\xe2\xe3\xcf\xd3\n")
    offs = [0]
    for o in objs:
        offs.append(len(out))
        out.extend(o + b"\n")
    xref = len(out)
    out.extend(f"xref\n0 {len(objs) + 1}\n0000000000 65535 f \n".encode())
    for off in offs[1:]:
        out.extend(f"{off:010d} 00000 n \n".encode())
    out.extend(f"trailer << /Size {len(objs) + 1} /Root 1 0 R >>\nstartxref\n{xref}\n%%EOF\n".encode())
    return bytes(out)


def generar_pdf(datos, filtros, generado):
    """Regresa los bytes del PDF con KPIs, gráficas en tabla, equipos y detalle."""
    try:
        from fpdf import FPDF
        from fpdf.enums import XPos, YPos
        from fpdf.fonts import FontFace
    except ImportError:
        return _generar_pdf_puro(datos, filtros, generado)

    from .dashboard import ETIQUETA_EVALUACION, formato_duracion

    class ReportePDF(FPDF):
        def __init__(self):
            super().__init__(orientation="L", format="Letter")
            self.set_auto_page_break(auto=True, margin=15)
            self.set_margins(15, 15, 15)

        def header(self):
            self.set_font("Helvetica", "B", 15)
            self.set_text_color(*MARCA)
            self.cell(0, 8, "Mesa de Ayuda TI - Reporte de operación", new_x=XPos.LMARGIN, new_y=YPos.NEXT)
            self.set_draw_color(*MARCA)
            self.line(self.l_margin, self.get_y() + 1, self.w - self.r_margin, self.get_y() + 1)
            self.ln(4)
            self.set_text_color(0, 0, 0)

        def footer(self):
            self.set_y(-12)
            self.set_font("Helvetica", "", 8)
            self.set_text_color(*GRIS)
            self.cell(0, 6, texto_pdf(f"Generado el {generado:%d/%m/%Y %H:%M} · Página {self.page_no()}/{{nb}}"),
                      align="C")

        def titulo(self, texto):
            self.ln(3)
            self.set_font("Helvetica", "B", 12)
            self.set_text_color(*MARCA)
            self.cell(0, 7, texto_pdf(texto), new_x=XPos.LMARGIN, new_y=YPos.NEXT)
            self.set_text_color(0, 0, 0)
            self.set_font("Helvetica", "", 9)

        def tabla(self, encabezados, filas, anchos, vacio="Sin datos en este periodo."):
            if not filas:
                self.set_text_color(*GRIS)
                self.cell(0, 6, texto_pdf(vacio), new_x=XPos.LMARGIN, new_y=YPos.NEXT)
                self.set_text_color(0, 0, 0)
                return
            estilo = FontFace(emphasis="BOLD", color=(255, 255, 255), fill_color=MARCA)
            with self.table(col_widths=anchos, headings_style=estilo, line_height=5.5,
                            cell_fill_color=MARCA_SUAVE, cell_fill_mode="ROWS", text_align="LEFT") as tbl:
                fila = tbl.row()
                for e in encabezados:
                    fila.cell(texto_pdf(e))
                for r in filas:
                    fila = tbl.row()
                    for valor in r:
                        fila.cell(texto_pdf(valor))

    pdf = ReportePDF()
    pdf.alias_nb_pages()
    pdf.add_page()
    pdf.set_font("Helvetica", "", 10)
    pdf.cell(0, 6, texto_pdf("   ·   ".join(f"{k}: {v}" for k, v in filtros.items())),
             new_x=XPos.LMARGIN, new_y=YPos.NEXT)

    k = datos["kpis"]
    pdf.titulo("Indicadores")
    pdf.tabla(["Tickets atendidos", "Tickets recibidos", "Tiempo promedio de solución", "Pendientes hoy"],
              [[f"{k['resueltos']}{_variacion(k['variacion_resueltos'])}",
                f"{k['recibidos']}{_variacion(k['variacion_recibidos'])}",
                formato_duracion(k["promedio_horas"]),
                f"{k['pendientes']} ({k['rezagados']} con rezago)"]], (1, 1, 1, 1))

    pdf.titulo("Fallas más comunes por categoría")
    pdf.tabla(["Categoría", "Tickets", "%"],
              [[c["nombre_categoria"], c["total"], f"{c['porcentaje']}%"] for c in datos["categorias"]],
              (3, 1, 1))

    pdf.titulo("Demanda de soporte por área")
    pdf.tabla(["Área", "Edificio", "Solicitudes", "%"],
              [[a["nombre_area"], a["edificio"], a["total"], f"{a['porcentaje']}%"] for a in datos["areas"]],
              (3, 2, 1, 1))

    pdf.titulo("Canales de recepción")
    pdf.tabla(["Canal", "Tickets", "%"],
              [[ETIQUETA_CANAL[c["canal_recepcion"]], c["total"], f"{c['porcentaje']}%"] for c in datos["canales"]],
              (3, 1, 1))

    pdf.titulo("Historial por equipo de cómputo (últimos 6 meses) - evaluación de renovación")
    pdf.tabla(["Equipo", "Área", "Fallas", "Visitas a taller", "Última incidencia", "Evaluación"],
              [[f"{e['numero_inventario']} · {e['marca_modelo'] or e['tipo_equipo']}",
                f"{e['nombre_area']} · {e['edificio']}", e["fallas"], e["visitas_taller"],
                texto_pdf(e["incidencias"][0]["titulo"], 60) if e["incidencias"] else "",
                ETIQUETA_EVALUACION[e["evaluacion"]]] for e in datos["equipos"]],
              (3, 3, 1, 1.3, 4, 1.7), vacio="Ningún equipo con fallas registradas.")

    pdf.titulo(f"Detalle de tickets y cómo se resolvieron ({len(datos['detalle'])})")
    pdf.tabla(["Folio", "Fecha", "Área", "Categoría", "Estado", "Técnico", "Solución"],
              [[folio(t["id_ticket"]), f"{t['fecha_creacion']:%d/%m/%Y}", t["nombre_area"], t["nombre_categoria"],
                ETIQUETA_ESTADO[t["estado"]], t["nombre_tecnico_asignado"] or "-",
                texto_pdf(t["solucion"], 160) if t["solucion"] else "-"] for t in datos["detalle"]],
              (1.3, 1.3, 2.2, 1.5, 1.5, 1.8, 6))
    return bytes(pdf.output())
