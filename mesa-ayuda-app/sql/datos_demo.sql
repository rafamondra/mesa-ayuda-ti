-- =====================================================================
-- DATOS DE DEMOSTRACIÓN (opcional) · Mesa de Ayuda TI
-- Agrega 6 meses de historial para que el dashboard directivo tenga qué mostrar,
-- más áreas, usuarios, equipos y guías de autoayuda.
-- Solo INSERTA datos (no borra nada). Se importa UNA vez, después de mesa_ayuda.sql:
--   mysql -u root mesa_ayuda < sql/datos_demo.sql
-- Las fechas son relativas al momento de importar (NOW() - INTERVAL ...).
-- Contraseña de los usuarios nuevos: demo1234
-- =====================================================================
SET NAMES utf8mb4;
USE mesa_ayuda;

INSERT INTO areas (id_area, nombre_area, edificio) VALUES
(5,'Biblioteca Central','Edificio A'),
(6,'Contabilidad y Finanzas','Edificio B'),
(7,'Docencia y Aulas','Edificio C'),
(8,'Servicios Escolares','Edificio A');

INSERT INTO usuarios (id_usuario, nombre_completo, correo, telefono_whatsapp, contrasena_hash, rol, id_area) VALUES
(8,'Rosa Delgado','rosa.delgado@escuela.test','5500000008','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','solicitante',5),
(9,'Héctor Ramírez','hector.ramirez@escuela.test','5500000009','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','solicitante',6),
(10,'Lucía Herrera','lucia.herrera@escuela.test','5500000010','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','jefe_area',6),
(11,'Fernando Ortiz','fernando.ortiz@escuela.test','5500000011','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','solicitante',7),
(12,'Sofía Castillo','sofia.castillo@escuela.test','5500000012','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','solicitante',7),
(13,'Raúl Medina','raul.medina@escuela.test','5500000013','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','solicitante',8),
(14,'Andrea Núñez','andrea.nunez@escuela.test','5500000014','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','solicitante',3),
(15,'Diego Flores','diego.flores@escuela.test','5500000015','a1b2c3d4e5f60718:f308d20b86554ddebf3148c17f8960e6e76d1c1742eaa3b526f8ffa06a261f81','solicitante',2);

INSERT INTO equipos (id_equipo, numero_inventario, tipo_equipo, marca_modelo, id_area) VALUES
(4,'PC-CONT-042','Computadora','Dell OptiPlex 3050',6),
(5,'IMP-BIB-003','Impresora','HP LaserJet Pro M404',5),
(6,'SW-LAB2-01','Switch','Switch 24p PoE',7),
(7,'PC-DOC-015','Computadora','HP ProDesk 400',7),
(8,'PROY-AULA-12','Proyector','Epson PowerLite',7),
(9,'PC-ESC-007','Computadora','Lenovo ThinkCentre M70',8),
(10,'IMP-CONT-001','Impresora','Brother HL-L5100',6),
(11,'LAP-RH-004','Laptop','Dell Latitude 3420',3),
(12,'PC-BIB-010','Computadora','Acer Veriton',5);


