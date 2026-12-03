// ============================================================================
// MÓDULO FRONTEND DE SEGURIDAD INTEGRAL (PGM_ADMIN)
// 1. Interceptor automático de trazabilidad (envía actor autenticado en cada fetch)
// 2. Verificación en Dos Pasos (2FA - Google Authenticator TOTP)
// 3. Bitácora de Trazabilidad Forense en Tiempo Real + Exportación CSV/PDF
// 4. Auto-Backup .SQL Programado, Vista Previa y Descarga
// ============================================================================

let temp2FATokenActivo = null;
let ultimosRegistrosBitacora = [];
let ultimosBackupCodesGenerados = [];

// 1. Interceptor ligero de window.fetch para inyectar actor de bitácora en peticiones API
(function instalarInterceptorBitacora() {
  const originalFetch = window.fetch.bind(window);
  window.fetch = function (input, init) {
    try {
      const url = typeof input === 'string' ? input : (input && input.url) || '';
      if (url.startsWith('/api/')) {
        const stored = sessionStorage.getItem('usuario_chivo_admin');
        if (stored) {
          const u = JSON.parse(stored);
          init = init ? { ...init } : {};
          const headers = new Headers(init.headers || {});
          if (!headers.has('X-Audit-User') && (u.nombre || u.usuario)) {
            headers.set('X-Audit-User', encodeURIComponent(u.nombre || u.usuario));
          }
          if (!headers.has('X-Audit-Role') && u.rol) {
            headers.set('X-Audit-Role', encodeURIComponent(u.rol));
          }
          init.headers = headers;
        }
      }
    } catch (e) {
      // No interferir si hay algún error leyendo sessionStorage
    }
    return originalFetch(input, init);
  };
})();

// Inicialización de listeners en tiempo real para Bitácora y Auto-Backup .SQL
document.addEventListener('DOMContentLoaded', () => {
  if (typeof socket !== 'undefined' && socket) {
    socket.on('bitacora_actualizada', () => {
      const tabBit = document.getElementById('tab-bitacora');
      if (tabBit && tabBit.style.display !== 'none') {
        cargarBitacora();
      }
    });

    socket.on('backup_sql_creado', (payload) => {
      const tabBak = document.getElementById('tab-backups');
      if (tabBak && tabBak.style.display !== 'none') {
        cargarBackupsSQL();
      }
      if (payload && payload.backup && typeof mostrarToastAdmin === 'function') {
        mostrarToastAdmin(`Auto-Backup .SQL creado: ${payload.backup.filename}`, 'success');
      }
    });
  }
});

// ============================================================================
// SECCIÓN A: FLUJO DE LOGIN CON VERIFICACIÓN EN DOS PASOS (GOOGLE AUTHENTICATOR)
// ============================================================================

function iniciarPaso2FALogin(tempToken, userPreview) {
  temp2FATokenActivo = tempToken;
  const formPass = document.getElementById('loginPassForm');
  const formPin = document.getElementById('loginPinForm');
  const btnSubmit = document.getElementById('btnSubmitLogin');
  const form2FA = document.getElementById('login2FAForm');
  const lbl = document.getElementById('login2FAUserLabel');
  const input = document.getElementById('login2FACode');
  const errBox = document.getElementById('loginErrorMsg');

  if (errBox) errBox.style.display = 'none';
  if (formPass) formPass.style.display = 'none';
  if (formPin) formPin.style.display = 'none';
  if (btnSubmit) btnSubmit.style.display = 'none';
  if (form2FA) form2FA.style.display = 'block';

  if (lbl && userPreview) {
    lbl.innerHTML = `Cuenta: <strong>${userPreview.nombre}</strong> (${userPreview.usuario})<br>Ingrese el código de 6 dígitos de Google Authenticator.`;
  }
  if (input) {
    input.value = '';
    setTimeout(() => input.focus(), 80);
  }
}

function cancelarPaso2FA() {
  temp2FATokenActivo = null;
  const form2FA = document.getElementById('login2FAForm');
  if (form2FA) form2FA.style.display = 'none';
  if (typeof cambiarModoLogin === 'function') cambiarModoLogin('pass');
}

