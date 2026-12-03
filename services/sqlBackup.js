// ============================================================================
// MOTOR DE AUTO-BACKUP .SQL EXCLUSIVO EN LA NUBE (GOOGLE DRIVE VÍA APPS SCRIPT)
// Genera dumps relacionales .SQL en memoria (DDL + DML + SHA-256) y los aloja
// directamente en una carpeta de Google Drive (cero escritura en disco local).
// ============================================================================

const crypto = require('crypto');
const path = require('path');

function getCloudConfig(db = null) {
  const fromDb = db && db.backupConfig && db.backupConfig.driveWebhookUrl
    ? String(db.backupConfig.driveWebhookUrl).trim()
    : '';
  const fromEnv = (process.env.GDRIVE_WEBHOOK_URL || '').trim();
  const webhookUrl = fromDb || fromEnv;
  const urlValida = /^https:\/\/script\.google\.com\/macros\/s\/[^/]+\/exec/i.test(webhookUrl);

  return {
    configured: Boolean(urlValida),
    webhookUrl: urlValida ? webhookUrl : '',
    folderName: (db && db.backupConfig && db.backupConfig.driveFolderName) || 'Backups_SQL_Chivo_al_Campo',
    folderUrl: (db && db.backupConfig && db.backupConfig.driveFolderUrl) || null,
    provider: 'Google Drive (Solo Nube)'
  };
}

function assertConfigured(db) {
  const cfg = getCloudConfig(db);
  if (!cfg.configured) {
    throw new Error('Google Drive no está vinculado aún. Pegue la URL de Google Apps Script (/exec) en la pestaña Auto-Backup .SQL y guarde.');
  }
  return cfg;
}

/**
 * Escapa de forma segura un valor JS a literal SQL estándar
 */
