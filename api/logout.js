'use strict';

const { lerUsuarioSessao, limparCookieSessao } = require('./_lib/auth');

module.exports = async function handler(req, res) {
  let tipo = req.query && req.query.tipo ? String(req.query.tipo) : '';

  if (!tipo) {
    try {
      const usuario = lerUsuarioSessao(req);
      tipo = (usuario && usuario.tipo_usuario) || 'candidato';
    } catch {
      tipo = 'candidato';
    }
  }

  limparCookieSessao(req, res);

  const destino =
    tipo === 'empresa'
      ? '/organizacao/login-empresa.html'
      : '/candidato/login-candidato.html';

  res.writeHead(302, { Location: destino });
  res.end();
};
