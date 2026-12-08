-- =====================================================================
-- SISTEMA DE MESA DE AYUDA TI  -  MySQL 8 / MariaDB 10.4 o superior
-- OJO: este script BORRA y vuelve a crear la base de datos mesa_ayuda.
-- =====================================================================
-- Ajuste 1: asegura que los acentos se guarden bien aunque se importe
-- desde la consola (sin esto "Méndez" puede quedar como "MÃ©ndez").
SET NAMES utf8mb4;

DROP DATABASE IF EXISTS mesa_ayuda;
CREATE DATABASE mesa_ayuda CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE mesa_ayuda;

-- 1. Áreas administrativas
CREATE TABLE areas (
    id_area      INT AUTO_INCREMENT PRIMARY KEY,
    nombre_area  VARCHAR(80) NOT NULL UNIQUE,
    edificio     VARCHAR(60) NOT NULL
);

-- 2. Usuarios (todos los roles)
CREATE TABLE usuarios (
    id_usuario        INT AUTO_INCREMENT PRIMARY KEY,
    nombre_completo   VARCHAR(120) NOT NULL,
    correo            VARCHAR(120) NOT NULL UNIQUE,
    telefono_whatsapp VARCHAR(20)  UNIQUE,
    contrasena_hash   VARCHAR(200) NOT NULL,
    rol               ENUM('solicitante','jefe_area','tecnico','lider_tecnico','jefe_ti','directivo') NOT NULL,
    id_area           INT NOT NULL,
    activo            BOOLEAN NOT NULL DEFAULT TRUE,
    FOREIGN KEY (id_area) REFERENCES areas(id_area)
);

-- 3. Categorías de falla
CREATE TABLE categorias (
    id_categoria     INT AUTO_INCREMENT PRIMARY KEY,
    nombre_categoria VARCHAR(60) NOT NULL UNIQUE
);

-- 4. Datos extra de quienes atienden tickets
CREATE TABLE tecnicos (
    id_usuario                  INT PRIMARY KEY,
    id_categoria_especialidad   INT NOT NULL,
    nivel_tecnico               TINYINT NOT NULL,
    disponible                  BOOLEAN NOT NULL DEFAULT TRUE,
    es_servicio_social          BOOLEAN NOT NULL DEFAULT FALSE,
    CHECK (nivel_tecnico BETWEEN 1 AND 3),
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
    FOREIGN KEY (id_categoria_especialidad) REFERENCES categorias(id_categoria)
);

-- 5. Equipos de cómputo (para el historial por equipo)
CREATE TABLE equipos (
    id_equipo         INT AUTO_INCREMENT PRIMARY KEY,
    numero_inventario VARCHAR(30)  NOT NULL UNIQUE,
    tipo_equipo       VARCHAR(40)  NOT NULL,
    marca_modelo      VARCHAR(100),
    id_area           INT NOT NULL,
    FOREIGN KEY (id_area) REFERENCES areas(id_area)
);

-- 6. Tickets (tabla central)
CREATE TABLE tickets (
    id_ticket                  INT AUTO_INCREMENT PRIMARY KEY,
    titulo                     VARCHAR(150) NOT NULL,
    descripcion                TEXT NOT NULL,
    id_usuario_afectado        INT NOT NULL,
    id_usuario_que_reporta     INT NOT NULL,
    id_area                    INT NOT NULL,
    edificio                   VARCHAR(60) NOT NULL,
    id_categoria               INT NOT NULL,
    id_equipo                  INT NULL,
    canal_recepcion            ENUM('portal_web','whatsapp','telefono','correo','presencial') NOT NULL DEFAULT 'portal_web',
    prioridad                  ENUM('baja','media','alta','critica') NOT NULL DEFAULT 'media',
    nivel_soporte_requerido    TINYINT NOT NULL DEFAULT 1,
    estado                     ENUM('en_espera','en_proceso','en_taller','resuelto') NOT NULL DEFAULT 'en_espera',
    id_tecnico_asignado        INT NULL,
    id_usuario_que_aprobo      INT NULL,
    solucion                   TEXT NULL,
    fecha_creacion             DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_asignacion           DATETIME NULL,
    fecha_ultima_actualizacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,  -- Ajuste 2: se actualiza sola (alertas de rezago)
    fecha_resolucion           DATETIME NULL,
    CHECK (nivel_soporte_requerido BETWEEN 1 AND 3),
    FOREIGN KEY (id_usuario_afectado)    REFERENCES usuarios(id_usuario),
    FOREIGN KEY (id_usuario_que_reporta) REFERENCES usuarios(id_usuario),
    FOREIGN KEY (id_area)                REFERENCES areas(id_area),
    FOREIGN KEY (id_categoria)           REFERENCES categorias(id_categoria),
    FOREIGN KEY (id_equipo)              REFERENCES equipos(id_equipo),
    FOREIGN KEY (id_tecnico_asignado)    REFERENCES tecnicos(id_usuario),
    FOREIGN KEY (id_usuario_que_aprobo)  REFERENCES usuarios(id_usuario),
    INDEX indice_tickets_fecha (fecha_creacion),
    INDEX indice_tickets_estado (estado),
    INDEX indice_tickets_tecnico (id_tecnico_asignado),
    INDEX indice_tickets_area (id_area),
    INDEX indice_tickets_equipo (id_equipo)
);

