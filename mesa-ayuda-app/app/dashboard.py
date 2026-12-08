"""Fase 6: dashboard directivo, filtros y exportación a CSV (Excel) y PDF.

Requerimientos cubiertos (Levantamiento, sección 3.4 y rol "Directivos"):
  - Dashboard en tiempo real: tickets atendidos, fallas más comunes, demanda por
    área e historial de incidencias por equipo de cómputo.
  - Filtros por día, mes o rango de fechas (y por área y edificio).
  - Consultar el detalle de cómo se resolvió cada caso.
  - Descargar reportes en PDF y en Excel/CSV.
"""
import csv
import io
from datetime import date, datetime, timedelta

from flask import Blueprint, Response, render_template, request

from .auth import login_requerido
from .db import consultar_todos, consultar_uno
from .tickets import ETIQUETA_CANAL, ETIQUETA_ESTADO, ETIQUETA_PRIORIDAD, folio

bp = Blueprint("dashboard", __name__, url_prefix="/directivo")

ROLES_DASHBOARD = ("directivo", "jefe_ti")
MAX_DIAS_RANGO = 366
DIAS_HISTORIAL_EQUIPO = 180           # ventana para evaluar la renovación (6 meses)
FALLAS_RENOVAR, FALLAS_VIGILAR = 4, 2
MESES = ("enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto",
         "septiembre", "octubre", "noviembre", "diciembre")


# --------------------------------------------------------------------------
# Reglas de negocio (funciones puras -> pruebas unitarias)
# --------------------------------------------------------------------------
def _fecha(texto):
    try:
        return date.fromisoformat(texto)
    except (TypeError, ValueError):
        return None


def periodo_desde_filtros(args, hoy):
    """Traduce los filtros de la pantalla a un periodo [desde, hasta] (ambos incluidos).

    periodo = dia   -> usa ?fecha=AAAA-MM-DD
    periodo = mes   -> usa ?mes=AAAA-MM (por omisión, el mes actual)
    periodo = rango -> usa ?desde=AAAA-MM-DD&hasta=AAAA-MM-DD
    Regresa (desde, hasta, etiqueta, error). Si hay error, usa el mes actual.
    """
    tipo = args.get("periodo") or "mes"
    mes_actual = (hoy.replace(day=1), _fin_de_mes(hoy), _nombre_mes(hoy))
    if tipo == "dia":
        dia = _fecha(args.get("fecha")) or hoy
        return dia, dia, dia.strftime("%d/%m/%Y"), None
    if tipo == "rango":
        desde, hasta = _fecha(args.get("desde")), _fecha(args.get("hasta"))
        if not desde or not hasta:
            return (*mes_actual, "Escribe las dos fechas del rango")
        if hasta < desde:
            return (*mes_actual, "La fecha final no puede ser anterior a la inicial")
        if (hasta - desde).days >= MAX_DIAS_RANGO:
            return (*mes_actual, f"El rango máximo es de {MAX_DIAS_RANGO} días")
        return desde, hasta, f"{desde:%d/%m/%Y} al {hasta:%d/%m/%Y}", None
    if tipo == "mes" and args.get("mes"):
        inicio = _fecha(args.get("mes") + "-01")
        if inicio is None:
            return (*mes_actual, "Mes no válido")
        return inicio, _fin_de_mes(inicio), _nombre_mes(inicio), None
    return (*mes_actual, None if tipo == "mes" else "Periodo no válido")


def _fin_de_mes(dia):
    siguiente = (dia.replace(day=28) + timedelta(days=4)).replace(day=1)
    return siguiente - timedelta(days=1)


def _nombre_mes(dia):
    return f"{MESES[dia.month - 1].capitalize()} {dia.year}"


def periodo_anterior(desde, hasta):
    """Periodo de la misma duración, justo antes (para comparar)."""
    dias = (hasta - desde).days + 1
    return desde - timedelta(days=dias), desde - timedelta(days=1)


def variacion(actual, anterior):
    """Cambio porcentual redondeado; None si no hay base para comparar."""
    if not anterior:
        return None
    return round((actual - anterior) * 100 / anterior)


