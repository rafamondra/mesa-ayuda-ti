// Registro e inicio de sesión con Supabase (tabla tbl_usuarios + funciones RPC)
// y persistencia básica con localStorage.
const CLAVE_SESION = "mesaAyuda.sesion";       // datos del usuario que inició sesión
const CLAVE_CORREO = "mesaAyuda.ultimoCorreo"; // "Recordar mi correo"
const CLAVE_BORRADOR = "mesaAyuda.borrador";   // borrador de reporte en home

const sb = window.supabase.createClient(window.SUPABASE_URL, window.SUPABASE_ANON_KEY);

function mostrar(id, texto, tipo) {
  const el = document.getElementById(id);
  el.textContent = texto;
  el.className = "msg " + tipo;
}

function guardarSesion(datos) { localStorage.setItem(CLAVE_SESION, JSON.stringify(datos)); }
function leerSesion() { try { return JSON.parse(localStorage.getItem(CLAVE_SESION)); } catch { return null; } }
function borrarSesion() { localStorage.removeItem(CLAVE_SESION); }

// Módulo de registro de usuarios: INSERT en tbl_usuarios mediante registrar_usuario()
async function registrar(e) {
  e.preventDefault();
  const nombre = document.getElementById("txtNombre").value.trim();
  const correo = document.getElementById("txtCorreo").value.trim().toLowerCase();
  const area = document.getElementById("selArea").value;
  const c1 = document.getElementById("txtContrasena").value;
  const c2 = document.getElementById("txtConfirmar").value;
  if (!nombre || !correo || !area || !c1) return mostrar("mensaje", "Llena todos los campos.", "err");
  if (!/^\S+@\S+\.\S+$/.test(correo)) return mostrar("mensaje", "Escribe un correo válido.", "err");
  if (c1.length < 8) return mostrar("mensaje", "La contraseña debe tener al menos 8 caracteres.", "err");
  if (c1 !== c2) return mostrar("mensaje", "Las contraseñas no coinciden.", "err");
  const btn = document.getElementById("btnRegistrar"); btn.disabled = true;
  const { data, error } = await sb.rpc("registrar_usuario",
    { p_nombre: nombre, p_correo: correo, p_area: area, p_contrasena: c1 });
  btn.disabled = false;
  if (error) return mostrar("mensaje", "No se pudo registrar: " + error.message, "err");
  localStorage.setItem(CLAVE_CORREO, correo);
  guardarSesion(data);
  location.href = "home.html";
}

// Módulo de inicio de sesión: valida las credenciales en Supabase con validar_credenciales()
async function iniciarSesion(e) {
  e.preventDefault();
  const correo = document.getElementById("txtCorreo").value.trim().toLowerCase();
  const contrasena = document.getElementById("txtContrasena").value;
  if (!correo || !contrasena) return mostrar("mensaje", "Escribe tu correo y tu contraseña.", "err");
  const btn = document.getElementById("btnIngresar"); btn.disabled = true;
  const { data, error } = await sb.rpc("validar_credenciales", { p_correo: correo, p_contrasena: contrasena });
  btn.disabled = false;
  if (error) return mostrar("mensaje", "No hay conexión con el servidor. Intenta de nuevo.", "err");
  if (!data) return mostrar("mensaje", "Credenciales incorrectas", "err");
  guardarSesion(data);
  if (document.getElementById("chkRecordar").checked) localStorage.setItem(CLAVE_CORREO, correo);
  else localStorage.removeItem(CLAVE_CORREO);
  location.href = "home.html";
}

function cerrarSesion() {
  borrarSesion();
  location.href = "login.html?salida=1";
}

function protegerPagina() {
  const s = leerSesion();
  if (!s) { location.href = "login.html"; return null; }
  return s;
}
