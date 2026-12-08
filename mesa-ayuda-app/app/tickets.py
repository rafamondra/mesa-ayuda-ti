"""Fase 2: el solicitante reporta fallas y da seguimiento a sus tickets.

Requerimientos cubiertos (Levantamiento, sección 3.1 y 3.2):
  - Datos obligatorios del solicitante: quién, área y edificio.
  - Detalle y evidencias: descripción, foto y prioridad.
  - Reportes por terceros: el jefe de área reporta a nombre de un colaborador.
  - Seguimiento en tiempo real: en espera, en proceso, en taller, resuelto.
"""
import os
import uuid

from flask import (Blueprint, abort, current_app, flash, redirect,
                   render_template, request, send_from_directory, session,
                   url_for)

from .auth import login_requerido
from .db import consultar_todos, consultar_uno, transaccion

bp = Blueprint("tickets", __name__, url_prefix="/tickets")

# --------------------------------------------------------------------------
# Catálogos y textos (mismos valores que los ENUM de mesa_ayuda.sql)
# --------------------------------------------------------------------------
ESTADOS = ["en_espera", "en_proceso", "en_taller", "resuelto"]
ETIQUETA_ESTADO = {
    "en_espera": "En espera",
    "en_proceso": "En proceso",
    "en_taller": "Equipo en taller",
    "resuelto": "Resuelto",
}
DESCRIPCION_ESTADO = {
    "en_espera": "Ticket recibido; espera aprobación del Jefe de TI",
    "en_proceso": "Un técnico ya está atendiendo tu reporte",
    "en_taller": "Solo si el equipo se tuvo que llevar al taller de TI",
    "resuelto": "Cierre con resumen de la solución",
}
PRIORIDADES = ["baja", "media", "alta", "critica"]
ETIQUETA_PRIORIDAD = {"baja": "Baja", "media": "Media", "alta": "Alta", "critica": "Crítica"}
AYUDA_PRIORIDAD = {
    "baja": "Puedo seguir trabajando",
    "media": "Me retrasa, pero hay alternativa",
    "alta": "No puedo trabajar",
    "critica": "Afecta a toda el área o a un servicio clave",
}
ETIQUETA_CANAL = {
    "portal_web": "Portal Web", "whatsapp": "WhatsApp Bot", "telefono": "Teléfono",
    "correo": "Correo", "presencial": "Presencial",
}
ROLES_SOLICITANTES = ("solicitante", "jefe_area")
ROLES_TI = ("jefe_ti", "lider_tecnico", "tecnico")

EXTENSIONES_PERMITIDAS = {"jpg", "jpeg", "png", "webp", "gif"}
LARGO_TITULO = 150
LARGO_MIN_DESCRIPCION = 10


def folio(id_ticket):
    """Número visible del ticket, como en el diseño: TI-0007"""
    return f"TI-{int(id_ticket):04d}"


# --------------------------------------------------------------------------
# Reglas de negocio (funciones puras: se prueban con pruebas unitarias)
# --------------------------------------------------------------------------
def extension_permitida(nombre_archivo):
    if not nombre_archivo or "." not in nombre_archivo:
        return False
    return nombre_archivo.rsplit(".", 1)[1].lower() in EXTENSIONES_PERMITIDAS


def validar_ticket(datos, categorias_validas, rol, companeros_validos=(), equipos_validos=()):
    """Revisa el formulario de nuevo ticket. Regresa {campo: mensaje} con los errores.

    datos: diccionario con titulo, descripcion, id_categoria, prioridad,
           id_equipo (opcional), por_terceros ('1' o vacío), id_afectado.
    """
    errores = {}
    titulo = (datos.get("titulo") or "").strip()
    descripcion = (datos.get("descripcion") or "").strip()

    if not titulo:
        errores["titulo"] = "Escribe un título corto, por ejemplo: «La impresora no imprime»"
    elif len(titulo) > LARGO_TITULO:
        errores["titulo"] = f"El título debe tener máximo {LARGO_TITULO} caracteres"

    if len(descripcion) < LARGO_MIN_DESCRIPCION:
        errores["descripcion"] = "Explica brevemente qué ocurre (mínimo 10 caracteres)"

    if _a_entero(datos.get("id_categoria")) not in categorias_validas:
        errores["id_categoria"] = "Elige el tipo de falla"

    if datos.get("prioridad") not in PRIORIDADES:
        errores["prioridad"] = "Elige qué tan urgente es"

    id_equipo = datos.get("id_equipo")
    if id_equipo and _a_entero(id_equipo) not in equipos_validos:
        errores["id_equipo"] = "El equipo seleccionado no es válido"

    if datos.get("por_terceros"):
        if rol != "jefe_area":
            errores["por_terceros"] = "Solo un jefe de área puede reportar a nombre de otra persona"
        elif _a_entero(datos.get("id_afectado")) not in companeros_validos:
            errores["id_afectado"] = "Elige a la persona afectada de tu área"
    return errores


