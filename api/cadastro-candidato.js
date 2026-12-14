'use strict';

const { supabaseRequest } = require('./_lib/supabase');
const {
  hashSenha,
  lerCorpo,
  responderOperacao,
  validarNomeCompleto,
  validarEmail,
  validarSenha,
} = require('./_lib/auth');

module.exports = async function handler(req, res) {
  if (req.method !== 'POST') {
    return responderOperacao(res, false, 'Método não permitido.', 405);
  }

  const body = lerCorpo(req);
  const nomeCompleto = String(body.nome_completo || '').trim();
  const email = String(body.email || '').trim().toLowerCase();
  const senha = String(body.senha || '');
  const confirmarSenha = String(body.confirmar_senha || '');
  const aceiteTermos =
    body.aceite_termos === '1' ||
    body.aceite_termos === true ||
    body.aceite_termos === 'true' ||
    body.aceite_termos === 'on';

  if (!validarNomeCompleto(nomeCompleto)) {
    return responderOperacao(res, false, 'Informe seu nome completo.', 422);
  }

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

  if (senha !== confirmarSenha) {
    return responderOperacao(
      res,
      false,
      'As senhas informadas devem ser iguais.',
      422
    );
  }

  if (!aceiteTermos) {
    return responderOperacao(
      res,
      false,
      'É necessário aceitar os Termos de Uso para continuar.',
      422
    );
  }

  try {
    const existentes = await supabaseRequest(
      `usuarios?select=id_usuario&email=eq.${encodeURIComponent(email)}&limit=1`
    );

    if (Array.isArray(existentes) && existentes.length > 0) {
      return responderOperacao(
        res,
        false,
        'Já existe uma conta cadastrada com este e-mail.',
        409
      );
    }

    const senhaHash = hashSenha(senha);

    const inseridos = await supabaseRequest('usuarios', {
      method: 'POST',
      prefer: 'return=representation',
      body: {
        tipo_usuario: 'candidato',
        nome_completo: nomeCompleto,
        email,
        senha_hash: senhaHash,
        aceite_termos: true,
        ativo: true,
      },
    });

    const novoUsuario = Array.isArray(inseridos) ? inseridos[0] : inseridos;

    return responderOperacao(
      res,
      true,
      'Conta criada com sucesso! Redirecionando para o login...',
      201,
      'login-candidato.html',
      { id_usuario: Number(novoUsuario.id_usuario) }
    );
  } catch (erro) {
    if (erro && erro.code === '23505') {
      return responderOperacao(
        res,
        false,
        'Já existe uma conta cadastrada com este e-mail.',
        409
      );
    }

    console.error('Erro em cadastro-candidato:', erro);
    return responderOperacao(
      res,
      false,
      'Não foi possível concluir o cadastro no momento. Tente novamente.',
      500
    );
  }
};