-- 7. Fotografías y capturas de pantalla (se guarda la ruta, no la imagen)
CREATE TABLE evidencias (
    id_evidencia INT AUTO_INCREMENT PRIMARY KEY,
    id_ticket    INT NOT NULL,
    ruta_archivo VARCHAR(255) NOT NULL,
    fecha_subida DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_ticket) REFERENCES tickets(id_ticket) ON DELETE CASCADE
);

-- 8. Historial: quién hizo qué y cuándo (trazabilidad)
CREATE TABLE historial_tickets (
    id_historial  INT AUTO_INCREMENT PRIMARY KEY,
    id_ticket     INT NOT NULL,
    id_usuario    INT NOT NULL,
    estado_nuevo  ENUM('en_espera','en_proceso','en_taller','resuelto') NOT NULL,
    comentario    VARCHAR(500),
    fecha_cambio  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_ticket)  REFERENCES tickets(id_ticket) ON DELETE CASCADE,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
);

-- 9. Notificaciones de avance, cierre y rezago
CREATE TABLE notificaciones (
    id_notificacion   INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario        INT NOT NULL,
    id_ticket         INT NOT NULL,
    tipo_notificacion ENUM('cambio_estado','asignacion','rezago') NOT NULL,
    mensaje           VARCHAR(300) NOT NULL,
    leida             BOOLEAN NOT NULL DEFAULT FALSE,
    fecha_creacion    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
    FOREIGN KEY (id_ticket)  REFERENCES tickets(id_ticket) ON DELETE CASCADE
);

-- 10. Días permitidos sin movimiento antes de alertar, según prioridad
CREATE TABLE configuracion_alertas (
    prioridad           ENUM('baja','media','alta','critica') PRIMARY KEY,
    dias_sin_movimiento INT NOT NULL
);

-- 11. Base de conocimiento: interna (técnicos) y autoayuda (usuarios)
CREATE TABLE articulos_conocimiento (
    id_articulo       INT AUTO_INCREMENT PRIMARY KEY,
    titulo            VARCHAR(150) NOT NULL,
    tipo_articulo     ENUM('interno','autoayuda') NOT NULL,
    id_categoria      INT NOT NULL,
    id_usuario_autor  INT NOT NULL,
    fecha_publicacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_categoria)     REFERENCES categorias(id_categoria),
    FOREIGN KEY (id_usuario_autor) REFERENCES usuarios(id_usuario)
);

-- 12. Pasos de cada artículo (texto corto + imagen)
CREATE TABLE pasos_articulo (
    id_articulo  INT NOT NULL,
    numero_paso  INT NOT NULL,
    instruccion  VARCHAR(500) NOT NULL,
    ruta_imagen  VARCHAR(255),
    PRIMARY KEY (id_articulo, numero_paso),
    FOREIGN KEY (id_articulo) REFERENCES articulos_conocimiento(id_articulo) ON DELETE CASCADE
);

