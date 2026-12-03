// ============================================================================
// MOTOR DE TRAZABILIDAD Y BITÁCORA DE AUDITORÍA FORENSE
// Registra cada acción relevante con usuario, rol, IP, módulo y hash SHA-256
// ============================================================================

const crypto = require('crypto');

const MAX_LOG_ENTRIES = 2000;

/**
 * Extrae la dirección IP del cliente desde la petición Express o Socket
 */
function extractClientIP(req) {
  if (!req) return '127.0.0.1';
  const forwarded = req.headers && (req.headers['x-forwarded-for'] || req.headers['x-real-ip']);
  if (forwarded) {
    return String(forwarded).split(',')[0].trim();
  }
  const remote = (req.socket && req.socket.remoteAddress) || (req.connection && req.connection.remoteAddress) || req.ip || '127.0.0.1';
  return String(remote).replace(/^::ffff:/, '');
}

/**
 * Extrae el actor (usuario y rol) desde headers personalizados o body de la petición
 */
function extractActorFromReq(req, fallbackUser = 'Sistema', fallbackRole = 'Automático') {
  if (!req) return { usuario: fallbackUser, rol: fallbackRole };
  const hUser = req.headers && req.headers['x-audit-user'];
  const hRole = req.headers && req.headers['x-audit-role'];
  if (hUser) {
    return {
      usuario: decodeURIComponent(String(hUser)),
      rol: hRole ? decodeURIComponent(String(hRole)) : fallbackRole
    };
  }
  return { usuario: fallbackUser, rol: fallbackRole };
}

/**
 * Registra un evento en db.bitacora (si se pasa un objeto db abierto lo muta sin doble escritura;
 * si no se pasa db, utiliza readDB y writeDB automáticamente).
 */
function registrarEventoBitacora({
  db = null,
  readDB = null,
  writeDB = null,
  io = null,
  req = null,
  usuario = null,
  rol = null,
  modulo = 'SISTEMA',
  accion = 'EVENTO',
  severidad = 'INFO', // INFO | EXITO | ADVERTENCIA | CRITICO
  detalle = '',
  metadatos = {}
}) {
  const autoSave = !db;
  const targetDB = db || (typeof readDB === 'function' ? readDB() : null);
  if (!targetDB) return null;

  if (!Array.isArray(targetDB.bitacora)) {
    targetDB.bitacora = [];
  }

  const actorReq = extractActorFromReq(req, 'Sistema', 'Operación Interna');
  const actorUsuario = usuario || actorReq.usuario;
  const actorRol = rol || actorReq.rol;
  const ip = extractClientIP(req);
  const fecha = new Date().toISOString();

  // Secuencia correlativa y cadena de hash SHA-256 para integridad forense
  const prevEntry = targetDB.bitacora[0] || null;
  const prevSeq = prevEntry && prevEntry.secuencia ? prevEntry.secuencia : targetDB.bitacora.length;
  const secuencia = prevSeq + 1;
  const prevHash = prevEntry && prevEntry.hashIntegridad ? prevEntry.hashIntegridad : 'GENESIS-CHIVO-2026';

  const payloadFirma = `${prevHash}|${secuencia}|${fecha}|${actorUsuario}|${modulo}|${accion}|${detalle}`;
  const hashIntegridad = crypto.createHash('sha256').update(payloadFirma).digest('hex').slice(0, 16).toUpperCase();

  const registro = {
    id: `LOG-${String(secuencia).padStart(6, '0')}`,
    secuencia,
    fecha,
    usuario: actorUsuario,
    rol: actorRol,
    ip,
    modulo: String(modulo).toUpperCase(),
    accion: String(accion).toUpperCase(),
    severidad: String(severidad).toUpperCase(),
    detalle: String(detalle || ''),
    metadatos: metadatos || {},
    hashIntegridad
  };

  targetDB.bitacora.unshift(registro);

  // Política de retención en JSON
  if (targetDB.bitacora.length > MAX_LOG_ENTRIES) {
    targetDB.bitacora = targetDB.bitacora.slice(0, MAX_LOG_ENTRIES);
  }

  if (autoSave && typeof writeDB === 'function') {
    writeDB(targetDB);
  }

  if (io && typeof io.emit === 'function') {
    io.emit('bitacora_actualizada', registro);
  }

  return registro;
}

/**
 * Verifica la integridad de la cadena de hashes de la bitácora
 */
function verificarIntegridadBitacora(bitacora = []) {
  if (!Array.isArray(bitacora) || bitacora.length === 0) {
    return { valida: true, totalVerificados: 0, alterados: [] };
  }

  // bitacora está ordenada del más reciente [0] al más antiguo [n-1]
  const cronologica = [...bitacora].reverse();
  const alterados = [];

  for (let i = 0; i < cronologica.length; i++) {
    const entry = cronologica[i];
    const prevHash = i === 0 ? 'GENESIS-CHIVO-2026' : cronologica[i - 1].hashIntegridad;
    const payload = `${prevHash}|${entry.secuencia}|${entry.fecha}|${entry.usuario}|${entry.modulo}|${entry.accion}|${entry.detalle}`;
    const expected = crypto.createHash('sha256').update(payload).digest('hex').slice(0, 16).toUpperCase();
    if (entry.hashIntegridad !== expected) {
      alterados.push(entry.id);
    }
  }

  return {
    valida: alterados.length === 0,
    totalVerificados: cronologica.length,
    alterados
  };
}

module.exports = {
  extractClientIP,
  extractActorFromReq,
  registrarEventoBitacora,
  verificarIntegridadBitacora
};
