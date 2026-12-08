"""Fase 4: vista del técnico y repositorio interno privado.

Requerimientos cubiertos (Levantamiento, sección 3.2 y 3.3):
  - El técnico actualiza el estado en vivo: en proceso, equipo en taller, resuelto.
  - Al cambiar de estado se notifica al usuario (notificaciones de avance y cierre).
  - Se documenta cómo se resolvió (detalle de solución consultable después).
  - Repositorio interno: biblioteca privada por categoría, NO visible para solicitantes.
"""
from flask import (Blueprint, abort, flash, redirect, render_template,
                   request, session, url_for)

from .auth import login_requerido
from .db import consultar_todos, consultar_uno, transaccion
from .tickets import ETIQUETA_ESTADO, folio

bp = Blueprint("tecnico", __name__, url_prefix="/tecnico")

ROLES_TECNICOS = ("tecnico", "lider_tecnico")
ROLES_REPOSITORIO = ("tecnico", "lider_tecnico", "jefe_ti")
LARGO_MIN_SOLUCION = 20

# Desde qué estado se puede pasar a cuál (el técnico no regresa un ticket a "en espera")
TRANSICIONES = {
    "en_espera": set(),                       # primero debe aprobarlo y asignarlo TI
    "en_proceso": {"en_taller", "resuelto"},
    "en_taller": {"en_proceso", "resuelto"},
    "resuelto": set(),                        # un ticket cerrado ya no cambia
}


# --------------------------------------------------------------------------
# Reglas de negocio (funciones puras -> pruebas unitarias)
# --------------------------------------------------------------------------
def validar_cambio_estado(estado_actual, estado_nuevo, solucion):
    """Regresa un mensaje de error o None si el cambio es válido."""
    if estado_nuevo not in ETIQUETA_ESTADO:
        return "Estado desconocido"
    if estado_nuevo not in TRANSICIONES.get(estado_actual, set()):
        return (f"No se puede pasar de «{ETIQUETA_ESTADO[estado_actual]}» "
                f"a «{ETIQUETA_ESTADO[estado_nuevo]}»")
    if estado_nuevo == "resuelto" and len((solucion or "").strip()) < LARGO_MIN_SOLUCION:
        return (f"Para cerrar el ticket documenta la solución "
                f"(mínimo {LARGO_MIN_SOLUCION} caracteres)")
    return None


def puede_atender(id_usuario, rol, ticket):
    """El técnico asignado atiende su ticket; el Jefe de TI y los líderes, cualquiera."""
    if rol in ("jefe_ti", "lider_tecnico"):
        return True
    return rol == "tecnico" and ticket["id_tecnico_asignado"] == id_usuario


def solucion_a_pasos(solucion, maximo=500):
    """Convierte el texto de la solución en pasos para el repositorio.

    Cada renglón no vacío es un paso; si todo viene en un renglón, se separa
    por oraciones. Quita viñetas y numeración que el técnico haya escrito.
    """
    import re
    renglones = [r.strip() for r in (solucion or "").splitlines() if r.strip()]
    if len(renglones) == 1:
        renglones = [o.strip() for o in re.split(r"(?<=[.;])\s+", renglones[0]) if o.strip()]
    pasos = []
    for r in renglones:
        r = re.sub(r"^(\d+[.)-]|[-•*])\s*", "", r)
        if r:
            pasos.append(r[:maximo])
    return pasos


# --------------------------------------------------------------------------
# Vistas
# --------------------------------------------------------------------------
@bp.route("")
@login_requerido(*ROLES_TECNICOS)
def inicio():
    tickets = consultar_todos(
        """SELECT d.*, DATEDIFF(CURRENT_DATE, d.fecha_ultima_actualizacion) AS dias_sin_movimiento,
                  (d.id_ticket IN (SELECT id_ticket FROM vista_tickets_rezagados)) AS rezagado
             FROM vista_tickets_detalle d
            WHERE d.id_tecnico_asignado = %s
            ORDER BY (d.estado = 'resuelto'), FIELD(d.prioridad, 'critica', 'alta', 'media', 'baja'),
                     d.fecha_creacion DESC""",
        (session["id_usuario"],))
    activos = [t for t in tickets if t["estado"] != "resuelto"]
    resueltos = [t for t in tickets if t["estado"] == "resuelto"][:10]
    return render_template("tecnico/inicio.html", activos=activos, resueltos=resueltos)


