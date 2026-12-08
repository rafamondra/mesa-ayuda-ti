"""Conexión dual a base de datos: MySQL/MariaDB (producción) + SQLite local (pruebas)."""
import datetime
import os
import re
import sqlite3

from flask import current_app, g

_SQLITE_SCHEMA = """
CREATE TABLE IF NOT EXISTS areas (
    id_area      INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre_area  TEXT NOT NULL UNIQUE,
    edificio     TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS usuarios (
    id_usuario        INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre_completo   TEXT NOT NULL,
    correo            TEXT NOT NULL UNIQUE,
    telefono_whatsapp TEXT UNIQUE,
    contrasena_hash   TEXT NOT NULL,
    rol               TEXT NOT NULL CHECK (rol IN ('solicitante','jefe_area','tecnico','lider_tecnico','jefe_ti','directivo')),
    id_area           INTEGER NOT NULL REFERENCES areas(id_area),
    activo            INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE IF NOT EXISTS categorias (
    id_categoria     INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre_categoria TEXT NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS tecnicos (
    id_usuario                INTEGER PRIMARY KEY REFERENCES usuarios(id_usuario),
    id_categoria_especialidad INTEGER NOT NULL REFERENCES categorias(id_categoria),
    nivel_tecnico             INTEGER NOT NULL CHECK (nivel_tecnico BETWEEN 1 AND 3),
    disponible                INTEGER NOT NULL DEFAULT 1,
    es_servicio_social        INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE IF NOT EXISTS equipos (
    id_equipo         INTEGER PRIMARY KEY AUTOINCREMENT,
    numero_inventario TEXT NOT NULL UNIQUE,
    tipo_equipo       TEXT NOT NULL,
    marca_modelo      TEXT,
    id_area           INTEGER NOT NULL REFERENCES areas(id_area)
);
CREATE TABLE IF NOT EXISTS tickets (
    id_ticket                  INTEGER PRIMARY KEY AUTOINCREMENT,
    titulo                     TEXT NOT NULL,
    descripcion                TEXT NOT NULL,
    id_usuario_afectado        INTEGER NOT NULL REFERENCES usuarios(id_usuario),
    id_usuario_que_reporta     INTEGER NOT NULL REFERENCES usuarios(id_usuario),
    id_area                    INTEGER NOT NULL REFERENCES areas(id_area),
    edificio                   TEXT NOT NULL,
    id_categoria               INTEGER NOT NULL REFERENCES categorias(id_categoria),
    id_equipo                  INTEGER NULL REFERENCES equipos(id_equipo),
    canal_recepcion            TEXT NOT NULL DEFAULT 'portal_web' CHECK (canal_recepcion IN ('portal_web','whatsapp','telefono','correo','presencial')),
    prioridad                  TEXT NOT NULL DEFAULT 'media' CHECK (prioridad IN ('baja','media','alta','critica')),
    nivel_soporte_requerido    INTEGER NOT NULL DEFAULT 1 CHECK (nivel_soporte_requerido BETWEEN 1 AND 3),
    estado                     TEXT NOT NULL DEFAULT 'en_espera' CHECK (estado IN ('en_espera','en_proceso','en_taller','resuelto')),
    id_tecnico_asignado        INTEGER NULL REFERENCES tecnicos(id_usuario),
    id_usuario_que_aprobo      INTEGER NULL REFERENCES usuarios(id_usuario),
    solucion                   TEXT NULL,
    fecha_creacion             TEXT NOT NULL DEFAULT (datetime('now','localtime')),
    fecha_asignacion           TEXT NULL,
    fecha_ultima_actualizacion TEXT NOT NULL DEFAULT (datetime('now','localtime')),
    fecha_resolucion           TEXT NULL
);
CREATE TABLE IF NOT EXISTS evidencias (
    id_evidencia INTEGER PRIMARY KEY AUTOINCREMENT,
    id_ticket    INTEGER NOT NULL REFERENCES tickets(id_ticket) ON DELETE CASCADE,
    ruta_archivo TEXT NOT NULL,
    fecha_subida TEXT NOT NULL DEFAULT (datetime('now','localtime'))
);
CREATE TABLE IF NOT EXISTS historial_tickets (
    id_historial INTEGER PRIMARY KEY AUTOINCREMENT,
    id_ticket    INTEGER NOT NULL REFERENCES tickets(id_ticket) ON DELETE CASCADE,
    id_usuario   INTEGER NOT NULL REFERENCES usuarios(id_usuario),
    estado_nuevo TEXT NOT NULL CHECK (estado_nuevo IN ('en_espera','en_proceso','en_taller','resuelto')),
    comentario   TEXT,
    fecha_cambio TEXT NOT NULL DEFAULT (datetime('now','localtime'))
);
CREATE TABLE IF NOT EXISTS notificaciones (
    id_notificacion   INTEGER PRIMARY KEY AUTOINCREMENT,
    id_usuario        INTEGER NOT NULL REFERENCES usuarios(id_usuario),
    id_ticket         INTEGER NOT NULL REFERENCES tickets(id_ticket) ON DELETE CASCADE,
    tipo_notificacion TEXT NOT NULL CHECK (tipo_notificacion IN ('cambio_estado','asignacion','rezago')),
    mensaje           TEXT NOT NULL,
    leida             INTEGER NOT NULL DEFAULT 0,
    fecha_creacion    TEXT NOT NULL DEFAULT (datetime('now','localtime'))
);
CREATE TABLE IF NOT EXISTS configuracion_alertas (
    prioridad           TEXT PRIMARY KEY CHECK (prioridad IN ('baja','media','alta','critica')),
    dias_sin_movimiento INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS articulos_conocimiento (
    id_articulo       INTEGER PRIMARY KEY AUTOINCREMENT,
    titulo            TEXT NOT NULL,
    tipo_articulo     TEXT NOT NULL CHECK (tipo_articulo IN ('interno','autoayuda')),
    id_categoria      INTEGER NOT NULL REFERENCES categorias(id_categoria),
    id_usuario_autor  INTEGER NOT NULL REFERENCES usuarios(id_usuario),
    fecha_publicacion TEXT NOT NULL DEFAULT (datetime('now','localtime'))
);
CREATE TABLE IF NOT EXISTS pasos_articulo (
    id_articulo INTEGER NOT NULL REFERENCES articulos_conocimiento(id_articulo) ON DELETE CASCADE,
    numero_paso INTEGER NOT NULL,
    instruccion TEXT NOT NULL,
    ruta_imagen TEXT,
    PRIMARY KEY (id_articulo, numero_paso)
);

CREATE TRIGGER IF NOT EXISTS trg_tickets_updated
AFTER UPDATE ON tickets
FOR EACH ROW
WHEN NEW.fecha_ultima_actualizacion = OLD.fecha_ultima_actualizacion
BEGIN
    UPDATE tickets
       SET fecha_ultima_actualizacion = datetime('now','localtime')
     WHERE id_ticket = NEW.id_ticket;
END;

DROP VIEW IF EXISTS vista_tickets_detalle;
CREATE VIEW vista_tickets_detalle AS
SELECT
    t.*,
    a.nombre_area,
    c.nombre_categoria,
    e.numero_inventario,
    ua.nombre_completo AS nombre_usuario_afectado,
    ur.nombre_completo AS nombre_usuario_que_reporta,
    ut.nombre_completo AS nombre_tecnico_asignado
FROM tickets t
INNER JOIN areas a      ON a.id_area = t.id_area
INNER JOIN categorias c ON c.id_categoria = t.id_categoria
LEFT JOIN  equipos e    ON e.id_equipo = t.id_equipo
LEFT JOIN  usuarios ua  ON ua.id_usuario = t.id_usuario_afectado
LEFT JOIN  usuarios ur  ON ur.id_usuario = t.id_usuario_que_reporta
LEFT JOIN  usuarios ut  ON ut.id_usuario = t.id_tecnico_asignado;

DROP VIEW IF EXISTS vista_tickets_rezagados;
CREATE VIEW vista_tickets_rezagados AS
SELECT
    t.id_ticket,
    t.titulo,
    t.prioridad,
    t.id_tecnico_asignado,
    t.fecha_ultima_actualizacion
FROM tickets t
INNER JOIN configuracion_alertas ca ON ca.prioridad = t.prioridad
WHERE t.estado <> 'resuelto'
  AND CAST(julianday(date('now','localtime')) - julianday(substr(t.fecha_ultima_actualizacion, 1, 10)) AS INTEGER)
      >= ca.dias_sin_movimiento;
"""