def porcentajes(filas, campo="total"):
    """Agrega 'porcentaje' (del total) y 'ancho' (relativo al mayor) a cada fila."""
    total = sum(f[campo] for f in filas)
    mayor = max((f[campo] for f in filas), default=0)
    for f in filas:
        f["porcentaje"] = round(f[campo] * 100 / total) if total else 0
        f["ancho"] = round(f[campo] * 100 / mayor) if mayor else 0
    return filas


def evaluar_equipo(fallas_6_meses):
    """Recomendación para el directivo según las fallas de los últimos 6 meses."""
    if fallas_6_meses >= FALLAS_RENOVAR:
        return "renovar"
    if fallas_6_meses >= FALLAS_VIGILAR:
        return "vigilar"
    return "operativo"


ETIQUETA_EVALUACION = {"renovar": "Renovar equipo", "vigilar": "Vigilar", "operativo": "Operativo"}


def formato_duracion(horas):
    if horas is None:
        return "—"
    if horas < 24:
        return f"{horas:.1f} h"
    return f"{horas / 24:.1f} días"


# --------------------------------------------------------------------------
# Consultas
# --------------------------------------------------------------------------
def _filtros_sql(id_area, edificio, alias="t"):
    condiciones, parametros = [], []
    if id_area:
        condiciones.append(f"{alias}.id_area = %s")
        parametros.append(id_area)
    if edificio:
        condiciones.append(f"{alias}.edificio = %s")
        parametros.append(edificio)
    return "".join(" AND " + c for c in condiciones), parametros


def _rango(desde, hasta):
    # [desde 00:00, hasta+1 00:00) para incluir todo el último día
    return datetime.combine(desde, datetime.min.time()), datetime.combine(hasta + timedelta(days=1),
                                                                         datetime.min.time())


def datos_dashboard(desde, hasta, id_area=None, edificio=None):
    extra, p = _filtros_sql(id_area, edificio)
    inicio, fin = _rango(desde, hasta)
    # Si el periodo no ha terminado (p. ej. el mes en curso), se compara solo lo transcurrido
    corte = min(hasta, date.today()) if desde <= date.today() else hasta
    ant_inicio, ant_fin = _rango(*periodo_anterior(desde, corte))

    def contar(campo, a, b):
        return consultar_uno(
            f"SELECT COUNT(*) AS n FROM tickets t WHERE t.{campo} >= %s AND t.{campo} < %s{extra}",
            (a, b, *p))["n"]

    resueltos = contar("fecha_resolucion", inicio, fin)
    recibidos = contar("fecha_creacion", inicio, fin)
    promedio = consultar_uno(
        f"""SELECT AVG(TIMESTAMPDIFF(MINUTE, t.fecha_creacion, t.fecha_resolucion)) / 60 AS horas
              FROM tickets t WHERE t.fecha_resolucion >= %s AND t.fecha_resolucion < %s{extra}""",
        (inicio, fin, *p))["horas"]
    pendientes = consultar_uno(
        f"""SELECT COUNT(*) AS n,
                   SUM(t.id_ticket IN (SELECT id_ticket FROM vista_tickets_rezagados)) AS rezagados
              FROM tickets t WHERE t.estado <> 'resuelto'{extra}""", tuple(p))
    kpis = {
        "resueltos": resueltos,
        "variacion_resueltos": variacion(resueltos, contar("fecha_resolucion", ant_inicio, ant_fin)),
        "recibidos": recibidos,
        "variacion_recibidos": variacion(recibidos, contar("fecha_creacion", ant_inicio, ant_fin)),
        "promedio_horas": float(promedio) if promedio is not None else None,
        "pendientes": pendientes["n"],
        "rezagados": int(pendientes["rezagados"] or 0),
    }
    categorias = porcentajes(consultar_todos(
        f"""SELECT c.nombre_categoria, COUNT(*) AS total FROM tickets t
              JOIN categorias c ON c.id_categoria = t.id_categoria
             WHERE t.fecha_creacion >= %s AND t.fecha_creacion < %s{extra}
             GROUP BY c.id_categoria, c.nombre_categoria ORDER BY total DESC, c.nombre_categoria""",
        (inicio, fin, *p)))
    areas = porcentajes(consultar_todos(
        f"""SELECT a.nombre_area, t.edificio, COUNT(*) AS total FROM tickets t
              JOIN areas a ON a.id_area = t.id_area
             WHERE t.fecha_creacion >= %s AND t.fecha_creacion < %s{extra}
             GROUP BY a.id_area, a.nombre_area, t.edificio ORDER BY total DESC, a.nombre_area""",
        (inicio, fin, *p)))
    canales = porcentajes(consultar_todos(
        f"""SELECT t.canal_recepcion, COUNT(*) AS total FROM tickets t
             WHERE t.fecha_creacion >= %s AND t.fecha_creacion < %s{extra}
             GROUP BY t.canal_recepcion ORDER BY total DESC""", (inicio, fin, *p)))
    return {"kpis": kpis, "categorias": categorias, "areas": areas, "canales": canales,
            "equipos": historial_equipos(hasta, id_area, edificio),
            "detalle": detalle_tickets(desde, hasta, id_area, edificio)}


