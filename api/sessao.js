'use strict';

const { lerUsuarioSessao } = require('./_lib/auth');

module.exports = async function handler(req, res) {
  res.setHeader('Cache-Control', 'no-store, no-cache, must-revalidate, max-age=0');

  try {
    const usuario = lerUsuarioSessao(req);

    if (!usuario) {
      return res.status(401).json({
        autenticado: false,
        usuario: null,
      });
    }

    return res.status(200).json({
      autenticado: true,
      usuario,
    });
  } catch (erro) {
    console.error('Erro em sessao:', erro);
    return res.status(500).json({
      autenticado: false,
      usuario: null,
    });
  }
};