_DEMO_HASH = "a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81"

_SQLITE_SEED = f"""
INSERT INTO areas (id_area, nombre_area, edificio) VALUES
(1,'Tecnologías de la Información','Edificio A'),
(2,'Control Escolar','Edificio B'),
(3,'Recursos Humanos','Edificio C'),
(4,'Dirección','Edificio A');

INSERT INTO usuarios (id_usuario, nombre_completo, correo, telefono_whatsapp, contrasena_hash, rol, id_area) VALUES
(1,'Laura Méndez','jefe.ti@escuela.test','5500000001','{_DEMO_HASH}','jefe_ti',1),
(2,'Carlos Ruiz','lider.redes@escuela.test','5500000002','{_DEMO_HASH}','lider_tecnico',1),
(3,'Ana Torres','tecnico@escuela.test','5500000003','{_DEMO_HASH}','tecnico',1),
(4,'Miguel Soto','becario@escuela.test','5500000004','{_DEMO_HASH}','tecnico',1),
(5,'Patricia Gómez','jefa.escolar@escuela.test','5500000005','{_DEMO_HASH}','jefe_area',2),
(6,'Jorge Luna','usuario@escuela.test','5500000006','{_DEMO_HASH}','solicitante',2),
(7,'Elena Vargas','directora@escuela.test','5500000007','{_DEMO_HASH}','directivo',4);

INSERT INTO categorias (id_categoria, nombre_categoria) VALUES
(1,'Redes'),(2,'Impresoras'),(3,'Software'),(4,'Hardware');

INSERT INTO tecnicos (id_usuario, id_categoria_especialidad, nivel_tecnico, disponible, es_servicio_social) VALUES
(2,1,3,1,0),
(3,2,2,1,0),
(4,4,1,1,1);

INSERT INTO equipos (id_equipo, numero_inventario, tipo_equipo, marca_modelo, id_area) VALUES
(1,'INV-0001','Computadora','Dell OptiPlex 3080',2),
(2,'INV-0002','Impresora','HP LaserJet Pro',2),
(3,'INV-0003','Laptop','Lenovo ThinkPad E14',3);

INSERT INTO configuracion_alertas (prioridad, dias_sin_movimiento) VALUES
('critica',1),('alta',2),('media',3),('baja',5);

INSERT INTO tickets (id_ticket, titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta,
    id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, nivel_soporte_requerido) VALUES
(1,'La impresora no imprime','Marca atasco de papel aunque no hay hojas atoradas',6,6,2,'Edificio B',2,2,'portal_web','media',1),
(2,'Sin internet','Mi computadora no se conecta a la red',6,5,2,'Edificio B',1,1,'portal_web','alta',2);

INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario) VALUES
(1,6,'en_espera','Ticket creado'),
(2,5,'en_espera','Ticket creado');

INSERT INTO articulos_conocimiento (id_articulo, titulo, tipo_articulo, id_categoria, id_usuario_autor) VALUES
(1,'No tengo internet','autoayuda',1,2),
(2,'Atasco falso en impresora láser','interno',2,3);

INSERT INTO pasos_articulo (id_articulo, numero_paso, instruccion, ruta_imagen) VALUES
(1,1,'Revisa que el cable de red esté bien conectado.',NULL),
(1,2,'Reinicia tu computadora.',NULL),
(2,1,'Apagar la impresora y revisar el sensor de papel.',NULL),
(2,2,'Limpiar los rodillos de arrastre.',NULL);
"""

