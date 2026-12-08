"""Qué pantalla de inicio le toca a cada rol de la tabla usuarios."""

# Rol en la BD  ->  (nombre del endpoint de inicio, texto para mostrar)
INICIO_POR_ROL = {
    "solicitante":   ("principal.inicio_solicitante", "Solicitante"),
    "jefe_area":     ("principal.inicio_solicitante", "Jefe de área"),
    "tecnico":       ("tecnico.inicio", "Técnico"),
    "lider_tecnico": ("ti.consola", "Líder técnico"),
    "jefe_ti":       ("ti.consola", "Jefe de TI"),
    "directivo":     ("principal.inicio_directivo", "Directivo"),
}


def endpoint_inicio(rol):
    return INICIO_POR_ROL[rol][0]


def nombre_rol(rol):
    return INICIO_POR_ROL.get(rol, (None, rol))[1]
