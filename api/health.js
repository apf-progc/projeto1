'use strict';

const { supabaseRequest } = require('./_lib/supabase');

module.exports = async function handler(req, res) {
  res.setHeader('Cache-Control', 'no-store');

  try {
    const idiomas = await supabaseRequest('idiomas?select=codigo,nome&limit=3');
    return res.status(200).json({
      ok: true,
      supabase: 'conectado',
      idiomas_amostra: Array.isArray(idiomas) ? idiomas.length : 0,
    });
  } catch (erro) {
    console.error('Erro em health:', erro);
    return res.status(500).json({
      ok: false,
      supabase: 'erro',
      mensagem: erro.message || 'Falha ao conectar no Supabase.',
    });
  }
};
