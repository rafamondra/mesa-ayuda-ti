"""Fase 5: Centro de Autoayuda guiado, centro de notificaciones y WhatsApp simulado.

Requerimientos cubiertos (Levantamiento, secciones 3.1, 3.2 y 3.3):
  - Autoayuda para usuarios: guías paso a paso muy visuales, sin bloques de texto.
  - Notificaciones de avance y cierre dentro del sistema.
  - Centralización multicanal: un mensaje de WhatsApp crea un ticket automático.
    La conexión real con WhatsApp Business requiere internet y una cuenta de Meta,
    lo que choca con la restricción de operar solo en la red local, así que el
    canal se SIMULA con una pantalla que hace lo mismo que haría el webhook.
"""
import os
import re
import uuid

from flask import (Blueprint, abort, current_app, flash, redirect,
                   render_template, request, session, url_for)

from .auth import login_requerido
from .db import consultar_todos, consultar_uno, transaccion
from .tickets import extension_permitida, folio

bp = Blueprint("autoayuda", __name__)

ROLES_EDITORES = ("jefe_ti", "lider_tecnico", "tecnico")
ROLES_SIMULADOR = ("jefe_ti", "lider_tecnico")

# Palabras clave para clasificar un mensaje de WhatsApp (id de categoría del SQL)
PALABRAS_CATEGORIA = [
    (1, ("internet", "red", "wifi", "wi-fi", "conexión", "conexion", "cable", "navegar", "switch", "ip")),
    (2, ("impresora", "imprime", "imprimir", "tóner", "toner", "escáner", "escaner", "papel", "atasco")),
    (3, ("sistema", "programa", "contraseña", "contrasena", "correo", "office", "word", "excel",
         "sesión", "sesion", "virus", "actualizar", "software", "instalar")),
]
ID_HARDWARE = 4


# --------------------------------------------------------------------------
# Reglas de negocio (funciones puras -> pruebas unitarias)
# --------------------------------------------------------------------------
def clasificar_mensaje(texto):
    """Adivina la categoría de la falla a partir del texto del mensaje.
    Si no reconoce ninguna palabra clave, la clasifica como Hardware."""
    palabras = set(re.findall(r"[\wáéíóúñ-]+", (texto or "").lower()))
    for id_categoria, claves in PALABRAS_CATEGORIA:
        if palabras & set(claves):
            return id_categoria
    return ID_HARDWARE


def titulo_desde_mensaje(texto, largo=60):
    """Primer renglón del mensaje, recortado sin partir palabras."""
    primero = (texto or "").strip().splitlines()[0] if (texto or "").strip() else ""
    if len(primero) <= largo:
        return primero
    return primero[:largo].rsplit(" ", 1)[0] + "…"


def normalizar_telefono(telefono):
    """Deja solo los últimos 10 dígitos: '+52 55-0000-0006' -> '5500000006'."""
    digitos = re.sub(r"\D", "", telefono or "")
    return digitos[-10:] if len(digitos) >= 10 else digitos


def pasos_desde_texto(texto):
    """Un paso por renglón no vacío (para las guías de autoayuda)."""
    return [r.strip()[:500] for r in (texto or "").splitlines() if r.strip()]


# --------------------------------------------------------------------------
# Autoayuda
# --------------------------------------------------------------------------
def _articulos_autoayuda(busqueda="", id_categoria=None):
    condiciones, parametros = ["a.tipo_articulo = 'autoayuda'"], []
    if id_categoria:
        condiciones.append("a.id_categoria = %s")
        parametros.append(id_categoria)
    if busqueda:
        condiciones.append(
            "(a.titulo LIKE %s OR EXISTS (SELECT 1 FROM pasos_articulo p "
            "WHERE p.id_articulo = a.id_articulo AND p.instruccion LIKE %s))")
        parametros += [f"%{busqueda}%", f"%{busqueda}%"]
    return consultar_todos(
        f"""SELECT a.id_articulo, a.titulo, a.id_categoria, c.nombre_categoria,
                   (SELECT COUNT(*) FROM pasos_articulo p WHERE p.id_articulo = a.id_articulo) AS num_pasos,
                   (SELECT p.instruccion FROM pasos_articulo p WHERE p.id_articulo = a.id_articulo
                     ORDER BY p.numero_paso LIMIT 1) AS primer_paso
              FROM articulos_conocimiento a JOIN categorias c ON c.id_categoria = a.id_categoria
             WHERE {' AND '.join(condiciones)}
             ORDER BY a.titulo""", tuple(parametros))


