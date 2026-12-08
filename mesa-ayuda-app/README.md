# Mesa de Ayuda TI

Sistema web de soporte técnico (proyecto final de Ingeniería de Software).
Python + Flask + MySQL/MariaDB. Pruebas con pytest y Selenium.

## Qué hay hasta ahora

- **Fase 1:** inicio de sesión con las contraseñas del SQL (scrypt) y control por rol.
- **Fase 2:** portal del solicitante: reportar falla (tipo, urgencia, descripción,
  equipo y foto), reporte por terceros para jefes de área, "Mis tickets" y
  detalle con línea de tiempo de los 4 estados e historial.
- **Fase 3:** consola del Jefe de TI y líderes técnicos: bandeja unificada,
  por aprobar, aprobar y asignar con técnico sugerido (especialidad,
  disponibilidad, nivel y carga), notificaciones al asignar, alertas de
  rezago con recordatorio balanceado (uno al día) y disponibilidad de técnicos.
- **Fase 4:** vista del técnico: sus tickets asignados, cambio de estado en vivo
  (en proceso, equipo en taller, resuelto) con aviso al usuario, solución
  obligatoria para cerrar y repositorio interno privado por categoría con buscador.
- **Fase 5:** autoayuda "De la manita" (guías visuales paso a paso; si no funcionan,
  el reporte se abre ya precargado), centro de notificaciones con campana y
  WhatsApp simulado (un mensaje de un número registrado crea el ticket solo).
- **Fase 6:** dashboard directivo: tickets atendidos, fallas por categoría, demanda
  por área, historial por equipo con sugerencia de renovación, detalle de cómo se
  resolvió cada caso; filtros por día, mes, rango, área y edificio; descarga en
  PDF y Excel/CSV.
- **Fase 7 (versión unificada):** protección CSRF en todos los formularios, límite
  de intentos de inicio de sesión (responde 429 tras 5 fallos en 5 minutos),
  cabeceras HTTP de seguridad, API REST JSON (`/api/salud`, `/api/tickets`,
  `/api/tickets/<id>`, `/api/tecnicos/sugeridos/<id>`, `/api/dashboard`,
  `/api/whatsapp/webhook` con token) y modo local con SQLite para probar sin MySQL.
- Estilos tomados del diseño de Figma (colores, iconos, insignias de estado).
- 171 casos de prueba (unitarias, integración y Selenium).

## Instalación (Windows con XAMPP)

1. Abre XAMPP y enciende **MySQL**.
2. En phpMyAdmin (http://localhost/phpmyadmin) ve a **Importar** y sube
   `sql/mesa_ayuda.sql`. Ojo: borra y recrea la base `mesa_ayuda`.
   Opcional: después importa también `sql/datos_demo.sql` (6 meses de historial,
   más áreas, usuarios, equipos y guías) para que el dashboard se vea lleno.
   Solo agrega datos; las pruebas pasan con o sin ellos.
3. Instala Python 3.11 o más nuevo (marca "Add python to PATH" y "pip").
4. En una terminal dentro de esta carpeta:

   ```
   python -m venv venv
   venv\Scripts\activate
   pip install -r requirements.txt
   python run.py
   ```

   En Mac/Linux la activación es `source venv/bin/activate`.
5. Abre http://localhost:5000 (o haz doble clic en `iniciar_local.bat`, que
   activa el venv y arranca el servidor).

Si tu MySQL tiene contraseña o otro usuario, antes de `python run.py`:

```
set DB_USER=mi_usuario
set DB_PASSWORD=mi_contrasena
```

### Base de datos: MySQL o SQLite

`DB_ENGINE` decide qué base usar:

- `auto` (por defecto): usa MySQL; si MySQL no está encendido, arranca con una
  base SQLite local (`sql/mesa_ayuda_local.db`) con los datos mínimos y botones
  de acceso rápido en el login. Sirve para enseñar la app en una compu sin XAMPP.
