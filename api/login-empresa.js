'use strict';

const { supabaseRequest } = require('./_lib/supabase');
const {
  verificarSenha,
  definirCookieSessao,
  lerCorpo,
  responderOperacao,
  validarEmail,
  validarSenha,
} = require('./_lib/auth');

module.exports = async function handler(req, res) {
  if (req.method !== 'POST') {
    return responderOperacao(res, false, 'Método não permitido.', 405);
  }

  const body = lerCorpo(req);
  const email = String(body.email || '').trim().toLowerCase();
  const senha = String(body.senha || '');

  if (!validarEmail(email)) {
    return responderOperacao(res, false, 'Informe um e-mail válido.', 422);
  }

  if (!validarSenha(senha)) {
    return responderOperacao(
      res,
      false,
      'A senha deve possuir entre 12 e 128 caracteres.',
      422
    );
  }

  try {
    const usuarios = await supabaseRequest(
      `usuarios?select=id_usuario,tipo_usuario,nome_completo,email,senha_hash,ativo,empresas(id_empresa,razao_social,nome_fantasia,cnpj)&email=eq.${encodeURIComponent(
        email
      )}&tipo_usuario=eq.empresa&limit=1`
    );

    const usuario = Array.isArray(usuarios) ? usuarios[0] : null;
    const empresa = usuario
      ? Array.isArray(usuario.empresas)
        ? usuario.empresas[0]
        : usuario.empresas
      : null;

    if (!usuario || !empresa || !verificarSenha(senha, usuario.senha_hash)) {
      return responderOperacao(res, false, 'E-mail ou senha inválidos.', 401);
    }

    if (!usuario.ativo) {
      return responderOperacao(
        res,
        false,
        'Esta conta empresarial está inativa. Entre em contato com o suporte.',
        403
      );
    }

    await supabaseRequest(
      `usuarios?id_usuario=eq.${encodeURIComponent(usuario.id_usuario)}`,
      {
        method: 'PATCH',
        body: { ultimo_acesso: new Date().toISOString() },
      }
    );

    const dadosSessao = {
      id_usuario: Number(usuario.id_usuario),
      id_empresa: Number(empresa.id_empresa),
      tipo_usuario: String(usuario.tipo_usuario),
      nome_completo: String(usuario.nome_completo),
      email: String(usuario.email),
      razao_social: String(empresa.razao_social),
      nome_fantasia:
        empresa.nome_fantasia !== null ? String(empresa.nome_fantasia) : null,
      cnpj: String(empresa.cnpj),
    };

    definirCookieSessao(req, res, dadosSessao);

    return responderOperacao(
      res,
      true,
      'Login realizado com sucesso! Redirecionando para o painel...',
      200,
      'painel-empresa.html',
      { usuario: dadosSessao }
    );
  } catch (erro) {
    console.error('Erro em login-empresa:', erro);
    return responderOperacao(
      res,
      false,
      'Não foi possível realizar o login no momento. Tente novamente.',
      500
    );
  }
};