async function verificarCodigo2FALogin() {
  const input = document.getElementById('login2FACode');
  const errBox = document.getElementById('loginErrorMsg');
  const btn = document.getElementById('btnVerify2FALogin');
  const code = input ? input.value.trim() : '';

  if (!temp2FATokenActivo) {
    cancelarPaso2FA();
    return;
  }
  if (!code || code.length < 6) {
    if (errBox) {
      errBox.innerText = 'Ingrese los 6 dígitos de Google Authenticator (o un código de recuperación XXXX-XXXX).';
      errBox.style.display = 'block';
    }
    return;
  }

  try {
    if (btn) btn.disabled = true;
    const res = await fetch('/api/auth/2fa/verify-login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ tempToken: temp2FATokenActivo, code })
    });
    const data = await res.json();

    if (data.success && data.user) {
      temp2FATokenActivo = null;
      if (window.AudioEngine) window.AudioEngine.playSuccessChime();
      usuarioSesion = data.user;
      sessionStorage.setItem('usuario_chivo_admin', JSON.stringify(data.user));
      aplicarDatosSesion(data.user);
      const form2FA = document.getElementById('login2FAForm');
      if (form2FA) form2FA.style.display = 'none';
      if (typeof cambiarModoLogin === 'function') cambiarModoLogin('pass');
      document.getElementById('loginOverlay').style.display = 'none';

      if (data.usadoRespaldo && typeof mostrarToastAdmin === 'function') {
        mostrarToastAdmin('Ingresó usando un código de recuperación 2FA de un solo uso.', 'warning');
      }
      cargarEstado2FA();
    } else {
      if (errBox) {
        errBox.innerText = data.error || 'Código 2FA inválido o expirado.';
        errBox.style.display = 'block';
      }
      if (input) {
        input.value = '';
        input.focus();
      }
    }
  } catch (err) {
    console.error('Error verificando 2FA:', err);
    if (errBox) {
      errBox.innerText = 'Error de conexión verificando el código 2FA.';
      errBox.style.display = 'block';
    }
  } finally {
    if (btn) btn.disabled = false;
  }
}

// ============================================================================
// SECCIÓN B: PANEL DE CONFIGURACIÓN GOOGLE AUTHENTICATOR (2FA)
// ============================================================================

function obtenerUsuarioActualSeguro() {
  if (typeof usuarioSesion !== 'undefined' && usuarioSesion) return usuarioSesion;
  try {
    const raw = sessionStorage.getItem('usuario_chivo_admin');
    return raw ? JSON.parse(raw) : { usuario: 'admin', nombre: 'Jeremi Santos', rol: 'Gerente General' };
  } catch {
    return { usuario: 'admin', nombre: 'Jeremi Santos', rol: 'Gerente General' };
  }
}

