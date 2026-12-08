"""Pantallas de inicio de cada rol (el directivo entra directo a su dashboard)."""
from flask import Blueprint, redirect, render_template, session, url_for

from .auth import login_requerido
from .roles import endpoint_inicio

bp = Blueprint("principal", __name__)


@bp.route("/")
def index():
    if "id_usuario" not in session:
        return redirect(url_for("auth.login"))
    return redirect(url_for(endpoint_inicio(session["rol"])))


@bp.route("/solicitante")
@login_requerido("solicitante", "jefe_area")
def inicio_solicitante():
    from .tickets import tickets_del_usuario
    return render_template("inicio/solicitante.html",
                           activos=tickets_del_usuario(session["id_usuario"], solo_activos=True))


@bp.route("/directivo")
@login_requerido("directivo", "jefe_ti")
def inicio_directivo():
    from .dashboard import pagina_dashboard
    return pagina_dashboard()
