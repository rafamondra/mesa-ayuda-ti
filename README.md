# Sistema web de Mesa de Ayuda TI

**Universidad Nacional Autónoma de México · Facultad de Ingeniería**
Ingeniería de Software · Grupo 6 · Semestre 2027-1 · Profesor: Ing. Marco Antonio Delgado González

**Equipo 1 · Toxicbrainz**

| Integrante | Rol |
|---|---|
| Carrillo Landa Octavio Ali | Project Manager |
| Pérez Ruíz Ashley Julissa | Desarrolladora de software |
| Mondragón Sánchez Rafael | Analista de requerimientos, desarrollador de software y tester |
| López Ibáñez Rubén | Tester y analista de requerimientos |

## Enlaces

- Portal desplegado en GitHub Pages: https://rafamondra.github.io/mesa-ayuda-ti/
- Diseño en Figma: https://www.figma.com/design/BI4w7KS41ZRQcJnbuwX4lP/Sistema-de-Soporte-Tecnico?node-id=0-1
- Documento principal: [`documentacion/`](documentacion/)

## Contenido del repositorio

| Carpeta | Qué contiene |
|---|---|
| `docs/` | Portal web publicado en GitHub Pages: `login.html`, `registro.html`, `home.html`. Usa Supabase para registrar usuarios y validar credenciales, y localStorage para la sesión, el último correo y el borrador del reporte. |
| `supabase/supabase.sql` | Tabla `tbl_usuarios` y funciones `registrar_usuario` / `validar_credenciales` (contraseñas cifradas con bcrypt). |
| `pruebas_portal/` | Pruebas Selenium WebDriver + Python del login del portal. |
| `mesa-ayuda-app/` | Sistema completo (7 fases): Python + Flask + MariaDB/MySQL. Portal del solicitante, consola del Jefe de TI, vista del técnico, autoayuda, notificaciones, WhatsApp simulado, dashboard con PDF/CSV, API, CSRF y límite de intentos. |
| `mesa-ayuda-app/tests/` | 171 casos de prueba: unitarias, integración y sistema con **Selenium WebDriver** (`tests/selenium/test_sistema_login.py` y demás). |
| `documentacion/` | Documento principal en PDF y archivos complementarios. |

## Sistema completo (instalación local en Windows)

```
cd mesa-ayuda-app
py -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
REM importar sql\mesa_ayuda.sql en MariaDB/MySQL (XAMPP)
set DB_ENGINE=mysql
py run.py
```

Pruebas: `py -m pytest -v` (requiere Google Chrome para las de Selenium). Más detalle en `mesa-ayuda-app/README.md`.

## Portal (GitHub Pages + Supabase)

1. En Supabase > SQL Editor ejecutar `supabase/supabase.sql`.
2. Poner la Project URL y la anon key en `docs/js/config.js`.
3. GitHub > Settings > Pages > Deploy from a branch > `main` / `/docs`.

Pruebas del portal:

```
py -m pip install selenium pytest
set PORTAL_URL=https://rafamondra.github.io/mesa-ayuda-ti/
py -m pytest pruebas_portal -v
```