@bp.route("/autoayuda")
@login_requerido()
def autoayuda():
    busqueda = (request.args.get("q") or "").strip()
    id_categoria = request.args.get("categoria", type=int)
    categorias = consultar_todos("SELECT id_categoria, nombre_categoria FROM categorias ORDER BY id_categoria")
    return render_template("autoayuda/lista.html", articulos=_articulos_autoayuda(busqueda, id_categoria),
                           categorias=categorias, busqueda=busqueda, id_categoria=id_categoria)


@bp.route("/autoayuda/<int:id_articulo>")
@login_requerido()
def guia(id_articulo):
    articulo = consultar_uno(
        """SELECT a.*, c.nombre_categoria FROM articulos_conocimiento a
             JOIN categorias c ON c.id_categoria = a.id_categoria
            WHERE a.id_articulo = %s AND a.tipo_articulo = 'autoayuda'""", (id_articulo,))
    if articulo is None:
        abort(404)  # los artículos internos no se muestran aquí
    pasos = consultar_todos(
        "SELECT numero_paso, instruccion, ruta_imagen FROM pasos_articulo WHERE id_articulo = %s ORDER BY numero_paso",
        (id_articulo,))
    return render_template("autoayuda/guia.html", articulo=articulo, pasos=pasos)


@bp.route("/autoayuda/<int:id_articulo>/resultado", methods=["POST"])
@login_requerido()
def resultado(id_articulo):
    articulo = consultar_uno(
        "SELECT titulo, id_categoria FROM articulos_conocimiento WHERE id_articulo = %s AND tipo_articulo = 'autoayuda'",
        (id_articulo,))
    if articulo is None:
        abort(404)
    if request.form.get("resuelto") == "si":
        flash("¡Qué bien! Te ahorraste un ticket. Si vuelve a fallar, aquí estamos.", "exito")
        return redirect(url_for("autoayuda.autoayuda"))
    flash("No te preocupes: levanta tu reporte y un técnico te ayudará.", "info")
    if session["rol"] not in ("solicitante", "jefe_area"):
        return redirect(url_for("autoayuda.autoayuda"))
    return redirect(url_for("tickets.nuevo", categoria=articulo["id_categoria"],
                            titulo=articulo["titulo"][:150]))


@bp.route("/autoayuda/nueva", methods=["GET", "POST"])
@login_requerido(*ROLES_EDITORES)
def nueva_guia():
    categorias = consultar_todos("SELECT id_categoria, nombre_categoria FROM categorias ORDER BY id_categoria")
    datos, errores = request.form, {}
    if request.method == "POST":
        titulo = (datos.get("titulo") or "").strip()
        pasos = pasos_desde_texto(datos.get("pasos"))
        id_categoria = datos.get("id_categoria", type=int)
        imagen = request.files.get("imagen")
        if not titulo or len(titulo) > 150:
            errores["titulo"] = "Escribe un título como lo diría el usuario, por ejemplo «No imprime»"
        if id_categoria not in {c["id_categoria"] for c in categorias}:
            errores["id_categoria"] = "Elige la categoría"
        if not 1 <= len(pasos) <= 8:
            errores["pasos"] = "Escribe de 1 a 8 pasos, uno por renglón (cortos y sencillos)"
        if imagen and imagen.filename and not extension_permitida(imagen.filename):
            errores["imagen"] = "La imagen debe ser JPG, PNG, WEBP o GIF"
        if not errores:
            ruta = _guardar_imagen(imagen) if imagen and imagen.filename else None
            with transaccion() as cursor:
                cursor.execute(
                    """INSERT INTO articulos_conocimiento (titulo, tipo_articulo, id_categoria, id_usuario_autor)
                       VALUES (%s, 'autoayuda', %s, %s)""", (titulo, id_categoria, session["id_usuario"]))
                id_articulo = cursor.lastrowid
                for numero, paso in enumerate(pasos, start=1):
                    cursor.execute(
                        """INSERT INTO pasos_articulo (id_articulo, numero_paso, instruccion, ruta_imagen)
                           VALUES (%s, %s, %s, %s)""",
                        (id_articulo, numero, paso, ruta if numero == 1 else None))
            flash("La guía ya está publicada para todos los usuarios.", "exito")
            return redirect(url_for("autoayuda.guia", id_articulo=id_articulo))
        flash("Revisa los campos marcados en rojo", "error")
    return render_template("autoayuda/nueva.html", categorias=categorias, datos=datos,
                           errores=errores), (400 if errores else 200)