_DATE_COL_RE = re.compile(r"^(fecha_|ultima|created_at|updated_at)")
_ISO_DT_RE = re.compile(r"^\d{4}-\d{2}-\d{2}[ T]\d{2}:\d{2}(:\d{2})?")


def _parse_dt(val):
    if isinstance(val, str) and _ISO_DT_RE.match(val):
        try:
            return datetime.datetime.fromisoformat(val.replace(" ", "T"))
        except ValueError:
            return val
    return val


def _datediff(a, b):
    if a is None or b is None:
        return None
    da = datetime.date.fromisoformat(str(a)[:10])
    db = datetime.date.fromisoformat(str(b)[:10])
    return (da - db).days


def _timestampdiff(unit, a, b):
    if a is None or b is None:
        return None
    da = datetime.datetime.fromisoformat(str(a)[:19].replace(" ", "T"))
    db = datetime.datetime.fromisoformat(str(b)[:19].replace(" ", "T"))
    secs = (db - da).total_seconds()
    u = str(unit).upper()
    if u == "MINUTE":
        return int(secs // 60)
    if u == "HOUR":
        return int(secs // 3600)
    if u == "DAY":
        return int(secs // 86400)
    return int(secs)


def _sql_field(val, *options):
    try:
        return options.index(val) + 1
    except ValueError:
        return len(options) + 1


def _adapt_sql_to_sqlite(sql, params):
    m_ai = re.match(r"^\s*ALTER\s+TABLE\s+(\w+)\s+AUTO_INCREMENT\s*=\s*(\d+)\s*;?\s*$", sql, re.I)
    if m_ai:
        tbl, num = m_ai.group(1), max(0, int(m_ai.group(2)) - 1)
        return "UPDATE sqlite_sequence SET seq = ? WHERE name = ?", (num, tbl)

    out = sql.replace("%s", "?")
    out = re.sub(r"\bNOW\(\)", "datetime('now','localtime')", out, flags=re.I)
    out = re.sub(r"\bCURRENT_DATE\b", "date('now','localtime')", out, flags=re.I)
    out = re.sub(r"\bTRUE\b", "1", out, flags=re.I)
    out = re.sub(r"\bFALSE\b", "0", out, flags=re.I)
    out = re.sub(r"TIMESTAMPDIFF\(\s*([A-Za-z]+)\s*,", lambda m: f"TIMESTAMPDIFF('{m.group(1)}',", out, flags=re.I)

    adapted_params = tuple(
        p.strftime("%Y-%m-%d %H:%M:%S") if isinstance(p, datetime.datetime)
        else p.isoformat() if isinstance(p, datetime.date)
        else p
        for p in (params or ())
    )
    return out, adapted_params


def _row_to_dict(row):
    if row is None:
        return None
    d = dict(row)
    for k, v in d.items():
        if _DATE_COL_RE.match(k) and isinstance(v, str):
            d[k] = _parse_dt(v)
    return d


def _ensure_sqlite_seeded(db_path):
    os.makedirs(os.path.dirname(db_path), exist_ok=True)
    need_seed = not os.path.exists(db_path) or os.path.getsize(db_path) == 0
    conn = sqlite3.connect(db_path)
    conn.execute("PRAGMA foreign_keys = ON;")
    if need_seed:
        conn.executescript(_SQLITE_SCHEMA)
        conn.executescript(_SQLITE_SEED)
        conn.commit()
    conn.close()


class _SqliteCursor:
    def __init__(self, raw_cursor):
        self._cur = raw_cursor

    def __enter__(self):
        return self

    def __exit__(self, *_):
        self._cur.close()

    @property
    def lastrowid(self):
        return self._cur.lastrowid

    def close(self):
        self._cur.close()

    def execute(self, sql, params=()):
        q, p = _adapt_sql_to_sqlite(sql, params)
        self._cur.execute(q, p)

    def fetchone(self):
        return _row_to_dict(self._cur.fetchone())

    def fetchall(self):
        return [_row_to_dict(r) for r in self._cur.fetchall()]


class _SqliteConn:
    def __init__(self, path):
        _ensure_sqlite_seeded(path)
        self._conn = sqlite3.connect(path, check_same_thread=False)
        self._conn.row_factory = sqlite3.Row
        self._conn.execute("PRAGMA foreign_keys = ON;")
        self._conn.create_function("DATEDIFF", 2, _datediff)
        self._conn.create_function("TIMESTAMPDIFF", 3, _timestampdiff)
        self._conn.create_function("FIELD", -1, _sql_field)
        self.autocommit = True

    def cursor(self):
        return _SqliteCursor(self._conn.cursor())

    def begin(self):
        self.autocommit = False

    def commit(self):
        self._conn.commit()
        self.autocommit = True

    def rollback(self):
        self._conn.rollback()
        self.autocommit = True

    def close(self):
        self._conn.close()


def _connect_mysql(cfg):
    import pymysql
    import pymysql.cursors
    return pymysql.connect(
        host=cfg["DB_HOST"],
        port=cfg["DB_PORT"],
        user=cfg["DB_USER"],
        password=cfg["DB_PASSWORD"],
        database=cfg["DB_NAME"],
        charset="utf8mb4",
        cursorclass=pymysql.cursors.DictCursor,
        autocommit=True,
        connect_timeout=2,
    )


def get_db():
    if "db" not in g:
        cfg = current_app.config
        engine = cfg.get("DB_ENGINE", "auto").lower()
        if engine == "mysql":
            g.db = _connect_mysql(cfg)
            g.db_engine = "MySQL / MariaDB"
        elif engine == "sqlite":
            g.db = _SqliteConn(cfg["SQLITE_PATH"])
            g.db_engine = "SQLite (Modo Local)"
        else:
            try:
                g.db = _connect_mysql(cfg)
                g.db_engine = "MySQL / MariaDB"
            except Exception:
                g.db = _SqliteConn(cfg["SQLITE_PATH"])
                g.db_engine = "SQLite (Modo Local)"
    return g.db


def motor_activo():
    get_db()
    return getattr(g, "db_engine", "Desconocido")


def consultar_uno(sql, parametros=()):
    with get_db().cursor() as cursor:
        cursor.execute(sql, parametros)
        return cursor.fetchone()


def consultar_todos(sql, parametros=()):
    with get_db().cursor() as cursor:
        cursor.execute(sql, parametros)
        return cursor.fetchall()


def ejecutar(sql, parametros=()):
    conn = get_db()
    with conn.cursor() as cursor:
        cursor.execute(sql, parametros)
        last_id = cursor.lastrowid
    if isinstance(conn, _SqliteConn) and conn.autocommit:
        conn.commit()
    return last_id


def transaccion():
    return _Transaccion(get_db())


class _Transaccion:
    def __init__(self, conexion):
        self.conexion = conexion

    def __enter__(self):
        self.conexion.begin()
        self.cursor = self.conexion.cursor()
        return self.cursor

    def __exit__(self, tipo_error, *_):
        if tipo_error is None:
            self.conexion.commit()
        else:
            self.conexion.rollback()
        self.cursor.close()
        return False


def cerrar_db(_error=None):
    db = g.pop("db", None)
    g.pop("db_engine", None)
    if db is not None:
        db.close()


def init_app(app):
    app.teardown_appcontext(cerrar_db)