def puede_ver_ticket(id_usuario, rol, ticket):
    """¿Este usuario puede ver el detalle del ticket?

    - Quien lo reportó o la persona afectada: sí.
    - Personal de TI y directivos: sí (lo necesitan para atender y analizar).
    - Cualquier otro solicitante: no.
    """
    if rol in ROLES_TI or rol == "directivo":
        return True
    return id_usuario in (ticket["id_usuario_afectado"], ticket["id_usuario_que_reporta"])


def linea_de_tiempo(estado_actual, historial):
    """Arma los 4 pasos del seguimiento (como en el diseño Web 01).

    Cada paso: estado, etiqueta, descripción, fecha (si ya ocurrió) y si es
    'hecho', 'actual' o 'pendiente'. El paso 'en taller' se marca 'omitido'
    cuando el ticket se resolvió sin pasar por taller.
    """
    fechas = {}
    for h in historial:
        fechas.setdefault(h["estado_nuevo"], h["fecha_cambio"])
    indice_actual = ESTADOS.index(estado_actual)
    pasos = []
    for i, estado in enumerate(ESTADOS):
        if i < indice_actual:
            situacion = "hecho" if (estado != "en_taller" or estado in fechas) else "omitido"
        elif i == indice_actual:
            situacion = "hecho" if estado == "resuelto" else "actual"
        else:
            situacion = "pendiente"
        pasos.append({
            "estado": estado,
            "etiqueta": ETIQUETA_ESTADO[estado],
            "descripcion": DESCRIPCION_ESTADO[estado],
            "fecha": fechas.get(estado),
            "situacion": situacion,
        })
    return pasos


def _a_entero(valor):
    try:
        return int(valor)
    except (TypeError, ValueError):
        return None


# --------------------------------------------------------------------------
# Consultas
# --------------------------------------------------------------------------
def _usuario_actual():
    return consultar_uno(
        """SELECT u.id_usuario, u.nombre_completo, u.rol, u.id_area, a.nombre_area, a.edificio
             FROM usuarios u JOIN areas a ON a.id_area = u.id_area
            WHERE u.id_usuario = %s""", (session["id_usuario"],))


def _catalogos(usuario):
    categorias = consultar_todos(
        "SELECT id_categoria, nombre_categoria FROM categorias ORDER BY id_categoria")
    equipos = consultar_todos(
        """SELECT id_equipo, numero_inventario, tipo_equipo, marca_modelo
             FROM equipos WHERE id_area = %s ORDER BY numero_inventario""",
        (usuario["id_area"],))
    companeros = []
    if usuario["rol"] == "jefe_area":
        companeros = consultar_todos(
            """SELECT id_usuario, nombre_completo FROM usuarios
                WHERE id_area = %s AND activo = TRUE AND id_usuario <> %s
                ORDER BY nombre_completo""",
            (usuario["id_area"], usuario["id_usuario"]))
    return categorias, equipos, companeros


def tickets_del_usuario(id_usuario, solo_activos=False):
    filtro = "AND estado <> 'resuelto'" if solo_activos else ""
    return consultar_todos(
        f"""SELECT * FROM vista_tickets_detalle
             WHERE (id_usuario_afectado = %s OR id_usuario_que_reporta = %s) {filtro}
             ORDER BY (estado = 'resuelto'), fecha_creacion DESC, id_ticket DESC""",
        (id_usuario, id_usuario))


# --------------------------------------------------------------------------
# Vistas
# --------------------------------------------------------------------------
@bp.route("/nuevo", methods=["GET", "POST"])
@login_requerido(*ROLES_SOLICITANTES)
def nuevo():
    usuario = _usuario_actual()
    categorias, equipos, companeros = _catalogos(usuario)
    if request.method == "POST":
        datos = request.form
    else:
        # Si viene de una guía de autoayuda que no funcionó, se precarga lo que ya sabemos
        datos = {"prioridad": "media", "titulo": (request.args.get("titulo") or "")[:150],
                 "id_categoria": request.args.get("categoria", "")}
    errores = {}

    if request.method == "POST":
        foto = request.files.get("foto")
        errores = validar_ticket(
            datos,
            categorias_validas={c["id_categoria"] for c in categorias},
            rol=usuario["rol"],
            companeros_validos={c["id_usuario"] for c in companeros},
            equipos_validos={e["id_equipo"] for e in equipos},
        )
        if foto and foto.filename and not extension_permitida(foto.filename):
            errores["foto"] = "La foto debe ser JPG, PNG, WEBP o GIF"

        if not errores:
            id_ticket = _guardar_ticket(usuario, datos, foto)
            flash(f"Tu reporte quedó registrado con el folio {folio(id_ticket)}. "
                  "Te avisaremos cuando cambie de estado.", "exito")
            return redirect(url_for("tickets.detalle", id_ticket=id_ticket))
        flash("Revisa los campos marcados en rojo", "error")

    return render_template(
        "tickets/nuevo.html", usuario=usuario, categorias=categorias, equipos=equipos,
        companeros=companeros, datos=datos, errores=errores, prioridades=PRIORIDADES,
        ayuda_prioridad=AYUDA_PRIORIDAD,
    ), (400 if errores else 200)