async function cargarEstado2FA() {
  const user = obtenerUsuarioActualSeguro();
  const nameEl = document.getElementById('sec2FAUserName');
  const badgeEl = document.getElementById('sec2FAStatusBadge');
  const pInactivo = document.getElementById('sec2FAPanelInactivo');
  const pSetup = document.getElementById('sec2FAPanelSetup');
  const pActivo = document.getElementById('sec2FAPanelActivo');

  if (nameEl) nameEl.innerText = `${user.nombre || user.usuario} (${user.usuario} • ${user.rol || 'Admin'})`;

  try {
    const res = await fetch(`/api/auth/2fa/status/${encodeURIComponent(user.usuario)}`);
    const data = await res.json();

    if (pSetup) pSetup.style.display = 'none';

    if (data.totpEnabled) {
      if (badgeEl) {
        badgeEl.className = 'badge badge-green';
        badgeEl.innerHTML = '<i class="fa-solid fa-lock"></i> 2FA Activo (Google Auth)';
      }
      if (pInactivo) pInactivo.style.display = 'none';
      if (pActivo) pActivo.style.display = 'block';

      const infoEl = document.getElementById('sec2FAActivadoInfo');
      if (infoEl) {
        const fechaTxt = data.totpFromEnv
          ? 'Permanente en Google Cloud Run (Variable de Entorno)'
          : (data.totpActivadoEn ? new Date(data.totpActivadoEn).toLocaleString('es-DO') : 'Activo');
        infoEl.innerText = `Vinculado con Google Authenticator: ${fechaTxt}`;
      }
      const bakEl = document.getElementById('sec2FABackupCount');
      if (bakEl) {
        bakEl.innerText = data.totpFromEnv
          ? 'Modo permanente activo: sobrevive reinicios y despliegues de Cloud Run.'
          : `Códigos de recuperación de emergencia disponibles: ${data.backupCodesRestantes ?? 0} de 6`;
      }

      const pTitle = document.getElementById('sec2FAPersistTitle');
      const pBody = document.getElementById('sec2FAPersistBody');
      if (pTitle && pBody) {
        if (data.totpFromEnv) {
          pTitle.innerHTML = '<i class="fa-solid fa-circle-check" style="color:#34d399;"></i> Persistencia Permanente Activada (Cloud Run)';
          pBody.innerHTML = `Tu clave está fija en la variable de entorno <code>${data.envVarName}</code>. Aunque subas cambios o Cloud Run se reinicie, <strong>tu Google Authenticator nunca se desactivará</strong>.`;
        } else if (data.driveSyncConfigured) {
          pTitle.innerHTML = '<i class="fa-brands fa-google-drive" style="color:#34d399;"></i> Sincronizado con Google Drive';
          pBody.innerHTML = `El estado 2FA se guarda en Google Drive. Para máxima permanencia al redesplegar, asegúrate de tener <code>GDRIVE_WEBHOOK_URL</code> o <code>${data.envVarName}</code> en las variables de entorno de Cloud Run.`;
        } else {
          pTitle.innerHTML = '<i class="fa-solid fa-triangle-exclamation" style="color:#f59e0b;"></i> Aviso de Cloud Run (Evitar reinicio de 2FA)';
          pBody.innerHTML = `En Cloud Run el disco se reinicia al subir cambios o tras inactividad. Agrega <code>${data.envVarName}</code> (con tu clave secreta) en <strong>Cloud Run ➔ Variables de entorno</strong> para que sea 100% permanente.`;
        }
      }
    } else {
      if (badgeEl) {
        badgeEl.className = 'badge badge-gold';
        badgeEl.innerHTML = '<i class="fa-solid fa-triangle-exclamation"></i> Sin 2FA Activado';
      }
      if (pActivo) pActivo.style.display = 'none';
      if (pInactivo) pInactivo.style.display = 'block';
    }

    // Tabla resumen de usuarios
    const tbody = document.getElementById('tbodyUsuarios2FA');
    if (tbody && Array.isArray(data.usuarios)) {
      tbody.innerHTML = data.usuarios.map(u => `
        <tr>
          <td style="font-family: monospace; font-weight: 700; color: #fff;">${u.usuario}</td>
          <td>
            <div style="font-weight: 700; color: #fff;">${u.nombre}</div>
            <div style="font-size: 0.75rem; color: var(--text-muted);">${u.rol}</div>
          </td>
          <td>
            ${u.totpEnabled
              ? '<span class="badge badge-green"><i class="fa-solid fa-shield-check"></i> Protegido 2FA</span>'
              : '<span class="badge badge-gold" style="opacity:0.85;">Solo Contraseña</span>'}
          </td>
        </tr>
      `).join('');
    }
  } catch (err) {
    console.error('Error cargando estado 2FA:', err);
  }
}

async function iniciarConfiguracion2FA() {
  const user = obtenerUsuarioActualSeguro();
  try {
    const res = await fetch('/api/auth/2fa/setup', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ usuario: user.usuario })
    });
    const data = await res.json();
    if (!data.success) {
      alert(data.error || 'No se pudo generar el Código QR de Google Authenticator.');
      return;
    }

    document.getElementById('sec2FAPanelInactivo').style.display = 'none';
    document.getElementById('sec2FAPanelSetup').style.display = 'block';
    document.getElementById('sec2FAQRImage').src = data.qrDataUrl;
    document.getElementById('sec2FASecretText').innerText = data.secret;
    const codeInput = document.getElementById('sec2FAConfirmCode');
    if (codeInput) {
      codeInput.value = '';
      codeInput.focus();
    }
  } catch (err) {
    console.error('Error iniciando configuración 2FA:', err);
    alert('Error de conexión al generar el Código QR.');
  }
}

function cancelarSetup2FA() {
  document.getElementById('sec2FAPanelSetup').style.display = 'none';
  document.getElementById('sec2FAPanelInactivo').style.display = 'block';
}

function copiarSecreto2FA() {
  const secret = document.getElementById('sec2FASecretText').innerText;
  if (navigator.clipboard) {
    navigator.clipboard.writeText(secret);
    alert(`Clave secreta copiada: ${secret}`);
  }
}