def _guardar_imagen(archivo):
    extension = archivo.filename.rsplit(".", 1)[1].lower()
    nombre = f"{uuid.uuid4().hex}.{extension}"
    carpeta = os.path.join(current_app.config["UPLOAD_FOLDER"], "guias")
    os.makedirs(carpeta, exist_ok=True)
    archivo.save(os.path.join(carpeta, nombre))
    return f"guias/{nombre}"


@bp.route("/autoayuda/imagen/<int:id_articulo>/<int:numero_paso>")
@login_requerido()
def imagen_paso(id_articulo, numero_paso):
    from flask import send_from_directory
    fila = consultar_uno(
        """SELECT p.ruta_imagen FROM pasos_articulo p JOIN articulos_conocimiento a ON a.id_articulo = p.id_articulo
            WHERE p.id_articulo = %s AND p.numero_paso = %s AND a.tipo_articulo = 'autoayuda'""",
        (id_articulo, numero_paso))
    if fila is None or not fila["ruta_imagen"]:
        abort(404)
    return send_from_directory(current_app.config["UPLOAD_FOLDER"], fila["ruta_imagen"])


# --------------------------------------------------------------------------
# Centro de notificaciones
# --------------------------------------------------------------------------
def no_leidas(id_usuario):
    return consultar_uno(
        "SELECT COUNT(*) AS n FROM notificaciones WHERE id_usuario = %s AND leida = FALSE",
        (id_usuario,))["n"]


@bp.route("/notificaciones")
@login_requerido()
def notificaciones():
    lista = consultar_todos(
        """SELECT n.*, t.titulo FROM notificaciones n JOIN tickets t ON t.id_ticket = n.id_ticket
            WHERE n.id_usuario = %s ORDER BY n.fecha_creacion DESC, n.id_notificacion DESC LIMIT 50""",
        (session["id_usuario"],))
    return render_template("autoayuda/notificaciones.html", notificaciones=lista)


@bp.route("/notificaciones/<int:id_notificacion>/abrir", methods=["POST"])
@login_requerido()
def abrir_notificacion(id_notificacion):
    nota = consultar_uno(
        "SELECT id_ticket FROM notificaciones WHERE id_notificacion = %s AND id_usuario = %s",
        (id_notificacion, session["id_usuario"]))
    if nota is None:
        abort(404)  # nadie puede abrir (ni marcar) avisos de otra persona
    with transaccion() as cursor:
        cursor.execute("UPDATE notificaciones SET leida = TRUE WHERE id_notificacion = %s", (id_notificacion,))
    if session["rol"] in ("tecnico", "lider_tecnico"):
        ticket = consultar_uno("SELECT id_tecnico_asignado FROM tickets WHERE id_ticket = %s", (nota["id_ticket"],))
        if ticket and ticket["id_tecnico_asignado"] == session["id_usuario"]:
            return redirect(url_for("tecnico.atender", id_ticket=nota["id_ticket"]))
    return redirect(url_for("tickets.detalle", id_ticket=nota["id_ticket"]))