@bp.route("/tickets/<int:id_ticket>", methods=["GET", "POST"])
@login_requerido(*ROLES_TECNICOS, "jefe_ti")
def atender(id_ticket):
    ticket = consultar_uno("SELECT * FROM vista_tickets_detalle WHERE id_ticket = %s", (id_ticket,))
    if ticket is None:
        abort(404)
    if not puede_atender(session["id_usuario"], session["rol"], ticket):
        abort(403)

    error = None
    if request.method == "POST":
        nuevo = request.form.get("estado", "")
        comentario = (request.form.get("comentario") or "").strip()[:400]
        solucion = (request.form.get("solucion") or "").strip()
        guardar_en_repositorio = bool(request.form.get("guardar_repositorio"))
        error = validar_cambio_estado(ticket["estado"], nuevo, solucion)
        if error is None:
            id_articulo = _guardar_cambio(ticket, nuevo, comentario, solucion, guardar_en_repositorio)
            texto = f"Ticket {folio(id_ticket)} ahora está «{ETIQUETA_ESTADO[nuevo]}». Se avisó al usuario."
            if id_articulo:
                texto += " La solución se guardó en el repositorio interno."
            flash(texto, "exito")
            return redirect(url_for("tecnico.atender", id_ticket=id_ticket))
        flash(error, "error")

    historial = consultar_todos(
        """SELECT h.estado_nuevo, h.comentario, h.fecha_cambio, u.nombre_completo
             FROM historial_tickets h JOIN usuarios u ON u.id_usuario = h.id_usuario
            WHERE h.id_ticket = %s ORDER BY h.fecha_cambio, h.id_historial""", (id_ticket,))
    evidencias = consultar_todos(
        "SELECT id_evidencia FROM evidencias WHERE id_ticket = %s", (id_ticket,))
    similares = consultar_todos(
        """SELECT a.id_articulo, a.titulo, u.nombre_completo AS autor
             FROM articulos_conocimiento a JOIN usuarios u ON u.id_usuario = a.id_usuario_autor
            WHERE a.tipo_articulo = 'interno' AND a.id_categoria = %s
            ORDER BY a.fecha_publicacion DESC LIMIT 3""", (ticket["id_categoria"],))
    return render_template(
        "tecnico/atender.html", ticket=ticket, historial=historial, evidencias=evidencias,
        similares=similares, opciones=sorted(TRANSICIONES[ticket["estado"]],
                                             key=list(ETIQUETA_ESTADO).index),
        form=request.form if error else {}, largo_min=LARGO_MIN_SOLUCION,
    ), (400 if error else 200)