async function confirmarActivacion2FA() {
  const user = obtenerUsuarioActualSeguro();
  const code = (document.getElementById('sec2FAConfirmCode').value || '').trim();
  if (!/^\d{6}$/.test(code)) {
    alert('Debe ingresar el código numérico de 6 dígitos que muestra la app Google Authenticator.');
    return;
  }

  try {
    const res = await fetch('/api/auth/2fa/confirm', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ usuario: user.usuario, code })
    });
    const data = await res.json();

    if (!data.success) {
      alert(data.error || 'El código no coincide. Verifique su app Google Authenticator.');
      return;
    }

    if (window.AudioEngine) window.AudioEngine.playSuccessChime();
    ultimosBackupCodesGenerados = data.backupCodes || [];

    // Mostrar variable de entorno permanente para Cloud Run
    const envRow = document.getElementById('sec2FAPersistEnvRow');
    const envTxt = document.getElementById('sec2FAPersistEnvText');
    if (envRow && envTxt && data.envVarName && data.envVarValue) {
      envTxt.innerText = `${data.envVarName}=${data.envVarValue}`;
      envTxt.dataset.secretVal = data.envVarValue;
      envTxt.dataset.envName = data.envVarName;
      envRow.style.display = 'flex';
    }

    // Mostrar códigos de respaldo de emergencia
    const box = document.getElementById('sec2FABackupCodesBox');
    const grid = document.getElementById('sec2FABackupCodesGrid');
    if (box && grid && ultimosBackupCodesGenerados.length > 0) {
      grid.innerHTML = ultimosBackupCodesGenerados.map(c =>
        `<div style="background: rgba(0,0,0,0.35); padding: 0.35rem 0.5rem; border-radius: 4px; text-align: center;">${c}</div>`
      ).join('');
      box.style.display = 'block';
    }

    await cargarEstado2FA();
    alert('¡Google Authenticator activado correctamente! Si usas Cloud Run, copia la variable TOTP_SECRET mostrada en el recuadro azul para que nunca se reinicie.');
  } catch (err) {
    console.error('Error confirmando 2FA:', err);
    alert('Error de conexión confirmando 2FA.');
  }
}

function copiarEnv2FA() {
  const el = document.getElementById('sec2FAPersistEnvText');
  if (!el || !navigator.clipboard) return;
  const val = el.dataset.secretVal || el.innerText;
  navigator.clipboard.writeText(val);
  alert(`Clave copiada. En Google Cloud Run crea la variable:\nNombre: ${el.dataset.envName || 'TOTP_SECRET_ADMIN'}\nValor: ${val}`);
}

function copiarBackupCodes2FA() {
  if (!ultimosBackupCodesGenerados.length) return;
  const texto = 'CODIGOS DE RECUPERACION 2FA - CHIVO AL CAMPO SRL\n' + ultimosBackupCodesGenerados.join('\n');
  if (navigator.clipboard) {
    navigator.clipboard.writeText(texto);
    alert('Códigos de recuperación copiados al portapapeles.');
  }
}

async function desactivar2FA() {
  const user = obtenerUsuarioActualSeguro();
  const val = (document.getElementById('sec2FADisableConfirm').value || '').trim();
  if (!val) {
    alert('Ingrese su contraseña actual o un código vigente de 6 dígitos de Google Authenticator para confirmar.');
    return;
  }
  if (!confirm('¿Confirma que desea desactivar la Verificación en Dos Pasos (Google Authenticator) en su cuenta?')) return;

  const payload = /^\d{6}$/.test(val)
    ? { usuario: user.usuario, code: val }
    : { usuario: user.usuario, password: val };

  try {
    const res = await fetch('/api/auth/2fa/disable', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload)
    });
    const data = await res.json();
    if (!data.success) {
      alert(data.error || 'No se pudo desactivar 2FA.');
      return;
    }

    document.getElementById('sec2FADisableConfirm').value = '';
    const box = document.getElementById('sec2FABackupCodesBox');
    if (box) box.style.display = 'none';
    await cargarEstado2FA();
    alert('Verificación en dos pasos desactivada correctamente.');
  } catch (err) {
    console.error('Error desactivando 2FA:', err);
  }
}

// ============================================================================
// SECCIÓN C: BITÁCORA DE TRAZABILIDAD Y AUDITORÍA FORENSE
// ============================================================================

async function cargarBitacora() {
  const modulo = document.getElementById('filtroBitacoraModulo')?.value || 'TODOS';
  const severidad = document.getElementById('filtroBitacoraSeveridad')?.value || 'TODAS';
  const desde = document.getElementById('filtroBitacoraDesde')?.value || '';
  const hasta = document.getElementById('filtroBitacoraHasta')?.value || '';
  const q = document.getElementById('filtroBitacoraTexto')?.value || '';

  const params = new URLSearchParams({ modulo, severidad, desde, hasta, q, limite: '300' });

  try {
    const res = await fetch(`/api/bitacora?${params.toString()}`);
    const data = await res.json();
    ultimosRegistrosBitacora = data.registros || [];

    // KPIs
    if (data.resumen) {
      const setT = (id, v) => { const el = document.getElementById(id); if (el) el.innerText = v; };
      setT('statBitacoraTotal', data.resumen.totalGeneral);
      setT('statBitacoraExitos', data.resumen.exitos);
      setT('statBitacoraAdvertencias', data.resumen.advertencias);
      setT('statBitacoraCriticos', data.resumen.criticos);
    }

    // Badge de integridad SHA-256
    const badge = document.getElementById('badgeIntegridadBitacora');
    if (badge && data.integridad) {
      if (data.integridad.valida) {
        badge.className = 'badge badge-green';
        badge.innerHTML = `<i class="fa-solid fa-link"></i> Cadena SHA-256 Íntegra (${data.integridad.totalVerificados} registros)`;
      } else {
        badge.className = 'badge badge-red';
        badge.innerHTML = `<i class="fa-solid fa-triangle-exclamation"></i> Alerta: ${data.integridad.alterados.length} registros alterados`;
      }
    }

    renderizarTablaBitacora(ultimosRegistrosBitacora);
  } catch (err) {
    console.error('Error cargando bitácora:', err);
  }
}