-- Tickets históricos, todos ya resueltos (con su historial)
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El Wi-Fi se desconecta a cada rato', 'El Wi-Fi se desconecta a cada rato. Reporte de demostración.', 11, 11, 7, 'Edificio C', 1, NULL, 'portal_web', 'alta', 'resuelto', 2, 1, 'Se cambió el canal del access point y se actualizó su firmware.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 179 DAY), INTERVAL 509 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 179 DAY), INTERVAL 509 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 179 DAY), INTERVAL 509 MINUTE) + INTERVAL 30 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 179 DAY), INTERVAL 509 MINUTE) + INTERVAL 30 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 179 DAY), INTERVAL 509 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 179 DAY), INTERVAL 509 MINUTE) + INTERVAL 2 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 179 DAY), INTERVAL 509 MINUTE) + INTERVAL 30 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No abre ninguna página', 'No abre ninguna página. Reporte de demostración.', 11, 11, 7, 'Edificio C', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se corrigió el DNS del equipo y se limpió la caché del navegador.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 173 DAY), INTERVAL 973 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 173 DAY), INTERVAL 973 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 173 DAY), INTERVAL 973 MINUTE) + INTERVAL 67 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 173 DAY), INTERVAL 973 MINUTE) + INTERVAL 67 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 173 DAY), INTERVAL 973 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 173 DAY), INTERVAL 973 MINUTE) + INTERVAL 3 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 173 DAY), INTERVAL 973 MINUTE) + INTERVAL 67 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No escanea a la carpeta', 'No escanea a la carpeta. Reporte de demostración.', 12, 12, 7, 'Edificio C', 2, NULL, 'whatsapp', 'media', 'resuelto', 3, 1, 'Se reconfiguró la ruta de escaneo en la red.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 173 DAY), INTERVAL 821 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 173 DAY), INTERVAL 821 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 173 DAY), INTERVAL 821 MINUTE) + INTERVAL 74 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 173 DAY), INTERVAL 821 MINUTE) + INTERVAL 74 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 173 DAY), INTERVAL 821 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 173 DAY), INTERVAL 821 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 173 DAY), INTERVAL 821 MINUTE) + INTERVAL 74 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin internet en mi computadora', 'Sin internet en mi computadora. Reporte de demostración.', 9, 9, 6, 'Edificio B', 1, NULL, 'portal_web', 'alta', 'resuelto', 2, 1, 'Se reconectó el cable de red al nodo y se renovó la IP.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 172 DAY), INTERVAL 1055 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 172 DAY), INTERVAL 1055 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 172 DAY), INTERVAL 1055 MINUTE) + INTERVAL 22 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 172 DAY), INTERVAL 1055 MINUTE) + INTERVAL 22 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 172 DAY), INTERVAL 1055 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 172 DAY), INTERVAL 1055 MINUTE) + INTERVAL 2 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 172 DAY), INTERVAL 1055 MINUTE) + INTERVAL 22 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No escanea a la carpeta', 'No escanea a la carpeta. Reporte de demostración.', 6, 6, 2, 'Edificio B', 2, NULL, 'whatsapp', 'critica', 'resuelto', 3, 1, 'Se reconfiguró la ruta de escaneo en la red.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 171 DAY), INTERVAL 1023 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 171 DAY), INTERVAL 1023 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 171 DAY), INTERVAL 1023 MINUTE) + INTERVAL 38 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 171 DAY), INTERVAL 1023 MINUTE) + INTERVAL 38 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 6, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 171 DAY), INTERVAL 1023 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 171 DAY), INTERVAL 1023 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 171 DAY), INTERVAL 1023 MINUTE) + INTERVAL 38 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin red en el laboratorio', 'Sin red en el laboratorio. Reporte de demostración.', 15, 15, 2, 'Edificio B', 1, NULL, 'portal_web', 'baja', 'resuelto', 2, 1, 'Se reinició el módulo PoE del switch tras un corte eléctrico.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 617 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 617 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 617 MINUTE) + INTERVAL 52 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 617 MINUTE) + INTERVAL 52 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 15, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 617 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 617 MINUTE) + INTERVAL 5 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 617 MINUTE) + INTERVAL 52 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Imprime manchado', 'Imprime manchado. Reporte de demostración.', 13, 13, 8, 'Edificio A', 2, NULL, 'whatsapp', 'media', 'resuelto', 3, 1, 'Se reemplazó el tóner y se limpió el fusor.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 643 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 643 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 643 MINUTE) + INTERVAL 56 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 643 MINUTE) + INTERVAL 56 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 643 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 643 MINUTE) + INTERVAL 2 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 643 MINUTE) + INTERVAL 56 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No abre Excel', 'No abre Excel. Reporte de demostración.', 9, 9, 6, 'Edificio B', 3, NULL, 'telefono', 'baja', 'resuelto', 3, 1, 'Se reparó la instalación de Office.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 734 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 734 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 734 MINUTE) + INTERVAL 53 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 734 MINUTE) + INTERVAL 53 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 734 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 734 MINUTE) + INTERVAL 5 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 167 DAY), INTERVAL 734 MINUTE) + INTERVAL 53 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora se reinicia sola', 'La computadora se reinicia sola. Reporte de demostración.', 8, 8, 5, 'Edificio A', 4, NULL, 'whatsapp', 'baja', 'resuelto', 4, 1, 'Se limpió el ventilador y se cambió la pasta térmica.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 166 DAY), INTERVAL 657 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 166 DAY), INTERVAL 657 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 166 DAY), INTERVAL 657 MINUTE) + INTERVAL 23 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 166 DAY), INTERVAL 657 MINUTE) + INTERVAL 23 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 166 DAY), INTERVAL 657 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 166 DAY), INTERVAL 657 MINUTE) + INTERVAL 3 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 166 DAY), INTERVAL 657 MINUTE) + INTERVAL 23 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El monitor parpadea', 'El monitor parpadea. Reporte de demostración.', 14, 14, 3, 'Edificio C', 4, NULL, 'portal_web', 'baja', 'resuelto', 4, 1, 'Se reemplazó el cable de video.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 166 DAY), INTERVAL 486 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 166 DAY), INTERVAL 486 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 166 DAY), INTERVAL 486 MINUTE) + INTERVAL 37 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 166 DAY), INTERVAL 486 MINUTE) + INTERVAL 37 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 14, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 166 DAY), INTERVAL 486 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 166 DAY), INTERVAL 486 MINUTE) + INTERVAL 3 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 166 DAY), INTERVAL 486 MINUTE) + INTERVAL 37 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora se reinicia sola', 'La computadora se reinicia sola. Reporte de demostración.', 11, 11, 7, 'Edificio C', 4, NULL, 'whatsapp', 'baja', 'resuelto', 4, 1, 'Se limpió el ventilador y se cambió la pasta térmica.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 164 DAY), INTERVAL 567 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 164 DAY), INTERVAL 567 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 164 DAY), INTERVAL 567 MINUTE) + INTERVAL 31 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 164 DAY), INTERVAL 567 MINUTE) + INTERVAL 31 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 164 DAY), INTERVAL 567 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 164 DAY), INTERVAL 567 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 164 DAY), INTERVAL 567 MINUTE) + INTERVAL 31 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El Wi-Fi se desconecta a cada rato', 'El Wi-Fi se desconecta a cada rato. Reporte de demostración.', 11, 11, 7, 'Edificio C', 1, NULL, 'portal_web', 'alta', 'resuelto', 2, 1, 'Se cambió el canal del access point y se actualizó su firmware.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 164 DAY), INTERVAL 913 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 164 DAY), INTERVAL 913 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 164 DAY), INTERVAL 913 MINUTE) + INTERVAL 25 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 164 DAY), INTERVAL 913 MINUTE) + INTERVAL 25 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 164 DAY), INTERVAL 913 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 164 DAY), INTERVAL 913 MINUTE) + INTERVAL 3 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 164 DAY), INTERVAL 913 MINUTE) + INTERVAL 25 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El Wi-Fi se desconecta a cada rato', 'El Wi-Fi se desconecta a cada rato. Reporte de demostración.', 12, 12, 7, 'Edificio C', 1, NULL, 'presencial', 'media', 'resuelto', 2, 1, 'Se cambió el canal del access point y se actualizó su firmware.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 162 DAY), INTERVAL 954 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 162 DAY), INTERVAL 954 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 162 DAY), INTERVAL 954 MINUTE) + INTERVAL 31 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 162 DAY), INTERVAL 954 MINUTE) + INTERVAL 31 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 162 DAY), INTERVAL 954 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 162 DAY), INTERVAL 954 MINUTE) + INTERVAL 3 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 162 DAY), INTERVAL 954 MINUTE) + INTERVAL 31 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 13, 13, 8, 'Edificio A', 4, NULL, 'telefono', 'media', 'resuelto', 4, 1, 'Se cambió el disco por un SSD y se reinstaló el sistema.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 159 DAY), INTERVAL 998 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 159 DAY), INTERVAL 998 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 159 DAY), INTERVAL 998 MINUTE) + INTERVAL 17 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 159 DAY), INTERVAL 998 MINUTE) + INTERVAL 17 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 159 DAY), INTERVAL 998 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 159 DAY), INTERVAL 998 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 159 DAY), INTERVAL 998 MINUTE) + INTERVAL 17 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No escanea a la carpeta', 'No escanea a la carpeta. Reporte de demostración.', 13, 13, 8, 'Edificio A', 2, NULL, 'whatsapp', 'media', 'resuelto', 3, 1, 'Se reconfiguró la ruta de escaneo en la red.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 154 DAY), INTERVAL 588 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 154 DAY), INTERVAL 588 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 154 DAY), INTERVAL 588 MINUTE) + INTERVAL 48 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 154 DAY), INTERVAL 588 MINUTE) + INTERVAL 48 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 154 DAY), INTERVAL 588 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 154 DAY), INTERVAL 588 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 154 DAY), INTERVAL 588 MINUTE) + INTERVAL 48 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora se reinicia sola', 'La computadora se reinicia sola. Reporte de demostración.', 8, 8, 5, 'Edificio A', 4, NULL, 'portal_web', 'critica', 'resuelto', 4, 1, 'Se limpió el ventilador y se cambió la pasta térmica.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 153 DAY), INTERVAL 551 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 153 DAY), INTERVAL 551 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 153 DAY), INTERVAL 551 MINUTE) + INTERVAL 59 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 153 DAY), INTERVAL 551 MINUTE) + INTERVAL 59 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 153 DAY), INTERVAL 551 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 153 DAY), INTERVAL 551 MINUTE) + INTERVAL 2 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 153 DAY), INTERVAL 551 MINUTE) + INTERVAL 3 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 153 DAY), INTERVAL 551 MINUTE) + INTERVAL 59 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora no enciende', 'La computadora no enciende. Reporte de demostración.', 10, 10, 6, 'Edificio B', 4, NULL, 'portal_web', 'media', 'resuelto', 4, 1, 'Se cambió la fuente de poder.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 151 DAY), INTERVAL 515 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 151 DAY), INTERVAL 515 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 151 DAY), INTERVAL 515 MINUTE) + INTERVAL 38 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 151 DAY), INTERVAL 515 MINUTE) + INTERVAL 38 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 151 DAY), INTERVAL 515 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 151 DAY), INTERVAL 515 MINUTE) + INTERVAL 2 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 151 DAY), INTERVAL 515 MINUTE) + INTERVAL 38 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 9, 9, 6, 'Edificio B', 4, 4, 'whatsapp', 'media', 'resuelto', 4, 1, 'Errores de disco SATA: se hizo respaldo y se dejó un equipo de reemplazo temporal.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 933 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 933 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 933 MINUTE) + INTERVAL 40 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 933 MINUTE) + INTERVAL 40 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 933 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 933 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 933 MINUTE) + INTERVAL 5 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 933 MINUTE) + INTERVAL 40 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Atasco en la impresora de biblioteca', 'Atasco en la impresora de biblioteca. Reporte de demostración.', 8, 8, 5, 'Edificio A', 2, 5, 'presencial', 'media', 'resuelto', 3, 1, 'Atasco de fusor recurrente: se limpió y ajustó el fusor en el taller.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 590 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 590 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 590 MINUTE) + INTERVAL 32 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 590 MINUTE) + INTERVAL 32 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 590 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 590 MINUTE) + INTERVAL 2 HOUR),
(@t, 3, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 590 MINUTE) + INTERVAL 3 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 150 DAY), INTERVAL 590 MINUTE) + INTERVAL 32 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No abre ninguna página', 'No abre ninguna página. Reporte de demostración.', 6, 6, 2, 'Edificio B', 1, NULL, 'whatsapp', 'critica', 'resuelto', 2, 1, 'Se corrigió el DNS del equipo y se limpió la caché del navegador.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 147 DAY), INTERVAL 1023 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 147 DAY), INTERVAL 1023 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 147 DAY), INTERVAL 1023 MINUTE) + INTERVAL 48 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 147 DAY), INTERVAL 1023 MINUTE) + INTERVAL 48 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 6, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 147 DAY), INTERVAL 1023 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 147 DAY), INTERVAL 1023 MINUTE) + INTERVAL 5 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 147 DAY), INTERVAL 1023 MINUTE) + INTERVAL 48 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Olvidé mi contraseña del sistema', 'Olvidé mi contraseña del sistema. Reporte de demostración.', 9, 9, 6, 'Edificio B', 3, NULL, 'whatsapp', 'media', 'resuelto', 3, 1, 'Se restableció la contraseña y se configuró la recuperación.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 139 DAY), INTERVAL 929 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 139 DAY), INTERVAL 929 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 139 DAY), INTERVAL 929 MINUTE) + INTERVAL 74 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 139 DAY), INTERVAL 929 MINUTE) + INTERVAL 74 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 139 DAY), INTERVAL 929 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 139 DAY), INTERVAL 929 MINUTE) + INTERVAL 3 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 139 DAY), INTERVAL 929 MINUTE) + INTERVAL 74 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No abre ninguna página', 'No abre ninguna página. Reporte de demostración.', 9, 9, 6, 'Edificio B', 1, NULL, 'whatsapp', 'baja', 'resuelto', 2, 1, 'Se corrigió el DNS del equipo y se limpió la caché del navegador.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 137 DAY), INTERVAL 738 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 137 DAY), INTERVAL 738 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 137 DAY), INTERVAL 738 MINUTE) + INTERVAL 13 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 137 DAY), INTERVAL 738 MINUTE) + INTERVAL 13 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 137 DAY), INTERVAL 738 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 137 DAY), INTERVAL 738 MINUTE) + INTERVAL 1 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 137 DAY), INTERVAL 738 MINUTE) + INTERVAL 13 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Olvidé mi contraseña del sistema', 'Olvidé mi contraseña del sistema. Reporte de demostración.', 10, 10, 6, 'Edificio B', 3, NULL, 'whatsapp', 'media', 'resuelto', 3, 1, 'Se restableció la contraseña y se configuró la recuperación.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 136 DAY), INTERVAL 1026 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 136 DAY), INTERVAL 1026 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 136 DAY), INTERVAL 1026 MINUTE) + INTERVAL 64 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 136 DAY), INTERVAL 1026 MINUTE) + INTERVAL 64 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 136 DAY), INTERVAL 1026 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 136 DAY), INTERVAL 1026 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 136 DAY), INTERVAL 1026 MINUTE) + INTERVAL 64 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No escanea a la carpeta', 'No escanea a la carpeta. Reporte de demostración.', 15, 15, 2, 'Edificio B', 2, NULL, 'portal_web', 'baja', 'resuelto', 3, 1, 'Se reconfiguró la ruta de escaneo en la red.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 133 DAY), INTERVAL 788 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 133 DAY), INTERVAL 788 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 133 DAY), INTERVAL 788 MINUTE) + INTERVAL 16 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 133 DAY), INTERVAL 788 MINUTE) + INTERVAL 16 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 15, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 133 DAY), INTERVAL 788 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 133 DAY), INTERVAL 788 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 133 DAY), INTERVAL 788 MINUTE) + INTERVAL 16 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El proyector del aula 12 no da imagen', 'El proyector del aula 12 no da imagen. Reporte de demostración.', 12, 12, 7, 'Edificio C', 4, 8, 'portal_web', 'critica', 'resuelto', 4, 1, 'Se limpió el filtro y se cambió la lámpara.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 130 DAY), INTERVAL 482 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 130 DAY), INTERVAL 482 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 130 DAY), INTERVAL 482 MINUTE) + INTERVAL 69 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 130 DAY), INTERVAL 482 MINUTE) + INTERVAL 69 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 130 DAY), INTERVAL 482 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 130 DAY), INTERVAL 482 MINUTE) + INTERVAL 1 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 130 DAY), INTERVAL 482 MINUTE) + INTERVAL 69 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El Wi-Fi se desconecta a cada rato', 'El Wi-Fi se desconecta a cada rato. Reporte de demostración.', 12, 12, 7, 'Edificio C', 1, NULL, 'portal_web', 'alta', 'resuelto', 2, 1, 'Se cambió el canal del access point y se actualizó su firmware.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 130 DAY), INTERVAL 619 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 130 DAY), INTERVAL 619 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 130 DAY), INTERVAL 619 MINUTE) + INTERVAL 36 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 130 DAY), INTERVAL 619 MINUTE) + INTERVAL 36 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 130 DAY), INTERVAL 619 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 130 DAY), INTERVAL 619 MINUTE) + INTERVAL 4 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 130 DAY), INTERVAL 619 MINUTE) + INTERVAL 36 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin red en el laboratorio', 'Sin red en el laboratorio. Reporte de demostración.', 11, 11, 7, 'Edificio C', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se reinició el módulo PoE del switch tras un corte eléctrico.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 124 DAY), INTERVAL 855 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 124 DAY), INTERVAL 855 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 124 DAY), INTERVAL 855 MINUTE) + INTERVAL 47 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 124 DAY), INTERVAL 855 MINUTE) + INTERVAL 47 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 124 DAY), INTERVAL 855 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 124 DAY), INTERVAL 855 MINUTE) + INTERVAL 5 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 124 DAY), INTERVAL 855 MINUTE) + INTERVAL 47 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Necesito instalar un programa', 'Necesito instalar un programa. Reporte de demostración.', 6, 6, 2, 'Edificio B', 3, NULL, 'whatsapp', 'media', 'resuelto', 3, 1, 'Se instaló el software autorizado.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 122 DAY), INTERVAL 628 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 122 DAY), INTERVAL 628 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 122 DAY), INTERVAL 628 MINUTE) + INTERVAL 18 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 122 DAY), INTERVAL 628 MINUTE) + INTERVAL 18 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 6, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 122 DAY), INTERVAL 628 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 122 DAY), INTERVAL 628 MINUTE) + INTERVAL 2 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 122 DAY), INTERVAL 628 MINUTE) + INTERVAL 18 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El monitor parpadea', 'El monitor parpadea. Reporte de demostración.', 10, 10, 6, 'Edificio B', 4, NULL, 'portal_web', 'baja', 'resuelto', 4, 1, 'Se reemplazó el cable de video.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 961 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 961 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 961 MINUTE) + INTERVAL 33 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 961 MINUTE) + INTERVAL 33 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 961 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 961 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 961 MINUTE) + INTERVAL 5 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 961 MINUTE) + INTERVAL 33 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No escanea a la carpeta', 'No escanea a la carpeta. Reporte de demostración.', 13, 13, 8, 'Edificio A', 2, NULL, 'portal_web', 'alta', 'resuelto', 3, 1, 'Se reconfiguró la ruta de escaneo en la red.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 618 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 618 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 618 MINUTE) + INTERVAL 70 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 618 MINUTE) + INTERVAL 70 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 618 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 618 MINUTE) + INTERVAL 2 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 121 DAY), INTERVAL 618 MINUTE) + INTERVAL 70 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 9, 9, 6, 'Edificio B', 4, 4, 'presencial', 'baja', 'resuelto', 4, 1, 'Errores de disco SATA: se hizo respaldo y se dejó un equipo de reemplazo temporal.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 818 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 818 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 818 MINUTE) + INTERVAL 28 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 818 MINUTE) + INTERVAL 28 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 818 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 818 MINUTE) + INTERVAL 5 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 818 MINUTE) + INTERVAL 6 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 818 MINUTE) + INTERVAL 28 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El correo no sincroniza', 'El correo no sincroniza. Reporte de demostración.', 12, 12, 7, 'Edificio C', 3, NULL, 'portal_web', 'media', 'resuelto', 3, 1, 'Se volvió a configurar la cuenta de correo.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 697 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 697 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 697 MINUTE) + INTERVAL 73 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 697 MINUTE) + INTERVAL 73 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 697 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 697 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 120 DAY), INTERVAL 697 MINUTE) + INTERVAL 73 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No escanea a la carpeta', 'No escanea a la carpeta. Reporte de demostración.', 11, 11, 7, 'Edificio C', 2, NULL, 'presencial', 'media', 'resuelto', 3, 1, 'Se reconfiguró la ruta de escaneo en la red.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 117 DAY), INTERVAL 591 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 117 DAY), INTERVAL 591 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 117 DAY), INTERVAL 591 MINUTE) + INTERVAL 57 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 117 DAY), INTERVAL 591 MINUTE) + INTERVAL 57 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 117 DAY), INTERVAL 591 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 117 DAY), INTERVAL 591 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 117 DAY), INTERVAL 591 MINUTE) + INTERVAL 57 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin internet en mi computadora', 'Sin internet en mi computadora. Reporte de demostración.', 13, 13, 8, 'Edificio A', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se reconectó el cable de red al nodo y se renovó la IP.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 117 DAY), INTERVAL 768 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 117 DAY), INTERVAL 768 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 117 DAY), INTERVAL 768 MINUTE) + INTERVAL 71 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 117 DAY), INTERVAL 768 MINUTE) + INTERVAL 71 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 117 DAY), INTERVAL 768 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 117 DAY), INTERVAL 768 MINUTE) + INTERVAL 2 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 117 DAY), INTERVAL 768 MINUTE) + INTERVAL 71 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La impresora no imprime', 'La impresora no imprime. Reporte de demostración.', 5, 5, 2, 'Edificio B', 2, NULL, 'whatsapp', 'media', 'resuelto', 3, 1, 'Se limpió el sensor de papel y se reinició la cola de impresión.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 116 DAY), INTERVAL 659 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 116 DAY), INTERVAL 659 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 116 DAY), INTERVAL 659 MINUTE) + INTERVAL 30 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 116 DAY), INTERVAL 659 MINUTE) + INTERVAL 30 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 5, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 116 DAY), INTERVAL 659 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 116 DAY), INTERVAL 659 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 116 DAY), INTERVAL 659 MINUTE) + INTERVAL 30 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No escanea a la carpeta', 'No escanea a la carpeta. Reporte de demostración.', 9, 9, 6, 'Edificio B', 2, NULL, 'presencial', 'critica', 'resuelto', 3, 1, 'Se reconfiguró la ruta de escaneo en la red.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 114 DAY), INTERVAL 935 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 114 DAY), INTERVAL 935 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 114 DAY), INTERVAL 935 MINUTE) + INTERVAL 48 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 114 DAY), INTERVAL 935 MINUTE) + INTERVAL 48 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 114 DAY), INTERVAL 935 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 114 DAY), INTERVAL 935 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 114 DAY), INTERVAL 935 MINUTE) + INTERVAL 48 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin internet en mi computadora', 'Sin internet en mi computadora. Reporte de demostración.', 8, 8, 5, 'Edificio A', 1, NULL, 'whatsapp', 'critica', 'resuelto', 2, 1, 'Se reconectó el cable de red al nodo y se renovó la IP.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 114 DAY), INTERVAL 1000 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 114 DAY), INTERVAL 1000 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 114 DAY), INTERVAL 1000 MINUTE) + INTERVAL 27 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 114 DAY), INTERVAL 1000 MINUTE) + INTERVAL 27 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 114 DAY), INTERVAL 1000 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 114 DAY), INTERVAL 1000 MINUTE) + INTERVAL 1 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 114 DAY), INTERVAL 1000 MINUTE) + INTERVAL 27 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El Wi-Fi se desconecta a cada rato', 'El Wi-Fi se desconecta a cada rato. Reporte de demostración.', 8, 8, 5, 'Edificio A', 1, NULL, 'portal_web', 'baja', 'resuelto', 2, 1, 'Se cambió el canal del access point y se actualizó su firmware.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 113 DAY), INTERVAL 725 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 113 DAY), INTERVAL 725 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 113 DAY), INTERVAL 725 MINUTE) + INTERVAL 12 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 113 DAY), INTERVAL 725 MINUTE) + INTERVAL 12 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 113 DAY), INTERVAL 725 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 113 DAY), INTERVAL 725 MINUTE) + INTERVAL 2 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 113 DAY), INTERVAL 725 MINUTE) + INTERVAL 12 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El Wi-Fi se desconecta a cada rato', 'El Wi-Fi se desconecta a cada rato. Reporte de demostración.', 13, 13, 8, 'Edificio A', 1, NULL, 'telefono', 'alta', 'resuelto', 2, 1, 'Se cambió el canal del access point y se actualizó su firmware.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 112 DAY), INTERVAL 959 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 112 DAY), INTERVAL 959 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 112 DAY), INTERVAL 959 MINUTE) + INTERVAL 14 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 112 DAY), INTERVAL 959 MINUTE) + INTERVAL 14 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 112 DAY), INTERVAL 959 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 112 DAY), INTERVAL 959 MINUTE) + INTERVAL 3 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 112 DAY), INTERVAL 959 MINUTE) + INTERVAL 14 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin red en el laboratorio', 'Sin red en el laboratorio. Reporte de demostración.', 9, 9, 6, 'Edificio B', 1, NULL, 'portal_web', 'alta', 'resuelto', 2, 1, 'Se reinició el módulo PoE del switch tras un corte eléctrico.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 111 DAY), INTERVAL 1000 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 111 DAY), INTERVAL 1000 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 111 DAY), INTERVAL 1000 MINUTE) + INTERVAL 76 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 111 DAY), INTERVAL 1000 MINUTE) + INTERVAL 76 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 111 DAY), INTERVAL 1000 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 111 DAY), INTERVAL 1000 MINUTE) + INTERVAL 5 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 111 DAY), INTERVAL 1000 MINUTE) + INTERVAL 76 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El correo no sincroniza', 'El correo no sincroniza. Reporte de demostración.', 6, 6, 2, 'Edificio B', 3, NULL, 'portal_web', 'media', 'resuelto', 3, 1, 'Se volvió a configurar la cuenta de correo.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 111 DAY), INTERVAL 794 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 111 DAY), INTERVAL 794 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 111 DAY), INTERVAL 794 MINUTE) + INTERVAL 57 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 111 DAY), INTERVAL 794 MINUTE) + INTERVAL 57 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 6, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 111 DAY), INTERVAL 794 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 111 DAY), INTERVAL 794 MINUTE) + INTERVAL 5 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 111 DAY), INTERVAL 794 MINUTE) + INTERVAL 57 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Atasco en la impresora de biblioteca', 'Atasco en la impresora de biblioteca. Reporte de demostración.', 8, 8, 5, 'Edificio A', 2, 5, 'portal_web', 'media', 'resuelto', 3, 1, 'Atasco de fusor recurrente: se limpió y ajustó el fusor en el taller.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 110 DAY), INTERVAL 864 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 110 DAY), INTERVAL 864 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 110 DAY), INTERVAL 864 MINUTE) + INTERVAL 18 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 110 DAY), INTERVAL 864 MINUTE) + INTERVAL 18 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 110 DAY), INTERVAL 864 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 110 DAY), INTERVAL 864 MINUTE) + INTERVAL 5 HOUR),
(@t, 3, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 110 DAY), INTERVAL 864 MINUTE) + INTERVAL 6 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 110 DAY), INTERVAL 864 MINUTE) + INTERVAL 18 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin internet en mi computadora', 'Sin internet en mi computadora. Reporte de demostración.', 13, 13, 8, 'Edificio A', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se reconectó el cable de red al nodo y se renovó la IP.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 104 DAY), INTERVAL 670 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 104 DAY), INTERVAL 670 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 104 DAY), INTERVAL 670 MINUTE) + INTERVAL 32 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 104 DAY), INTERVAL 670 MINUTE) + INTERVAL 32 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 104 DAY), INTERVAL 670 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 104 DAY), INTERVAL 670 MINUTE) + INTERVAL 5 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 104 DAY), INTERVAL 670 MINUTE) + INTERVAL 32 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No escanea a la carpeta', 'No escanea a la carpeta. Reporte de demostración.', 13, 13, 8, 'Edificio A', 2, NULL, 'portal_web', 'alta', 'resuelto', 3, 1, 'Se reconfiguró la ruta de escaneo en la red.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 103 DAY), INTERVAL 629 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 103 DAY), INTERVAL 629 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 103 DAY), INTERVAL 629 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 103 DAY), INTERVAL 629 MINUTE) + INTERVAL 5 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 103 DAY), INTERVAL 629 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 103 DAY), INTERVAL 629 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 103 DAY), INTERVAL 629 MINUTE) + INTERVAL 5 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El monitor parpadea', 'El monitor parpadea. Reporte de demostración.', 13, 13, 8, 'Edificio A', 4, NULL, 'whatsapp', 'media', 'resuelto', 4, 1, 'Se reemplazó el cable de video.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 102 DAY), INTERVAL 1075 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 102 DAY), INTERVAL 1075 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 102 DAY), INTERVAL 1075 MINUTE) + INTERVAL 38 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 102 DAY), INTERVAL 1075 MINUTE) + INTERVAL 38 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 102 DAY), INTERVAL 1075 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 102 DAY), INTERVAL 1075 MINUTE) + INTERVAL 5 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 102 DAY), INTERVAL 1075 MINUTE) + INTERVAL 6 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 102 DAY), INTERVAL 1075 MINUTE) + INTERVAL 38 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No escanea a la carpeta', 'No escanea a la carpeta. Reporte de demostración.', 11, 11, 7, 'Edificio C', 2, NULL, 'portal_web', 'baja', 'resuelto', 3, 1, 'Se reconfiguró la ruta de escaneo en la red.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 99 DAY), INTERVAL 791 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 99 DAY), INTERVAL 791 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 99 DAY), INTERVAL 791 MINUTE) + INTERVAL 76 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 99 DAY), INTERVAL 791 MINUTE) + INTERVAL 76 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 99 DAY), INTERVAL 791 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 99 DAY), INTERVAL 791 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 99 DAY), INTERVAL 791 MINUTE) + INTERVAL 76 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin internet en mi computadora', 'Sin internet en mi computadora. Reporte de demostración.', 13, 13, 8, 'Edificio A', 1, NULL, 'whatsapp', 'media', 'resuelto', 2, 1, 'Se reconectó el cable de red al nodo y se renovó la IP.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 98 DAY), INTERVAL 584 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 98 DAY), INTERVAL 584 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 98 DAY), INTERVAL 584 MINUTE) + INTERVAL 59 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 98 DAY), INTERVAL 584 MINUTE) + INTERVAL 59 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 98 DAY), INTERVAL 584 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 98 DAY), INTERVAL 584 MINUTE) + INTERVAL 4 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 98 DAY), INTERVAL 584 MINUTE) + INTERVAL 59 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin red en el laboratorio 2', 'Sin red en el laboratorio 2. Reporte de demostración.', 12, 12, 7, 'Edificio C', 1, 6, 'whatsapp', 'media', 'resuelto', 2, 1, 'Se reinició el módulo PoE del switch tras un corte eléctrico.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 95 DAY), INTERVAL 587 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 95 DAY), INTERVAL 587 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 95 DAY), INTERVAL 587 MINUTE) + INTERVAL 9 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 95 DAY), INTERVAL 587 MINUTE) + INTERVAL 9 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 95 DAY), INTERVAL 587 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 95 DAY), INTERVAL 587 MINUTE) + INTERVAL 5 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 95 DAY), INTERVAL 587 MINUTE) + INTERVAL 9 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin red en el laboratorio', 'Sin red en el laboratorio. Reporte de demostración.', 12, 12, 7, 'Edificio C', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se reinició el módulo PoE del switch tras un corte eléctrico.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 95 DAY), INTERVAL 679 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 95 DAY), INTERVAL 679 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 95 DAY), INTERVAL 679 MINUTE) + INTERVAL 29 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 95 DAY), INTERVAL 679 MINUTE) + INTERVAL 29 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 95 DAY), INTERVAL 679 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 95 DAY), INTERVAL 679 MINUTE) + INTERVAL 5 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 95 DAY), INTERVAL 679 MINUTE) + INTERVAL 29 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin red en el laboratorio', 'Sin red en el laboratorio. Reporte de demostración.', 9, 9, 6, 'Edificio B', 1, NULL, 'whatsapp', 'media', 'resuelto', 2, 1, 'Se reinició el módulo PoE del switch tras un corte eléctrico.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 94 DAY), INTERVAL 838 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 94 DAY), INTERVAL 838 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 94 DAY), INTERVAL 838 MINUTE) + INTERVAL 62 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 94 DAY), INTERVAL 838 MINUTE) + INTERVAL 62 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 94 DAY), INTERVAL 838 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 94 DAY), INTERVAL 838 MINUTE) + INTERVAL 2 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 94 DAY), INTERVAL 838 MINUTE) + INTERVAL 62 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No escanea a la carpeta', 'No escanea a la carpeta. Reporte de demostración.', 14, 14, 3, 'Edificio C', 2, NULL, 'portal_web', 'baja', 'resuelto', 3, 1, 'Se reconfiguró la ruta de escaneo en la red.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 94 DAY), INTERVAL 638 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 94 DAY), INTERVAL 638 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 94 DAY), INTERVAL 638 MINUTE) + INTERVAL 68 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 94 DAY), INTERVAL 638 MINUTE) + INTERVAL 68 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 14, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 94 DAY), INTERVAL 638 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 94 DAY), INTERVAL 638 MINUTE) + INTERVAL 5 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 94 DAY), INTERVAL 638 MINUTE) + INTERVAL 68 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El monitor parpadea', 'El monitor parpadea. Reporte de demostración.', 10, 10, 6, 'Edificio B', 4, NULL, 'portal_web', 'media', 'resuelto', 4, 1, 'Se reemplazó el cable de video.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 93 DAY), INTERVAL 626 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 93 DAY), INTERVAL 626 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 93 DAY), INTERVAL 626 MINUTE) + INTERVAL 7 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 93 DAY), INTERVAL 626 MINUTE) + INTERVAL 7 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 93 DAY), INTERVAL 626 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 93 DAY), INTERVAL 626 MINUTE) + INTERVAL 3 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 93 DAY), INTERVAL 626 MINUTE) + INTERVAL 7 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Atasco de papel constante', 'Atasco de papel constante. Reporte de demostración.', 8, 8, 5, 'Edificio A', 2, NULL, 'whatsapp', 'baja', 'resuelto', 3, 1, 'Se cambiaron los rodillos de arrastre.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 93 DAY), INTERVAL 880 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 93 DAY), INTERVAL 880 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 93 DAY), INTERVAL 880 MINUTE) + INTERVAL 59 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 93 DAY), INTERVAL 880 MINUTE) + INTERVAL 59 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 93 DAY), INTERVAL 880 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 93 DAY), INTERVAL 880 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 93 DAY), INTERVAL 880 MINUTE) + INTERVAL 59 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Necesito instalar un programa', 'Necesito instalar un programa. Reporte de demostración.', 13, 13, 8, 'Edificio A', 3, NULL, 'presencial', 'media', 'resuelto', 3, 1, 'Se instaló el software autorizado.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 92 DAY), INTERVAL 951 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 92 DAY), INTERVAL 951 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 92 DAY), INTERVAL 951 MINUTE) + INTERVAL 52 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 92 DAY), INTERVAL 951 MINUTE) + INTERVAL 52 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 92 DAY), INTERVAL 951 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 92 DAY), INTERVAL 951 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 92 DAY), INTERVAL 951 MINUTE) + INTERVAL 52 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 14, 14, 3, 'Edificio C', 4, NULL, 'portal_web', 'alta', 'resuelto', 4, 1, 'Se cambió el disco por un SSD y se reinstaló el sistema.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 736 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 736 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 736 MINUTE) + INTERVAL 58 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 736 MINUTE) + INTERVAL 58 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 14, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 736 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 736 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 736 MINUTE) + INTERVAL 5 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 736 MINUTE) + INTERVAL 58 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora se reinicia sola', 'La computadora se reinicia sola. Reporte de demostración.', 15, 15, 2, 'Edificio B', 4, NULL, 'portal_web', 'critica', 'resuelto', 4, 1, 'Se limpió el ventilador y se cambió la pasta térmica.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 579 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 579 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 579 MINUTE) + INTERVAL 10 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 579 MINUTE) + INTERVAL 10 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 15, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 579 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 579 MINUTE) + INTERVAL 5 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 579 MINUTE) + INTERVAL 10 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Atasco de papel constante', 'Atasco de papel constante. Reporte de demostración.', 13, 13, 8, 'Edificio A', 2, NULL, 'whatsapp', 'media', 'resuelto', 3, 1, 'Se cambiaron los rodillos de arrastre.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 854 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 854 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 854 MINUTE) + INTERVAL 26 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 854 MINUTE) + INTERVAL 26 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 854 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 854 MINUTE) + INTERVAL 3 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 854 MINUTE) + INTERVAL 26 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 14, 14, 3, 'Edificio C', 4, NULL, 'portal_web', 'media', 'resuelto', 4, 1, 'Se cambió el disco por un SSD y se reinstaló el sistema.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 1041 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 1041 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 1041 MINUTE) + INTERVAL 57 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 1041 MINUTE) + INTERVAL 57 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 14, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 1041 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 1041 MINUTE) + INTERVAL 5 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 91 DAY), INTERVAL 1041 MINUTE) + INTERVAL 57 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 10, 10, 6, 'Edificio B', 4, 4, 'portal_web', 'media', 'resuelto', 4, 1, 'Errores de disco SATA: se hizo respaldo y se dejó un equipo de reemplazo temporal.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 88 DAY), INTERVAL 742 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 88 DAY), INTERVAL 742 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 88 DAY), INTERVAL 742 MINUTE) + INTERVAL 37 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 88 DAY), INTERVAL 742 MINUTE) + INTERVAL 37 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 88 DAY), INTERVAL 742 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 88 DAY), INTERVAL 742 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 88 DAY), INTERVAL 742 MINUTE) + INTERVAL 5 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 88 DAY), INTERVAL 742 MINUTE) + INTERVAL 37 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Imprime manchado', 'Imprime manchado. Reporte de demostración.', 13, 13, 8, 'Edificio A', 2, NULL, 'portal_web', 'media', 'resuelto', 3, 1, 'Se reemplazó el tóner y se limpió el fusor.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 87 DAY), INTERVAL 730 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 87 DAY), INTERVAL 730 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 87 DAY), INTERVAL 730 MINUTE) + INTERVAL 22 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 87 DAY), INTERVAL 730 MINUTE) + INTERVAL 22 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 87 DAY), INTERVAL 730 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 87 DAY), INTERVAL 730 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 87 DAY), INTERVAL 730 MINUTE) + INTERVAL 22 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin internet en mi computadora', 'Sin internet en mi computadora. Reporte de demostración.', 10, 10, 6, 'Edificio B', 1, NULL, 'whatsapp', 'media', 'resuelto', 2, 1, 'Se reconectó el cable de red al nodo y se renovó la IP.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 84 DAY), INTERVAL 519 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 84 DAY), INTERVAL 519 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 84 DAY), INTERVAL 519 MINUTE) + INTERVAL 9 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 84 DAY), INTERVAL 519 MINUTE) + INTERVAL 9 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 84 DAY), INTERVAL 519 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 84 DAY), INTERVAL 519 MINUTE) + INTERVAL 3 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 84 DAY), INTERVAL 519 MINUTE) + INTERVAL 9 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Necesito instalar un programa', 'Necesito instalar un programa. Reporte de demostración.', 6, 6, 2, 'Edificio B', 3, NULL, 'presencial', 'media', 'resuelto', 3, 1, 'Se instaló el software autorizado.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 773 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 773 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 773 MINUTE) + INTERVAL 34 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 773 MINUTE) + INTERVAL 34 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 6, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 773 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 773 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 773 MINUTE) + INTERVAL 34 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora se reinicia sola', 'La computadora se reinicia sola. Reporte de demostración.', 10, 10, 6, 'Edificio B', 4, NULL, 'whatsapp', 'media', 'resuelto', 4, 1, 'Se limpió el ventilador y se cambió la pasta térmica.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 1052 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 1052 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 1052 MINUTE) + INTERVAL 49 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 1052 MINUTE) + INTERVAL 49 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 1052 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 1052 MINUTE) + INTERVAL 3 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 1052 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 83 DAY), INTERVAL 1052 MINUTE) + INTERVAL 49 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Atasco de papel constante', 'Atasco de papel constante. Reporte de demostración.', 8, 8, 5, 'Edificio A', 2, NULL, 'whatsapp', 'alta', 'resuelto', 3, 1, 'Se cambiaron los rodillos de arrastre.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 873 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 873 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 873 MINUTE) + INTERVAL 55 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 873 MINUTE) + INTERVAL 55 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 873 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 873 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 873 MINUTE) + INTERVAL 55 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora no enciende', 'La computadora no enciende. Reporte de demostración.', 9, 9, 6, 'Edificio B', 4, NULL, 'telefono', 'alta', 'resuelto', 4, 1, 'Se cambió la fuente de poder.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 997 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 997 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 997 MINUTE) + INTERVAL 51 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 997 MINUTE) + INTERVAL 51 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 997 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 997 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 997 MINUTE) + INTERVAL 5 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 76 DAY), INTERVAL 997 MINUTE) + INTERVAL 51 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Atasco en la impresora de biblioteca', 'Atasco en la impresora de biblioteca. Reporte de demostración.', 8, 8, 5, 'Edificio A', 2, 5, 'portal_web', 'media', 'resuelto', 3, 1, 'Atasco de fusor recurrente: se limpió y ajustó el fusor en el taller.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 75 DAY), INTERVAL 555 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 75 DAY), INTERVAL 555 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 75 DAY), INTERVAL 555 MINUTE) + INTERVAL 26 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 75 DAY), INTERVAL 555 MINUTE) + INTERVAL 26 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 75 DAY), INTERVAL 555 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 75 DAY), INTERVAL 555 MINUTE) + INTERVAL 2 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 75 DAY), INTERVAL 555 MINUTE) + INTERVAL 26 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La impresora no imprime', 'La impresora no imprime. Reporte de demostración.', 15, 15, 2, 'Edificio B', 2, NULL, 'portal_web', 'baja', 'resuelto', 3, 1, 'Se limpió el sensor de papel y se reinició la cola de impresión.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 75 DAY), INTERVAL 872 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 75 DAY), INTERVAL 872 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 75 DAY), INTERVAL 872 MINUTE) + INTERVAL 51 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 75 DAY), INTERVAL 872 MINUTE) + INTERVAL 51 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 15, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 75 DAY), INTERVAL 872 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 75 DAY), INTERVAL 872 MINUTE) + INTERVAL 2 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 75 DAY), INTERVAL 872 MINUTE) + INTERVAL 51 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No abre ninguna página', 'No abre ninguna página. Reporte de demostración.', 11, 11, 7, 'Edificio C', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se corrigió el DNS del equipo y se limpió la caché del navegador.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 72 DAY), INTERVAL 553 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 72 DAY), INTERVAL 553 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 72 DAY), INTERVAL 553 MINUTE) + INTERVAL 21 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 72 DAY), INTERVAL 553 MINUTE) + INTERVAL 21 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 72 DAY), INTERVAL 553 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 72 DAY), INTERVAL 553 MINUTE) + INTERVAL 4 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 72 DAY), INTERVAL 553 MINUTE) + INTERVAL 21 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin internet en mi computadora', 'Sin internet en mi computadora. Reporte de demostración.', 6, 6, 2, 'Edificio B', 1, NULL, 'portal_web', 'baja', 'resuelto', 2, 1, 'Se reconectó el cable de red al nodo y se renovó la IP.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 566 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 566 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 566 MINUTE) + INTERVAL 45 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 566 MINUTE) + INTERVAL 45 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 6, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 566 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 566 MINUTE) + INTERVAL 2 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 566 MINUTE) + INTERVAL 45 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El Wi-Fi se desconecta a cada rato', 'El Wi-Fi se desconecta a cada rato. Reporte de demostración.', 8, 8, 5, 'Edificio A', 1, NULL, 'whatsapp', 'baja', 'resuelto', 2, 1, 'Se cambió el canal del access point y se actualizó su firmware.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 822 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 822 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 822 MINUTE) + INTERVAL 62 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 822 MINUTE) + INTERVAL 62 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 822 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 822 MINUTE) + INTERVAL 2 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 822 MINUTE) + INTERVAL 62 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Imprime manchado', 'Imprime manchado. Reporte de demostración.', 9, 9, 6, 'Edificio B', 2, NULL, 'portal_web', 'baja', 'resuelto', 3, 1, 'Se reemplazó el tóner y se limpió el fusor.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 715 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 715 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 715 MINUTE) + INTERVAL 69 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 715 MINUTE) + INTERVAL 69 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 715 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 715 MINUTE) + INTERVAL 5 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 71 DAY), INTERVAL 715 MINUTE) + INTERVAL 69 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El proyector del aula 12 no da imagen', 'El proyector del aula 12 no da imagen. Reporte de demostración.', 11, 11, 7, 'Edificio C', 4, 8, 'portal_web', 'alta', 'resuelto', 4, 1, 'Se limpió el filtro y se cambió la lámpara.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 70 DAY), INTERVAL 795 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 70 DAY), INTERVAL 795 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 70 DAY), INTERVAL 795 MINUTE) + INTERVAL 60 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 70 DAY), INTERVAL 795 MINUTE) + INTERVAL 60 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 70 DAY), INTERVAL 795 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 70 DAY), INTERVAL 795 MINUTE) + INTERVAL 2 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 70 DAY), INTERVAL 795 MINUTE) + INTERVAL 3 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 70 DAY), INTERVAL 795 MINUTE) + INTERVAL 60 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 14, 14, 3, 'Edificio C', 4, NULL, 'portal_web', 'media', 'resuelto', 4, 1, 'Se cambió el disco por un SSD y se reinstaló el sistema.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 69 DAY), INTERVAL 1010 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 69 DAY), INTERVAL 1010 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 69 DAY), INTERVAL 1010 MINUTE) + INTERVAL 22 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 69 DAY), INTERVAL 1010 MINUTE) + INTERVAL 22 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 14, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 69 DAY), INTERVAL 1010 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 69 DAY), INTERVAL 1010 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 69 DAY), INTERVAL 1010 MINUTE) + INTERVAL 22 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No abre ninguna página', 'No abre ninguna página. Reporte de demostración.', 12, 12, 7, 'Edificio C', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se corrigió el DNS del equipo y se limpió la caché del navegador.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 69 DAY), INTERVAL 568 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 69 DAY), INTERVAL 568 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 69 DAY), INTERVAL 568 MINUTE) + INTERVAL 13 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 69 DAY), INTERVAL 568 MINUTE) + INTERVAL 13 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 69 DAY), INTERVAL 568 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 69 DAY), INTERVAL 568 MINUTE) + INTERVAL 4 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 69 DAY), INTERVAL 568 MINUTE) + INTERVAL 13 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin red en el laboratorio', 'Sin red en el laboratorio. Reporte de demostración.', 11, 11, 7, 'Edificio C', 1, NULL, 'whatsapp', 'media', 'resuelto', 2, 1, 'Se reinició el módulo PoE del switch tras un corte eléctrico.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 65 DAY), INTERVAL 506 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 65 DAY), INTERVAL 506 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 65 DAY), INTERVAL 506 MINUTE) + INTERVAL 58 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 65 DAY), INTERVAL 506 MINUTE) + INTERVAL 58 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 65 DAY), INTERVAL 506 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 65 DAY), INTERVAL 506 MINUTE) + INTERVAL 2 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 65 DAY), INTERVAL 506 MINUTE) + INTERVAL 58 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora no enciende', 'La computadora no enciende. Reporte de demostración.', 14, 14, 3, 'Edificio C', 4, 3, 'portal_web', 'baja', 'resuelto', 4, 1, 'Se cambió la fuente de poder.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 64 DAY), INTERVAL 846 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 64 DAY), INTERVAL 846 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 64 DAY), INTERVAL 846 MINUTE) + INTERVAL 26 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 64 DAY), INTERVAL 846 MINUTE) + INTERVAL 26 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 14, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 64 DAY), INTERVAL 846 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 64 DAY), INTERVAL 846 MINUTE) + INTERVAL 3 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 64 DAY), INTERVAL 846 MINUTE) + INTERVAL 26 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin internet en mi computadora', 'Sin internet en mi computadora. Reporte de demostración.', 10, 10, 6, 'Edificio B', 1, NULL, 'whatsapp', 'media', 'resuelto', 2, 1, 'Se reconectó el cable de red al nodo y se renovó la IP.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 769 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 769 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 769 MINUTE) + INTERVAL 19 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 769 MINUTE) + INTERVAL 19 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 769 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 769 MINUTE) + INTERVAL 4 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 769 MINUTE) + INTERVAL 19 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El Wi-Fi se desconecta a cada rato', 'El Wi-Fi se desconecta a cada rato. Reporte de demostración.', 11, 11, 7, 'Edificio C', 1, NULL, 'portal_web', 'alta', 'resuelto', 2, 1, 'Se cambió el canal del access point y se actualizó su firmware.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 896 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 896 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 896 MINUTE) + INTERVAL 36 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 896 MINUTE) + INTERVAL 36 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 896 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 896 MINUTE) + INTERVAL 1 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 896 MINUTE) + INTERVAL 36 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora se reinicia sola', 'La computadora se reinicia sola. Reporte de demostración.', 13, 13, 8, 'Edificio A', 4, NULL, 'portal_web', 'media', 'resuelto', 4, 1, 'Se limpió el ventilador y se cambió la pasta térmica.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 707 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 707 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 707 MINUTE) + INTERVAL 74 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 707 MINUTE) + INTERVAL 74 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 707 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 707 MINUTE) + INTERVAL 5 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 63 DAY), INTERVAL 707 MINUTE) + INTERVAL 74 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 9, 9, 6, 'Edificio B', 4, 4, 'portal_web', 'media', 'resuelto', 4, 1, 'Errores de disco SATA: se hizo respaldo y se dejó un equipo de reemplazo temporal.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 999 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 999 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 999 MINUTE) + INTERVAL 72 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 999 MINUTE) + INTERVAL 72 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 999 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 999 MINUTE) + INTERVAL 3 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 999 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 999 MINUTE) + INTERVAL 72 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No abre ninguna página', 'No abre ninguna página. Reporte de demostración.', 5, 5, 2, 'Edificio B', 1, NULL, 'portal_web', 'alta', 'resuelto', 2, 1, 'Se corrigió el DNS del equipo y se limpió la caché del navegador.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 705 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 705 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 705 MINUTE) + INTERVAL 63 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 705 MINUTE) + INTERVAL 63 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 5, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 705 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 705 MINUTE) + INTERVAL 5 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 705 MINUTE) + INTERVAL 63 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El correo no sincroniza', 'El correo no sincroniza. Reporte de demostración.', 13, 13, 8, 'Edificio A', 3, NULL, 'portal_web', 'baja', 'resuelto', 3, 1, 'Se volvió a configurar la cuenta de correo.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 739 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 739 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 739 MINUTE) + INTERVAL 34 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 739 MINUTE) + INTERVAL 34 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 739 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 739 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 60 DAY), INTERVAL 739 MINUTE) + INTERVAL 34 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin internet en mi computadora', 'Sin internet en mi computadora. Reporte de demostración.', 10, 10, 6, 'Edificio B', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se reconectó el cable de red al nodo y se renovó la IP.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 59 DAY), INTERVAL 826 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 59 DAY), INTERVAL 826 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 59 DAY), INTERVAL 826 MINUTE) + INTERVAL 46 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 59 DAY), INTERVAL 826 MINUTE) + INTERVAL 46 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 59 DAY), INTERVAL 826 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 59 DAY), INTERVAL 826 MINUTE) + INTERVAL 1 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 59 DAY), INTERVAL 826 MINUTE) + INTERVAL 46 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El monitor parpadea', 'El monitor parpadea. Reporte de demostración.', 10, 10, 6, 'Edificio B', 4, NULL, 'telefono', 'critica', 'resuelto', 4, 1, 'Se reemplazó el cable de video.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 56 DAY), INTERVAL 1044 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 56 DAY), INTERVAL 1044 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 56 DAY), INTERVAL 1044 MINUTE) + INTERVAL 50 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 56 DAY), INTERVAL 1044 MINUTE) + INTERVAL 50 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 56 DAY), INTERVAL 1044 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 56 DAY), INTERVAL 1044 MINUTE) + INTERVAL 1 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 56 DAY), INTERVAL 1044 MINUTE) + INTERVAL 50 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No abre ninguna página', 'No abre ninguna página. Reporte de demostración.', 10, 10, 6, 'Edificio B', 1, NULL, 'portal_web', 'alta', 'resuelto', 2, 1, 'Se corrigió el DNS del equipo y se limpió la caché del navegador.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 53 DAY), INTERVAL 1040 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 53 DAY), INTERVAL 1040 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 53 DAY), INTERVAL 1040 MINUTE) + INTERVAL 55 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 53 DAY), INTERVAL 1040 MINUTE) + INTERVAL 55 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 53 DAY), INTERVAL 1040 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 53 DAY), INTERVAL 1040 MINUTE) + INTERVAL 5 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 53 DAY), INTERVAL 1040 MINUTE) + INTERVAL 55 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Necesito instalar un programa', 'Necesito instalar un programa. Reporte de demostración.', 12, 12, 7, 'Edificio C', 3, NULL, 'portal_web', 'media', 'resuelto', 3, 1, 'Se instaló el software autorizado.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 51 DAY), INTERVAL 830 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 51 DAY), INTERVAL 830 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 51 DAY), INTERVAL 830 MINUTE) + INTERVAL 66 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 51 DAY), INTERVAL 830 MINUTE) + INTERVAL 66 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 51 DAY), INTERVAL 830 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 51 DAY), INTERVAL 830 MINUTE) + INTERVAL 3 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 51 DAY), INTERVAL 830 MINUTE) + INTERVAL 66 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El Wi-Fi se desconecta a cada rato', 'El Wi-Fi se desconecta a cada rato. Reporte de demostración.', 11, 11, 7, 'Edificio C', 1, NULL, 'presencial', 'alta', 'resuelto', 2, 1, 'Se cambió el canal del access point y se actualizó su firmware.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 51 DAY), INTERVAL 1021 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 51 DAY), INTERVAL 1021 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 51 DAY), INTERVAL 1021 MINUTE) + INTERVAL 74 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 51 DAY), INTERVAL 1021 MINUTE) + INTERVAL 74 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 51 DAY), INTERVAL 1021 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 51 DAY), INTERVAL 1021 MINUTE) + INTERVAL 3 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 51 DAY), INTERVAL 1021 MINUTE) + INTERVAL 74 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El correo no sincroniza', 'El correo no sincroniza. Reporte de demostración.', 15, 15, 2, 'Edificio B', 3, NULL, 'portal_web', 'alta', 'resuelto', 3, 1, 'Se volvió a configurar la cuenta de correo.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 807 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 807 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 807 MINUTE) + INTERVAL 54 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 807 MINUTE) + INTERVAL 54 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 15, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 807 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 807 MINUTE) + INTERVAL 3 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 807 MINUTE) + INTERVAL 54 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Imprime manchado', 'Imprime manchado. Reporte de demostración.', 13, 13, 8, 'Edificio A', 2, NULL, 'portal_web', 'baja', 'resuelto', 3, 1, 'Se reemplazó el tóner y se limpió el fusor.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 493 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 493 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 493 MINUTE) + INTERVAL 11 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 493 MINUTE) + INTERVAL 11 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 493 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 493 MINUTE) + INTERVAL 2 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 493 MINUTE) + INTERVAL 11 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Atasco de papel constante', 'Atasco de papel constante. Reporte de demostración.', 12, 12, 7, 'Edificio C', 2, NULL, 'whatsapp', 'media', 'resuelto', 3, 1, 'Se cambiaron los rodillos de arrastre.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 1054 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 1054 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 1054 MINUTE) + INTERVAL 19 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 1054 MINUTE) + INTERVAL 19 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 1054 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 1054 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 49 DAY), INTERVAL 1054 MINUTE) + INTERVAL 19 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin red en el laboratorio', 'Sin red en el laboratorio. Reporte de demostración.', 6, 6, 2, 'Edificio B', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se reinició el módulo PoE del switch tras un corte eléctrico.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 48 DAY), INTERVAL 1023 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 48 DAY), INTERVAL 1023 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 48 DAY), INTERVAL 1023 MINUTE) + INTERVAL 21 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 48 DAY), INTERVAL 1023 MINUTE) + INTERVAL 21 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 6, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 48 DAY), INTERVAL 1023 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 48 DAY), INTERVAL 1023 MINUTE) + INTERVAL 3 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 48 DAY), INTERVAL 1023 MINUTE) + INTERVAL 21 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Atasco de papel constante', 'Atasco de papel constante. Reporte de demostración.', 15, 15, 2, 'Edificio B', 2, NULL, 'presencial', 'alta', 'resuelto', 3, 1, 'Se cambiaron los rodillos de arrastre.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 47 DAY), INTERVAL 598 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 47 DAY), INTERVAL 598 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 47 DAY), INTERVAL 598 MINUTE) + INTERVAL 12 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 47 DAY), INTERVAL 598 MINUTE) + INTERVAL 12 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 15, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 47 DAY), INTERVAL 598 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 47 DAY), INTERVAL 598 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 47 DAY), INTERVAL 598 MINUTE) + INTERVAL 12 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No escanea a la carpeta', 'No escanea a la carpeta. Reporte de demostración.', 10, 10, 6, 'Edificio B', 2, NULL, 'whatsapp', 'alta', 'resuelto', 3, 1, 'Se reconfiguró la ruta de escaneo en la red.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 47 DAY), INTERVAL 488 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 47 DAY), INTERVAL 488 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 47 DAY), INTERVAL 488 MINUTE) + INTERVAL 9 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 47 DAY), INTERVAL 488 MINUTE) + INTERVAL 9 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 47 DAY), INTERVAL 488 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 47 DAY), INTERVAL 488 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 47 DAY), INTERVAL 488 MINUTE) + INTERVAL 9 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin red en el laboratorio', 'Sin red en el laboratorio. Reporte de demostración.', 8, 8, 5, 'Edificio A', 1, NULL, 'telefono', 'media', 'resuelto', 2, 1, 'Se reinició el módulo PoE del switch tras un corte eléctrico.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 45 DAY), INTERVAL 815 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 45 DAY), INTERVAL 815 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 45 DAY), INTERVAL 815 MINUTE) + INTERVAL 30 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 45 DAY), INTERVAL 815 MINUTE) + INTERVAL 30 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 45 DAY), INTERVAL 815 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 45 DAY), INTERVAL 815 MINUTE) + INTERVAL 4 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 45 DAY), INTERVAL 815 MINUTE) + INTERVAL 30 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El Wi-Fi se desconecta a cada rato', 'El Wi-Fi se desconecta a cada rato. Reporte de demostración.', 11, 11, 7, 'Edificio C', 1, NULL, 'whatsapp', 'alta', 'resuelto', 2, 1, 'Se cambió el canal del access point y se actualizó su firmware.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 44 DAY), INTERVAL 760 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 44 DAY), INTERVAL 760 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 44 DAY), INTERVAL 760 MINUTE) + INTERVAL 28 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 44 DAY), INTERVAL 760 MINUTE) + INTERVAL 28 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 44 DAY), INTERVAL 760 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 44 DAY), INTERVAL 760 MINUTE) + INTERVAL 5 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 44 DAY), INTERVAL 760 MINUTE) + INTERVAL 28 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin internet en mi computadora', 'Sin internet en mi computadora. Reporte de demostración.', 9, 9, 6, 'Edificio B', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se reconectó el cable de red al nodo y se renovó la IP.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 43 DAY), INTERVAL 936 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 43 DAY), INTERVAL 936 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 43 DAY), INTERVAL 936 MINUTE) + INTERVAL 67 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 43 DAY), INTERVAL 936 MINUTE) + INTERVAL 67 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 43 DAY), INTERVAL 936 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 43 DAY), INTERVAL 936 MINUTE) + INTERVAL 4 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 43 DAY), INTERVAL 936 MINUTE) + INTERVAL 67 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Imprime manchado', 'Imprime manchado. Reporte de demostración.', 9, 9, 6, 'Edificio B', 2, NULL, 'portal_web', 'media', 'resuelto', 3, 1, 'Se reemplazó el tóner y se limpió el fusor.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 43 DAY), INTERVAL 769 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 43 DAY), INTERVAL 769 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 43 DAY), INTERVAL 769 MINUTE) + INTERVAL 19 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 43 DAY), INTERVAL 769 MINUTE) + INTERVAL 19 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 43 DAY), INTERVAL 769 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 43 DAY), INTERVAL 769 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 43 DAY), INTERVAL 769 MINUTE) + INTERVAL 19 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Atasco en la impresora de biblioteca', 'Atasco en la impresora de biblioteca. Reporte de demostración.', 8, 8, 5, 'Edificio A', 2, 5, 'portal_web', 'alta', 'resuelto', 3, 1, 'Atasco de fusor recurrente: se limpió y ajustó el fusor en el taller.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 999 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 999 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 999 MINUTE) + INTERVAL 30 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 999 MINUTE) + INTERVAL 30 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 999 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 999 MINUTE) + INTERVAL 2 HOUR),
(@t, 3, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 999 MINUTE) + INTERVAL 3 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 999 MINUTE) + INTERVAL 30 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora se reinicia sola', 'La computadora se reinicia sola. Reporte de demostración.', 12, 12, 7, 'Edificio C', 4, NULL, 'portal_web', 'baja', 'resuelto', 4, 1, 'Se limpió el ventilador y se cambió la pasta térmica.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 536 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 536 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 536 MINUTE) + INTERVAL 27 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 536 MINUTE) + INTERVAL 27 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 536 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 536 MINUTE) + INTERVAL 1 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 536 MINUTE) + INTERVAL 27 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Atasco de papel constante', 'Atasco de papel constante. Reporte de demostración.', 14, 14, 3, 'Edificio C', 2, NULL, 'whatsapp', 'baja', 'resuelto', 3, 1, 'Se cambiaron los rodillos de arrastre.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 594 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 594 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 594 MINUTE) + INTERVAL 49 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 594 MINUTE) + INTERVAL 49 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 14, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 594 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 594 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 40 DAY), INTERVAL 594 MINUTE) + INTERVAL 49 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La impresora no imprime', 'La impresora no imprime. Reporte de demostración.', 11, 11, 7, 'Edificio C', 2, NULL, 'portal_web', 'media', 'resuelto', 3, 1, 'Se limpió el sensor de papel y se reinició la cola de impresión.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 39 DAY), INTERVAL 681 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 39 DAY), INTERVAL 681 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 39 DAY), INTERVAL 681 MINUTE) + INTERVAL 16 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 39 DAY), INTERVAL 681 MINUTE) + INTERVAL 16 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 39 DAY), INTERVAL 681 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 39 DAY), INTERVAL 681 MINUTE) + INTERVAL 3 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 39 DAY), INTERVAL 681 MINUTE) + INTERVAL 16 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin red en el laboratorio', 'Sin red en el laboratorio. Reporte de demostración.', 6, 6, 2, 'Edificio B', 1, NULL, 'whatsapp', 'alta', 'resuelto', 2, 1, 'Se reinició el módulo PoE del switch tras un corte eléctrico.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 39 DAY), INTERVAL 584 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 39 DAY), INTERVAL 584 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 39 DAY), INTERVAL 584 MINUTE) + INTERVAL 63 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 39 DAY), INTERVAL 584 MINUTE) + INTERVAL 63 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 6, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 39 DAY), INTERVAL 584 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 39 DAY), INTERVAL 584 MINUTE) + INTERVAL 2 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 39 DAY), INTERVAL 584 MINUTE) + INTERVAL 63 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 15, 15, 2, 'Edificio B', 4, NULL, 'portal_web', 'baja', 'resuelto', 4, 1, 'Se cambió el disco por un SSD y se reinstaló el sistema.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 38 DAY), INTERVAL 609 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 38 DAY), INTERVAL 609 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 38 DAY), INTERVAL 609 MINUTE) + INTERVAL 74 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 38 DAY), INTERVAL 609 MINUTE) + INTERVAL 74 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 15, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 38 DAY), INTERVAL 609 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 38 DAY), INTERVAL 609 MINUTE) + INTERVAL 2 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 38 DAY), INTERVAL 609 MINUTE) + INTERVAL 74 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No escanea a la carpeta', 'No escanea a la carpeta. Reporte de demostración.', 14, 14, 3, 'Edificio C', 2, NULL, 'portal_web', 'alta', 'resuelto', 3, 1, 'Se reconfiguró la ruta de escaneo en la red.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 1061 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 1061 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 1061 MINUTE) + INTERVAL 52 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 1061 MINUTE) + INTERVAL 52 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 14, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 1061 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 1061 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 1061 MINUTE) + INTERVAL 52 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 12, 12, 7, 'Edificio C', 4, NULL, 'whatsapp', 'media', 'resuelto', 4, 1, 'Se cambió el disco por un SSD y se reinstaló el sistema.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 904 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 904 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 904 MINUTE) + INTERVAL 24 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 904 MINUTE) + INTERVAL 24 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 904 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 904 MINUTE) + INTERVAL 5 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 904 MINUTE) + INTERVAL 6 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 37 DAY), INTERVAL 904 MINUTE) + INTERVAL 24 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 9, 9, 6, 'Edificio B', 4, 4, 'portal_web', 'critica', 'resuelto', 4, 1, 'Errores de disco SATA: se hizo respaldo y se dejó un equipo de reemplazo temporal.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 982 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 982 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 982 MINUTE) + INTERVAL 39 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 982 MINUTE) + INTERVAL 39 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 982 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 982 MINUTE) + INTERVAL 2 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 982 MINUTE) + INTERVAL 3 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 982 MINUTE) + INTERVAL 39 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora no enciende', 'La computadora no enciende. Reporte de demostración.', 5, 5, 2, 'Edificio B', 4, NULL, 'telefono', 'critica', 'resuelto', 4, 1, 'Se cambió la fuente de poder.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 617 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 617 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 617 MINUTE) + INTERVAL 56 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 617 MINUTE) + INTERVAL 56 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 5, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 617 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 617 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 35 DAY), INTERVAL 617 MINUTE) + INTERVAL 56 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No abre ninguna página', 'No abre ninguna página. Reporte de demostración.', 9, 9, 6, 'Edificio B', 1, NULL, 'presencial', 'alta', 'resuelto', 2, 1, 'Se corrigió el DNS del equipo y se limpió la caché del navegador.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 33 DAY), INTERVAL 679 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 33 DAY), INTERVAL 679 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 33 DAY), INTERVAL 679 MINUTE) + INTERVAL 36 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 33 DAY), INTERVAL 679 MINUTE) + INTERVAL 36 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 33 DAY), INTERVAL 679 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 33 DAY), INTERVAL 679 MINUTE) + INTERVAL 1 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 33 DAY), INTERVAL 679 MINUTE) + INTERVAL 36 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No abre ninguna página', 'No abre ninguna página. Reporte de demostración.', 13, 13, 8, 'Edificio A', 1, NULL, 'portal_web', 'critica', 'resuelto', 2, 1, 'Se corrigió el DNS del equipo y se limpió la caché del navegador.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 33 DAY), INTERVAL 920 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 33 DAY), INTERVAL 920 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 33 DAY), INTERVAL 920 MINUTE) + INTERVAL 43 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 33 DAY), INTERVAL 920 MINUTE) + INTERVAL 43 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 33 DAY), INTERVAL 920 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 33 DAY), INTERVAL 920 MINUTE) + INTERVAL 3 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 33 DAY), INTERVAL 920 MINUTE) + INTERVAL 43 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 14, 14, 3, 'Edificio C', 4, NULL, 'telefono', 'media', 'resuelto', 4, 1, 'Se cambió el disco por un SSD y se reinstaló el sistema.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 558 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 558 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 558 MINUTE) + INTERVAL 17 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 558 MINUTE) + INTERVAL 17 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 14, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 558 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 558 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 558 MINUTE) + INTERVAL 17 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin internet en mi computadora', 'Sin internet en mi computadora. Reporte de demostración.', 9, 9, 6, 'Edificio B', 1, NULL, 'whatsapp', 'media', 'resuelto', 2, 1, 'Se reconectó el cable de red al nodo y se renovó la IP.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 500 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 500 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 500 MINUTE) + INTERVAL 7 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 500 MINUTE) + INTERVAL 7 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 500 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 500 MINUTE) + INTERVAL 2 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 500 MINUTE) + INTERVAL 7 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin red en el laboratorio', 'Sin red en el laboratorio. Reporte de demostración.', 5, 5, 2, 'Edificio B', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se reinició el módulo PoE del switch tras un corte eléctrico.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 933 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 933 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 933 MINUTE) + INTERVAL 48 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 933 MINUTE) + INTERVAL 48 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 5, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 933 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 933 MINUTE) + INTERVAL 4 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 32 DAY), INTERVAL 933 MINUTE) + INTERVAL 48 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No abre ninguna página', 'No abre ninguna página. Reporte de demostración.', 13, 13, 8, 'Edificio A', 1, NULL, 'telefono', 'media', 'resuelto', 2, 1, 'Se corrigió el DNS del equipo y se limpió la caché del navegador.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 31 DAY), INTERVAL 833 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 31 DAY), INTERVAL 833 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 31 DAY), INTERVAL 833 MINUTE) + INTERVAL 70 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 31 DAY), INTERVAL 833 MINUTE) + INTERVAL 70 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 31 DAY), INTERVAL 833 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 31 DAY), INTERVAL 833 MINUTE) + INTERVAL 5 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 31 DAY), INTERVAL 833 MINUTE) + INTERVAL 70 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Atasco de papel constante', 'Atasco de papel constante. Reporte de demostración.', 10, 10, 6, 'Edificio B', 2, NULL, 'portal_web', 'critica', 'resuelto', 3, 1, 'Se cambiaron los rodillos de arrastre.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 31 DAY), INTERVAL 520 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 31 DAY), INTERVAL 520 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 31 DAY), INTERVAL 520 MINUTE) + INTERVAL 51 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 31 DAY), INTERVAL 520 MINUTE) + INTERVAL 51 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 31 DAY), INTERVAL 520 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 31 DAY), INTERVAL 520 MINUTE) + INTERVAL 3 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 31 DAY), INTERVAL 520 MINUTE) + INTERVAL 51 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No escanea a la carpeta', 'No escanea a la carpeta. Reporte de demostración.', 10, 10, 6, 'Edificio B', 2, NULL, 'portal_web', 'critica', 'resuelto', 3, 1, 'Se reconfiguró la ruta de escaneo en la red.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 874 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 874 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 874 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 874 MINUTE) + INTERVAL 5 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 874 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 874 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 874 MINUTE) + INTERVAL 5 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Olvidé mi contraseña del sistema', 'Olvidé mi contraseña del sistema. Reporte de demostración.', 8, 8, 5, 'Edificio A', 3, NULL, 'telefono', 'media', 'resuelto', 3, 1, 'Se restableció la contraseña y se configuró la recuperación.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 1022 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 1022 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 1022 MINUTE) + INTERVAL 24 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 1022 MINUTE) + INTERVAL 24 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 1022 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 1022 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 1022 MINUTE) + INTERVAL 24 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No escanea a la carpeta', 'No escanea a la carpeta. Reporte de demostración.', 9, 9, 6, 'Edificio B', 2, NULL, 'portal_web', 'media', 'resuelto', 3, 1, 'Se reconfiguró la ruta de escaneo en la red.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 787 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 787 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 787 MINUTE) + INTERVAL 20 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 787 MINUTE) + INTERVAL 20 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 787 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 787 MINUTE) + INTERVAL 3 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 29 DAY), INTERVAL 787 MINUTE) + INTERVAL 20 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('No abre ninguna página', 'No abre ninguna página. Reporte de demostración.', 15, 15, 2, 'Edificio B', 1, NULL, 'portal_web', 'alta', 'resuelto', 2, 1, 'Se corrigió el DNS del equipo y se limpió la caché del navegador.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 28 DAY), INTERVAL 733 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 28 DAY), INTERVAL 733 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 28 DAY), INTERVAL 733 MINUTE) + INTERVAL 7 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 28 DAY), INTERVAL 733 MINUTE) + INTERVAL 7 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 15, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 28 DAY), INTERVAL 733 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 28 DAY), INTERVAL 733 MINUTE) + INTERVAL 4 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 28 DAY), INTERVAL 733 MINUTE) + INTERVAL 7 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Necesito instalar un programa', 'Necesito instalar un programa. Reporte de demostración.', 10, 10, 6, 'Edificio B', 3, NULL, 'whatsapp', 'alta', 'resuelto', 3, 1, 'Se instaló el software autorizado.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 27 DAY), INTERVAL 791 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 27 DAY), INTERVAL 791 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 27 DAY), INTERVAL 791 MINUTE) + INTERVAL 22 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 27 DAY), INTERVAL 791 MINUTE) + INTERVAL 22 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 27 DAY), INTERVAL 791 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 27 DAY), INTERVAL 791 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 27 DAY), INTERVAL 791 MINUTE) + INTERVAL 22 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora se reinicia sola', 'La computadora se reinicia sola. Reporte de demostración.', 10, 10, 6, 'Edificio B', 4, NULL, 'portal_web', 'media', 'resuelto', 4, 1, 'Se limpió el ventilador y se cambió la pasta térmica.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 25 DAY), INTERVAL 619 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 25 DAY), INTERVAL 619 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 25 DAY), INTERVAL 619 MINUTE) + INTERVAL 42 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 25 DAY), INTERVAL 619 MINUTE) + INTERVAL 42 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 25 DAY), INTERVAL 619 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 25 DAY), INTERVAL 619 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 25 DAY), INTERVAL 619 MINUTE) + INTERVAL 5 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 25 DAY), INTERVAL 619 MINUTE) + INTERVAL 42 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La impresora no imprime', 'La impresora no imprime. Reporte de demostración.', 8, 8, 5, 'Edificio A', 2, NULL, 'whatsapp', 'alta', 'resuelto', 3, 1, 'Se limpió el sensor de papel y se reinició la cola de impresión.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 24 DAY), INTERVAL 665 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 24 DAY), INTERVAL 665 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 24 DAY), INTERVAL 665 MINUTE) + INTERVAL 54 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 24 DAY), INTERVAL 665 MINUTE) + INTERVAL 54 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 24 DAY), INTERVAL 665 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 24 DAY), INTERVAL 665 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 24 DAY), INTERVAL 665 MINUTE) + INTERVAL 54 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La impresora no imprime', 'La impresora no imprime. Reporte de demostración.', 8, 8, 5, 'Edificio A', 2, NULL, 'whatsapp', 'alta', 'resuelto', 3, 1, 'Se limpió el sensor de papel y se reinició la cola de impresión.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 23 DAY), INTERVAL 769 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 23 DAY), INTERVAL 769 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 23 DAY), INTERVAL 769 MINUTE) + INTERVAL 35 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 23 DAY), INTERVAL 769 MINUTE) + INTERVAL 35 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 23 DAY), INTERVAL 769 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 23 DAY), INTERVAL 769 MINUTE) + INTERVAL 3 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 23 DAY), INTERVAL 769 MINUTE) + INTERVAL 35 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El Wi-Fi se desconecta a cada rato', 'El Wi-Fi se desconecta a cada rato. Reporte de demostración.', 10, 10, 6, 'Edificio B', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se cambió el canal del access point y se actualizó su firmware.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 23 DAY), INTERVAL 965 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 23 DAY), INTERVAL 965 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 23 DAY), INTERVAL 965 MINUTE) + INTERVAL 38 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 23 DAY), INTERVAL 965 MINUTE) + INTERVAL 38 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 23 DAY), INTERVAL 965 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 23 DAY), INTERVAL 965 MINUTE) + INTERVAL 2 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 23 DAY), INTERVAL 965 MINUTE) + INTERVAL 38 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin internet en mi computadora', 'Sin internet en mi computadora. Reporte de demostración.', 13, 13, 8, 'Edificio A', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se reconectó el cable de red al nodo y se renovó la IP.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 22 DAY), INTERVAL 719 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 22 DAY), INTERVAL 719 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 22 DAY), INTERVAL 719 MINUTE) + INTERVAL 57 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 22 DAY), INTERVAL 719 MINUTE) + INTERVAL 57 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 22 DAY), INTERVAL 719 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 22 DAY), INTERVAL 719 MINUTE) + INTERVAL 3 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 22 DAY), INTERVAL 719 MINUTE) + INTERVAL 57 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin red en el laboratorio 2', 'Sin red en el laboratorio 2. Reporte de demostración.', 12, 12, 7, 'Edificio C', 1, 6, 'portal_web', 'alta', 'resuelto', 2, 1, 'Se reinició el módulo PoE del switch tras un corte eléctrico.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 20 DAY), INTERVAL 764 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 20 DAY), INTERVAL 764 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 20 DAY), INTERVAL 764 MINUTE) + INTERVAL 8 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 20 DAY), INTERVAL 764 MINUTE) + INTERVAL 8 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 20 DAY), INTERVAL 764 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 20 DAY), INTERVAL 764 MINUTE) + INTERVAL 1 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 20 DAY), INTERVAL 764 MINUTE) + INTERVAL 8 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin internet en mi computadora', 'Sin internet en mi computadora. Reporte de demostración.', 10, 10, 6, 'Edificio B', 1, NULL, 'telefono', 'media', 'resuelto', 2, 1, 'Se reconectó el cable de red al nodo y se renovó la IP.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 19 DAY), INTERVAL 824 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 19 DAY), INTERVAL 824 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 19 DAY), INTERVAL 824 MINUTE) + INTERVAL 52 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 19 DAY), INTERVAL 824 MINUTE) + INTERVAL 52 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 19 DAY), INTERVAL 824 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 19 DAY), INTERVAL 824 MINUTE) + INTERVAL 1 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 19 DAY), INTERVAL 824 MINUTE) + INTERVAL 52 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Necesito instalar un programa', 'Necesito instalar un programa. Reporte de demostración.', 12, 12, 7, 'Edificio C', 3, NULL, 'portal_web', 'baja', 'resuelto', 3, 1, 'Se instaló el software autorizado.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 18 DAY), INTERVAL 845 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 18 DAY), INTERVAL 845 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 18 DAY), INTERVAL 845 MINUTE) + INTERVAL 38 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 18 DAY), INTERVAL 845 MINUTE) + INTERVAL 38 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 18 DAY), INTERVAL 845 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 18 DAY), INTERVAL 845 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 18 DAY), INTERVAL 845 MINUTE) + INTERVAL 38 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La impresora no imprime', 'La impresora no imprime. Reporte de demostración.', 11, 11, 7, 'Edificio C', 2, NULL, 'telefono', 'media', 'resuelto', 3, 1, 'Se limpió el sensor de papel y se reinició la cola de impresión.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 680 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 680 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 680 MINUTE) + INTERVAL 47 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 680 MINUTE) + INTERVAL 47 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 680 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 680 MINUTE) + INTERVAL 5 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 680 MINUTE) + INTERVAL 47 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Imprime manchado', 'Imprime manchado. Reporte de demostración.', 13, 13, 8, 'Edificio A', 2, NULL, 'whatsapp', 'media', 'resuelto', 3, 1, 'Se reemplazó el tóner y se limpió el fusor.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 523 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 523 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 523 MINUTE) + INTERVAL 26 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 523 MINUTE) + INTERVAL 26 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 523 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 523 MINUTE) + INTERVAL 3 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 523 MINUTE) + INTERVAL 26 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Imprime manchado', 'Imprime manchado. Reporte de demostración.', 12, 12, 7, 'Edificio C', 2, NULL, 'whatsapp', 'baja', 'resuelto', 3, 1, 'Se reemplazó el tóner y se limpió el fusor.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 749 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 749 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 749 MINUTE) + INTERVAL 16 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 749 MINUTE) + INTERVAL 16 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 749 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 749 MINUTE) + INTERVAL 5 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 749 MINUTE) + INTERVAL 16 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El correo no sincroniza', 'El correo no sincroniza. Reporte de demostración.', 13, 13, 8, 'Edificio A', 3, NULL, 'presencial', 'media', 'resuelto', 3, 1, 'Se volvió a configurar la cuenta de correo.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 840 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 840 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 840 MINUTE) + INTERVAL 54 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 840 MINUTE) + INTERVAL 54 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 840 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 840 MINUTE) + INTERVAL 2 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 16 DAY), INTERVAL 840 MINUTE) + INTERVAL 54 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El proyector del aula 12 no da imagen', 'El proyector del aula 12 no da imagen. Reporte de demostración.', 12, 12, 7, 'Edificio C', 4, 8, 'portal_web', 'alta', 'resuelto', 4, 1, 'Se limpió el filtro y se cambió la lámpara.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 15 DAY), INTERVAL 1004 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 15 DAY), INTERVAL 1004 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 15 DAY), INTERVAL 1004 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 15 DAY), INTERVAL 1004 MINUTE) + INTERVAL 3 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 15 DAY), INTERVAL 1004 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 15 DAY), INTERVAL 1004 MINUTE) + INTERVAL 1 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 15 DAY), INTERVAL 1004 MINUTE) + INTERVAL 3 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Sin internet en mi computadora', 'Sin internet en mi computadora. Reporte de demostración.', 11, 11, 7, 'Edificio C', 1, NULL, 'portal_web', 'baja', 'resuelto', 2, 1, 'Se reconectó el cable de red al nodo y se renovó la IP.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 14 DAY), INTERVAL 820 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 14 DAY), INTERVAL 820 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 14 DAY), INTERVAL 820 MINUTE) + INTERVAL 6 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 14 DAY), INTERVAL 820 MINUTE) + INTERVAL 6 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 14 DAY), INTERVAL 820 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 14 DAY), INTERVAL 820 MINUTE) + INTERVAL 2 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 14 DAY), INTERVAL 820 MINUTE) + INTERVAL 6 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La impresora no imprime', 'La impresora no imprime. Reporte de demostración.', 11, 11, 7, 'Edificio C', 2, NULL, 'portal_web', 'alta', 'resuelto', 3, 1, 'Se limpió el sensor de papel y se reinició la cola de impresión.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 13 DAY), INTERVAL 1026 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 13 DAY), INTERVAL 1026 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 13 DAY), INTERVAL 1026 MINUTE) + INTERVAL 12 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 13 DAY), INTERVAL 1026 MINUTE) + INTERVAL 12 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 13 DAY), INTERVAL 1026 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 13 DAY), INTERVAL 1026 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 13 DAY), INTERVAL 1026 MINUTE) + INTERVAL 12 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 9, 9, 6, 'Edificio B', 4, 4, 'portal_web', 'baja', 'resuelto', 4, 1, 'Errores de disco SATA: se hizo respaldo y se dejó un equipo de reemplazo temporal.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 912 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 912 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 912 MINUTE) + INTERVAL 8 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 912 MINUTE) + INTERVAL 8 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 912 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 912 MINUTE) + INTERVAL 2 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 912 MINUTE) + INTERVAL 3 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 912 MINUTE) + INTERVAL 8 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El Wi-Fi se desconecta a cada rato', 'El Wi-Fi se desconecta a cada rato. Reporte de demostración.', 13, 13, 8, 'Edificio A', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se cambió el canal del access point y se actualizó su firmware.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 753 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 753 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 753 MINUTE) + INTERVAL 68 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 753 MINUTE) + INTERVAL 68 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 753 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 753 MINUTE) + INTERVAL 5 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 12 DAY), INTERVAL 753 MINUTE) + INTERVAL 68 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 9, 9, 6, 'Edificio B', 4, NULL, 'telefono', 'media', 'resuelto', 4, 1, 'Se cambió el disco por un SSD y se reinstaló el sistema.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 885 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 885 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 885 MINUTE) + INTERVAL 15 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 885 MINUTE) + INTERVAL 15 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 885 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 885 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 885 MINUTE) + INTERVAL 15 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora se reinicia sola', 'La computadora se reinicia sola. Reporte de demostración.', 13, 13, 8, 'Edificio A', 4, NULL, 'portal_web', 'media', 'resuelto', 4, 1, 'Se limpió el ventilador y se cambió la pasta térmica.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 785 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 785 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 785 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 785 MINUTE) + INTERVAL 3 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 785 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 785 MINUTE) + INTERVAL 1 HOUR),
(@t, 4, 'en_taller', 'Equipo trasladado al taller de TI', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 785 MINUTE) + INTERVAL 2 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 11 DAY), INTERVAL 785 MINUTE) + INTERVAL 3 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora se reinicia sola', 'La computadora se reinicia sola. Reporte de demostración.', 9, 9, 6, 'Edificio B', 4, NULL, 'whatsapp', 'baja', 'resuelto', 4, 1, 'Se limpió el ventilador y se cambió la pasta térmica.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 9 DAY), INTERVAL 483 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 9 DAY), INTERVAL 483 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 9 DAY), INTERVAL 483 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 9 DAY), INTERVAL 483 MINUTE) + INTERVAL 5 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 9, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 9 DAY), INTERVAL 483 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 9 DAY), INTERVAL 483 MINUTE) + INTERVAL 3 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 9 DAY), INTERVAL 483 MINUTE) + INTERVAL 5 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Atasco en la impresora de biblioteca', 'Atasco en la impresora de biblioteca. Reporte de demostración.', 8, 8, 5, 'Edificio A', 2, 5, 'whatsapp', 'critica', 'resuelto', 3, 1, 'Atasco de fusor recurrente: se limpió y ajustó el fusor en el taller.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 8 DAY), INTERVAL 730 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 8 DAY), INTERVAL 730 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 8 DAY), INTERVAL 730 MINUTE) + INTERVAL 31 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 8 DAY), INTERVAL 730 MINUTE) + INTERVAL 31 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 8, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 8 DAY), INTERVAL 730 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 8 DAY), INTERVAL 730 MINUTE) + INTERVAL 4 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 8 DAY), INTERVAL 730 MINUTE) + INTERVAL 31 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('El Wi-Fi se desconecta a cada rato', 'El Wi-Fi se desconecta a cada rato. Reporte de demostración.', 12, 12, 7, 'Edificio C', 1, NULL, 'portal_web', 'media', 'resuelto', 2, 1, 'Se cambió el canal del access point y se actualizó su firmware.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 6 DAY), INTERVAL 906 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 6 DAY), INTERVAL 906 MINUTE) + INTERVAL 3 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 6 DAY), INTERVAL 906 MINUTE) + INTERVAL 49 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 6 DAY), INTERVAL 906 MINUTE) + INTERVAL 49 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 12, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 6 DAY), INTERVAL 906 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 6 DAY), INTERVAL 906 MINUTE) + INTERVAL 3 HOUR),
(@t, 2, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 6 DAY), INTERVAL 906 MINUTE) + INTERVAL 49 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('Imprime manchado', 'Imprime manchado. Reporte de demostración.', 13, 13, 8, 'Edificio A', 2, NULL, 'portal_web', 'media', 'resuelto', 3, 1, 'Se reemplazó el tóner y se limpió el fusor.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), INTERVAL 596 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), INTERVAL 596 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), INTERVAL 596 MINUTE) + INTERVAL 57 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), INTERVAL 596 MINUTE) + INTERVAL 57 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), INTERVAL 596 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), INTERVAL 596 MINUTE) + INTERVAL 2 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), INTERVAL 596 MINUTE) + INTERVAL 57 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora se reinicia sola', 'La computadora se reinicia sola. Reporte de demostración.', 14, 14, 3, 'Edificio C', 4, NULL, 'portal_web', 'alta', 'resuelto', 4, 1, 'Se limpió el ventilador y se cambió la pasta térmica.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), INTERVAL 649 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), INTERVAL 649 MINUTE) + INTERVAL 5 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), INTERVAL 649 MINUTE) + INTERVAL 64 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), INTERVAL 649 MINUTE) + INTERVAL 64 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 14, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), INTERVAL 649 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), INTERVAL 649 MINUTE) + INTERVAL 5 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), INTERVAL 649 MINUTE) + INTERVAL 64 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 10, 10, 6, 'Edificio B', 4, NULL, 'whatsapp', 'baja', 'resuelto', 4, 1, 'Se cambió el disco por un SSD y se reinstaló el sistema.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY), INTERVAL 1066 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY), INTERVAL 1066 MINUTE) + INTERVAL 2 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY), INTERVAL 1066 MINUTE) + INTERVAL 41 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY), INTERVAL 1066 MINUTE) + INTERVAL 41 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 10, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY), INTERVAL 1066 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY), INTERVAL 1066 MINUTE) + INTERVAL 2 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY), INTERVAL 1066 MINUTE) + INTERVAL 41 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La computadora está muy lenta', 'La computadora está muy lenta. Reporte de demostración.', 13, 13, 8, 'Edificio A', 4, 9, 'whatsapp', 'critica', 'resuelto', 4, 1, 'Se cambió el disco por un SSD y se reinstaló el sistema.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY), INTERVAL 672 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY), INTERVAL 672 MINUTE) + INTERVAL 4 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY), INTERVAL 672 MINUTE) + INTERVAL 9 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY), INTERVAL 672 MINUTE) + INTERVAL 9 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 13, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY), INTERVAL 672 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY), INTERVAL 672 MINUTE) + INTERVAL 4 HOUR),
(@t, 4, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY), INTERVAL 672 MINUTE) + INTERVAL 9 HOUR);
INSERT INTO tickets (titulo, descripcion, id_usuario_afectado, id_usuario_que_reporta, id_area, edificio, id_categoria, id_equipo, canal_recepcion, prioridad, estado, id_tecnico_asignado, id_usuario_que_aprobo, solucion, fecha_creacion, fecha_asignacion, fecha_ultima_actualizacion, fecha_resolucion)
VALUES ('La impresora no imprime', 'La impresora no imprime. Reporte de demostración.', 11, 11, 7, 'Edificio C', 2, NULL, 'whatsapp', 'baja', 'resuelto', 3, 1, 'Se limpió el sensor de papel y se reinició la cola de impresión.', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 2 DAY), INTERVAL 986 MINUTE), DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 2 DAY), INTERVAL 986 MINUTE) + INTERVAL 1 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 2 DAY), INTERVAL 986 MINUTE) + INTERVAL 14 HOUR, DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 2 DAY), INTERVAL 986 MINUTE) + INTERVAL 14 HOUR);
SET @t = LAST_INSERT_ID();
INSERT INTO historial_tickets (id_ticket, id_usuario, estado_nuevo, comentario, fecha_cambio) VALUES
(@t, 11, 'en_espera', 'Ticket creado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 2 DAY), INTERVAL 986 MINUTE)),
(@t, 1, 'en_proceso', 'Aprobado y asignado', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 2 DAY), INTERVAL 986 MINUTE) + INTERVAL 1 HOUR),
(@t, 3, 'resuelto', 'Ticket resuelto', DATE_ADD(DATE_SUB(CURRENT_DATE, INTERVAL 2 DAY), INTERVAL 986 MINUTE) + INTERVAL 14 HOUR);