function sqlVal(val) {
  if (val === null || val === undefined) return 'NULL';
  if (typeof val === 'boolean') return val ? '1' : '0';
  if (typeof val === 'number') return Number.isFinite(val) ? String(val) : 'NULL';
  if (typeof val === 'object') {
    const jsonStr = JSON.stringify(val);
    return `'${jsonStr.replace(/\\/g, '\\\\').replace(/'/g, "''")}'`;
  }
  const str = String(val)
    .replace(/\\/g, '\\\\')
    .replace(/'/g, "''")
    .replace(/\r/g, '\\r')
    .replace(/\n/g, '\\n');
  return `'${str}'`;
}

/**
 * Construye el contenido íntegro de un archivo .SQL (DDL + DML + transacción) en memoria
 */
function buildSqlDump(db, { tipo = 'AUTOMATICO', generadoPor = 'Auto-Backup Google Drive' } = {}) {
  const now = new Date();
  const isoNow = now.toISOString();
  const rest = db.restaurante || {};
  const cloudCfg = getCloudConfig(db);
  const lines = [];

  lines.push('-- ============================================================================');
  lines.push('-- RESPALDO OFICIAL EN GOOGLE DRIVE (.SQL) - RESTAURANTE CHIVO AL CAMPO SRL');
  lines.push('-- Universidad Tecnológica de Santiago (UTESA) - Proyecto Integrador');
  lines.push('-- ============================================================================');
  lines.push(`-- Empresa:          ${rest.nombre || 'Restaurante Chivo al Campo SRL'}`);
  lines.push(`-- RNC DGII:         ${rest.rnc || '132-90740-1'}`);
  lines.push(`-- Fecha Generación: ${isoNow}`);
  lines.push(`-- Destino Nube:     Google Drive / ${cloudCfg.folderName}`);
  lines.push(`-- Tipo de Respaldo: ${tipo}`);
  lines.push(`-- Generado Por:     ${generadoPor}`);
  lines.push('-- Estándar SQL:     ANSI SQL / MySQL 8.0+ / MariaDB / PostgreSQL compatible');
  lines.push('-- ============================================================================');
  lines.push('');
  lines.push('SET NAMES utf8mb4;');
  lines.push('SET FOREIGN_KEY_CHECKS = 0;');
  lines.push('START TRANSACTION;');
  lines.push('');

  // 1. Tabla restaurante
  lines.push('-- 1. Configuración Institucional del Restaurante');
  lines.push(`CREATE TABLE IF NOT EXISTS restaurante (
  id INT PRIMARY KEY,
  nombre VARCHAR(180) NOT NULL,
  rnc VARCHAR(30) NOT NULL,
  direccion VARCHAR(255),
  telefono VARCHAR(40),
  email VARCHAR(120),
  itbis_porcentaje DECIMAL(5,4) DEFAULT 0.1800,
  propina_legal_porcentaje DECIMAL(5,4) DEFAULT 0.1000
);`);
  lines.push('DELETE FROM restaurante;');
  lines.push(
    `INSERT INTO restaurante (id, nombre, rnc, direccion, telefono, email, itbis_porcentaje, propina_legal_porcentaje) VALUES (1, ${sqlVal(rest.nombre)}, ${sqlVal(rest.rnc)}, ${sqlVal(rest.direccion)}, ${sqlVal(rest.telefono)}, ${sqlVal(rest.email)}, ${sqlVal(rest.itbisPorcentaje ?? 0.18)}, ${sqlVal(rest.propinaLegalPorcentaje ?? 0.10)});`
  );
  lines.push('');

  // 2. Tabla ncf_config
  const ncf = db.ncfConfig || {};
  lines.push('-- 2. Secuencias Fiscales Electrónicas DGII (Ley 32-23)');
  lines.push(`CREATE TABLE IF NOT EXISTS ncf_config (
  id INT PRIMARY KEY,
  e31_prefijo VARCHAR(10),
  e31_secuencia INT DEFAULT 0,
  e32_prefijo VARCHAR(10),
  e32_secuencia INT DEFAULT 0,
  e34_prefijo VARCHAR(10),
  e34_secuencia INT DEFAULT 0
);`);
  lines.push('DELETE FROM ncf_config;');
  lines.push(
    `INSERT INTO ncf_config (id, e31_prefijo, e31_secuencia, e32_prefijo, e32_secuencia, e34_prefijo, e34_secuencia) VALUES (1, ${sqlVal(ncf.E31_prefijo || 'E31')}, ${sqlVal(ncf.E31_secuencia || 0)}, ${sqlVal(ncf.E32_prefijo || 'E32')}, ${sqlVal(ncf.E32_secuencia || 0)}, ${sqlVal(ncf.E34_prefijo || 'E34')}, ${sqlVal(ncf.E34_secuencia || 0)});`
  );
  lines.push('');

  // 3. Tabla usuarios
  const usuarios = db.usuarios || [];
  lines.push(`-- 3. Usuarios del Sistema y Seguridad 2FA (${usuarios.length} registros)`);
  lines.push(`CREATE TABLE IF NOT EXISTS usuarios (
  id INT PRIMARY KEY,
  usuario VARCHAR(60) NOT NULL UNIQUE,
  password_hash VARCHAR(128) NOT NULL,
  nombre VARCHAR(120) NOT NULL,
  rol VARCHAR(60) NOT NULL,
  email VARCHAR(120),
  totp_enabled TINYINT(1) DEFAULT 0,
  totp_activado_en VARCHAR(40)
);`);
  lines.push('DELETE FROM usuarios;');
  usuarios.forEach(u => {
    lines.push(
      `INSERT INTO usuarios (id, usuario, password_hash, nombre, rol, email, totp_enabled, totp_activado_en) VALUES (${sqlVal(u.id)}, ${sqlVal(u.usuario)}, ${sqlVal(u.passwordHash || '')}, ${sqlVal(u.nombre)}, ${sqlVal(u.rol)}, ${sqlVal(u.email)}, ${sqlVal(Boolean(u.totpEnabled))}, ${sqlVal(u.totpActivadoEn || null)});`
    );
  });
  lines.push('');

  // 4. Tabla mesas
  const mesas = db.mesas || [];
  lines.push(`-- 4. Mesas del Salón (${mesas.length} registros)`);
  lines.push(`CREATE TABLE IF NOT EXISTS mesas (
  id INT PRIMARY KEY,
  nombre VARCHAR(60) NOT NULL,
  capacidad INT DEFAULT 4,
  estado VARCHAR(30) DEFAULT 'disponible'
);`);
  lines.push('DELETE FROM mesas;');
  mesas.forEach(m => {
    lines.push(
      `INSERT INTO mesas (id, nombre, capacidad, estado) VALUES (${sqlVal(m.id)}, ${sqlVal(m.nombre)}, ${sqlVal(m.capacidad)}, ${sqlVal(m.estado)});`
    );
  });
  lines.push('');

  // 5. Tabla platos
  const platos = db.platos || [];
  lines.push(`-- 5. Catálogo Gastronómico de Platos (${platos.length} registros)`);
  lines.push(`CREATE TABLE IF NOT EXISTS platos (
  id INT PRIMARY KEY,
  nombre VARCHAR(140) NOT NULL,
  categoria VARCHAR(60),
  precio DECIMAL(10,2) NOT NULL,
  descripcion TEXT,
  imagen VARCHAR(255),
  disponible TINYINT(1) DEFAULT 1
);`);
  lines.push('DELETE FROM platos;');
  platos.forEach(p => {
    lines.push(
      `INSERT INTO platos (id, nombre, categoria, precio, descripcion, imagen, disponible) VALUES (${sqlVal(p.id)}, ${sqlVal(p.nombre)}, ${sqlVal(p.categoria)}, ${sqlVal(p.precio)}, ${sqlVal(p.descripcion)}, ${sqlVal(p.imagen)}, ${sqlVal(p.disponible !== false)});`
    );
  });
  lines.push('');

  // 6. Tabla pedidos
  const pedidos = db.pedidos || [];
  lines.push(`-- 6. Comandas y Pedidos KDS (${pedidos.length} registros)`);
  lines.push(`CREATE TABLE IF NOT EXISTS pedidos (
  id VARCHAR(40) PRIMARY KEY,
  mesa_id INT,
  mesa_nombre VARCHAR(60),
  estatus VARCHAR(30),
  pagado TINYINT(1) DEFAULT 0,
  total DECIMAL(12,2) DEFAULT 0.00,
  fecha VARCHAR(40),
  items_json TEXT
);`);
  lines.push('DELETE FROM pedidos;');
  pedidos.forEach(p => {
    lines.push(
      `INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES (${sqlVal(p.id)}, ${sqlVal(p.mesaId)}, ${sqlVal(p.mesaNombre)}, ${sqlVal(p.estatus || p.estado)}, ${sqlVal(Boolean(p.pagado))}, ${sqlVal(p.total || 0)}, ${sqlVal(p.fecha)}, ${sqlVal(p.items || [])});`
    );
  });
  lines.push('');

  // 7. Tabla facturas
  const facturas = db.facturas || [];
  lines.push(`-- 7. Facturas Fiscales Electrónicas e-CF DGII (${facturas.length} registros)`);
  lines.push(`CREATE TABLE IF NOT EXISTS facturas (
  id VARCHAR(40) PRIMARY KEY,
  ncf VARCHAR(30) NOT NULL,
  tipo_comprobante VARCHAR(10),
  fecha VARCHAR(40),
  mesa_id INT,
  rnc_cliente VARCHAR(30),
  razon_social VARCHAR(180),
  subtotal DECIMAL(12,2),
  itbis DECIMAL(12,2),
  propina DECIMAL(12,2),
  total DECIMAL(12,2),
  metodo_pago VARCHAR(50),
  estado_pago VARCHAR(30),
  anulada TINYINT(1) DEFAULT 0,
  ncf_nota_credito VARCHAR(30),
  items_json TEXT
);`);
  lines.push('DELETE FROM facturas;');
  facturas.forEach(f => {
    lines.push(
      `INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES (${sqlVal(f.id)}, ${sqlVal(f.encf || f.ncf)}, ${sqlVal(f.tipoComprobante || 'E32')}, ${sqlVal(f.fecha)}, ${sqlVal(f.mesaId)}, ${sqlVal(f.rncCliente || null)}, ${sqlVal(f.razonSocial || null)}, ${sqlVal(f.subtotal || 0)}, ${sqlVal(f.itbis || 0)}, ${sqlVal(f.propina || 0)}, ${sqlVal(f.total || 0)}, ${sqlVal(f.metodoPago || 'Efectivo')}, ${sqlVal(f.estadoPago || 'PAGADO')}, ${sqlVal(Boolean(f.anulada))}, ${sqlVal(f.ncfNotaCredito || null)}, ${sqlVal(f.items || [])});`
    );
  });
  lines.push('');

  // 8. Tabla notas_credito
  const notas = db.notasCredito || [];
  lines.push(`-- 8. Notas de Crédito Electrónicas E34 (${notas.length} registros)`);
  lines.push(`CREATE TABLE IF NOT EXISTS notas_credito (
  id VARCHAR(40) PRIMARY KEY,
  factura_id VARCHAR(40),
  ncf_modificado VARCHAR(30),
  encf VARCHAR(30),
  fecha VARCHAR(40),
  motivo VARCHAR(255),
  monto_total DECIMAL(12,2),
  rnc_cliente VARCHAR(30),
  razon_social VARCHAR(180)
);`);
  lines.push('DELETE FROM notas_credito;');
  notas.forEach(nc => {
    lines.push(
      `INSERT INTO notas_credito (id, factura_id, ncf_modificado, encf, fecha, motivo, monto_total, rnc_cliente, razon_social) VALUES (${sqlVal(nc.id)}, ${sqlVal(nc.facturaId)}, ${sqlVal(nc.ncfModificado)}, ${sqlVal(nc.encf)}, ${sqlVal(nc.fecha)}, ${sqlVal(nc.motivo)}, ${sqlVal(nc.montoTotal || 0)}, ${sqlVal(nc.rncCliente || null)}, ${sqlVal(nc.razonSocial || null)});`
    );
  });
  lines.push('');

  // 9. Tabla inventario
  const inventario = db.inventario || [];
  lines.push(`-- 9. Inventario de Insumos y Almacén (${inventario.length} registros)`);
  lines.push(`CREATE TABLE IF NOT EXISTS inventario (
  id INT PRIMARY KEY,
  nombre VARCHAR(140) NOT NULL,
  categoria VARCHAR(60),
  cantidad DECIMAL(10,2) DEFAULT 0,
  unidad VARCHAR(30),
  stock_minimo DECIMAL(10,2) DEFAULT 0,
  costo_unitario DECIMAL(10,2) DEFAULT 0,
  proveedor VARCHAR(140)
);`);
  lines.push('DELETE FROM inventario;');
  inventario.forEach(inv => {
    lines.push(
      `INSERT INTO inventario (id, nombre, categoria, cantidad, unidad, stock_minimo, costo_unitario, proveedor) VALUES (${sqlVal(inv.id)}, ${sqlVal(inv.nombre)}, ${sqlVal(inv.categoria)}, ${sqlVal(inv.cantidad ?? inv.stock ?? 0)}, ${sqlVal(inv.unidad)}, ${sqlVal(inv.stockMinimo ?? inv.minimo ?? 0)}, ${sqlVal(inv.costoUnitario ?? inv.costo ?? 0)}, ${sqlVal(inv.proveedor || null)});`
    );
  });
  lines.push('');

  // 10. Tabla movimientos_inventario
  const movs = db.movimientosInventario || [];
  lines.push(`-- 10. Kardex de Movimientos de Inventario (${movs.length} registros)`);
  lines.push(`CREATE TABLE IF NOT EXISTS movimientos_inventario (
  id VARCHAR(50) PRIMARY KEY,
  insumo_id INT,
  insumo_nombre VARCHAR(140),
  tipo VARCHAR(30),
  cantidad DECIMAL(10,2),
  motivo VARCHAR(255),
  fecha VARCHAR(40)
);`);
  lines.push('DELETE FROM movimientos_inventario;');
  movs.forEach((m, idx) => {
    lines.push(
      `INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES (${sqlVal(m.id || `MOV-${idx + 1}`)}, ${sqlVal(m.insumoId || null)}, ${sqlVal(m.insumoNombre || m.insumo || '')}, ${sqlVal(m.tipo || 'MOV')}, ${sqlVal(m.cantidad || 0)}, ${sqlVal(m.motivo || m.referencia || '')}, ${sqlVal(m.fecha || null)});`
    );
  });
  lines.push('');

  // 11. Tabla empleados
  const empleados = db.empleados || [];
  lines.push(`-- 11. Personal y Nómina de Empleados (${empleados.length} registros)`);
  lines.push(`CREATE TABLE IF NOT EXISTS empleados (
  id INT PRIMARY KEY,
  nombre VARCHAR(140) NOT NULL,
  cedula VARCHAR(30),
  cargo VARCHAR(80),
  turno VARCHAR(60),
  telefono VARCHAR(40),
  estado VARCHAR(30)
);`);
  lines.push('DELETE FROM empleados;');
  empleados.forEach(e => {
    lines.push(
      `INSERT INTO empleados (id, nombre, cedula, cargo, turno, telefono, estado) VALUES (${sqlVal(e.id)}, ${sqlVal(e.nombre)}, ${sqlVal(e.cedula || null)}, ${sqlVal(e.cargo)}, ${sqlVal(e.turno)}, ${sqlVal(e.telefono || null)}, ${sqlVal(e.estado || 'Activo')});`
    );
  });
  lines.push('');

  // 12. Tabla proveedores
  const proveedores = db.proveedores || [];
  lines.push(`-- 12. Directorio de Suplidores Locales (${proveedores.length} registros)`);
  lines.push(`CREATE TABLE IF NOT EXISTS proveedores (
  id INT PRIMARY KEY,
  nombre VARCHAR(160) NOT NULL,
  rnc VARCHAR(30),
  categoria VARCHAR(80),
  contacto VARCHAR(120),
  telefono VARCHAR(40),
  direccion VARCHAR(200),
  dias_entrega VARCHAR(80)
);`);
  lines.push('DELETE FROM proveedores;');
  proveedores.forEach(p => {
    lines.push(
      `INSERT INTO proveedores (id, nombre, rnc, categoria, contacto, telefono, direccion, dias_entrega) VALUES (${sqlVal(p.id)}, ${sqlVal(p.nombre)}, ${sqlVal(p.rnc || null)}, ${sqlVal(p.categoria || null)}, ${sqlVal(p.contacto || null)}, ${sqlVal(p.telefono || null)}, ${sqlVal(p.direccion || null)}, ${sqlVal(p.diasEntrega || null)});`
    );
  });
  lines.push('');

  // 13. Tabla bitacora_auditoria
  const bitacora = db.bitacora || [];
  lines.push(`-- 13. Bitácora de Trazabilidad y Auditoría (${bitacora.length} registros)`);
  lines.push(`CREATE TABLE IF NOT EXISTS bitacora_auditoria (
  id VARCHAR(30) PRIMARY KEY,
  secuencia INT,
  fecha VARCHAR(40),
  usuario VARCHAR(100),
  rol VARCHAR(60),
  ip VARCHAR(60),
  modulo VARCHAR(50),
  accion VARCHAR(80),
  severidad VARCHAR(20),
  detalle TEXT,
  hash_integridad VARCHAR(32)
);`);
  lines.push('DELETE FROM bitacora_auditoria;');
  bitacora.forEach(b => {
    lines.push(
      `INSERT INTO bitacora_auditoria (id, secuencia, fecha, usuario, rol, ip, modulo, accion, severidad, detalle, hash_integridad) VALUES (${sqlVal(b.id)}, ${sqlVal(b.secuencia)}, ${sqlVal(b.fecha)}, ${sqlVal(b.usuario)}, ${sqlVal(b.rol)}, ${sqlVal(b.ip)}, ${sqlVal(b.modulo)}, ${sqlVal(b.accion)}, ${sqlVal(b.severidad)}, ${sqlVal(b.detalle)}, ${sqlVal(b.hashIntegridad)});`
    );
  });
  lines.push('');

  lines.push('COMMIT;');
  lines.push('SET FOREIGN_KEY_CHECKS = 1;');

  const bodySql = lines.join('\n') + '\n';
  const sha256 = crypto.createHash('sha256').update(bodySql, 'utf8').digest('hex').toUpperCase();
  const finalSql = `${bodySql}-- SHA-256 INTEGRIDAD DEL ARCHIVO: ${sha256}\n-- FIN DEL RESPALDO SQL EN GOOGLE DRIVE\n`;

  const totalRegistros =
    1 + 1 + usuarios.length + mesas.length + platos.length + pedidos.length +
    facturas.length + notas.length + inventario.length + movs.length +
    empleados.length + proveedores.length + bitacora.length;

  return {
    sql: finalSql,
    sha256,
    totalTablas: 13,
    totalRegistros
  };
}

function sanitizeFilename(filename) {
  const safeName = path.basename(String(filename || ''));
  if (!safeName.endsWith('.sql') || safeName.includes('..') || !/^[a-zA-Z0-9._-]+$/.test(safeName)) {
    return null;
  }
  return safeName;
}

async function callDriveGet(webhookUrl, queryObj) {
  const qs = new URLSearchParams(queryObj).toString();
  const sep = webhookUrl.includes('?') ? '&' : '?';
  const res = await fetch(`${webhookUrl}${sep}${qs}`, {
    method: 'GET',
    redirect: 'follow'
  });
  const text = await res.text();
  try {
    return JSON.parse(text);
  } catch {
    throw new Error('Google Apps Script devolvió una respuesta no JSON. Verifique que la implementación tenga acceso "Cualquier persona".');
  }
}

async function callDrivePost(webhookUrl, payload) {
  const res = await fetch(webhookUrl, {
    method: 'POST',
    headers: { 'Content-Type': 'text/plain;charset=utf-8' },
    body: JSON.stringify(payload),
    redirect: 'follow'
  });
  const text = await res.text();
  try {
    return JSON.parse(text);
  } catch {
    throw new Error('Google Apps Script rechazó el envío. Verifique que implementó como "Aplicación web" con acceso "Cualquier persona".');
  }
}

/**
 * Sube un respaldo .SQL directamente desde memoria a Google Drive (CERO archivos locales)
 */
async function executeSqlBackup(db, { tipo = 'AUTOMATICO', generadoPor = 'Auto-Backup Google Drive', retencionMaxima = 20 } = {}) {
  const cfg = assertConfigured(db);

  const now = new Date();
  const pad = (n) => String(n).padStart(2, '0');
  const stamp = `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(now.getDate())}_${pad(now.getHours())}-${pad(now.getMinutes())}-${pad(now.getSeconds())}`;
  const tag = tipo === 'MANUAL' ? 'manual' : (tipo === 'PRE-PURGA' ? 'prepurga' : 'auto');
  const filename = `chivo_al_campo_${tag}_${stamp}.sql`;

  const { sql, sha256, totalTablas, totalRegistros } = buildSqlDump(db, { tipo, generadoPor });
  const data = await callDrivePost(cfg.webhookUrl, {
    action: 'upload',
    filename,
    content: sql,
    retencionMaxima: Math.max(3, parseInt(retencionMaxima) || 20)
  });

  if (!data || !data.ok) {
    throw new Error((data && data.error) || 'No se pudo guardar el archivo .SQL en Google Drive.');
  }

  const sizeBytes = Buffer.byteLength(sql, 'utf8');
  return {
    filename,
    fileId: data.fileId,
    driveUrl: data.driveUrl,
    folderUrl: data.folderUrl,
    sizeBytes,
    sizeKB: Math.round((sizeBytes / 1024) * 100) / 100,
    fecha: now.toISOString(),
    tipo,
    generadoPor,
    sha256: sha256.slice(0, 16),
    totalTablas,
    totalRegistros
  };
}

/**
 * Lista todos los archivos .SQL alojados en la carpeta de Google Drive
 */
async function listSqlBackups(db) {
  const cfg = assertConfigured(db);
  const data = await callDriveGet(cfg.webhookUrl, { action: 'list' });
  if (!data || !data.ok) {
    throw new Error((data && data.error) || 'Error listando archivos .SQL desde Google Drive.');
  }
  return {
    folderUrl: data.folderUrl || cfg.folderUrl,
    archivos: Array.isArray(data.archivos) ? data.archivos : []
  };
}

/**
 * Descarga el contenido íntegro de un archivo .SQL directamente desde Google Drive
 */
async function readSqlBackupContent(db, filename) {
  const safeName = sanitizeFilename(filename);
  if (!safeName) return null;

  const cfg = assertConfigured(db);
  const data = await callDriveGet(cfg.webhookUrl, { action: 'read', filename: safeName });
  if (!data || !data.ok) return null;

  return {
    safeName: data.filename || safeName,
    driveUrl: data.driveUrl || null,
    content: data.content || ''
  };
}

/**
 * Envía un respaldo .SQL a la papelera de Google Drive
 */
async function deleteSqlBackup(db, filename) {
  const safeName = sanitizeFilename(filename);
  if (!safeName) return false;

  const cfg = assertConfigured(db);
  const data = await callDrivePost(cfg.webhookUrl, { action: 'delete', filename: safeName });
  if (!data || !data.ok) return false;
  return safeName;
}

/**
 * Verifica conectividad real con el Google Apps Script de Google Drive
 */
async function getCloudStorageStatus(db) {
  const cfg = getCloudConfig(db);
  if (!cfg.configured) {
    return {
      ...cfg,
      conectado: false,
      error: 'Aún no has pegado la URL de tu Google Apps Script (/exec). Haz clic en "Ver Script de Google Drive" para copiarlo y conectarlo en 1 minuto.'
    };
  }

  try {
    const ping = await callDriveGet(cfg.webhookUrl, { action: 'ping' });
    if (!ping || !ping.ok) {
      return {
        ...cfg,
        conectado: false,
        error: (ping && ping.error) || 'Google Drive respondió con error. Verifique permisos del Apps Script.'
      };
    }
    return {
      ...cfg,
      conectado: true,
      folderName: ping.folderName || cfg.folderName,
      folderUrl: ping.folderUrl || cfg.folderUrl,
      error: null
    };
  } catch (err) {
    return {
      ...cfg,
      conectado: false,
      error: `No se pudo conectar con Google Drive: ${err.message}`
    };
  }
}

/**
 * Sincroniza el estado de Verificación en Dos Pasos (2FA) hacia Google Drive
 * para que persista aunque Cloud Run escale a 0 o se despliegue una nueva revisión.
 */
async function sync2FAStateToDrive(db) {
  const cfg = getCloudConfig(db);
  if (!cfg.configured) return false;
  const usuarios2FA = {};
  (db.usuarios || []).forEach(u => {
    if (u.totpEnabled && u.totpSecret && !u.totpFromEnv) {
      usuarios2FA[u.usuario.toLowerCase()] = {
        totpEnabled: true,
        totpSecret: u.totpSecret,
        totpActivadoEn: u.totpActivadoEn || new Date().toISOString(),
        totpBackupCodes: u.totpBackupCodes || []
      };
    }
  });
  const res = await callDrivePost(cfg.webhookUrl, {
    action: 'save_state',
    state: { updatedAt: new Date().toISOString(), usuarios2FA }
  });
  return Boolean(res && res.ok);
}

/**
 * Restaura el estado 2FA almacenado en Google Drive al iniciar el contenedor en Cloud Run
 */
async function load2FAStateFromDrive(db) {
  const cfg = getCloudConfig(db);
  if (!cfg.configured) return null;
  const res = await callDriveGet(cfg.webhookUrl, { action: 'load_state' });
  if (!res || !res.ok || !res.state || !res.state.usuarios2FA) return null;
  return res.state.usuarios2FA;
}

module.exports = {
  getCloudConfig,
  getCloudStorageStatus,
  buildSqlDump,
  executeSqlBackup,
  listSqlBackups,
  readSqlBackupContent,
  deleteSqlBackup,
  sync2FAStateToDrive,
  load2FAStateFromDrive
};
