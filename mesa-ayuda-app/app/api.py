"""API REST JSON complementaria (/api/*) integrada sobre el núcleo Flask."""
import hmac
from datetime import date
from flask import Blueprint, current_app, jsonify, request, session

from .auth import login_requerido
from .autoayuda import recibir_mensaje_whatsapp
from .dashboard import datos_dashboard, periodo_desde_filtros
from .db import consultar_todos, consultar_uno, motor_activo
from .ti import sugerir_tecnicos, tecnicos_con_carga
from .tickets import puede_ver_ticket

bp = Blueprint("api", __name__, url_prefix="/api")


@bp.route("/salud")
def salud():
    return jsonify({"estado": "ok", "motor_bd": motor_activo()})


@bp.route("/tickets")
@login_requerido()
def listar_tickets():
    rol = session["rol"]
    if rol in ("jefe_ti", "lider_tecnico", "directivo"):
        rows = consultar_todos(
            "SELECT * FROM vista_tickets_detalle ORDER BY fecha_creacion DESC, id_ticket DESC LIMIT 100"
        )
    elif rol == "tecnico":
        rows = consultar_todos(
            "SELECT * FROM vista_tickets_detalle WHERE id_tecnico_asignado = %s ORDER BY fecha_creacion DESC",
            (session["id_usuario"],),
        )
    else:
        rows = consultar_todos(
            """SELECT * FROM vista_tickets_detalle
                WHERE id_usuario_afectado = %s OR id_usuario_que_reporta = %s
                ORDER BY fecha_creacion DESC""",
            (session["id_usuario"], session["id_usuario"]),
        )
    return jsonify(rows)


@bp.route("/tickets/<int:id_ticket>")
@login_requerido()
def detalle_ticket(id_ticket):
    ticket = consultar_uno("SELECT * FROM vista_tickets_detalle WHERE id_ticket = %s", (id_ticket,))
    if ticket is None:
        return jsonify({"error": "Ticket no encontrado"}), 404
    if not puede_ver_ticket(session["id_usuario"], session["rol"], ticket):
        return jsonify({"error": "Sin permiso"}), 403
    historial = consultar_todos(
        """SELECT h.estado_nuevo, h.comentario, h.fecha_cambio, u.nombre_completo
             FROM historial_tickets h JOIN usuarios u ON u.id_usuario = h.id_usuario
            WHERE h.id_ticket = %s ORDER BY h.fecha_cambio, h.id_historial""",
        (id_ticket,),
    )
    evidencias = consultar_todos("SELECT id_evidencia, ruta_archivo FROM evidencias WHERE id_ticket = %s", (id_ticket,))
    return jsonify({"ticket": ticket, "historial": historial, "evidencias": evidencias})


@bp.route("/tecnicos/sugeridos/<int:id_ticket>")
@login_requerido("jefe_ti", "lider_tecnico")
def tecnicos_sugeridos(id_ticket):
    ticket = consultar_uno("SELECT * FROM tickets WHERE id_ticket = %s", (id_ticket,))
    if ticket is None:
        return jsonify({"error": "Ticket no encontrado"}), 404
    tecnicos = [t for t in tecnicos_con_carga() if t["activo"]]
    return jsonify(sugerir_tecnicos(ticket, tecnicos))


@bp.route("/dashboard")
@login_requerido("directivo", "jefe_ti")
def dashboard_json():
    desde, hasta, etiqueta, error = periodo_desde_filtros(request.args, date.today())
    id_area = request.args.get("area", type=int)
    edificio = (request.args.get("edificio") or "").strip() or None
    datos = datos_dashboard(desde, hasta, id_area, edificio)
    return jsonify({"periodo": etiqueta, "error": error, "datos": datos})


@bp.route("/whatsapp/webhook", methods=["POST"])
def whatsapp_webhook():
    token_cfg = current_app.config.get("WHATSAPP_WEBHOOK_TOKEN") or ""
    if token_cfg:
        token_req = request.headers.get("X-Webhook-Token", "")
        if not hmac.compare_digest(token_cfg, token_req):
            return jsonify({"error": "Token de webhook inválido"}), 403
    elif session.get("rol") not in ("jefe_ti", "lider_tecnico") and not current_app.config.get("TESTING"):
        return jsonify({"error": "Configura WHATSAPP_WEBHOOK_TOKEN o inicia sesión como TI"}), 403

    payload = request.get_json(silent=True) or {}
    res = recibir_mensaje_whatsapp(payload.get("telefono"), payload.get("mensaje"))
    status = 201 if res.get("id_ticket") else 400
    return jsonify(res), status