def historial_equipos(hasta, id_area=None, edificio=None, limite=10):
    """Equipos con más fallas en los 6 meses que terminan en 'hasta'."""
    extra, p = _filtros_sql(id_area, edificio)
    inicio = datetime.combine(hasta - timedelta(days=DIAS_HISTORIAL_EQUIPO), datetime.min.time())
    _, fin = _rango(hasta, hasta)
    equipos = consultar_todos(
        f"""SELECT e.id_equipo, e.numero_inventario, e.tipo_equipo, e.marca_modelo, a.nombre_area,
                   a.edificio, COUNT(*) AS fallas,
                   SUM(EXISTS (SELECT 1 FROM historial_tickets h WHERE h.id_ticket = t.id_ticket
                                AND h.estado_nuevo = 'en_taller')) AS visitas_taller
              FROM tickets t
              JOIN equipos e ON e.id_equipo = t.id_equipo
              JOIN areas a ON a.id_area = e.id_area
             WHERE t.fecha_creacion >= %s AND t.fecha_creacion < %s{extra}
             GROUP BY e.id_equipo, e.numero_inventario, e.tipo_equipo, e.marca_modelo, a.nombre_area, a.edificio
             ORDER BY fallas DESC, e.numero_inventario LIMIT {int(limite)}""", (inicio, fin, *p))
    if not equipos:
        return []
    marcadores = ", ".join(["%s"] * len(equipos))
    incidencias = {}
    for fila in consultar_todos(
            f"""SELECT t.id_equipo, t.id_ticket, t.titulo, t.estado, t.fecha_creacion, t.solucion
                  FROM tickets t WHERE t.id_equipo IN ({marcadores})
                 ORDER BY t.fecha_creacion DESC""", tuple(e["id_equipo"] for e in equipos)):
        incidencias.setdefault(fila["id_equipo"], []).append(fila)
    for e in equipos:
        e["visitas_taller"] = int(e["visitas_taller"] or 0)
        e["evaluacion"] = evaluar_equipo(e["fallas"])
        e["incidencias"] = incidencias.get(e["id_equipo"], [])
    return equipos


def detalle_tickets(desde, hasta, id_area=None, edificio=None):
    """Tickets creados en el periodo, con cómo se resolvió cada uno."""
    extra, p = _filtros_sql(id_area, edificio, alias="d")
    inicio, fin = _rango(desde, hasta)
    return consultar_todos(
        f"""SELECT d.id_ticket, d.titulo, d.fecha_creacion, d.fecha_resolucion, d.nombre_area,
                   d.edificio, d.nombre_categoria, d.numero_inventario, d.prioridad, d.canal_recepcion,
                   d.estado, d.nombre_tecnico_asignado, d.nombre_usuario_afectado, d.solucion,
                   TIMESTAMPDIFF(MINUTE, d.fecha_creacion, d.fecha_resolucion) / 60 AS horas
              FROM vista_tickets_detalle d
             WHERE d.fecha_creacion >= %s AND d.fecha_creacion < %s{extra}
             ORDER BY d.fecha_creacion DESC, d.id_ticket DESC""", (inicio, fin, *p))