function renderizarTablaBitacora(registros) {
  const tbody = document.getElementById('tbodyBitacora');
  if (!tbody) return;

  if (!registros.length) {
    tbody.innerHTML = `<tr><td colspan="9" style="text-align:center; padding: 2rem; color: var(--text-muted);">No existen eventos registrados con los filtros seleccionados.</td></tr>`;
    return;
  }

  tbody.innerHTML = registros.map(r => {
    const fechaFmt = r.fecha ? new Date(r.fecha).toLocaleString('es-DO') : '--';
    let sevBadge = 'badge-gold';
    let sevColor = '#38bdf8';
    if (r.severidad === 'EXITO') { sevBadge = 'badge-green'; sevColor = '#10b981'; }
    else if (r.severidad === 'ADVERTENCIA') { sevBadge = 'badge-gold'; sevColor = '#f59e0b'; }
    else if (r.severidad === 'CRITICO') { sevBadge = 'badge-red'; sevColor = '#ef4444'; }
    else { sevBadge = ''; sevColor = '#38bdf8'; }

    const badgeHtml = sevBadge
      ? `<span class="badge ${sevBadge}" style="font-size: 0.72rem;">${r.severidad}</span>`
      : `<span class="badge" style="background: rgba(56,189,248,0.15); color: #38bdf8; border: 1px solid rgba(56,189,248,0.35); font-size: 0.72rem;">${r.severidad}</span>`;

    return `
      <tr>
        <td style="font-family: monospace; font-weight: 700; color: var(--accent-gold); white-space: nowrap;">${r.id}</td>
        <td style="font-size: 0.78rem; color: var(--text-secondary); white-space: nowrap;">${fechaFmt}</td>
        <td>
          <div style="font-weight: 700; color: #fff; font-size: 0.82rem;">${r.usuario}</div>
          <div style="font-size: 0.7rem; color: var(--text-muted);">${r.rol || ''}</div>
        </td>
        <td style="font-family: monospace; font-size: 0.76rem; color: var(--text-muted);">${r.ip || '127.0.0.1'}</td>
        <td><span style="font-size: 0.74rem; font-weight: 700; color: ${sevColor};">${r.modulo}</span></td>
        <td style="font-family: monospace; font-size: 0.76rem; color: #fff;">${r.accion}</td>
        <td>${badgeHtml}</td>
        <td style="font-size: 0.8rem; color: var(--text-secondary); max-width: 340px;">${r.detalle}</td>
        <td style="font-family: monospace; font-size: 0.72rem; color: #94a3b8;">${r.hashIntegridad || '--'}</td>
      </tr>
    `;
  }).join('');
}

async function verificarCadenaBitacora() {
  try {
    const res = await fetch('/api/bitacora/verificar');
    const data = await res.json();
    if (data.valida) {
      if (window.AudioEngine) window.AudioEngine.playSuccessChime();
      alert(`AUDITORÍA CRIPTOGRÁFICA EXITOSA:\nSe verificaron ${data.totalVerificados} eventos encadenados con SHA-256.\nAlteraciones detectadas: 0 (Integridad 100% certificada).`);
    } else {
      alert(`ALERTA DE INTEGRIDAD:\nSe detectaron ${data.alterados.length} registros alterados: ${data.alterados.join(', ')}`);
    }
    cargarBitacora();
  } catch (err) {
    console.error('Error auditando bitácora:', err);
  }
}

