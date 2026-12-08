"""Datos y funciones de apoyo compartidos por las pruebas."""

CONTRASENA_DEMO = "demo1234"

# correo de ejemplo -> ruta a la que debe llegar después del login
USUARIOS_DEMO = {
    "usuario@escuela.test": "/solicitante",      # solicitante
    "jefa.escolar@escuela.test": "/solicitante",  # jefe_area
    "tecnico@escuela.test": "/tecnico",           # tecnico
    "lider.redes@escuela.test": "/ti",            # lider_tecnico
    "jefe.ti@escuela.test": "/ti",                # jefe_ti
    "directora@escuela.test": "/directivo",       # directivo
}


def iniciar_sesion(client, correo, contrasena=CONTRASENA_DEMO):
    return client.post("/login", data={"correo": correo, "contrasena": contrasena})


def datos_ticket(**cambios):
    """Formulario válido de nuevo ticket; se puede cambiar cualquier campo."""
    datos = {
        "titulo": "La impresora no imprime",
        "descripcion": "Marca atasco de papel aunque no hay hojas atoradas.",
        "id_categoria": "2",
        "prioridad": "media",
        "id_equipo": "",
    }
    datos.update(cambios)
    return datos
