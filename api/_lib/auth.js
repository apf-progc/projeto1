'use strict';

const crypto = require('crypto');

const COOKIE_NAME = 'anamo_sessao';
const SESSION_MAX_AGE_SECONDS = 60 * 60 * 24 * 7; // 7 dias

function obterSegredoSessao() {
  const secret = (process.env.SESSION_SECRET || '').trim();
  if (!secret || secret.length < 16) {
    throw new Error('Variável SESSION_SECRET não configurada no ambiente.');
  }
  return secret;
}

function hashSenha(senha) {
  const salt = crypto.randomBytes(16).toString('hex');
  const derived = crypto.scryptSync(senha, salt, 64).toString('hex');
  return `scrypt$${salt}$${derived}`;
}

function verificarSenha(senha, hashArmazenado) {
  if (typeof hashArmazenado !== 'string' || !hashArmazenado.startsWith('scrypt$')) {
    return false;
  }

  const partes = hashArmazenado.split('$');
  if (partes.length !== 3) {
    return false;
  }

  const [, salt, hashHex] = partes;
  const derived = crypto.scryptSync(senha, salt, 64);
  const esperado = Buffer.from(hashHex, 'hex');

  if (derived.length !== esperado.length) {
    return false;
  }

  return crypto.timingSafeEqual(derived, esperado);
}

function assinarToken(payload) {
  const secret = obterSegredoSessao();
  const data = Buffer.from(JSON.stringify(payload), 'utf8').toString('base64url');
  const assinatura = crypto
    .createHmac('sha256', secret)
    .update(data)
    .digest('base64url');
  return `${data}.${assinatura}`;
}

function verificarToken(token) {
  if (typeof token !== 'string' || !token.includes('.')) {
    return null;
  }

  const [data, assinatura] = token.split('.');
  if (!data || !assinatura) {
    return null;
  }

  const secret = obterSegredoSessao();
  const esperada = crypto
    .createHmac('sha256', secret)
    .update(data)
    .digest('base64url');

  const bufRecebida = Buffer.from(assinatura);
  const bufEsperada = Buffer.from(esperada);

  if (
    bufRecebida.length !== bufEsperada.length ||
    !crypto.timingSafeEqual(bufRecebida, bufEsperada)
  ) {
    return null;
  }

  try {
    const payload = JSON.parse(Buffer.from(data, 'base64url').toString('utf8'));
    if (!payload || !payload.exp || Date.now() > payload.exp) {
      return null;
    }
    return payload.usuario || null;
  } catch {
    return null;
  }
}

function parseCookies(req) {
  const header = req.headers && req.headers.cookie ? req.headers.cookie : '';
  const cookies = {};

  header.split(';').forEach((par) => {
    const idx = par.indexOf('=');
    if (idx === -1) return;
    const chave = par.slice(0, idx).trim();
    const valor = par.slice(idx + 1).trim();
    if (chave) {
      cookies[chave] = decodeURIComponent(valor);
    }
  });

  return cookies;
}

function ehHttps(req) {
  const proto = req.headers && req.headers['x-forwarded-proto'];
  return proto === 'https' || process.env.VERCEL === '1';
}

function definirCookieSessao(req, res, usuario) {
  const token = assinarToken({
    usuario,
    exp: Date.now() + SESSION_MAX_AGE_SECONDS * 1000,
  });

  const partes = [
    `${COOKIE_NAME}=${encodeURIComponent(token)}`,
    'Path=/',
    'HttpOnly',
    'SameSite=Lax',
    `Max-Age=${SESSION_MAX_AGE_SECONDS}`,
  ];

  if (ehHttps(req)) {
    partes.push('Secure');
  }

  res.setHeader('Set-Cookie', partes.join('; '));
}

function limparCookieSessao(req, res) {
  const partes = [
    `${COOKIE_NAME}=`,
    'Path=/',
    'HttpOnly',
    'SameSite=Lax',
    'Max-Age=0',
  ];

  if (ehHttps(req)) {
    partes.push('Secure');
  }

  res.setHeader('Set-Cookie', partes.join('; '));
}

function lerUsuarioSessao(req) {
  const cookies = parseCookies(req);
  const token = cookies[COOKIE_NAME];
  if (!token) {
    return null;
  }
  return verificarToken(token);
}

function lerCorpo(req) {
  if (!req.body) {
    return {};
  }
  if (typeof req.body === 'string') {
    try {
      return JSON.parse(req.body);
    } catch {
      return Object.fromEntries(new URLSearchParams(req.body));
    }
  }
  return req.body;
}

function responderOperacao(
  res,
  sucesso,
  mensagem,
  statusHttp = 200,
  redirecionar = null,
  extras = {}
) {
  const payload = {
    sucesso,
    mensagem,
    ...extras,
  };

  if (redirecionar !== null) {
    payload.redirecionar = redirecionar;
  }

  res.status(statusHttp).json(payload);
}

function validarNomeCompleto(nome) {
  const texto = String(nome || '').trim();
  const partes = texto.split(/\s+/).filter(Boolean);
  return partes.length >= 2 && texto.length <= 150;
}

function validarEmail(email) {
  const texto = String(email || '').trim();
  return (
    texto !== '' &&
    texto.length <= 254 &&
    /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(texto)
  );
}

function validarSenha(senha) {
  const texto = String(senha || '');
  return texto.length >= 12 && texto.length <= 128;
}

function normalizarCnpj(cnpj) {
  return String(cnpj || '')
    .trim()
    .toUpperCase()
    .replace(/[.\s/-]/g, '');
}

function formatarCnpj(cnpjLimpo) {
  return `${cnpjLimpo.slice(0, 2)}.${cnpjLimpo.slice(2, 5)}.${cnpjLimpo.slice(5, 8)}/${cnpjLimpo.slice(8, 12)}-${cnpjLimpo.slice(12, 14)}`;
}

function calcularDigitoVerificador(base, pesos) {
  let soma = 0;
  for (let i = 0; i < base.length; i += 1) {
    const valor = base.charCodeAt(i) - 48;
    soma += valor * pesos[i];
  }
  const resto = soma % 11;
  return resto < 2 ? 0 : 11 - resto;
}

function validarCnpj(cnpj) {
  const limpo = normalizarCnpj(cnpj);

  if (!/^[A-Z0-9]{12}[0-9]{2}$/.test(limpo)) {
    return false;
  }

  if (/^(\d)\1{13}$/.test(limpo)) {
    return false;
  }

  const base = limpo.slice(0, 12);
  const pesos1 = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  const pesos2 = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];

  const d1 = calcularDigitoVerificador(base, pesos1);
  const d2 = calcularDigitoVerificador(base + d1, pesos2);

  return limpo === `${base}${d1}${d2}`;
}

module.exports = {
  hashSenha,
  verificarSenha,
  definirCookieSessao,
  limparCookieSessao,
  lerUsuarioSessao,
  lerCorpo,
  responderOperacao,
  validarNomeCompleto,
  validarEmail,
  validarSenha,
  normalizarCnpj,
  formatarCnpj,
  validarCnpj,
};
