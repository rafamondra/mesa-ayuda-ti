"""Fase 3: consola del Jefe de TI (y líderes técnicos).

Requerimientos cubiertos (Levantamiento, sección 3.2 y perfiles):
  - Recibe las solicitudes centralizadas (bandeja unificada web + otros canales).
  - Asignación semiautomática: el sistema SUGIERE técnico según categoría,
    criticidad, disponibilidad, nivel y carga; la decisión final la toma
    el Jefe de TI o un líder técnico (no es un flujo 100 % rígido).
  - Notifica al usuario y al técnico cuando se asigna.
  - Alertas de rezago balanceadas: un solo recordatorio por ticket al día.
  - Gestiona técnicos (disponibilidad).
"""
from flask import (Blueprint, abort, flash, redirect, render_template,
                   request, session, url_for)

from .auth import login_requerido
from .db import consultar_todos, consultar_uno, transaccion
from .tickets import ETIQUETA_PRIORIDAD, PRIORIDADES, folio

bp = Blueprint("ti", __name__, url_prefix="/ti")

ROLES_CONSOLA = ("jefe_ti", "lider_tecnico")
CARGA_MAXIMA = 5  # tickets activos a partir de los cuales un técnico se considera saturado

VISTAS = {
    "bandeja": "Bandeja unificada",
    "por_aprobar": "Por aprobar",
    "rezago": "Alertas de rezago",
}


# --------------------------------------------------------------------------
# Regla de negocio: sugerencia de técnico (función pura -> prueba unitaria)
# --------------------------------------------------------------------------
def sugerir_tecnicos(ticket, tecnicos):
    """Ordena a los técnicos del más recomendado al menos recomendado.

    ticket:   dict con id_categoria, prioridad y nivel_soporte_requerido.
    tecnicos: lista de dicts con id_usuario, nombre_completo,
              id_categoria_especialidad, nivel_tecnico, disponible,
              es_servicio_social y carga (tickets activos asignados).

    Puntaje (0 a 100):
      + 40  si su especialidad coincide con la categoría de la falla
      + 25  si está disponible
      + 20  si su nivel alcanza el nivel de soporte requerido
      + 15  según su carga (0 tickets = 15, CARGA_MAXIMA o más = 0)
      - 15  si es de servicio social y la prioridad es alta o crítica
    """
    resultado = []
    for t in tecnicos:
        puntos, motivos = 0, []
        if t["id_categoria_especialidad"] == ticket["id_categoria"]:
            puntos += 40
            motivos.append("Especialista en esta falla")
        else:
            motivos.append("Otra especialidad")
        if t["disponible"]:
            puntos += 25
            motivos.append("Disponible")
        else:
            motivos.append("No disponible")
        if t["nivel_tecnico"] >= ticket["nivel_soporte_requerido"]:
            puntos += 20
        else:
            motivos.append(f"Nivel {t['nivel_tecnico']} menor al requerido")
        carga = min(t["carga"], CARGA_MAXIMA)
        puntos += round(15 * (CARGA_MAXIMA - carga) / CARGA_MAXIMA)
        motivos.append(f"{t['carga']}/{CARGA_MAXIMA} tickets")
        if t["es_servicio_social"] and ticket["prioridad"] in ("alta", "critica"):
            puntos -= 15
            motivos.append("Servicio social: mejor como apoyo")
        resultado.append({**t, "puntaje": max(puntos, 0), "motivos": motivos})
    # Mayor puntaje primero; si empatan, el de menor carga
    resultado.sort(key=lambda x: (-x["puntaje"], x["carga"], x["nombre_completo"]))
    if resultado:
        resultado[0]["recomendado"] = True
    return resultado


def debe_alertar(ultima_alerta, hoy):
    """Alerta balanceada: como máximo un recordatorio por ticket al día."""
    return ultima_alerta is None or ultima_alerta.date() < hoy


# --------------------------------------------------------------------------
# Consultas
# --------------------------------------------------------------------------
def tecnicos_con_carga():
    return consultar_todos(
        """SELECT t.id_usuario, u.nombre_completo, t.id_categoria_especialidad,
                  c.nombre_categoria AS especialidad, t.nivel_tecnico, t.disponible,
                  t.es_servicio_social, u.activo,
                  (SELECT COUNT(*) FROM tickets k
                    WHERE k.id_tecnico_asignado = t.id_usuario AND k.estado <> 'resuelto') AS carga
             FROM tecnicos t
             JOIN usuarios u ON u.id_usuario = t.id_usuario
             JOIN categorias c ON c.id_categoria = t.id_categoria_especialidad
            ORDER BY u.nombre_completo""")