-- Guías visuales del Centro de Autoayuda
INSERT INTO articulos_conocimiento (titulo, tipo_articulo, id_categoria, id_usuario_autor) VALUES ('La impresora no imprime', 'autoayuda', 2, 2);
SET @a = LAST_INSERT_ID();
INSERT INTO pasos_articulo (id_articulo, numero_paso, instruccion) VALUES
(@a, 1, 'Revisa que la impresora esté encendida y con hojas.'),
(@a, 2, 'Apágala, espera 10 segundos y vuelve a encenderla.'),
(@a, 3, 'En tu computadora, abre Impresoras y quita los documentos atorados.'),
(@a, 4, 'Manda a imprimir de nuevo.');
INSERT INTO articulos_conocimiento (titulo, tipo_articulo, id_categoria, id_usuario_autor) VALUES ('Olvidé mi contraseña del correo', 'autoayuda', 3, 2);
SET @a = LAST_INSERT_ID();
INSERT INTO pasos_articulo (id_articulo, numero_paso, instruccion) VALUES
(@a, 1, 'Entra a la página de inicio de sesión del correo.'),
(@a, 2, 'Da clic en «¿Olvidaste tu contraseña?».'),
(@a, 3, 'Escribe tu correo institucional y sigue el enlace que te llega al celular.');
INSERT INTO articulos_conocimiento (titulo, tipo_articulo, id_categoria, id_usuario_autor) VALUES ('La computadora está muy lenta', 'autoayuda', 4, 2);
SET @a = LAST_INSERT_ID();
INSERT INTO pasos_articulo (id_articulo, numero_paso, instruccion) VALUES
(@a, 1, 'Guarda tu trabajo y cierra los programas que no uses.'),
(@a, 2, 'Reinicia la computadora (no solo la apagues de la pantalla).'),
(@a, 3, 'Si sigue lenta, levanta un reporte: puede necesitar mantenimiento.');
INSERT INTO articulos_conocimiento (titulo, tipo_articulo, id_categoria, id_usuario_autor) VALUES ('No se escucha el sonido', 'autoayuda', 4, 2);
SET @a = LAST_INSERT_ID();
INSERT INTO pasos_articulo (id_articulo, numero_paso, instruccion) VALUES
(@a, 1, 'Revisa que las bocinas estén encendidas y conectadas.'),
(@a, 2, 'Da clic en la bocina de abajo a la derecha y sube el volumen.'),
(@a, 3, 'Prueba con audífonos para saber si es la bocina o la computadora.');
INSERT INTO articulos_conocimiento (titulo, tipo_articulo, id_categoria, id_usuario_autor) VALUES ('El Wi-Fi no aparece', 'autoayuda', 1, 2);
SET @a = LAST_INSERT_ID();
INSERT INTO pasos_articulo (id_articulo, numero_paso, instruccion) VALUES
(@a, 1, 'Revisa que el modo avión esté apagado.'),
(@a, 2, 'Desactiva y activa el Wi-Fi desde el ícono de red.'),
(@a, 3, 'Acércate al access point de tu pasillo e intenta de nuevo.');
