'use strict';

function obterConfigSupabase() {
  const url = (process.env.SUPABASE_URL || '').trim().replace(/\/+$/, '');
  const serviceKey = (process.env.SUPABASE_SERVICE_ROLE_KEY || '').trim();

  if (!url || !serviceKey) {
    throw new Error(
      'Variáveis SUPABASE_URL e SUPABASE_SERVICE_ROLE_KEY não configuradas no ambiente.'
    );
  }

  return { url, serviceKey };
}

/**
 * Faz chamadas à API REST (PostgREST) do Supabase usando a chave secreta do servidor.
 */
async function supabaseRequest(path, { method = 'GET', body = undefined, prefer = '' } = {}) {
  const { url, serviceKey } = obterConfigSupabase();
  const headers = {
    apikey: serviceKey,
    Authorization: `Bearer ${serviceKey}`,
    Accept: 'application/json',
  };

  if (body !== undefined) {
    headers['Content-Type'] = 'application/json';
  }

  if (prefer) {
    headers.Prefer = prefer;
  }

  const resposta = await fetch(`${url}/rest/v1/${path}`, {
    method,
    headers,
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });

  const texto = await resposta.text();
  let dados = null;

  if (texto) {
    try {
      dados = JSON.parse(texto);
    } catch {
      dados = texto;
    }
  }

  if (!resposta.ok) {
    const erro = new Error(
      (dados && (dados.message || dados.error_description || dados.hint)) ||
        `Erro Supabase HTTP ${resposta.status}`
    );
    erro.status = resposta.status;
    erro.code = dados && dados.code ? dados.code : null;
    erro.details = dados;
    throw erro;
  }

  return dados;
}

module.exports = {
  obterConfigSupabase,
  supabaseRequest,
};