def contadores():
    fila = consultar_uno(
        """SELECT
             SUM(estado <> 'resuelto') AS bandeja,
             SUM(estado = 'en_espera' AND id_tecnico_asignado IS NULL) AS por_aprobar
           FROM tickets""")
    rezago = consultar_uno("SELECT COUNT(*) AS n FROM vista_tickets_rezagados")["n"]
    return {"bandeja": int(fila["bandeja"] or 0), "por_aprobar": int(fila["por_aprobar"] or 0),
            "rezago": int(rezago)}


def tickets_de_vista(vista):
    if vista == "por_aprobar":
        filtro = "WHERE d.estado = 'en_espera' AND d.id_tecnico_asignado IS NULL"
    elif vista == "rezago":
        filtro = "WHERE d.id_ticket IN (SELECT id_ticket FROM vista_tickets_rezagados)"
    else:
        filtro = "WHERE d.estado <> 'resuelto'"
    return consultar_todos(
        f"""SELECT d.*, DATEDIFF(CURRENT_DATE, d.fecha_ultima_actualizacion) AS dias_sin_movimiento,
                   (d.id_ticket IN (SELECT id_ticket FROM vista_tickets_rezagados)) AS rezagado,
                   (SELECT COUNT(*) FROM evidencias e WHERE e.id_ticket = d.id_ticket) AS fotos
              FROM vista_tickets_detalle d {filtro}
             ORDER BY FIELD(d.prioridad, 'critica', 'alta', 'media', 'baja'),
                      d.fecha_creacion""")


# --------------------------------------------------------------------------
# Vistas
# --------------------------------------------------------------------------
@bp.route("")
@login_requerido(*ROLES_CONSOLA)
def consola():
    vista = request.args.get("vista", "bandeja")
    if vista not in VISTAS:
        vista = "bandeja"
    return render_template("ti/consola.html", vista=vista, titulo_vista=VISTAS[vista],
                           tickets=tickets_de_vista(vista), cuentas=contadores())


@bp.route("/tickets/<int:id_ticket>/asignar", methods=["GET", "POST"])
@login_requerido(*ROLES_CONSOLA)
def asignar(id_ticket):
    ticket = consultar_uno("SELECT * FROM vista_tickets_detalle WHERE id_ticket = %s", (id_ticket,))
    if ticket is None:
        abort(404)
    if ticket["estado"] == "resuelto":
        flash("Este ticket ya está resuelto; no se puede reasignar.", "error")
        return redirect(url_for("tickets.detalle", id_ticket=id_ticket))

    tecnicos = [t for t in tecnicos_con_carga() if t["activo"]]
    sugerencias = sugerir_tecnicos(ticket, tecnicos)
    evidencias = consultar_todos(
        "SELECT id_evidencia FROM evidencias WHERE id_ticket = %s", (id_ticket,))

    if request.method == "POST":
        id_tecnico = _a_entero(request.form.get("id_tecnico"))
        prioridad = request.form.get("prioridad", ticket["prioridad"])
        comentario = (request.form.get("comentario") or "").strip()[:300]
        tecnico = next((t for t in tecnicos if t["id_usuario"] == id_tecnico), None)
        if tecnico is None or prioridad not in PRIORIDADES:
            flash("Elige un técnico de la lista para asignar el ticket.", "error")
        else:
            _guardar_asignacion(ticket, tecnico, prioridad, comentario)
            flash(f"Ticket {folio(id_ticket)} asignado a {tecnico['nombre_completo']}. "
                  "Se notificó al técnico y al usuario.", "exito")
            return redirect(url_for("ti.consola", vista="por_aprobar"))

    return render_template("ti/asignar.html", ticket=ticket, sugerencias=sugerencias,
                           evidencias=evidencias, prioridades=PRIORIDADES,
                           carga_maxima=CARGA_MAXIMA)