def _leer_filtros():
    hoy = date.today()
    desde, hasta, etiqueta, error = periodo_desde_filtros(request.args, hoy)
    id_area = request.args.get("area", type=int)
    edificio = (request.args.get("edificio") or "").strip() or None
    return {"desde": desde, "hasta": hasta, "etiqueta": etiqueta, "error": error,
            "id_area": id_area, "edificio": edificio}


def _nombre_area(id_area):
    if not id_area:
        return "Todas las áreas"
    fila = consultar_uno("SELECT nombre_area FROM areas WHERE id_area = %s", (id_area,))
    return fila["nombre_area"] if fila else "Área desconocida"


# --------------------------------------------------------------------------
# Vistas
# --------------------------------------------------------------------------
def pagina_dashboard():
    """La usa principal.inicio_directivo (la pantalla de inicio del directivo)."""
    from flask import flash
    f = _leer_filtros()
    if f["error"]:
        flash(f["error"] + ". Se muestra el mes actual.", "error")
    datos = datos_dashboard(f["desde"], f["hasta"], f["id_area"], f["edificio"])
    areas = consultar_todos("SELECT id_area, nombre_area FROM areas ORDER BY nombre_area")
    edificios = [e["edificio"] for e in consultar_todos("SELECT DISTINCT edificio FROM areas ORDER BY edificio")]
    parametros = {k: v for k, v in request.args.items() if v}
    return render_template("dashboard/inicio.html", f=f, datos=datos, areas=areas, edificios=edificios,
                           parametros=parametros, actualizado=datetime.now(),
                           formato_duracion=formato_duracion, ETIQUETA_EVALUACION=ETIQUETA_EVALUACION,
                           hoy=date.today()), (400 if f["error"] else 200)


COLUMNAS_CSV = ["Folio", "Fecha de reporte", "Área", "Edificio", "Categoría", "Equipo", "Prioridad",
                "Canal", "Estado", "Usuario afectado", "Técnico", "Fecha de resolución",
                "Horas para resolver", "Solución"]


def filas_csv(detalle):
    for t in detalle:
        yield [folio(t["id_ticket"]), t["fecha_creacion"].strftime("%Y-%m-%d %H:%M"), t["nombre_area"],
               t["edificio"], t["nombre_categoria"], t["numero_inventario"] or "",
               ETIQUETA_PRIORIDAD[t["prioridad"]], ETIQUETA_CANAL[t["canal_recepcion"]],
               ETIQUETA_ESTADO[t["estado"]], t["nombre_usuario_afectado"], t["nombre_tecnico_asignado"] or "",
               t["fecha_resolucion"].strftime("%Y-%m-%d %H:%M") if t["fecha_resolucion"] else "",
               f"{float(t['horas']):.1f}" if t["horas"] is not None else "", t["solucion"] or ""]


@bp.route("/exportar.csv")
@login_requerido(*ROLES_DASHBOARD)
def exportar_csv():
    f = _leer_filtros()
    salida = io.StringIO()
    escritor = csv.writer(salida)
    escritor.writerow(COLUMNAS_CSV)
    escritor.writerows(filas_csv(detalle_tickets(f["desde"], f["hasta"], f["id_area"], f["edificio"])))
    # BOM para que Excel abra bien los acentos
    contenido = "﻿" + salida.getvalue()
    nombre = f"reporte_tickets_{f['desde']:%Y%m%d}_{f['hasta']:%Y%m%d}.csv"
    return Response(contenido.encode("utf-8"), mimetype="text/csv",
                    headers={"Content-Disposition": f'attachment; filename="{nombre}"'})


@bp.route("/exportar.pdf")
@login_requerido(*ROLES_DASHBOARD)
def exportar_pdf():
    from .reporte_pdf import generar_pdf
    f = _leer_filtros()
    datos = datos_dashboard(f["desde"], f["hasta"], f["id_area"], f["edificio"])
    filtros = {"Periodo": f["etiqueta"], "Área": _nombre_area(f["id_area"]),
               "Edificio": f["edificio"] or "Todos"}
    contenido = generar_pdf(datos, filtros, datetime.now())
    nombre = f"reporte_mesa_ayuda_{f['desde']:%Y%m%d}_{f['hasta']:%Y%m%d}.pdf"
    return Response(contenido, mimetype="application/pdf",
                    headers={"Content-Disposition": f'attachment; filename="{nombre}"'})
