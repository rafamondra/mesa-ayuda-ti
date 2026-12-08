"""Inicio y cierre de sesión, límite de intentos y decorador para proteger páginas por rol."""
from functools import wraps

from flask import (Blueprint, abort, current_app, flash, redirect,
                   render_template, request, session, url_for)

from .db import consultar_uno, motor_activo
from .roles import endpoint_inicio
from .seguridad import limitador_login, verificar_contrasena

bp = Blueprint("auth", __name__)

MENSAJE_ERROR = "Credenciales incorrectas"


def login_requerido(*roles_permitidos):
    """Protege una vista. Sin roles: basta con haber iniciado sesión."""
    def decorador(vista):
        @wraps(vista)
        def envoltura(*args, **kwargs):
            if "id_usuario" not in session:
                return redirect(url_for("auth.login"))
            if roles_permitidos and session["rol"] not in roles_permitidos:
                abort(403)
            return vista(*args, **kwargs)
        return envoltura
    return decorador


def autenticar(correo, contrasena):
    """Regresa el usuario si correo y contraseña son válidos y está activo."""
    usuario = consultar_uno(
        """SELECT u.id_usuario, u.nombre_completo, u.contrasena_hash, u.rol,
                  u.activo, a.nombre_area, a.edificio
             FROM usuarios u
             JOIN areas a ON a.id_area = u.id_area
            WHERE u.correo = %s""",
        (correo,),
    )
    if usuario is None or not usuario["activo"]:
        return None
    if not verificar_contrasena(contrasena, usuario["contrasena_hash"]):
        return None
    return usuario


def _mostrar_accesos_demo():
    if current_app.config.get("TESTING"):
        return False
    flag = str(current_app.config.get("DEMO_LOGIN", "auto")).lower()
    if flag in ("1", "true", "si"):
        return True
    if flag in ("0", "false", "no"):
        return False
    return "SQLite" in motor_activo()


@bp.route("/login", methods=["GET", "POST"])
def login():
    if "id_usuario" in session:
        return redirect(url_for(endpoint_inicio(session["rol"])))

    correo = ""
    estado_http = 200
    if request.method == "POST":
        correo = request.form.get("correo", "").strip().lower()
        contrasena = request.form.get("contrasena", "")
        ip = request.remote_addr or "local"
        clave_limite = f"{ip}:{correo or '*'}"
        max_intentos = current_app.config.get("LOGIN_MAX_INTENTOS", 5)
        ventana = current_app.config.get("LOGIN_VENTANA_SEGUNDOS", 300)

        bloqueado, segundos = limitador_login.esta_bloqueado(clave_limite, max_intentos, ventana)
        if bloqueado:
            flash(f"Demasiados intentos fallidos. Espera {segundos} segundos e intenta de nuevo.", "error")
            estado_http = 429
        elif not correo or not contrasena:
            flash("Escribe tu correo y tu contraseña", "error")
            estado_http = 400
        else:
            usuario = autenticar(correo, contrasena)
            if usuario is None:
                limitador_login.registrar_fallo(clave_limite, ventana)
                flash(MENSAJE_ERROR, "error")
                estado_http = 401
            else:
                limitador_login.limpiar(clave_limite)
                session.clear()
                session["id_usuario"] = usuario["id_usuario"]
                session["nombre"] = usuario["nombre_completo"]
                session["rol"] = usuario["rol"]
                session["area"] = usuario["nombre_area"]
                session["edificio"] = usuario["edificio"]
                return redirect(url_for(endpoint_inicio(usuario["rol"])))

    return render_template("login.html", correo=correo, mostrar_demo=_mostrar_accesos_demo()), estado_http


@bp.route("/logout", methods=["POST"])
def logout():
    session.clear()
    flash("Cerraste sesión correctamente", "info")
    return redirect(url_for("auth.login"))
