// ============================================================================
// GOOGLE APPS SCRIPT - AUTO-BACKUP .SQL EN GOOGLE DRIVE
// Restaurante Chivo al Campo SRL (Proyecto Integrador - UTESA)
//
// INSTRUCCIONES (1 minuto):
// 1. Entra a https://script.google.com y crea un "Nuevo proyecto".
// 2. Borra lo que aparece y pega TODO este código.
// 3. Clic en "Implementar" -> "Nueva implementación" -> tipo "Aplicación web":
//    - Ejecutar como: "Yo"
//    - Quién tiene acceso: "Cualquier persona"
// 4. Autoriza los permisos de Google Drive y copia la URL que termina en /exec.
// 5. Pega esa URL en Gerencia (/admin.html -> Auto-Backup .SQL) y guarda.
// ============================================================================

const FOLDER_NAME = 'Backups_SQL_Chivo_al_Campo';

function getOrCreateFolder() {
  const it = DriveApp.getFoldersByName(FOLDER_NAME);
  if (it.hasNext()) return it.next();
  return DriveApp.createFolder(FOLDER_NAME);
}

function jsonResponse(obj) {
  return ContentService
    .createTextOutput(JSON.stringify(obj))
    .setMimeType(ContentService.MimeType.JSON);
}

function doGet(e) {
  try {
    const action = (e && e.parameter && e.parameter.action) || 'ping';
    const folder = getOrCreateFolder();

    if (action === 'ping') {
      return jsonResponse({
        ok: true,
        folderName: folder.getName(),
        folderId: folder.getId(),
        folderUrl: folder.getUrl()
      });
    }

    if (action === 'list') {
      const files = [];
      const it = folder.getFiles();
      while (it.hasNext()) {
        const f = it.next();
        const name = f.getName();
        if (!name.endsWith('.sql')) continue;
        let tipo = 'AUTOMATICO';
        if (name.indexOf('_manual_') !== -1) tipo = 'MANUAL';
        else if (name.indexOf('_prepurga_') !== -1) tipo = 'PRE-PURGA';
        const sizeBytes = f.getSize();
        files.push({
          id: f.getId(),
          filename: name,
          tipo: tipo,
          sizeBytes: sizeBytes,
          sizeKB: Math.round((sizeBytes / 1024) * 100) / 100,
          fecha: f.getLastUpdated().toISOString(),
          driveUrl: f.getUrl()
        });
      }
      files.sort(function (a, b) {
        return new Date(b.fecha) - new Date(a.fecha);
      });
      return jsonResponse({ ok: true, folderUrl: folder.getUrl(), archivos: files });
    }

    if (action === 'read') {
      const filename = e.parameter.filename || '';
      const it = folder.getFilesByName(filename);
      if (!it.hasNext()) return jsonResponse({ ok: false, error: 'Archivo no encontrado en Google Drive.' });
      const f = it.next();
      return jsonResponse({
        ok: true,
        filename: f.getName(),
        driveUrl: f.getUrl(),
        content: f.getBlob().getDataAsString('UTF-8')
      });
    }

    if (action === 'load_state') {
      const it = folder.getFilesByName('_estado_2fa_chivo.json');
      if (!it.hasNext()) return jsonResponse({ ok: true, state: null });
      const f = it.next();
      return jsonResponse({
        ok: true,
        state: JSON.parse(f.getBlob().getDataAsString('UTF-8') || '{}')
      });
    }

    return jsonResponse({ ok: false, error: 'Acción no reconocida.' });
  } catch (err) {
    return jsonResponse({ ok: false, error: String(err) });
  }
}

function doPost(e) {
  try {
    const body = JSON.parse((e && e.postData && e.postData.contents) || '{}');
    const action = body.action || 'upload';
    const folder = getOrCreateFolder();

    if (action === 'upload') {
      const filename = body.filename || ('backup_' + Date.now() + '.sql');
      const content = body.content || '';
      const maxKeep = Math.max(3, parseInt(body.retencionMaxima, 10) || 20);

      const file = folder.createFile(filename, content, 'text/plain');

      // Aplicar retención máxima en la carpeta de Google Drive
      const list = [];
      const it = folder.getFiles();
      while (it.hasNext()) {
        const f = it.next();
        if (f.getName().endsWith('.sql')) {
          list.push({ file: f, date: f.getLastUpdated().getTime() });
        }
      }
      list.sort(function (a, b) { return b.date - a.date; });
      for (var i = maxKeep; i < list.length; i++) {
        list[i].file.setTrashed(true);
      }

      return jsonResponse({
        ok: true,
        fileId: file.getId(),
        filename: file.getName(),
        sizeBytes: file.getSize(),
        driveUrl: file.getUrl(),
        folderUrl: folder.getUrl()
      });
    }

    if (action === 'delete') {
      const filename = body.filename || '';
      const it = folder.getFilesByName(filename);
      if (!it.hasNext()) return jsonResponse({ ok: false, error: 'Archivo no encontrado.' });
      it.next().setTrashed(true);
      return jsonResponse({ ok: true, deleted: filename });
    }

    if (action === 'save_state') {
      const content = JSON.stringify(body.state || {}, null, 2);
      const it = folder.getFilesByName('_estado_2fa_chivo.json');
      if (it.hasNext()) {
        it.next().setContent(content);
      } else {
        folder.createFile('_estado_2fa_chivo.json', content, 'application/json');
      }
      return jsonResponse({ ok: true });
    }

    return jsonResponse({ ok: false, error: 'Acción POST no soportada.' });
  } catch (err) {
    return jsonResponse({ ok: false, error: String(err) });
  }
}