- `mysql`: solo MySQL. **Úsenlo para la entrega y la presentación**, así si
  XAMPP está apagado se ve el error en vez de abrir la base de prueba vacía.
- `sqlite`: solo la base local.

```
set DB_ENGINE=mysql
```

En un servidor real definan también `SECRET_KEY` (clave larga aleatoria),
`DEMO_LOGIN=0` y, si conectan WhatsApp, `WHATSAPP_WEBHOOK_TOKEN`.

## Usuarios de prueba (contraseña de todos: `demo1234`)

| Correo | Rol | Entra a |
|---|---|---|
| usuario@escuela.test | Solicitante | /solicitante |
| jefa.escolar@escuela.test | Jefe de área | /solicitante |
| tecnico@escuela.test | Técnico | /tecnico |
| becario@escuela.test | Técnico (servicio social) | /tecnico |
| lider.redes@escuela.test | Líder técnico | /ti |
| jefe.ti@escuela.test | Jefe de TI | /ti |
| directora@escuela.test | Directivo | /directivo |

## Pruebas

```
pytest tests --ignore=tests/selenium -v   # unitarias + integración (MySQL encendido)
pytest tests/selenium -v                  # sistema con Selenium (Google Chrome)
set NAVEGADOR=edge                        # opcional: usar Microsoft Edge en vez de Chrome
```

Las pruebas de Selenium levantan la app solas en el puerto 5055 y guardan
una captura de cada caso en `evidencias_pruebas/` para el reporte.
La matriz de casos está en `docs/matriz_pruebas.md`.

### Reporte de pruebas en Word

```
pytest tests -v --junitxml=evidencias_pruebas/resultados.xml
python docs/generar_reporte.py
```

Genera `docs/Reporte_de_pruebas.docx` con ambiente, resumen, matriz de casos
(ISO 29119), defectos, capturas de Selenium y la decisión de liberación.
Vuelvan a correrlo en cada fase: sirve como prueba de regresión.

## Estructura

```
run.py               arranca el servidor
iniciar_local.bat    arranque con doble clic en Windows
config.py            datos de conexión (variables de entorno)
app/__init__.py      crea la app Flask
app/db.py            conexión a MySQL (o SQLite local)
app/seguridad.py     contraseñas (scrypt), tokens CSRF y límite de intentos
app/roles.py         a qué pantalla va cada rol
app/auth.py          login, logout y decorador @login_requerido
app/principal.py     pantallas de inicio por rol
app/tickets.py       Fase 2: reportar fallas y seguimiento
app/ti.py            Fase 3: consola del Jefe de TI
app/tecnico.py       Fase 4: vista del técnico y repositorio interno
app/autoayuda.py     Fase 5: autoayuda, notificaciones y WhatsApp simulado
app/dashboard.py     Fase 6: dashboard directivo y exportación CSV
app/reporte_pdf.py   Fase 6: reporte PDF (fpdf2, con respaldo sin librerías)
app/api.py           Fase 7: API REST JSON
app/templates/       HTML (Jinja)
app/static/css/      estilos con los colores del diseño
sql/mesa_ayuda.sql   base de datos (con 2 ajustes al original + 3 índices)
sql/datos_demo.sql   datos de demostración opcionales (solo INSERT)
uploads/             fotos que suben los usuarios (se crea sola)
tests/               pruebas
```

## Cambios al SQL original

1. `SET NAMES utf8mb4;` al inicio para que los acentos no se rompan al importar.
2. `fecha_ultima_actualizacion` ahora tiene `ON UPDATE CURRENT_TIMESTAMP`,
   necesario para que funcione la vista de tickets rezagados.
3. Índices extra en `tickets` (técnico, área y equipo) para que la consola y el
   dashboard respondan rápido con muchos tickets. No cambian datos.

## Pendiente

- Conexión real con WhatsApp Business (el webhook ya existe en `/api/whatsapp/webhook`).
- Pantalla para dar de alta usuarios, áreas y equipos.