function exportarBitacoraCSV() {
  if (!ultimosRegistrosBitacora.length) {
    alert('No hay registros de bitácora para exportar.');
    return;
  }

  const esc = (v) => `"${String(v ?? '').replace(/"/g, '""')}"`;
  const headers = ['ID', 'Fecha_ISO', 'Usuario', 'Rol', 'IP', 'Modulo', 'Accion', 'Severidad', 'Detalle', 'Hash_SHA256'];
  const lines = [headers.join(',')];

  ultimosRegistrosBitacora.forEach(r => {
    lines.push([
      esc(r.id), esc(r.fecha), esc(r.usuario), esc(r.rol), esc(r.ip),
      esc(r.modulo), esc(r.accion), esc(r.severidad), esc(r.detalle), esc(r.hashIntegridad)
    ].join(','));
  });

  const blob = new Blob(['\uFEFF' + lines.join('\r\n')], { type: 'text/csv;charset=utf-8;' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = `BITACORA_AUDITORIA_CHIVO_AL_CAMPO_${new Date().toISOString().slice(0, 10)}.csv`;
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  URL.revokeObjectURL(url);
}

function imprimirBitacora() {
  const w = window.open('', '_blank');
  const rowsHtml = ultimosRegistrosBitacora.map(r => `
    <tr>
      <td>${r.id}</td>
      <td>${new Date(r.fecha).toLocaleString('es-DO')}</td>
      <td>${r.usuario} (${r.rol})</td>
      <td>${r.ip}</td>
      <td>${r.modulo}</td>
      <td>${r.accion}</td>
      <td>${r.severidad}</td>
      <td>${r.detalle}</td>
      <td style="font-family:monospace;">${r.hashIntegridad}</td>
    </tr>
  `).join('');

  w.document.write(`
    <!DOCTYPE html><html lang="es"><head><meta charset="UTF-8">
    <title>Bitácora de Auditoría - Chivo al Campo SRL</title>
    <style>
      body { font-family: Arial, sans-serif; font-size: 11px; color: #111; margin: 20px; }
      h2 { margin: 0 0 4px 0; color: #0f2b48; }
      p { margin: 0 0 12px 0; color: #555; }
      table { width: 100%; border-collapse: collapse; }
      th, td { border: 1px solid #ccc; padding: 5px; text-align: left; }
      th { background: #0f2b48; color: #fff; }
      tr:nth-child(even) { background: #f8fafc; }
    </style></head><body>
    <h2>RESTAURANTE CHIVO AL CAMPO SRL — BITÁCORA DE TRAZABILIDAD FORENSE</h2>
    <p>RNC: 132-90740-1 • Generado el ${new Date().toLocaleString('es-DO')} • Total de registros: ${ultimosRegistrosBitacora.length}</p>
    <table>
      <thead><tr><th>ID</th><th>Fecha</th><th>Usuario / Rol</th><th>IP</th><th>Módulo</th><th>Acción</th><th>Sev.</th><th>Detalle</th><th>Hash SHA-256</th></tr></thead>
      <tbody>${rowsHtml}</tbody>
    </table>
    <script>window.onload = () => window.print();</script>
    </body></html>
  `);
  w.document.close();
}

// ============================================================================
// SECCIÓN D: AUTO-BACKUP .SQL PROGRAMADO, VISTA PREVIA Y DESCARGA
// ============================================================================

async function cargarBackupsSQL() {
  try {
    const res = await fetch('/api/backups');
    const data = await res.json();
    const cfg = data.config || {};
    const cloud = data.cloud || {};

    const inpUrl = document.getElementById('backupDriveWebhookUrl');
    const selEstado = document.getElementById('backupConfigEstado');
    const selInt = document.getElementById('backupConfigIntervalo');
    const inpRet = document.getElementById('backupConfigRetencion');

    if (inpUrl && cfg.driveWebhookUrl) inpUrl.value = cfg.driveWebhookUrl;
    if (selEstado) selEstado.value = String(cfg.habilitado !== false);
    if (selInt) {
      const val = String(cfg.intervaloMinutos || 30);
      if ([...selInt.options].some(o => o.value === val)) selInt.value = val;
    }
    if (inpRet) inpRet.value = cfg.retencionMaxima || 20;

    const elCount = document.getElementById('statBackupCount');
    const elUlt = document.getElementById('statBackupUltimo');
    const elProx = document.getElementById('statBackupProximo');
    const elUri = document.getElementById('statBackupBucketUri');
    const badgeGCS = document.getElementById('badgeEstadoGCS');
    const alertaGCS = document.getElementById('alertaConfigGCS');

    if (elCount) elCount.innerText = data.totalBackups || 0;
    if (elUlt) elUlt.innerText = cfg.ultimoBackup ? new Date(cfg.ultimoBackup).toLocaleString('es-DO') : 'Sin respaldos';
    if (elProx) elProx.innerText = cfg.habilitado && cfg.proximoBackup
      ? new Date(cfg.proximoBackup).toLocaleString('es-DO')
      : (cfg.habilitado ? 'Programado' : 'Pausado');

    if (elUri) {
      elUri.innerHTML = cloud.folderUrl
        ? `<a href="${cloud.folderUrl}" target="_blank" style="color:#38bdf8; text-decoration:underline; font-weight:700;"><i class="fa-solid fa-folder-open"></i> ${cloud.folderName || 'Backups_SQL_Chivo_al_Campo'} (Abrir en Google Drive)</a>`
        : `<code>${cloud.folderName || 'Backups_SQL_Chivo_al_Campo'}</code> (sin conectar)`;
    }

    if (badgeGCS) {
      if (cloud.conectado) {
        badgeGCS.className = 'badge badge-green';
        badgeGCS.innerHTML = `<i class="fa-brands fa-google-drive"></i> Google Drive Conectado`;
      } else {
        badgeGCS.className = 'badge badge-gold';
        badgeGCS.innerHTML = '<i class="fa-brands fa-google-drive"></i> Google Drive Pendiente';
      }
    }

    if (alertaGCS) {
      if (!cloud.conectado) {
        alertaGCS.style.display = 'block';
        alertaGCS.innerHTML = `
          <strong><i class="fa-brands fa-google-drive"></i> Almacenamiento Solo Nube en tu Google Drive:</strong><br>
          ${cloud.error || 'Pega la URL de Google Apps Script (/exec) en el campo inferior y presiona "Conectar y Guardar".'}<br>
          <span style="color:#cbd5e1;">Pulsa el botón azul <strong>"Ver Script de Google Drive"</strong> arriba para copiar el script listo y conectarlo en 1 minuto.</span>
        `;
      } else {
        alertaGCS.style.display = 'none';
      }
    }

    renderizarTablaBackupsSQL(data.archivos || [], cloud);
  } catch (err) {
    console.error('Error cargando backups SQL:', err);
  }
}

function renderizarTablaBackupsSQL(archivos, cloud = {}) {
  const tbody = document.getElementById('tbodyBackupsSQL');
  if (!tbody) return;

  if (!archivos.length) {
    const msg = cloud.conectado
      ? 'Tu carpeta en Google Drive aún no tiene respaldos .SQL. Pulse "Subir Backup .SQL a Drive".'
      : 'Conecta tu Google Drive pegando la URL de Google Apps Script (/exec) para empezar a guardar respaldos .SQL en la nube.';
    tbody.innerHTML = `<tr><td colspan="5" style="text-align:center; padding: 2rem; color: var(--text-muted);">${msg}</td></tr>`;
    return;
  }

  tbody.innerHTML = archivos.map(a => {
    const fechaFmt = new Date(a.fecha).toLocaleString('es-DO');
    let tipoBadge = '<span class="badge badge-green">AUTOMÁTICO (DRIVE)</span>';
    if (a.tipo === 'MANUAL') tipoBadge = '<span class="badge badge-gold">MANUAL (DRIVE)</span>';
    else if (a.tipo === 'PRE-PURGA') tipoBadge = '<span class="badge badge-red">PRE-PURGA (DRIVE)</span>';

    return `
      <tr>
        <td>
          <div style="font-family: monospace; font-weight: 700; color: #34d399;">
            <i class="fa-brands fa-google-drive" style="margin-right: 0.4rem;"></i>${a.filename}
          </div>
          ${a.driveUrl ? `<a href="${a.driveUrl}" target="_blank" style="font-size: 0.72rem; color: #38bdf8; text-decoration: none;"><i class="fa-solid fa-arrow-up-right-from-square"></i> Abrir en Google Drive</a>` : ''}
        </td>
        <td>${tipoBadge}</td>
        <td style="color: var(--text-secondary); font-size: 0.82rem;">${fechaFmt}</td>
        <td style="font-family: monospace; color: #fff;">${a.sizeKB} KB</td>
        <td style="text-align: right; white-space: nowrap;">
          <button onclick="verPreviewBackupSQL('${a.filename}')" class="btn btn-outline btn-sm"
            style="border-color: #38bdf8; color: #38bdf8; padding: 0.3rem 0.65rem; font-size: 0.78rem; margin-right: 0.3rem;">
            <i class="fa-solid fa-eye"></i> Ver SQL
          </button>
          <a href="/api/backups/descargar/${encodeURIComponent(a.filename)}" class="btn btn-outline btn-sm"
            style="border-color: #10b981; color: #34d399; padding: 0.3rem 0.65rem; font-size: 0.78rem; text-decoration: none; margin-right: 0.3rem;">
            <i class="fa-solid fa-download"></i> Descargar .SQL
          </a>
          <button onclick="eliminarBackupSQL('${a.filename}')" class="btn btn-outline btn-sm"
            style="border-color: rgba(239,68,68,0.4); color: #f87171; padding: 0.3rem 0.6rem; font-size: 0.78rem;">
            <i class="fa-solid fa-trash"></i>
          </button>
        </td>
      </tr>
    `;
  }).join('');
}

async function abrirModalScriptDrive() {
  document.getElementById('modalScriptDrive').classList.add('active');
  const pre = document.getElementById('codeScriptDrive');
  try {
    const res = await fetch('/api/backups/drive-script');
    const data = await res.json();
    if (pre) pre.textContent = data.code || 'No se pudo cargar el script.';
  } catch (err) {
    if (pre) pre.textContent = 'Error cargando el script de Google Drive.';
  }
}

function cerrarModalScriptDrive() {
  document.getElementById('modalScriptDrive').classList.remove('active');
}

function copiarScriptDrive() {
  const code = document.getElementById('codeScriptDrive')?.textContent || '';
  if (navigator.clipboard && code) {
    navigator.clipboard.writeText(code);
    alert('¡Código copiado! Ahora pégalo en script.google.com y dale a Implementar -> Aplicación web.');
  }
}

async function ejecutarBackupSQLManual() {
  const btn = document.getElementById('btnEjecutarBackupAhora');
  try {
    if (btn) btn.disabled = true;
    const res = await fetch('/api/backups/ejecutar', { method: 'POST' });
    const data = await res.json();
    if (data.success) {
      if (window.AudioEngine) window.AudioEngine.playSuccessChime();
      await cargarBackupsSQL();
      alert(`${data.mensaje}\nTablas exportadas: ${data.backup.totalTablas} • Registros: ${data.backup.totalRegistros}\nSHA-256: ${data.backup.sha256}`);
    } else {
      alert(data.error || 'Error generando el respaldo .SQL.');
    }
  } catch (err) {
    console.error('Error ejecutando backup manual:', err);
  } finally {
    if (btn) btn.disabled = false;
  }
}

async function guardarConfigBackupSQL() {
  const driveWebhookUrl = (document.getElementById('backupDriveWebhookUrl')?.value || '').trim();
  const habilitado = document.getElementById('backupConfigEstado').value === 'true';
  const intervaloMinutos = parseInt(document.getElementById('backupConfigIntervalo').value) || 30;
  const retencionMaxima = parseInt(document.getElementById('backupConfigRetencion').value) || 20;

  try {
    const res = await fetch('/api/backups/config', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ driveWebhookUrl, habilitado, intervaloMinutos, retencionMaxima })
    });
    const data = await res.json();
    if (data.success) {
      if (window.AudioEngine) window.AudioEngine.playSuccessChime();
      await cargarBackupsSQL();
      alert(data.mensaje);
    } else {
      alert(data.error || 'No se pudo guardar la configuración.');
    }
  } catch (err) {
    console.error('Error guardando configuración de backup:', err);
  }
}