def _guardar_ticket(usuario, datos, foto):
    por_terceros = bool(datos.get("por_terceros"))
    id_afectado = int(datos["id_afectado"]) if por_terceros else usuario["id_usuario"]
    ruta_foto = _guardar_foto(foto) if foto and foto.filename else None
    comentario = "Ticket creado desde el portal web"
    if por_terceros:
        comentario += f" por {usuario['nombre_completo']} (reporte por terceros)"

    with transaccion() as cursor:
        cursor.execute(
            """INSERT INTO tickets (titulo, descripcion, id_usuario_afectado,
                   id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo,
                   canal_recepcion, prioridad)
               VALUES (%s, %s, %s, %s, %s, %s, %s, %s, 'portal_web', %s)""",
            (datos["titulo"].strip(), datos["descripcion"].strip(), id_afectado,
             usuario["id_usuario"], usuario["id_area"], usuario["edificio"],
             int(datos["id_categoria"]), int(datos["id_equipo"]) if datos.get("id_equipo") else None,
             datos["prioridad"]))
        id_ticket = cursor.lastrowid
        cursor.execute(
            """INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario)
               VALUES (%s, %s, 'en_espera', %s)""",
            (id_ticket, usuario["id_usuario"], comentario))
        if ruta_foto:
            cursor.execute(
                "INSERT INTO evidencias (id_ticket, ruta_archivo) VALUES (%s, %s)",
                (id_ticket, ruta_foto))
    return id_ticket


def _guardar_foto(foto):
    """Guarda la foto con un nombre aleatorio (nunca el nombre original, por
    seguridad) y regresa la ruta relativa que se guarda en la BD."""
    extension = foto.filename.rsplit(".", 1)[1].lower()
    nombre = f"{uuid.uuid4().hex}.{extension}"
    carpeta = os.path.join(current_app.config["UPLOAD_FOLDER"], "evidencias")
    os.makedirs(carpeta, exist_ok=True)
    foto.save(os.path.join(carpeta, nombre))
    return f"evidencias/{nombre}"


@bp.route("/mis-tickets")
@login_requerido(*ROLES_SOLICITANTES)
def mis_tickets():
    return render_template("tickets/mis_tickets.html",
                           tickets=tickets_del_usuario(session["id_usuario"]))


@bp.route("/<int:id_ticket>")
@login_requerido()
def detalle(id_ticket):
    ticket = consultar_uno("SELECT * FROM vista_tickets_detalle WHERE id_ticket = %s", (id_ticket,))
    if ticket is None:
        abort(404)
    if not puede_ver_ticket(session["id_usuario"], session["rol"], ticket):
        abort(403)
    historial = consultar_todos(
        """SELECT h.estado_nuevo, h.comentario, h.fecha_cambio, u.nombre_completo
             FROM historial_tickets h JOIN usuarios u ON u.id_usuario = h.id_usuario
            WHERE h.id_ticket = %s ORDER BY h.fecha_cambio, h.id_historial""", (id_ticket,))
    evidencias = consultar_todos(
        "SELECT id_evidencia, ruta_archivo FROM evidencias WHERE id_ticket = %s", (id_ticket,))
    return render_template("tickets/detalle.html", ticket=ticket, historial=historial,
                           evidencias=evidencias,
                           pasos=linea_de_tiempo(ticket["estado"], historial))


@bp.route("/evidencia/<int:id_evidencia>")
@login_requerido()
def evidencia(id_evidencia):
    """Sirve una foto solo a quien puede ver el ticket al que pertenece."""
    fila = consultar_uno(
        """SELECT e.ruta_archivo, t.id_usuario_afectado, t.id_usuario_que_reporta
             FROM evidencias e JOIN tickets t ON t.id_ticket = e.id_ticket
            WHERE e.id_evidencia = %s""", (id_evidencia,))
    if fila is None:
        abort(404)
    if not puede_ver_ticket(session["id_usuario"], session["rol"], fila):
        abort(403)
    return send_from_directory(current_app.config["UPLOAD_FOLDER"], fila["ruta_archivo"])
