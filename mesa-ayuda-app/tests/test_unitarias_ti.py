"""Pruebas UNITARIAS de la Fase 3: sugerencia de técnico y alertas balanceadas."""
import datetime

from app.ti import CARGA_MAXIMA, debe_alertar, sugerir_tecnicos

TICKET_REDES = {"id_categoria": 1, "prioridad": "media", "nivel_soporte_requerido": 2}


def tecnico(id_usuario, nombre, especialidad, nivel=2, disponible=True, carga=0, social=False):
    return {"id_usuario": id_usuario, "nombre_completo": nombre,
            "id_categoria_especialidad": especialidad, "nivel_tecnico": nivel,
            "disponible": disponible, "carga": carga, "es_servicio_social": social}


def orden(ticket, tecnicos):
    return [t["nombre_completo"] for t in sugerir_tecnicos(ticket, tecnicos)]


def test_cu20_especialista_va_primero():
    lista = [tecnico(1, "Impresoras", 2), tecnico(2, "Redes", 1)]
    sugerencias = sugerir_tecnicos(TICKET_REDES, lista)
    assert sugerencias[0]["nombre_completo"] == "Redes"
    assert sugerencias[0]["recomendado"] is True
    assert "recomendado" not in sugerencias[1]


def test_cu21_especialista_no_disponible_baja_de_lugar():
    lista = [tecnico(1, "Redes ocupado", 1, disponible=False), tecnico(2, "Redes libre", 1)]
    assert orden(TICKET_REDES, lista) == ["Redes libre", "Redes ocupado"]


def test_cu22_con_todo_igual_gana_el_de_menor_carga():
    lista = [tecnico(1, "Cargado", 1, carga=4), tecnico(2, "Libre", 1, carga=1)]
    assert orden(TICKET_REDES, lista) == ["Libre", "Cargado"]


def test_cu23_servicio_social_no_es_primera_opcion_en_urgencias():
    urgente = {**TICKET_REDES, "prioridad": "critica"}
    lista = [tecnico(1, "Becario", 1, social=True), tecnico(2, "Titular", 1)]
    assert orden(urgente, lista) == ["Titular", "Becario"]
    # En prioridad media no se penaliza: empatan y decide el nombre
    assert sugerir_tecnicos(TICKET_REDES, lista)[0]["puntaje"] == sugerir_tecnicos(TICKET_REDES, lista)[1]["puntaje"]


def test_cu24_nivel_insuficiente_resta_puntos():
    lista = [tecnico(1, "Nivel 1", 1, nivel=1), tecnico(2, "Nivel 3", 1, nivel=3)]
    sugerencias = sugerir_tecnicos(TICKET_REDES, lista)
    assert [s["nombre_completo"] for s in sugerencias] == ["Nivel 3", "Nivel 1"]
    assert any("menor al requerido" in m for m in sugerencias[1]["motivos"])


def test_cu25_puntaje_entre_0_y_100():
    ideal = sugerir_tecnicos(TICKET_REDES, [tecnico(1, "Ideal", 1, nivel=3)])[0]
    peor = sugerir_tecnicos({**TICKET_REDES, "prioridad": "alta", "nivel_soporte_requerido": 3},
                            [tecnico(2, "Peor", 4, nivel=1, disponible=False,
                                     carga=CARGA_MAXIMA + 3, social=True)])[0]
    assert ideal["puntaje"] == 100
    assert peor["puntaje"] == 0


def test_cu26_sin_tecnicos_regresa_lista_vacia():
    assert sugerir_tecnicos(TICKET_REDES, []) == []


def test_cu27_alerta_balanceada_una_al_dia():
    hoy = datetime.date(2026, 12, 3)
    assert debe_alertar(None, hoy) is True
    assert debe_alertar(datetime.datetime(2026, 12, 2, 9, 0), hoy) is True
    assert debe_alertar(datetime.datetime(2026, 12, 3, 9, 0), hoy) is False