def _guardar_asignacion(ticket, tecnico, prioridad, comentario):
    reasignacion = ticket["id_tecnico_asignado"] is not None
    nuevo_estado = "en_proceso" if ticket["estado"] == "en_espera" else ticket["estado"]
    texto = (f"{'Reasignado' if reasignacion else 'Aprobado'} por {session['nombre']}; "
             f"atiende {tecnico['nombre_completo']}")
    if prioridad != ticket["prioridad"]:
        texto += f". Prioridad ajustada a {ETIQUETA_PRIORIDAD[prioridad]}"
    if comentario:
        texto += f". Nota: {comentario}"
    with transaccion() as cursor:
        cursor.execute(
            """UPDATE tickets SET id_tecnico_asignado = %s, id_usuario_que_aprobo = %s,
                      fecha_asignacion = NOW(), estado = %s, prioridad = %s
                WHERE id_ticket = %s""",
            (tecnico["id_usuario"], session["id_usuario"], nuevo_estado, prioridad,
             ticket["id_ticket"]))
        cursor.execute(
            """INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario)
               VALUES (%s, %s, %s, %s)""",
            (ticket["id_ticket"], session["id_usuario"], nuevo_estado, texto[:500]))
        cursor.execute(
            """INSERT INTO notificaciones (id_usuario, id_ticket, tipo_notificacion, mensaje)
               VALUES (%s, %s, 'asignacion', %s)""",
            (tecnico["id_usuario"], ticket["id_ticket"],
             f"Se te asignó el ticket {folio(ticket['id_ticket'])}: {ticket['titulo']}"[:300]))
        destinatarios = {ticket["id_usuario_afectado"], ticket["id_usuario_que_reporta"]}
        for id_usuario in destinatarios:
            cursor.execute(
                """INSERT INTO notificaciones (id_usuario, id_ticket, tipo_notificacion, mensaje)
                   VALUES (%s, %s, 'cambio_estado', %s)""",
                (id_usuario, ticket["id_ticket"],
                 f"Tu ticket {folio(ticket['id_ticket'])} ya está en proceso. "
                 f"Lo atiende {tecnico['nombre_completo']}."[:300]))


@bp.route("/rezago/recordatorios", methods=["POST"])
@login_requerido(*ROLES_CONSOLA)
def enviar_recordatorios():
    enviados = generar_alertas_rezago()
    if enviados:
        flash(f"Se enviaron {enviados} recordatorios de rezago al equipo de TI.", "exito")
    else:
        flash("No hay recordatorios nuevos: hoy ya se avisó de todos los tickets rezagados.", "info")
    return redirect(url_for("ti.consola", vista="rezago"))


def generar_alertas_rezago():
    """Crea un recordatorio por ticket rezagado (máximo uno al día por ticket).

    Va al técnico asignado; si no tiene, a los Jefes de TI activos.
    Regresa cuántas notificaciones se crearon.
    """
    import datetime
    hoy = datetime.date.today()
    rezagados = consultar_todos(
        """SELECT r.id_ticket, r.titulo, r.id_tecnico_asignado,
                  DATEDIFF(CURRENT_DATE, r.fecha_ultima_actualizacion) AS dias,
                  (SELECT MAX(n.fecha_creacion) FROM notificaciones n
                    WHERE n.id_ticket = r.id_ticket AND n.tipo_notificacion = 'rezago') AS ultima
             FROM vista_tickets_rezagados r""")
    jefes = [f["id_usuario"] for f in consultar_todos(
        "SELECT id_usuario FROM usuarios WHERE rol = 'jefe_ti' AND activo = TRUE")]
    creadas = 0
    with transaccion() as cursor:
        for r in rezagados:
            if not debe_alertar(r["ultima"], hoy):
                continue
            destinos = [r["id_tecnico_asignado"]] if r["id_tecnico_asignado"] else jefes
            for id_usuario in destinos:
                cursor.execute(
                    """INSERT INTO notificaciones (id_usuario, id_ticket, tipo_notificacion, mensaje)
                       VALUES (%s, %s, 'rezago', %s)""",
                    (id_usuario, r["id_ticket"],
                     f"Recordatorio: el ticket {folio(r['id_ticket'])} lleva {r['dias']} días "
                     f"sin movimiento ({r['titulo']})"[:300]))
                creadas += 1
    return creadas


@bp.route("/tecnicos")
@login_requerido(*ROLES_CONSOLA)
def tecnicos():
    return render_template("ti/tecnicos.html", tecnicos=tecnicos_con_carga(),
                           cuentas=contadores(), carga_maxima=CARGA_MAXIMA)


@bp.route("/tecnicos/<int:id_usuario>/disponibilidad", methods=["POST"])
@login_requerido(*ROLES_CONSOLA)
def cambiar_disponibilidad(id_usuario):
    tecnico = consultar_uno(
        """SELECT t.disponible, u.nombre_completo FROM tecnicos t
             JOIN usuarios u ON u.id_usuario = t.id_usuario WHERE t.id_usuario = %s""",
        (id_usuario,))
    if tecnico is None:
        abort(404)
    with transaccion() as cursor:
        cursor.execute("UPDATE tecnicos SET disponible = NOT disponible WHERE id_usuario = %s",
                       (id_usuario,))
    estado = "no disponible" if tecnico["disponible"] else "disponible"
    flash(f"{tecnico['nombre_completo']} ahora está {estado}.", "exito")
    return redirect(url_for("ti.tecnicos"))


def _a_entero(valor):
    try:
        return int(valor)
    except (TypeError, ValueError):
        return None
