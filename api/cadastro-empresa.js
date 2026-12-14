'use strict';

const { supabaseRequest } = require('./_lib/supabase');
const {
  hashSenha,
  lerCorpo,
  responderOperacao,
  validarNomeCompleto,
  validarEmail,
  validarSenha,
  normalizarCnpj,
  formatarCnpj,
  validarCnpj,
} = require('./_lib/auth');

module.exports = async function handler(req, res) {
  if (req.method !== 'POST') {
    return responderOperacao(res, false, 'Método não permitido.', 405);
  }

  const body = lerCorpo(req);
  const razaoSocial = String(body.razao_social || '').trim();
  const nomeFantasia = String(body.nome_fantasia || '').trim();
  const cnpjInformado = String(body.cnpj || '').trim();
  const nomeCompleto = String(body.nome_completo || '').trim();
  const email = String(body.email || '').trim().toLowerCase();
  const senha = String(body.senha || '');
  const confirmarSenha = String(body.confirmar_senha || '');
  const aceiteTermos =
    body.aceite_termos === '1' ||
    body.aceite_termos === true ||
    body.aceite_termos === 'true' ||
    body.aceite_termos === 'on';

  if (razaoSocial === '' || razaoSocial.length > 200) {
    return responderOperacao(
      res,
      false,
      'Informe a razão social da empresa.',
      422
    );
  }

  if (nomeFantasia.length > 150) {
    return responderOperacao(
      res,
      false,
      'O nome fantasia deve possuir no máximo 150 caracteres.',
      422
    );
  }

  if (!validarCnpj(cnpjInformado)) {
    return responderOperacao(res, false, 'Informe um CNPJ válido.', 422);
  }

  if (!validarNomeCompleto(nomeCompleto)) {
    return responderOperacao(
      res,
      false,
      'Informe o nome completo do responsável.',
      422
    );
  }

  if (!validarEmail(email)) {
    return responderOperacao(
      res,
      false,
      'Informe um e-mail corporativo válido.',
      422
    );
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

  const cnpjFormatado = formatarCnpj(normalizarCnpj(cnpjInformado));
  let idUsuarioCriado = null;

  try {
    const emailExistente = await supabaseRequest(
      `usuarios?select=id_usuario&email=eq.${encodeURIComponent(email)}&limit=1`
    );

    if (Array.isArray(emailExistente) && emailExistente.length > 0) {
      return responderOperacao(
        res,
        false,
        'Já existe uma conta cadastrada com este e-mail.',
        409
      );
    }

    const cnpjExistente = await supabaseRequest(
      `empresas?select=id_empresa&cnpj=eq.${encodeURIComponent(cnpjFormatado)}&limit=1`
    );

    if (Array.isArray(cnpjExistente) && cnpjExistente.length > 0) {
      return responderOperacao(
        res,
        false,
        'Já existe uma empresa cadastrada com este CNPJ.',
        409
      );
    }

    const senhaHash = hashSenha(senha);

    const usuariosInseridos = await supabaseRequest('usuarios', {
      method: 'POST',
      prefer: 'return=representation',
      body: {
        tipo_usuario: 'empresa',
        nome_completo: nomeCompleto,
        email,
        senha_hash: senhaHash,
        aceite_termos: true,
        ativo: true,
      },
    });

    const novoUsuario = Array.isArray(usuariosInseridos)
      ? usuariosInseridos[0]
      : usuariosInseridos;
    idUsuarioCriado = Number(novoUsuario.id_usuario);

    const empresasInseridas = await supabaseRequest('empresas', {
      method: 'POST',
      prefer: 'return=representation',
      body: {
        id_usuario: idUsuarioCriado,
        razao_social: razaoSocial,
        nome_fantasia: nomeFantasia !== '' ? nomeFantasia : null,
        cnpj: cnpjFormatado,
      },
    });

    const novaEmpresa = Array.isArray(empresasInseridas)
      ? empresasInseridas[0]
      : empresasInseridas;

    return responderOperacao(
      res,
      true,
      'Empresa cadastrada com sucesso! Redirecionando para o login...',
      201,
      'login-empresa.html',
      {
        id_usuario: idUsuarioCriado,
        id_empresa: Number(novaEmpresa.id_empresa),
      }
    );
  } catch (erro) {
    if (idUsuarioCriado !== null) {
      try {
        await supabaseRequest(
          `usuarios?id_usuario=eq.${encodeURIComponent(idUsuarioCriado)}`,
          { method: 'DELETE' }
        );
      } catch (erroRollback) {
        console.error('Erro ao desfazer criação de usuário:', erroRollback);
      }
    }

    if (erro && erro.code === '23505') {
      return responderOperacao(
        res,
        false,
        'E-mail ou CNPJ já cadastrado no sistema.',
        409
      );
    }

    console.error('Erro em cadastro-empresa:', erro);
    return responderOperacao(
      res,
      false,
      'Não foi possível concluir o cadastro da empresa no momento. Tente novamente.',
      500
    );
  }
};