-- =====================================================================
-- VISTAS
-- (usuarios se consulta con subconsultas porque aparece 2 veces por ticket)
-- =====================================================================
CREATE VIEW vista_tickets_detalle AS
SELECT
    tickets.*,
    areas.nombre_area,
    categorias.nombre_categoria,
    equipos.numero_inventario,
    (SELECT usuarios.nombre_completo FROM usuarios
      WHERE usuarios.id_usuario = tickets.id_usuario_afectado)    AS nombre_usuario_afectado,
    (SELECT usuarios.nombre_completo FROM usuarios
      WHERE usuarios.id_usuario = tickets.id_usuario_que_reporta) AS nombre_usuario_que_reporta,
    (SELECT usuarios.nombre_completo FROM usuarios
      WHERE usuarios.id_usuario = tickets.id_tecnico_asignado)    AS nombre_tecnico_asignado
FROM tickets
INNER JOIN areas      ON areas.id_area           = tickets.id_area
INNER JOIN categorias ON categorias.id_categoria = tickets.id_categoria
LEFT JOIN  equipos    ON equipos.id_equipo       = tickets.id_equipo;

CREATE VIEW vista_tickets_rezagados AS
SELECT
    tickets.id_ticket,
    tickets.titulo,
    tickets.prioridad,
    tickets.id_tecnico_asignado,
    tickets.fecha_ultima_actualizacion
FROM tickets
INNER JOIN configuracion_alertas
        ON configuracion_alertas.prioridad = tickets.prioridad
WHERE tickets.estado <> 'resuelto'
  AND DATEDIFF(CURRENT_DATE, tickets.fecha_ultima_actualizacion)
      >= configuracion_alertas.dias_sin_movimiento;

-- =====================================================================
-- DATOS DE EJEMPLO  (contraseña de todos los usuarios: demo1234)
-- =====================================================================
INSERT INTO areas (id_area, nombre_area, edificio) VALUES
(1,'Tecnologías de la Información','Edificio A'),
(2,'Control Escolar','Edificio B'),
(3,'Recursos Humanos','Edificio C'),
(4,'Dirección','Edificio A');

INSERT INTO usuarios (id_usuario, nombre_completo, correo, telefono_whatsapp, contrasena_hash, rol, id_area) VALUES
(1,'Laura Méndez','jefe.ti@escuela.test','5500000001','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','jefe_ti',1),
(2,'Carlos Ruiz','lider.redes@escuela.test','5500000002','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','lider_tecnico',1),
(3,'Ana Torres','tecnico@escuela.test','5500000003','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','tecnico',1),
(4,'Miguel Soto','becario@escuela.test','5500000004','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','tecnico',1),
(5,'Patricia Gómez','jefa.escolar@escuela.test','5500000005','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','jefe_area',2),
(6,'Jorge Luna','usuario@escuela.test','5500000006','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','solicitante',2),
(7,'Elena Vargas','directora@escuela.test','5500000007','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','directivo',4);

INSERT INTO categorias (id_categoria, nombre_categoria) VALUES
(1,'Redes'),(2,'Impresoras'),(3,'Software'),(4,'Hardware');

INSERT INTO tecnicos (id_usuario, id_categoria_especialidad, nivel_tecnico, disponible, es_servicio_social) VALUES
(2,1,3,TRUE,FALSE),
(3,2,2,TRUE,FALSE),
(4,4,1,TRUE,TRUE);

INSERT INTO equipos (id_equipo, numero_inventario, tipo_equipo, marca_modelo, id_area) VALUES
(1,'INV-0001','Computadora','Dell OptiPlex 3080',2),
(2,'INV-0002','Impresora','HP LaserJet Pro',2),
(3,'INV-0003','Laptop','Lenovo ThinkPad E14',3);

INSERT INTO configuracion_alertas (prioridad, dias_sin_movimiento) VALUES
('critica',1),('alta',2),('media',3),('baja',5);

INSERT INTO tickets (id_ticket, titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta,
    id_area, edificio, id_categoria, id_equipo, prioridad, nivel_soporte_requerido) VALUES
(1,'La impresora no imprime','Marca atasco de papel aunque no hay hojas atoradas',6,6,2,'Edificio B',2,2,'media',1),
(2,'Sin internet','Mi computadora no se conecta a la red',6,5,2,'Edificio B',1,1,'alta',2);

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
