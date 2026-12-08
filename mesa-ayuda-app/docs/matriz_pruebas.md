# Matriz de pruebas: Mesa de Ayuda TI

Formato de caso de prueba según ISO 29119 (como en la unidad T5).
La columna "Req." liga cada caso con el Levantamiento de Requerimientos:
2 = Roles y perfiles · 3.1 = Recepción y registro de tickets ·
3.2 = Seguimiento · 3.3 = Conocimiento · 3.4 = Reportes y analítica · RNF = Requerimientos no funcionales (responsivo, red local).

| ID | Nivel | Descripción | Entrada | Resultado esperado | Script | Resultado real | Estado |
|---|---|---|---|---|---|---|---|
| CU-01 | Unitaria | Verificar contraseña del SQL | demo1234 + hash del SQL | True | test_unitarias.py | | |
| CU-02 | Unitaria | Rechazar contraseña distinta | Demo1234 | False | test_unitarias.py | | |
| CU-03 | Unitaria | Hash nuevo verificable | Secreta#2026 | True / False con otra | test_unitarias.py | | |
| CU-04 | Unitaria | Sal aleatoria | Misma contraseña 2 veces | Hashes distintos | test_unitarias.py | | |
| CU-05 | Unitaria | Entradas inválidas | Vacía, None, sin ":" | False | test_unitarias.py | | |
| CU-06 | Unitaria | Pantalla de inicio por rol | Los 6 roles | Endpoint correcto | test_unitarias.py | | |
| CU-07 | Unitaria | Nombre legible del rol | jefe_ti | "Jefe de TI" | test_unitarias.py | | |
| CU-08 | Unitaria | Ticket válido no tiene errores | Formulario completo | Sin errores | test_unitarias_tickets.py | | |
| CU-09 | Unitaria | Campos inválidos se rechazan | Título vacío o > 150, descripción corta, categoría/prioridad/equipo inválidos | Error en el campo | test_unitarias_tickets.py | | |
| CU-10 | Unitaria | Valor límite del título | 150 caracteres | Se acepta | test_unitarias_tickets.py | | |
| CU-11 | Unitaria | Solo jefe de área reporta por terceros | Solicitante vs jefe_area | Rechaza / acepta | test_unitarias_tickets.py | | |
| CU-12 | Unitaria | Terceros exige persona de su área | Sin persona / persona de otra área | Error | test_unitarias_tickets.py | | |
| CU-13 | Unitaria | Extensiones de foto permitidas | .jpg .png .webp / .exe .php sin extensión | Acepta / rechaza | test_unitarias_tickets.py | | |
| CU-14 | Unitaria | Quién puede ver un ticket | Afectado, reportante, TI, directivo, ajeno | Solo el ajeno no | test_unitarias_tickets.py | | |
| CU-15 | Unitaria | Folio con formato del diseño | 7 / 1048 | TI-0007 / TI-1048 | test_unitarias_tickets.py | | |
| CU-16 | Unitaria | Línea de tiempo ticket nuevo | en_espera | Paso 1 actual | test_unitarias_tickets.py | | |
| CU-17 | Unitaria | Línea de tiempo en proceso | en_proceso | Paso 2 actual | test_unitarias_tickets.py | | |
| CU-18 | Unitaria | Resuelto sin pasar por taller | resuelto sin en_taller | Taller "omitido" | test_unitarias_tickets.py | | |
| CU-19 | Unitaria | Resuelto pasando por taller | 4 estados | Los 4 hechos | test_unitarias_tickets.py | | |
| CU-20 | Unitaria | Sugerencia: especialista primero (3.2) | Técnico de Redes vs Impresoras, falla de Redes | Redes recomendado | test_unitarias_ti.py | | |
| CU-21 | Unitaria | Sugerencia: disponibilidad | Especialista no disponible vs disponible | Disponible primero | test_unitarias_ti.py | | |
| CU-22 | Unitaria | Sugerencia: carga de trabajo | 4 vs 1 tickets activos | Menor carga primero | test_unitarias_ti.py | | |
| CU-23 | Unitaria | Servicio social en urgencias | Prioridad crítica | Titular antes que becario | test_unitarias_ti.py | | |
| CU-24 | Unitaria | Nivel técnico insuficiente | Nivel 1 en ticket nivel 2 | Baja de lugar con motivo | test_unitarias_ti.py | | |
| CU-25 | Unitaria | Valores límite del puntaje | Caso ideal y peor caso | 100 y 0 | test_unitarias_ti.py | | |
| CU-26 | Unitaria | Sin técnicos | Lista vacía | Lista vacía | test_unitarias_ti.py | | |
| CU-27 | Unitaria | Alerta balanceada (3.2) | Sin aviso / aviso ayer / aviso hoy | Sí / Sí / No | test_unitarias_ti.py | | |
| CU-28 | Unitaria | Cambios de estado permitidos (3.2) | proceso↔taller, → resuelto | Válidos | test_unitarias_tecnico.py | | |
| CU-29 | Unitaria | Cambios de estado no permitidos | Sin asignar, mismo estado, regresar, reabrir, inexistente | Rechazados | test_unitarias_tecnico.py | | |
| CU-30 | Unitaria | Cerrar exige solución (3.4 detalle de solución) | Vacía, 19 y 20 caracteres | Solo ≥ 20 se acepta | test_unitarias_tecnico.py | | |
| CU-31 | Unitaria | Llevar a taller no exige solución | Solución vacía | Válido | test_unitarias_tecnico.py | | |
| CU-32 | Unitaria | Quién puede atender un ticket | Asignado, otro técnico, líder, jefe, solicitante, directivo | Solo asignado, líder y jefe | test_unitarias_tecnico.py | | |
| CU-33 | Unitaria | Solución en renglones → pasos (3.3) | Renglones con viñetas y números | Pasos limpios | test_unitarias_tecnico.py | | |
| CU-34 | Unitaria | Solución en un renglón → pasos | Oraciones | Un paso por oración | test_unitarias_tecnico.py | | |
| CU-35 | Unitaria | Valor límite del paso | 900 caracteres | Se recorta a 500 (límite de la BD) | test_unitarias_tecnico.py | | |
| CU-36 | Unitaria | Clasificar mensaje de WhatsApp (3.1) | "no tiene internet", "impresora", "contraseña"… | Redes / Impresoras / Software | test_unitarias_autoayuda.py | | |
| CU-37 | Unitaria | Mensaje sin palabras clave | "Mi PC no enciende", vacío, None | Hardware | test_unitarias_autoayuda.py | | |
| CU-38 | Unitaria | No confundir palabras parecidas | "equipo", "redondo" | Hardware (no Redes) | test_unitarias_autoayuda.py | | |
| CU-39 | Unitaria | Título desde el mensaje | Corto, dos renglones, vacío | Primer renglón | test_unitarias_autoayuda.py | | |
| CU-40 | Unitaria | Título largo se recorta | Mensaje de 75 caracteres | ≤ 60 sin partir palabras, con "…" | test_unitarias_autoayuda.py | | |
| CU-41 | Unitaria | Normalizar teléfono | "+52 55-0000-0006", "(55) 0000 0006" | 5500000006 | test_unitarias_autoayuda.py | | |
| CU-42 | Unitaria | Pasos de la guía | Renglones con vacíos y uno de 600 | 3 pasos, máx. 500 caracteres | test_unitarias_autoayuda.py | | |
| CU-43 | Unitaria | Periodo por omisión (3.4) | Sin filtros, hoy 03/12/2026 | Diciembre 2026 completo | test_unitarias_dashboard.py | | |
| CU-44 | Unitaria | Filtro por mes (3.4) | 2026-11, 2028-02, 2027-02 | Del día 1 al último (29 en bisiesto) | test_unitarias_dashboard.py | | |
| CU-45 | Unitaria | Filtro por día (3.4) | 2026-11-15 / sin fecha | Ese día / hoy | test_unitarias_dashboard.py | | |
| CU-46 | Unitaria | Filtro por rango (3.4) | 01/09/2026 al 30/11/2026 | Periodo y etiqueta correctos | test_unitarias_dashboard.py | | |
| CU-47 | Unitaria | Filtros inválidos | Rango invertido, incompleto, > 366 días, mes 13, "semana" | Error y mes actual | test_unitarias_dashboard.py | | |
| CU-48 | Unitaria | Valor límite del rango | 366 y 367 días | Acepta / rechaza | test_unitarias_dashboard.py | | |
| CU-49 | Unitaria | Periodo anterior para comparar | Noviembre / un día | Misma duración, justo antes | test_unitarias_dashboard.py | | |
| CU-50 | Unitaria | Variación porcentual | 114 vs 100, 7 vs 0… | +14 %, sin base = None | test_unitarias_dashboard.py | | |
| CU-51 | Unitaria | Porcentajes y ancho de barras | 130, 99, 72, 41 | 38/29/21/12 %, barra mayor = 100 | test_unitarias_dashboard.py | | |
| CU-52 | Unitaria | Evaluación de renovación | 0 a 9 fallas en 6 meses | Operativo / Vigilar (2-3) / Renovar (4+) | test_unitarias_dashboard.py | | |
| CU-53 | Unitaria | Formato del tiempo de solución | None, 5.25 h, 36 h | —, 5.2 h, 1.5 días | test_unitarias_dashboard.py | | |
| CU-54 | Unitaria | Texto compatible con el PDF | Guiones largos, "…", emoji | Se reemplazan sin romper acentos | test_unitarias_dashboard.py | | |
| CI-01 | Integración | Página de login responde | GET /login | 200 | test_integracion_login.py | | |
| CI-02 | Integración | Login válido por rol | 6 usuarios demo | Redirige a su pantalla | test_integracion_login.py | | |
| CI-02b | Integración | Acentos desde la BD | jefe.ti | "Laura Méndez" | test_integracion_login.py | | |
| CI-03 | Integración | Correo con mayúsculas/espacios | " USUARIO@Escuela.TEST " | Entra | test_integracion_login.py | | |
| CI-04 | Integración | Contraseña incorrecta | contrasena_mala | 401 "Credenciales incorrectas" | test_integracion_login.py | | |
| CI-05 | Integración | Correo inexistente | no_existo@mail.com | Mismo mensaje | test_integracion_login.py | | |
| CI-06 | Integración | Campos vacíos | "" / "" | 400 y aviso | test_integracion_login.py | | |
| CI-07 | Integración | Usuario desactivado | activo = FALSE | 401 | test_integracion_login.py | | |
| CI-08 | Integración | Páginas protegidas sin sesión | /, /ti, ... | Redirige a /login | test_integracion_login.py | | |
| CI-09 | Integración | Rol sin permiso | Solicitante abre /ti | 403 | test_integracion_login.py | | |
| CI-10 | Integración | Cerrar sesión | POST /logout | Sesión borrada | test_integracion_login.py | | |
| CI-11 | Integración | Formulario de reporte carga (3.1) | Solicitante abre /tickets/nuevo | Categorías del SQL y datos del solicitante | test_integracion_tickets.py | | |
| CI-12 | Integración | Crear ticket guarda todo en la BD (3.1) | Formulario válido | Ticket en_espera con área, edificio, prioridad y equipo | test_integracion_tickets.py | | |
| CI-13 | Integración | Trazabilidad: historial al crear | Formulario válido | 1 registro en historial_tickets | test_integracion_tickets.py | | |
| CI-14 | Integración | Ticket con foto (3.1 evidencias) | PNG adjunto | Se guarda con nombre aleatorio y se puede ver | test_integracion_tickets.py | | |
| CI-15 | Integración | Foto con extensión peligrosa | programa.exe | 400 y no crea ticket | test_integracion_tickets.py | | |
| CI-16 | Integración | Formulario incompleto | Campos vacíos | 400 y no crea ticket | test_integracion_tickets.py | | |
| CI-17 | Integración | Reporte por terceros (3.1) | Jefa de área a nombre de Jorge | Afectado ≠ reportante; Jorge lo ve | test_integracion_tickets.py | | |
| CI-18 | Integración | Solicitante no reporta por terceros | por_terceros=1 | 400 | test_integracion_tickets.py | | |
| CI-19 | Integración | Mis tickets e inicio muestran el ticket (3.2) | Ticket nuevo | Aparece en ambas pantallas | test_integracion_tickets.py | | |
| CI-20 | Integración | Detalle con seguimiento (3.2) | Ticket nuevo | Folio, "En espera (actual)", sin técnico | test_integracion_tickets.py | | |
| CI-21 | Integración | Permisos sobre ticket ajeno | Técnico, directivo, otra persona | 200, 200, 403 | test_integracion_tickets.py | | |
| CI-22 | Integración | Foto ajena no se descarga | Otra persona pide la foto | 403 | test_integracion_tickets.py | | |
| CI-23 | Integración | Ticket inexistente | /tickets/999999 | 404 | test_integracion_tickets.py | | |
| CI-24 | Integración | Personal de TI no ve el formulario | Técnico, jefe TI, directivo | 403 | test_integracion_tickets.py | | |
| CI-25 | Integración | Acceso a la consola por rol | 5 roles | Solo Jefe de TI y líder | test_integracion_ti.py | | |
| CI-26 | Integración | Ticket nuevo en bandeja y por aprobar (3.2) | Ticket recién creado | Aparece en ambas vistas | test_integracion_ti.py | | |
| CI-27 | Integración | Asignación sugiere especialista (3.2) | Falla de Redes | Carlos Ruiz recomendado | test_integracion_ti.py | | |
| CI-28 | Integración | Aprobar y asignar actualiza todo (3.2) | Técnico, prioridad y nota | en_proceso, aprobador, fecha e historial | test_integracion_ti.py | | |
| CI-29 | Integración | Notificaciones al asignar (3.2) | Asignar a Ana | Aviso al técnico y al usuario | test_integracion_ti.py | | |
| CI-30 | Integración | Solicitante ve quién lo atiende (3.2) | Ticket asignado | "En proceso (actual)" y técnico | test_integracion_ti.py | | |
| CI-31 | Integración | Asignación inválida | Sin técnico / no técnico / prioridad falsa | No cambia nada | test_integracion_ti.py | | |
| CI-32 | Integración | Reasignar conserva estado | Ticket en taller | Sigue en taller, historial "Reasignado" | test_integracion_ti.py | | |
| CI-33 | Integración | Ticket resuelto no se reasigna | Ticket resuelto | Redirige sin cambios | test_integracion_ti.py | | |
| CI-34 | Integración | Ticket viejo en rezago (3.2) | Alta con 3 días sin movimiento | Aparece con "Rezago · 3 días" | test_integracion_ti.py | | |
| CI-35 | Integración | Ticket reciente sin rezago | Baja con 4 días (límite 5) | No aparece | test_integracion_ti.py | | |
| CI-36 | Integración | Recordatorios balanceados (3.2) | 2 tickets rezagados, 2 clics | 1 aviso por ticket: técnico o Jefe de TI | test_integracion_ti.py | | |
| CI-37 | Integración | Cambiar disponibilidad de técnico | Clic en el botón | Cambia en la BD | test_integracion_ti.py | | |
| CI-38 | Integración | Técnico no disponible en sugerencias | Especialista no disponible | Aparece con motivo "No disponible" | test_integracion_ti.py | | |
| CI-39 | Integración | Técnico ve sus asignados | Ticket asignado a Ana | Aparece en /tecnico | test_integracion_tecnico.py | | |
| CI-40 | Integración | Otro técnico no lo atiende | Miguel abre ticket de Ana | No aparece y 403 | test_integracion_tecnico.py | | |
| CI-41 | Integración | Llevar equipo a taller (3.2) | estado en_taller + comentario | Estado e historial guardados | test_integracion_tecnico.py | | |
| CI-42 | Integración | Avance notifica al usuario (3.2) | Cambio a taller | Aviso a Jorge que menciona el taller | test_integracion_tecnico.py | | |
| CI-43 | Integración | Resolver guarda solución y fecha | Solución de 3 renglones | Resuelto con solución y fecha | test_integracion_tecnico.py | | |
| CI-44 | Integración | Resolver sin solución | "listo" | 400 y sigue en proceso | test_integracion_tecnico.py | | |
| CI-45 | Integración | Solución al repositorio interno (3.3) | Casilla marcada | Artículo interno con 3 pasos y se encuentra | test_integracion_tecnico.py | | |
| CI-46 | Integración | Sin casilla no se crea artículo | Casilla desmarcada | Sin artículos nuevos | test_integracion_tecnico.py | | |
| CI-47 | Integración | Ticket resuelto ya no cambia | Intentar reabrir | 400 y sigue resuelto | test_integracion_tecnico.py | | |
| CI-48 | Integración | Solicitante ve la solución (3.2) | Ticket resuelto | Solución y paso 4 hecho | test_integracion_tecnico.py | | |
| CI-49 | Integración | Repositorio privado (3.3) | 6 roles | Solo TI entra | test_integracion_tecnico.py | | |
| CI-50 | Integración | Repositorio por categoría (3.3) | Impresoras / Redes | Filtra y excluye autoayuda | test_integracion_tecnico.py | | |
| CI-51 | Integración | Guías visibles, internas ocultas (3.3) | Solicitante abre /autoayuda y /autoayuda/2 | Ve "No tengo internet", 404 en la interna | test_integracion_autoayuda.py | | |
| CI-52 | Integración | Buscar y filtrar guías | q=cable, q=impresora, categoría 2 | Encuentra / no encuentra | test_integracion_autoayuda.py | | |
| CI-53 | Integración | Guía no funcionó → reporte precargado | Clic en "No" | Formulario con título y categoría, sin ticket aún | test_integracion_autoayuda.py | | |
| CI-54 | Integración | Guía sí funcionó | Clic en "Sí" | Mensaje y ningún ticket creado | test_integracion_autoayuda.py | | |
| CI-55 | Integración | Técnico publica guía con imagen | Título, categoría, 3 pasos + PNG | Guía de autoayuda con imagen en el paso 1 | test_integracion_autoayuda.py | | |
| CI-56 | Integración | Guía inválida | Sin título, categoría 99, 0 o 9 pasos | 400 y no se guarda | test_integracion_autoayuda.py | | |
| CI-57 | Integración | Solicitante no publica guías | Abrir /autoayuda/nueva | 403 | test_integracion_autoayuda.py | | |
| CI-58 | Integración | Campana y centro de notificaciones (3.2) | Ticket asignado | Contador 1 y aviso sin leer | test_integracion_autoayuda.py | | |
| CI-59 | Integración | Abrir aviso lo marca leído | Clic en el aviso | Lleva al ticket y baja el contador | test_integracion_autoayuda.py | | |
| CI-60 | Integración | Técnico abre aviso de asignación | Aviso de asignación | Lleva a su vista para atender | test_integracion_autoayuda.py | | |
| CI-61 | Integración | Avisos privados | Otra persona abre el aviso | 404 y sigue sin leer | test_integracion_autoayuda.py | | |
| CI-62 | Integración | Marcar todas como leídas | 2 tickets asignados | 0 sin leer (solo los de esa persona) | test_integracion_autoayuda.py | | |
| CI-63 | Integración | WhatsApp crea ticket automático (3.1) | Número de Jorge + mensaje + foto | Ticket canal WhatsApp, Redes, con foto e historial | test_integracion_autoayuda.py | | |
| CI-64 | Integración | WhatsApp rechaza | Número desconocido / mensaje corto | Respuesta del bot y sin ticket | test_integracion_autoayuda.py | | |
| CI-65 | Integración | Simulador solo para TI | Solicitante, técnico, directivo | 403 | test_integracion_autoayuda.py | | |
| CI-66 | Integración | KPIs del periodo (3.4) | 6 tickets en marzo 2020, 1 en febrero | 5 atendidos, 6 recibidos, +400 %, 7.2 h | test_integracion_dashboard.py | | |
| CI-67 | Integración | Fallas por categoría y demanda por área (3.4) | Marzo 2020 (Jefe de TI) | Impresoras 4 (67 %), Control Escolar 4 | test_integracion_dashboard.py | | |
| CI-68 | Integración | Filtro por área y edificio (3.4) | area=3 / Edificio B | 2 / 4 tickets | test_integracion_dashboard.py | | |
| CI-69 | Integración | Filtro por día y por rango (3.4) | 31/03/2020; 01/02 al 31/03 | 1 / 7 tickets | test_integracion_dashboard.py | | |
| CI-70 | Integración | Rango inválido | Hasta antes de desde | 400 y aviso | test_integracion_dashboard.py | | |
| CI-71 | Integración | Detalle de cómo se resolvió (3.4) | Marzo 2020 | Muestra la solución, excluye febrero | test_integracion_dashboard.py | | |
| CI-72 | Integración | Historial por equipo (3.4) | Impresora con 4 fallas | "Renovar equipo", 1 en taller, incidencias | test_integracion_dashboard.py | | |
| CI-73 | Integración | Exportar Excel/CSV (3.4) | Marzo 2020, área 2 | CSV con BOM, 4 filas de Impresoras | test_integracion_dashboard.py | | |
| CI-74 | Integración | Descargar PDF (3.4) | Marzo 2020 | Archivo %PDF con nombre del periodo | test_integracion_dashboard.py | | |
| CI-75 | Integración | Periodo sin tickets | Enero 2019 | Mensajes de vacío y PDF igual se genera | test_integracion_dashboard.py | | |
| CI-76 | Integración | Métricas solo para directivos y Jefe de TI | 4 roles operativos | 403 en pantalla, CSV y PDF | test_integracion_dashboard.py | | |
| CI-77 | Integración | Protección CSRF en formularios (RNF seguridad) | POST de login sin token / con token del formulario | 403 sin token; con token entra a /solicitante | test_integracion_seguridad.py | | |
| CI-78 | Integración | Límite de intentos de inicio de sesión | 3 contraseñas malas seguidas (límite de prueba = 3) | El 4.º intento responde 429 aunque la contraseña sea correcta | test_integracion_seguridad.py | | |
| CI-79 | Integración | API REST, PDF y CSV con la base local SQLite | Jefe de TI en modo SQLite | /api/salud, /api/tickets, /api/dashboard, PDF y CSV responden bien | test_integracion_seguridad.py | | |
| CI-80 | Integración | Webhook de WhatsApp protegido con token | Mensaje sin token / con token correcto | 403 sin token; 201 y folio nuevo con token | test_integracion_seguridad.py | | |
| CP-001 | Sistema (Selenium) | La página de login carga | Abrir /login | Título contiene "Iniciar sesión" | test_sistema_login.py | | |
| CP-002 | Sistema (Selenium) | Login válido Jefe de TI | jefe.ti@escuela.test / demo1234 | Consola de TI con su nombre | test_sistema_login.py | | |
| CP-003 | Sistema (Selenium) | Login inválido | no_existo@mail.com / contrasena_mala | "Credenciales incorrectas" | test_sistema_login.py | | |
| CP-004 | Sistema (Selenium) | Campos vacíos | Clic en Ingresar | Aviso de campos | test_sistema_login.py | | |
| CP-005 | Sistema (Selenium) | Cerrar sesión | Clic en Salir | Vuelve a login y bloquea páginas | test_sistema_login.py | | |
| CP-006 | Sistema (Selenium) | Login en celular | Ventana 390 px | Sin scroll horizontal | test_sistema_login.py | | |
| CP-007 | Sistema (Selenium) | Reportar falla con foto (3.1) | Formulario completo + PNG | Folio TI-…, detalle con foto y prioridad Alta | test_sistema_tickets.py | | |
| CP-008 | Sistema (Selenium) | Formulario incompleto | Clic en Enviar sin datos | Errores en título, tipo y descripción | test_sistema_tickets.py | | |
| CP-009 | Sistema (Selenium) | Seguimiento en Mis tickets (3.2) | Crear y abrir desde Mis tickets | En espera como paso actual, 3 pendientes | test_sistema_tickets.py | | |
| CP-010 | Sistema (Selenium) | Reporte por terceros (3.1) | Jefa activa terceros y elige a Jorge | Afectado Jorge, reportó Patricia | test_sistema_tickets.py | | |
| CP-011 | Sistema (Selenium) | Reportar desde el celular (RNF) | Ventana 390 px | Sin scroll horizontal y ticket creado | test_sistema_tickets.py | | |
| CP-012 | Sistema (Selenium) | Ticket ajeno bloqueado | Otra persona abre la URL | "Sin permiso" | test_sistema_tickets.py | | |
| CP-013 | Sistema (Selenium) | Jefe de TI aprueba y asigna (3.2) | Ticket de Redes, técnico sugerido | Asignado a Carlos Ruiz, sale de Por aprobar | test_sistema_ti.py | | |
| CP-014 | Sistema (Selenium) | Flujo completo entre roles (3.1 y 3.2) | Solicitante reporta, Jefe asigna a Ana | Solicitante ve En proceso y a Ana | test_sistema_ti.py | | |
| CP-015 | Sistema (Selenium) | Alerta y recordatorio de rezago (3.2) | Ticket alto con 3 días sin movimiento | Aviso, fila marcada y recordatorio enviado | test_sistema_ti.py | | |
| CP-016 | Sistema (Selenium) | Disponibilidad de técnico | Clic en Marcar no disponible | Cambia la insignia | test_sistema_ti.py | | |
| CP-017 | Sistema (Selenium) | Solicitante no entra a la consola | Abrir /ti | "Sin permiso" | test_sistema_ti.py | | |
| CP-018 | Sistema (Selenium) | Consola en celular (RNF) | Ventana 390 px | Sin scroll horizontal | test_sistema_ti.py | | |
| CP-019 | Sistema (Selenium) | Técnico lleva equipo a taller (3.2) | Elegir "Equipo en taller" | Insignia e historial actualizados | test_sistema_tecnico.py | | |
| CP-020 | Sistema (Selenium) | Resolver y guardar en repositorio (3.3) | Solución de 3 pasos | Aparece al buscar "rodillos" con 3 pasos | test_sistema_tecnico.py | | |
| CP-021 | Sistema (Selenium) | No cerrar sin documentar | Solución "Listo" | Error y sigue en proceso | test_sistema_tecnico.py | | |
| CP-022 | Sistema (Selenium) | Ciclo completo del ticket (3.1 a 3.3) | Solicitante → Jefe de TI → Técnico → Solicitante | Resuelto, taller omitido, solución visible | test_sistema_tecnico.py | | |
| CP-023 | Sistema (Selenium) | Solicitante no ve el repositorio (3.3) | Abrir /tecnico/repositorio | "Sin permiso" | test_sistema_tecnico.py | | |
| CP-024 | Sistema (Selenium) | Técnico en celular (RNF) | Ventana 390 px | Sin scroll horizontal | test_sistema_tecnico.py | | |
| CP-025 | Sistema (Selenium) | Guía resuelve el problema (autoayuda) | Inicio → Autoayuda → "No tengo internet" → Sí | 2 pasos y mensaje "Te ahorraste un ticket" | test_sistema_autoayuda.py | | |
| CP-026 | Sistema (Selenium) | Guía no funcionó → reporte (3.1) | Clic en "No" y descripción | Título/categoría precargados y folio creado | test_sistema_autoayuda.py | | |
| CP-027 | Sistema (Selenium) | Técnico publica guía y usuario la encuentra | Nueva guía "La pantalla se ve negra" | Aparece al buscar "pantalla" | test_sistema_autoayuda.py | | |
| CP-028 | Sistema (Selenium) | Campana de notificaciones (3.2) | Aviso sin leer | Contador 1, abre el ticket, contador desaparece | test_sistema_autoayuda.py | | |
| CP-029 | Sistema (Selenium) | WhatsApp crea ticket (3.1) | Jorge escribe "La impresora… no imprime" | Bot responde con folio y el ticket abre en la consola | test_sistema_autoayuda.py | | |
| CP-030 | Sistema (Selenium) | WhatsApp de número no registrado | 5599999999 | "no está registrado" y sin ticket | test_sistema_autoayuda.py | | |
| CP-031 | Sistema (Selenium) | Directivo consulta métricas del mes (3.4) | Marzo 2020 con 4 tickets | KPIs 4/4/4.0 h y gráficas | test_sistema_dashboard.py | | |
| CP-032 | Sistema (Selenium) | Filtrar por área (3.4) | Elegir Recursos Humanos → Aplicar | 1 ticket, sin Impresoras | test_sistema_dashboard.py | | |
| CP-033 | Sistema (Selenium) | Filtrar por rango de fechas (3.4) | 01/03/2020 al 10/03/2020 | Etiqueta del rango y 2 tickets | test_sistema_dashboard.py | | |
| CP-034 | Sistema (Selenium) | Historial de equipo (3.4) | Abrir la impresora INV-0002 | "Vigilar" y su historial con solución | test_sistema_dashboard.py | | |
| CP-035 | Sistema (Selenium) | Exportar CSV y PDF (3.4) | Botones de exportar | Respetan filtros; CSV con 4 filas y PDF válido | test_sistema_dashboard.py | | |
| CP-036 | Sistema (Selenium) | Permisos y dashboard en celular (RNF) | Solicitante / ventana 390 px | "Sin permiso" / sin scroll horizontal | test_sistema_dashboard.py | | |

Estado: ✅ Pasa / ⚠ Mejora / ❌ Falla. "Resultado real" y "Estado" se llenan al ejecutar.