async function verPreviewBackupSQL(filename) {
  try {
    const res = await fetch(`/api/backups/preview/${encodeURIComponent(filename)}`);
    const data = await res.json();
    if (data.error) {
      alert(data.error);
      return;
    }

    document.getElementById('previewSQLTitle').innerText = data.filename;
    document.getElementById('previewSQLMeta').innerText = `Total de líneas SQL: ${data.totalLineas}${data.truncado ? ' (mostrando primeras 220 líneas)' : ''}`;
    document.getElementById('previewSQLCode').textContent = data.preview;
    document.getElementById('btnDescargarDesdePreviewSQL').href = `/api/backups/descargar/${encodeURIComponent(data.filename)}`;
    document.getElementById('modalPreviewSQL').classList.add('active');
  } catch (err) {
    console.error('Error previsualizando SQL:', err);
  }
}

function cerrarModalPreviewSQL() {
  document.getElementById('modalPreviewSQL').classList.remove('active');
}

async function eliminarBackupSQL(filename) {
  if (!confirm(`¿Confirma que desea eliminar permanentemente el archivo ${filename}?`)) return;
  try {
    const res = await fetch(`/api/backups/${encodeURIComponent(filename)}`, { method: 'DELETE' });
    const data = await res.json();
    if (data.success) cargarBackupsSQL();
  } catch (err) {
    console.error('Error eliminando backup:', err);
  }
}
