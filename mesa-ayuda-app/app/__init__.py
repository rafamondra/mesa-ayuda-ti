from flask import Flask, abort, render_template, request, session

from config import Config


def create_app(config_extra=None):
    """Crea y configura la aplicación Flask (patrón 'application factory')."""
    app = Flask(__name__)
    app.config.from_object(Config)
    if config_extra:
        app.config.update(config_extra)

    if app.config.get("TESTING") and (not config_extra or "CSRF_ENABLED" not in config_extra):
        app.config["CSRF_ENABLED"] = False

    from . import db
    db.init_app(app)

    from .auth import bp as auth_bp
    from .principal import bp as principal_bp
    from .tickets import bp as tickets_bp
    from .ti import bp as ti_bp
    from .tecnico import bp as tecnico_bp
    from .autoayuda import bp as autoayuda_bp
    from .dashboard import bp as dashboard_bp
    from .api import bp as api_bp
    app.register_blueprint(auth_bp)
    app.register_blueprint(principal_bp)
    app.register_blueprint(tickets_bp)
    app.register_blueprint(ti_bp)
    app.register_blueprint(tecnico_bp)
    app.register_blueprint(autoayuda_bp)
    app.register_blueprint(dashboard_bp)
    app.register_blueprint(api_bp)

    from .seguridad import obtener_o_crear_csrf, validar_csrf

    @app.before_request
    def verificar_csrf():
        if not app.config.get("CSRF_ENABLED", True):
            return
        if request.method not in ("POST", "PUT", "PATCH", "DELETE"):
            return
        if request.path.startswith("/api/whatsapp/webhook"):
            return
        token = request.form.get("csrf_token") or request.headers.get("X-CSRF-Token")
        if not validar_csrf(session, token):
            abort(403)

    @app.after_request
    def cabeceras_seguridad(response):
        response.headers.setdefault("X-Content-Type-Options", "nosniff")
        response.headers.setdefault("X-Frame-Options", "SAMEORIGIN")
        response.headers.setdefault("Referrer-Policy", "same-origin")
        return response

    @app.errorhandler(413)
    def archivo_muy_grande(_error):
        return render_template("error.html", titulo="Archivo demasiado grande",
                               mensaje="La foto debe pesar menos de 5 MB."), 413

    @app.errorhandler(403)
    def prohibido(_error):
        return render_template("error.html", titulo="Sin permiso",
                               mensaje="Tu usuario no tiene acceso a esta página o la sesión expiró."), 403

    @app.errorhandler(404)
    def no_encontrado(_error):
        return render_template("error.html", titulo="No encontrado",
                               mensaje="La página o el ticket que buscas no existe."), 404

    from .roles import nombre_rol
    from .tickets import (ETIQUETA_ESTADO, ETIQUETA_PRIORIDAD, ETIQUETA_CANAL, folio)
    from .autoayuda import no_leidas

    @app.context_processor
    def variables_globales():
        avisos = no_leidas(session["id_usuario"]) if session.get("id_usuario") else 0
        return {
            "avisos_sin_leer": avisos,
            "nombre_rol": nombre_rol,
            "folio": folio,
            "ETIQUETA_ESTADO": ETIQUETA_ESTADO,
            "ETIQUETA_PRIORIDAD": ETIQUETA_PRIORIDAD,
            "ETIQUETA_CANAL": ETIQUETA_CANAL,
            "csrf_token": lambda: obtener_o_crear_csrf(session),
            "motor_bd": db.motor_activo,
        }

    return app