@bp.route("/notificaciones/leer-todas", methods=["POST"])
@login_requerido()
def leer_todas():
    with transaccion() as cursor:
        cursor.execute("UPDATE notificaciones SET leida = TRUE WHERE id_usuario = %s AND leida = FALSE",
                       (session["id_usuario"],))
    flash("Marcaste todos los avisos como leídos.", "info")
    return redirect(url_for("autoayuda.notificaciones"))


# --------------------------------------------------------------------------
# WhatsApp simulado
# --------------------------------------------------------------------------
@bp.route("/whatsapp", methods=["GET", "POST"])
@login_requerido(*ROLES_SIMULADOR)
def whatsapp():
    """Pantalla que simula el celular de un usuario escribiendo al WhatsApp de TI.
    Lo que se envía aquí sigue exactamente el camino que seguiría el webhook real."""
    respuesta, enviado = None, {}
    if request.method == "POST":
        enviado = request.form
        respuesta = recibir_mensaje_whatsapp(request.form.get("telefono"), request.form.get("mensaje"),
                                             request.files.get("foto"))
    usuarios = consultar_todos(
        """SELECT nombre_completo, telefono_whatsapp FROM usuarios
            WHERE telefono_whatsapp IS NOT NULL AND activo = TRUE AND rol IN ('solicitante', 'jefe_area')
            ORDER BY nombre_completo""")
    return render_template("autoayuda/whatsapp.html", respuesta=respuesta, enviado=enviado, usuarios=usuarios)


def recibir_mensaje_whatsapp(telefono, mensaje, foto=None):
    """Crea un ticket automático a partir de un mensaje. Regresa el texto que
    el bot le contestaría al usuario y el id del ticket (o None)."""
    from .tickets import _guardar_foto
    mensaje = (mensaje or "").strip()
    usuario = consultar_uno(
        """SELECT u.id_usuario, u.nombre_completo, u.id_area, a.edificio FROM usuarios u
             JOIN areas a ON a.id_area = u.id_area
            WHERE u.telefono_whatsapp = %s AND u.activo = TRUE""", (normalizar_telefono(telefono),))
    if usuario is None:
        return {"texto": "Hola. Este número no está registrado en la Mesa de Ayuda TI. "
                         "Pide a tu jefe de área que te registre o reporta desde el portal.", "id_ticket": None}
    if len(mensaje) < 10:
        return {"texto": "Cuéntanos con un poco más de detalle qué falla (y si puedes, manda una foto).",
                "id_ticket": None}
    if foto and foto.filename and not extension_permitida(foto.filename):
        foto = None
    ruta_foto = _guardar_foto(foto) if foto and foto.filename else None
    with transaccion() as cursor:
        cursor.execute(
            """INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta,
                   id_area, edificio, id_categoria, canal_recepcion, prioridad)
               VALUES (%s, %s, %s, %s, %s, %s, %s, 'whatsapp', 'media')""",
            (titulo_desde_mensaje(mensaje), mensaje, usuario["id_usuario"], usuario["id_usuario"],
             usuario["id_area"], usuario["edificio"], clasificar_mensaje(mensaje)))
        id_ticket = cursor.lastrowid
        cursor.execute(
            """INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario)
               VALUES (%s, %s, 'en_espera', 'Ticket creado automáticamente desde WhatsApp')""",
            (id_ticket, usuario["id_usuario"]))
        if ruta_foto:
            cursor.execute("INSERT INTO evidencias (id_ticket, ruta_archivo) VALUES (%s, %s)", (id_ticket, ruta_foto))
    nombre = usuario["nombre_completo"].split()[0]
    return {"texto": f"¡Hola {nombre}! Recibimos tu reporte con el folio {folio(id_ticket)}. "
                     "Te avisaremos por aquí cuando un técnico lo atienda.", "id_ticket": id_ticket}