def _guardar_cambio(ticket, nuevo, comentario, solucion, guardar_en_repositorio):
    id_articulo = None
    texto_historial = comentario or {
        "en_proceso": "El técnico retomó la atención",
        "en_taller": "Equipo trasladado al taller de TI",
        "resuelto": "Ticket resuelto",
    }[nuevo]
    with transaccion() as cursor:
        if nuevo == "resuelto":
            cursor.execute(
                """UPDATE tickets SET estado = 'resuelto', solucion = %s, fecha_resolucion = NOW()
                    WHERE id_ticket = %s""", (solucion, ticket["id_ticket"]))
        else:
            cursor.execute("UPDATE tickets SET estado = %s WHERE id_ticket = %s",
                           (nuevo, ticket["id_ticket"]))
        cursor.execute(
            """INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario)
               VALUES (%s, %s, %s, %s)""",
            (ticket["id_ticket"], session["id_usuario"], nuevo, texto_historial[:500]))

        mensaje = {
            "en_proceso": f"Tu ticket {folio(ticket['id_ticket'])} está de nuevo en proceso.",
            "en_taller": f"Tu equipo del ticket {folio(ticket['id_ticket'])} se llevó al taller de TI. "
                         "Te avisaremos al terminar.",
            "resuelto": f"¡Listo! Tu ticket {folio(ticket['id_ticket'])} quedó resuelto.",
        }[nuevo]
        for id_usuario in {ticket["id_usuario_afectado"], ticket["id_usuario_que_reporta"]}:
            cursor.execute(
                """INSERT INTO notificaciones (id_usuario, id_ticket, tipo_notificacion, mensaje)
                   VALUES (%s, %s, 'cambio_estado', %s)""",
                (id_usuario, ticket["id_ticket"], mensaje[:300]))

        if nuevo == "resuelto" and guardar_en_repositorio:
            cursor.execute(
                """INSERT INTO articulos_conocimiento (titulo, tipo_articulo, id_categoria, id_usuario_autor)
                   VALUES (%s, 'interno', %s, %s)""",
                (ticket["titulo"][:150], ticket["id_categoria"], session["id_usuario"]))
            id_articulo = cursor.lastrowid
            for numero, paso in enumerate(solucion_a_pasos(solucion), start=1):
                cursor.execute(
                    """INSERT INTO pasos_articulo (id_articulo, numero_paso, instruccion)
                       VALUES (%s, %s, %s)""", (id_articulo, numero, paso))
    return id_articulo


@bp.route("/repositorio")
@login_requerido(*ROLES_REPOSITORIO)
def repositorio():
    id_categoria = request.args.get("categoria", type=int)
    busqueda = (request.args.get("q") or "").strip()
    categorias = consultar_todos(
        """SELECT c.id_categoria, c.nombre_categoria,
                  (SELECT COUNT(*) FROM articulos_conocimiento a
                    WHERE a.id_categoria = c.id_categoria AND a.tipo_articulo = 'interno') AS total
             FROM categorias c ORDER BY c.id_categoria""")
    condiciones, parametros = ["a.tipo_articulo = 'interno'"], []
    if id_categoria:
        condiciones.append("a.id_categoria = %s")
        parametros.append(id_categoria)
    if busqueda:
        condiciones.append(
            "(a.titulo LIKE %s OR EXISTS (SELECT 1 FROM pasos_articulo p "
            "WHERE p.id_articulo = a.id_articulo AND p.instruccion LIKE %s))")
        parametros += [f"%{busqueda}%", f"%{busqueda}%"]
    articulos = consultar_todos(
        f"""SELECT a.id_articulo, a.titulo, a.fecha_publicacion, c.nombre_categoria,
                   u.nombre_completo AS autor
              FROM articulos_conocimiento a
              JOIN categorias c ON c.id_categoria = a.id_categoria
              JOIN usuarios u ON u.id_usuario = a.id_usuario_autor
             WHERE {' AND '.join(condiciones)}
             ORDER BY a.fecha_publicacion DESC, a.id_articulo DESC""", tuple(parametros))
    pasos = {}
    if articulos:
        marcadores = ", ".join(["%s"] * len(articulos))
        for p in consultar_todos(
                f"""SELECT id_articulo, numero_paso, instruccion FROM pasos_articulo
                     WHERE id_articulo IN ({marcadores}) ORDER BY id_articulo, numero_paso""",
                tuple(a["id_articulo"] for a in articulos)):
            pasos.setdefault(p["id_articulo"], []).append(p)
    return render_template("tecnico/repositorio.html", categorias=categorias, articulos=articulos,
                           pasos=pasos, id_categoria=id_categoria, busqueda=busqueda)
