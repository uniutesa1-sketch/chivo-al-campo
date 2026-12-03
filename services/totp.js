// ============================================================================
// MOTOR DE VERIFICACIÓN EN DOS PASOS (2FA) - TOTP RFC 6238 (GOOGLE AUTHENTICATOR)
// Implementación criptográfica nativa sobre Node.js crypto (HMAC-SHA1 + Base32)
// ============================================================================

const crypto = require('crypto');
const QRCode = require('qrcode');

const BASE32_ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

/**
 * Codifica un Buffer binario a cadena Base32 estándar (RFC 4648 sin padding)
 */
function base32Encode(buffer) {
  let bits = 0;
  let value = 0;
  let output = '';

  for (let i = 0; i < buffer.length; i++) {
    value = (value << 8) | buffer[i];
    bits += 8;

    while (bits >= 5) {
      output += BASE32_ALPHABET[(value >>> (bits - 5)) & 31];
      bits -= 5;
    }
  }

  if (bits > 0) {
    output += BASE32_ALPHABET[(value << (5 - bits)) & 31];
  }

  return output;
}

/**
 * Decodifica una cadena Base32 (RFC 4648) a Buffer binario
 */
function base32Decode(str) {
  const clean = String(str || '').toUpperCase().replace(/[^A-Z2-7]/g, '');
  let bits = 0;
  let value = 0;
  const bytes = [];

  for (let i = 0; i < clean.length; i++) {
    const idx = BASE32_ALPHABET.indexOf(clean[i]);
    if (idx === -1) continue;

    value = (value << 5) | idx;
    bits += 5;

    if (bits >= 8) {
      bytes.push((value >>> (bits - 8)) & 255);
      bits -= 8;
    }
  }

  return Buffer.from(bytes);
}

/**
 * Genera un secreto criptográficamente seguro de 160 bits (20 bytes -> 32 caracteres Base32)
 */
function generateSecret(numBytes = 20) {
  const randomBytes = crypto.randomBytes(numBytes);
  return base32Encode(randomBytes);
}

/**
 * Genera el código TOTP de 6 dígitos para un instante específico (RFC 6238 / Google Authenticator)
 */
function generateTOTP(secretBase32, timestampMs = Date.now(), stepSeconds = 30, digits = 6) {
  const key = base32Decode(secretBase32);
  const counter = Math.floor(timestampMs / 1000 / stepSeconds);

  // Contador big-endian de 8 bytes (64 bits)
  const counterBuf = Buffer.alloc(8);
  const high = Math.floor(counter / 0x100000000);
  const low = counter >>> 0;
  counterBuf.writeUInt32BE(high, 0);
  counterBuf.writeUInt32BE(low, 4);

  const hmac = crypto.createHmac('sha1', key).update(counterBuf).digest();

  // Truncamiento dinámico (RFC 4226 sección 5.3)
  const offset = hmac[hmac.length - 1] & 0x0f;
  const binaryCode =
    ((hmac[offset] & 0x7f) << 24) |
    ((hmac[offset + 1] & 0xff) << 16) |
    ((hmac[offset + 2] & 0xff) << 8) |
    (hmac[offset + 3] & 0xff);

  const otp = binaryCode % Math.pow(10, digits);
  return String(otp).padStart(digits, '0');
}

/**
 * Verifica un código TOTP de 6 dígitos con tolerancia de +/- window intervalos de 30s
 */
function verifyTOTP(secretBase32, token, window = 1, stepSeconds = 30, digits = 6) {
  if (!secretBase32 || !token) return false;

  const cleanToken = String(token).replace(/\s+/g, '').trim();
  if (!/^\d{6}$/.test(cleanToken)) return false;

  const now = Date.now();
  const tokenBuf = Buffer.from(cleanToken, 'utf8');

  for (let delta = -window; delta <= window; delta++) {
    const candidate = generateTOTP(secretBase32, now + delta * stepSeconds * 1000, stepSeconds, digits);
    const candidateBuf = Buffer.from(candidate, 'utf8');
    if (candidateBuf.length === tokenBuf.length && crypto.timingSafeEqual(candidateBuf, tokenBuf)) {
      return true;
    }
  }

  return false;
}

/**
 * Construye la URI estándar otpauth:// para escanear con Google Authenticator
 */
function buildOtpAuthURI({ issuer = 'Chivo al Campo SRL', accountName, secret }) {
  const encIssuer = encodeURIComponent(issuer);
  const encAccount = encodeURIComponent(accountName);
  return `otpauth://totp/${encIssuer}:${encAccount}?secret=${secret}&issuer=${encIssuer}&algorithm=SHA1&digits=6&period=30`;
}

/**
 * Genera el código QR en formato Data URL PNG (100% local, sin exponer el secreto a terceros)
 */
async function generateQRCodeDataURL(otpAuthUri) {
  return QRCode.toDataURL(otpAuthUri, {
    width: 240,
    margin: 2,
    color: {
      dark: '#0f172a',
      light: '#ffffff'
    }
  });
}

/**
 * Genera códigos de respaldo de emergencia (un solo uso) y sus hashes SHA-256
 */
function generateBackupCodes(count = 6) {
  const plainCodes = [];
  const hashedCodes = [];

  for (let i = 0; i < count; i++) {
    const partA = crypto.randomBytes(2).toString('hex').toUpperCase();
    const partB = crypto.randomBytes(2).toString('hex').toUpperCase();
    const code = `${partA}-${partB}`;
    plainCodes.push(code);
    hashedCodes.push({
      hash: crypto.createHash('sha256').update(code).digest('hex'),
      usado: false
    });
  }

  return { plainCodes, hashedCodes };
}

/**
 * Verifica y consume un código de respaldo de un solo uso
 */
function verifyAndConsumeBackupCode(backupCodesList, inputCode) {
  if (!Array.isArray(backupCodesList) || !inputCode) return false;
  const normalized = String(inputCode).trim().toUpperCase();
  const inputHash = crypto.createHash('sha256').update(normalized).digest('hex');

  const match = backupCodesList.find(c => !c.usado && c.hash === inputHash);
  if (!match) return false;

  match.usado = true;
  match.fechaUso = new Date().toISOString();
  return true;
}

module.exports = {
  generateSecret,
  generateTOTP,
  verifyTOTP,
  buildOtpAuthURI,
  generateQRCodeDataURL,
  generateBackupCodes,
  verifyAndConsumeBackupCode
};
