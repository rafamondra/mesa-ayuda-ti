"""Funciones de seguridad: contraseñas scrypt, tokens CSRF y límite de intentos de login."""
import hashlib
import hmac
import secrets
import threading
import time
from collections import defaultdict

_N, _R, _P, _LARGO = 16384, 8, 1, 32


def _scrypt(contrasena, sal):
    return hashlib.scrypt(
        contrasena.encode("utf-8"), salt=sal.encode("utf-8"),
        n=_N, r=_R, p=_P, dklen=_LARGO,
    ).hex()


def hash_contrasena(contrasena):
    """Genera 'sal:hash' para guardar un usuario nuevo."""
    sal = secrets.token_hex(8)
    return f"{sal}:{_scrypt(contrasena, sal)}"


def verificar_contrasena(contrasena, guardado):
    """True si la contraseña coincide con el valor 'sal:hash' guardado."""
    if not contrasena or not guardado or ":" not in guardado:
        return False
    sal, esperado = guardado.split(":", 1)
    return hmac.compare_digest(_scrypt(contrasena, sal), esperado)


def obtener_o_crear_csrf(session):
    token = session.get("_csrf_token")
    if not token:
        token = secrets.token_urlsafe(32)
        session["_csrf_token"] = token
    return token


def validar_csrf(session, token_recibido):
    esperado = session.get("_csrf_token")
    if not esperado or not token_recibido:
        return False
    return hmac.compare_digest(str(esperado), str(token_recibido))


class ControladorIntentosLogin:
    """Bloquea temporalmente combinaciones (ip, correo) tras demasiados fallos."""

    def __init__(self):
        self._intentos = defaultdict(list)
        self._lock = threading.Lock()

    def _limpiar(self, clave, ahora, ventana):
        corte = ahora - ventana
        self._intentos[clave] = [ts for ts in self._intentos[clave] if ts > corte]

    def esta_bloqueado(self, clave, max_intentos, ventana, ahora=None):
        ahora = ahora if ahora is not None else time.monotonic()
        with self._lock:
            self._limpiar(clave, ahora, ventana)
            lista = self._intentos[clave]
            if len(lista) >= max_intentos:
                restante = int(max(1, ventana - (ahora - lista[0])))
                return True, restante
            return False, 0

    def registrar_fallo(self, clave, ventana, ahora=None):
        ahora = ahora if ahora is not None else time.monotonic()
        with self._lock:
            self._limpiar(clave, ahora, ventana)
            self._intentos[clave].append(ahora)

    def limpiar(self, clave):
        with self._lock:
            self._intentos.pop(clave, None)

    def reiniciar_todo(self):
        with self._lock:
            self._intentos.clear()


limitador_login = ControladorIntentosLogin()
