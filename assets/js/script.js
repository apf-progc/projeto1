// FUNÇÕES REUTILIZÁVEIS DE VALIDAÇÃO

// Criando uma função responsável por validar o nome completo
function validarNomeCompleto(nome) {
  // trim remove os espaços existentes no início e no final do texto
  // split divide o texto em partes
  // filter remove os elementos vazios
  // length retorna a quantidade de elementos
  return nome.trim().split(/\s+/).filter(Boolean).length >= 2;
}

// Criando uma função responsável por validar o formato do e-mail
function validarEmail(campoEmail) {
  // checkValidity verifica se o campo atende às regras definidas no HTML
  return campoEmail.value.trim() !== "" && campoEmail.checkValidity();
}

// Criando uma função responsável por validar a quantidade de caracteres da senha
function validarSenha(senha) {
  return senha.length >= 12 && senha.length <= 128;
}

// Criando uma função responsável por comparar as senhas
function validarConfirmacaoSenha(senha, confirmacaoSenha) {
  // === compara os valores e os tipos das informações
  return confirmacaoSenha !== "" && senha === confirmacaoSenha;
}

// Criando uma função responsável por verificar o preenchimento de um campo
function validarCampoObrigatorio(valor) {
  return valor.trim() !== "";
}

// Criando uma função responsável por calcular os dígitos verificadores
// Esta função será reutilizada na validação do CPF e do CNPJ
function calcularDigitoVerificador(base, pesos) {
  // Criando uma variável para armazenar a soma dos valores
  let soma = 0;

  // Percorrendo os caracteres da base
  for (let i = 0; i < base.length; i++) {
    // Convertendo o caractere em seu valor numérico
    const valor = base.charCodeAt(i) - 48;

    // Multiplicando o valor pelo peso correspondente
    soma += valor * pesos[i];
  }

  // Calculando o resto da divisão por 11
  const resto = soma % 11;

  // Retornando o dígito verificador
  return resto < 2 ? 0 : 11 - resto;
}

// Criando uma função responsável por validar o CNPJ
// Considerando os formatos numérico e alfanumérico
function validarCNPJ(cnpj) {
  // Convertendo as letras para maiúsculas
  // Removendo os pontos, barras, hífens e espaços
  cnpj = cnpj.toUpperCase().replace(/[.\s\/-]/g, "");

  // Verificando se existem 12 caracteres alfanuméricos e 2 dígitos numéricos
  if (!/^[A-Z0-9]{12}[0-9]{2}$/.test(cnpj)) {
    return false;
  }

  // Impedindo a utilização de CNPJs numéricos com todos os dígitos iguais
  if (/^(\d)\1{13}$/.test(cnpj)) {
    return false;
  }

  // Separando os 12 primeiros caracteres do CNPJ
  const base = cnpj.slice(0, 12);

  // Definindo os pesos utilizados no cálculo dos dígitos verificadores
  const pesosPrimeiroDigito = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  const pesosSegundoDigito = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];

  // Reutilizando a função de cálculo dos dígitos verificadores
  const primeiroDigito = calcularDigitoVerificador(base, pesosPrimeiroDigito);
  const segundoDigito = calcularDigitoVerificador(
    base + primeiroDigito,
    pesosSegundoDigito,
  );

  // Comparando os dígitos calculados com os dígitos informados
  return cnpj === base + primeiroDigito + segundoDigito;
}

// Criando uma função responsável por validar o CPF
function validarCPF(cpf) {
  // Removendo os caracteres utilizados na formatação
  cpf = cpf.replace(/[.\s-]/g, "");

  // Verificando se o CPF possui exatamente 11 dígitos
  if (!/^\d{11}$/.test(cpf)) {
    return false;
  }

  // Impedindo a utilização de CPFs com todos os dígitos iguais
  if (/^(\d)\1{10}$/.test(cpf)) {
    return false;
  }

  // Separando os nove primeiros dígitos do CPF
  const base = cpf.slice(0, 9);

  // Definindo os pesos utilizados no cálculo
  const pesosPrimeiroDigito = [10, 9, 8, 7, 6, 5, 4, 3, 2];
  const pesosSegundoDigito = [11, 10, 9, 8, 7, 6, 5, 4, 3, 2];

  // Reutilizando a função de cálculo dos dígitos verificadores
  const primeiroDigito = calcularDigitoVerificador(base, pesosPrimeiroDigito);
  const segundoDigito = calcularDigitoVerificador(
    base + primeiroDigito,
    pesosSegundoDigito,
  );

  // Comparando os dígitos calculados com os dígitos informados
  return cpf === base + primeiroDigito + segundoDigito;
}

// Criando uma função responsável por validar o telefone
function validarTelefone(telefone) {
  // Removendo os caracteres utilizados na formatação
  const numeros = telefone.replace(/\D/g, "");

  // Verificando se o telefone possui DDD e 8 ou 9 dígitos
  return /^\d{10,11}$/.test(numeros);
}

// Criando uma função responsável por validar a data de nascimento
function validarDataNascimento(dataNascimento) {
  // Verificando se a data foi preenchida
  if (!dataNascimento) {
    return false;
  }

  // Convertendo o valor informado em uma data
  const nascimento = new Date(dataNascimento + "T00:00:00");

  // Recuperando a data atual do dispositivo
  const hoje = new Date();

  // Desconsiderando as informações de horário
  hoje.setHours(0, 0, 0, 0);

  // Verificando se a data é válida e não está no futuro
  return !Number.isNaN(nascimento.getTime()) && nascimento <= hoje;
}

// Criando uma função responsável por validar o arquivo de fotografia
function validarFoto(campoFoto) {
  // Permitindo que o campo permaneça vazio por ser opcional
  if (campoFoto.files.length === 0) {
    return true;
  }

  // Recuperando o arquivo selecionado
  const arquivo = campoFoto.files[0];

  // Verificando se o navegador identifica o arquivo como uma imagem
  return arquivo.type.startsWith("image/");
}

// FUNÇÕES REUTILIZÁVEIS DE FORMATAÇÃO

// Criando uma função responsável por formatar o CPF
function formatarCPF(valor) {
  // Removendo os caracteres que não representam números
  valor = valor.replace(/\D/g, "").slice(0, 11);

  // Inserindo os pontos e o hífen nas posições correspondentes
  valor = valor.replace(/^(\d{3})(\d)/, "$1.$2");
  valor = valor.replace(/^(\d{3})\.(\d{3})(\d)/, "$1.$2.$3");
  valor = valor.replace(/\.(\d{3})(\d)/, ".$1-$2");

  // Retornando o CPF formatado
  return valor;
}

// Criando uma função responsável por formatar o CNPJ
function formatarCNPJ(valor) {
  // Convertendo as letras para maiúsculas
  // Mantendo os caracteres alfanuméricos
  valor = valor
    .toUpperCase()
    .replace(/[^A-Z0-9]/g, "")
    .slice(0, 14);

  // Inserindo os caracteres utilizados na formatação
  valor = valor.replace(/^([A-Z0-9]{2})([A-Z0-9])/, "$1.$2");
  valor = valor.replace(/^([A-Z0-9]{2})\.([A-Z0-9]{3})([A-Z0-9])/, "$1.$2.$3");
  valor = valor.replace(/\.([A-Z0-9]{3})([A-Z0-9])/, ".$1/$2");
  valor = valor.replace(/\/([A-Z0-9]{4})([A-Z0-9])/, "/$1-$2");

  // Retornando o CNPJ formatado
  return valor;
}

// Criando uma função responsável por formatar o telefone
function formatarTelefone(valor) {
  // Mantendo somente os números e limitando a quantidade de caracteres
  valor = valor.replace(/\D/g, "").slice(0, 11);

  // Inserindo os parênteses correspondentes ao DDD
  valor = valor.replace(/^(\d{2})(\d)/, "($1) $2");

  // Inserindo o hífen conforme a quantidade de números
  valor = valor.replace(/(\d{4,5})(\d{4})$/, "$1-$2");

  // Retornando o telefone formatado
  return valor;
}

// Criando uma função reutilizável para aplicar a formatação aos campos
function configurarFormatacaoCampo(campo, funcaoFormatacao) {
  // Verificando se o campo existe na página atual
  if (!campo) {
    return;
  }

  // Executando a formatação sempre que o conteúdo for alterado
  campo.addEventListener("input", function () {
    campo.value = funcaoFormatacao(campo.value);
  });
}

// FUNÇÕES REUTILIZÁVEIS DE INTERFACE

// Criando uma função responsável por apresentar mensagens gerais
function exibirMensagem(elemento, mensagem, tipo) {
  // Verificando se o elemento existe
  if (!elemento) {
    return;
  }

  // textContent permite inserir conteúdo textual em um elemento
  elemento.textContent = mensagem;

  // Removendo as classes CSS relacionadas às mensagens anteriores
  elemento.classList.remove("mensagem-erro", "mensagem-sucesso");

  // Verificando se existe uma mensagem a ser apresentada
  if (mensagem !== "" && tipo !== "") {
    // Adicionando a classe correspondente ao tipo da mensagem
    elemento.classList.add("mensagem-" + tipo);
  }
}

// Criando uma função responsável por apresentar erros individuais
function exibirErroCampo(campo, mensagem) {
  // Verificando se o campo existe
  if (!campo) {
    return;
  }

  // Localizando o grupo de elementos correspondente ao campo
  const grupoCampo = campo.closest(".grupo-campo, .grupo-termos");

  // Interrompendo a função caso o grupo não seja encontrado
  if (!grupoCampo) {
    return;
  }

  // Criando um identificador único para a mensagem de erro
  const identificadorErro = "erro-" + campo.id;

  // Verificando se já existe uma mensagem de erro para o campo
  let elementoErro = document.getElementById(identificadorErro);

  // Criando a mensagem somente quando ela ainda não existir
  if (!elementoErro) {
    // createElement permite criar um novo elemento HTML
    elementoErro = document.createElement("small");
    elementoErro.id = identificadorErro;
    elementoErro.classList.add("mensagem-erro-campo");
    elementoErro.setAttribute("aria-live", "polite");

    // appendChild insere o elemento dentro do grupo correspondente
    grupoCampo.appendChild(elementoErro);
  }

  // Atualizando o conteúdo da mensagem
  elementoErro.textContent = mensagem;

  // Aplicando a classe CSS responsável pela identificação visual do erro
  campo.classList.add("campo-invalido");

  // Informando aos recursos de acessibilidade que o campo está inválido
  campo.setAttribute("aria-invalid", "true");

  // Recuperando as descrições anteriormente associadas ao campo
  const descricoes = (campo.getAttribute("aria-describedby") || "")
    .split(/\s+/)
    .filter(Boolean);

  // Acrescentando a mensagem de erro sem remover as orientações existentes
  if (!descricoes.includes(identificadorErro)) {
    descricoes.push(identificadorErro);
  }

  // Atualizando as descrições acessíveis do campo
  campo.setAttribute("aria-describedby", descricoes.join(" "));
}

// Criando uma função responsável por remover os erros individuais
function limparErroCampo(campo) {
  // Verificando se o campo existe
  if (!campo) {
    return;
  }

  // Identificando a mensagem de erro correspondente
  const identificadorErro = "erro-" + campo.id;
  const elementoErro = document.getElementById(identificadorErro);

  // Removendo a mensagem de erro quando ela existir
  if (elementoErro) {
    elementoErro.remove();
  }

  // Removendo a identificação visual do erro
  campo.classList.remove("campo-invalido");

  // Removendo a identificação de campo inválido
  campo.removeAttribute("aria-invalid");

  // Recuperando as descrições associadas ao campo
  const descricoes = (campo.getAttribute("aria-describedby") || "")
    .split(/\s+/)
    .filter(function (descricao) {
      return descricao !== "" && descricao !== identificadorErro;
    });

  // Preservando as orientações originais do campo
  if (descricoes.length > 0) {
    campo.setAttribute("aria-describedby", descricoes.join(" "));
  } else {
    campo.removeAttribute("aria-describedby");
  }
}

// Criando uma função responsável por controlar a habilitação dos botões
function atualizarEstadoBotao(botao, habilitado) {
  // Verificando se o botão existe
  if (botao) {
    botao.disabled = !habilitado;
  }
}

// Criando uma função responsável por verificar um campo
function verificarCampo(campo, valido, mensagem, exibirErro) {
  // Permitindo a reutilização da função em formulários com campos diferentes
  if (!campo) {
    return true;
  }

  // Verificando as regras específicas e as regras definidas no HTML
  const campoValido = valido && campo.checkValidity();

  // Atualizando a identificação visual do campo
  if (campoValido) {
    limparErroCampo(campo);
  } else if (exibirErro) {
    exibirErroCampo(campo, mensagem);
  }

  // Retornando o resultado da validação
  return campoValido;
}

// Criando uma função responsável por identificar a interação com um campo
function campoInteragido(campo) {
  // dataset permite acessar informações personalizadas de um elemento HTML
  return campo && campo.dataset.interagido === "true";
}

// CONTROLE REUTILIZÁVEL DOS FORMULÁRIOS

// Criando uma função responsável por configurar os eventos dos formulários
function configurarEventosFormulario(
  formulario,
  verificarFormulario,
  mensagemSucesso,
  enviarServidor = false,
) {
  // Localizando os elementos compartilhados pelos formulários
  const mensagem = formulario.querySelector(".mensagem-formulario");
  const botao = formulario.querySelector('[type="submit"]');

  // Desativando a apresentação automática das mensagens do navegador
  // As regras do HTML continuarão sendo verificadas pelo JavaScript
  formulario.noValidate = true;

  // Criando uma função para tratar alterações nos campos
  function tratarAlteracao(evento) {
    // Identificando o elemento que recebeu a alteração
    const campo = evento.target;

    // Verificando se o elemento corresponde a um campo do formulário
    if (!campo.matches("input, select, textarea")) {
      return;
    }

    // Registrando que o usuário interagiu com o campo
    campo.dataset.interagido = "true";

    // Limpando mensagens gerais de operações anteriores
    exibirMensagem(mensagem, "", "");

    // Executando novamente a validação
    verificarFormulario(false);
  }

  // Executando a validação durante o preenchimento dos campos
  formulario.addEventListener("input", tratarAlteracao);

  // Executando a validação quando uma alteração for confirmada
  formulario.addEventListener("change", tratarAlteracao);

  // Executando a validação quando o usuário sair de um campo
  formulario.addEventListener("focusout", tratarAlteracao);

  // Configurando o comportamento durante o envio do formulário
  formulario.addEventListener("submit", async function (evento) {
    // Impedindo o recarregamento padrão da página para tratar a resposta via JavaScript
    evento.preventDefault();

    // Verificando todos os campos e apresentando os erros existentes
    const formularioValido = verificarFormulario(true);

    // Interrompendo o envio quando houver campos inválidos
    if (!formularioValido) {
      exibirMensagem(
        mensagem,
        "Verifique os campos destacados antes de continuar.",
        "erro",
      );

      // Localizando o primeiro campo inválido
      const primeiroCampoInvalido = formulario.querySelector(".campo-invalido");

      // Direcionando o foco para o primeiro campo inválido
      if (primeiroCampoInvalido) {
        primeiroCampoInvalido.focus();
      }
      return;
    }

    // Mantendo o comportamento local nos formulários ainda não integrados ao servidor
    if (!enviarServidor) {
      exibirMensagem(mensagem, mensagemSucesso, "sucesso");
      return;
    }

    const textoOriginalBotao = botao ? botao.textContent : "";

    try {
      atualizarEstadoBotao(botao, false);
      if (botao) {
        botao.textContent = "Processando...";
      }
      exibirMensagem(mensagem, "", "");

      const dadosFormulario = Object.fromEntries(new FormData(formulario));

      const resposta = await fetch(formulario.getAttribute("action"), {
        method: "POST",
        body: JSON.stringify(dadosFormulario),
        headers: {
          "Content-Type": "application/json",
          Accept: "application/json",
          "X-Requested-With": "XMLHttpRequest",
        },
        credentials: "same-origin",
      });

      const dados = await resposta.json().catch(function () {
        return null;
      });

      if (!dados) {
        exibirMensagem(
          mensagem,
          "Não foi possível interpretar a resposta do servidor. Tente novamente em instantes.",
          "erro",
        );
        atualizarEstadoBotao(botao, true);
        if (botao) {
          botao.textContent = textoOriginalBotao;
        }
        return;
      }

      if (resposta.ok && dados.sucesso) {
        exibirMensagem(
          mensagem,
          dados.mensagem || mensagemSucesso,
          "sucesso",
        );

        if (dados.redirecionar) {
          window.setTimeout(function () {
            window.location.href = dados.redirecionar;
          }, 900);
        } else {
          atualizarEstadoBotao(botao, true);
          if (botao) {
            botao.textContent = textoOriginalBotao;
          }
        }
      } else {
        exibirMensagem(
          mensagem,
          dados.mensagem || "Não foi possível concluir a operação.",
          "erro",
        );
        atualizarEstadoBotao(botao, true);
        if (botao) {
          botao.textContent = textoOriginalBotao;
        }
      }
    } catch (erro) {
      exibirMensagem(
        mensagem,
        "Erro de comunicação com o servidor. Verifique sua conexão e tente novamente.",
        "erro",
      );
      atualizarEstadoBotao(botao, true);
      if (botao) {
        botao.textContent = textoOriginalBotao;
      }
    }
  });

  // Executando a validação inicial sem apresentar mensagens de erro
  verificarFormulario(false);

  // Habilitando o botão após a configuração dos eventos
  // Isso permite apresentar os erros quando o usuário tentar enviar o formulário
  atualizarEstadoBotao(botao, true);
}

// CONFIGURAÇÃO DOS FORMULÁRIOS DE CADASTRO

// Criando uma função compartilhada pelo cadastro de candidatos e empresas
function configurarFormularioCadastro(formulario) {
  // Identificando os campos compartilhados entre candidatos e empresas
  const nome = formulario.querySelector('[name="nome_completo"]');
  const email = formulario.querySelector('[name="email"]');
  const senha = formulario.querySelector('[name="senha"]');
  const confirmarSenha = formulario.querySelector('[name="confirmar_senha"]');
  const aceiteTermos = formulario.querySelector('[name="aceite_termos"]');

  // Identificando os campos específicos do cadastro empresarial
  const razaoSocial = formulario.querySelector('[name="razao_social"]');
  const nomeFantasia = formulario.querySelector('[name="nome_fantasia"]');
  const cnpj = formulario.querySelector('[name="cnpj"]');

  // Configurando a formatação do CNPJ quando o campo existir
  configurarFormatacaoCampo(cnpj, formatarCNPJ);

  // Criando uma função interna para verificar os campos do formulário
  function verificarFormulario(exibirTodosErros) {
    // Validando o nome completo
    const nomeValido = verificarCampo(
      nome,
      validarNomeCompleto(nome.value),
      "Informe seu nome completo.",
      exibirTodosErros || campoInteragido(nome),
    );

    // Validando o e-mail
    const emailValido = verificarCampo(
      email,
      validarEmail(email),
      "Informe um e-mail válido.",
      exibirTodosErros || campoInteragido(email),
    );

    // Validando a senha
    const senhaValida = verificarCampo(
      senha,
      validarSenha(senha.value),
      "A senha deve possuir entre 12 e 128 caracteres.",
      exibirTodosErros || campoInteragido(senha),
    );

    // Verificando se as senhas informadas são iguais
    const confirmacaoValida = verificarCampo(
      confirmarSenha,
      validarConfirmacaoSenha(senha.value, confirmarSenha.value),
      "Confirme sua senha. As senhas devem ser iguais.",
      exibirTodosErros || campoInteragido(confirmarSenha),
    );

    // Verificando o aceite dos termos de uso
    const termosValidos = verificarCampo(
      aceiteTermos,
      aceiteTermos.checked,
      "É necessário aceitar os Termos de Uso para continuar.",
      exibirTodosErros || campoInteragido(aceiteTermos),
    );

    // Validando a razão social somente quando o campo existir
    const razaoSocialValida = verificarCampo(
      razaoSocial,
      razaoSocial ? validarCampoObrigatorio(razaoSocial.value) : true,
      "Informe a razão social da empresa.",
      exibirTodosErros || campoInteragido(razaoSocial),
    );

    // Verificando o nome fantasia sem tornar seu preenchimento obrigatório
    const nomeFantasiaValido = verificarCampo(
      nomeFantasia,
      true,
      "Verifique o nome fantasia informado.",
      exibirTodosErros || campoInteragido(nomeFantasia),
    );

    // Validando o CNPJ somente quando o campo existir
    const cnpjValido = verificarCampo(
      cnpj,
      cnpj ? validarCNPJ(cnpj.value) : true,
      "Informe um CNPJ válido.",
      exibirTodosErros || campoInteragido(cnpj),
    );

    // Verificando se todos os campos atendem às regras estabelecidas
    return (
      nomeValido &&
      emailValido &&
      senhaValida &&
      confirmacaoValida &&
      termosValidos &&
      razaoSocialValida &&
      nomeFantasiaValido &&
      cnpjValido &&
      formulario.checkValidity()
    );
  }

  // Reutilizando a função responsável pela configuração dos eventos
  configurarEventosFormulario(
    formulario,
    verificarFormulario,
    "Cadastro realizado com sucesso!",
    true,
  );
}

// CONFIGURAÇÃO DOS FORMULÁRIOS DE LOGIN
// Criando uma função compartilhada pelo login de candidatos e empresas
function configurarFormularioLogin(formulario) {
  // Identificando os campos existentes dentro do formulário
  const email = formulario.querySelector('[name="email"]');
  const senha = formulario.querySelector('[name="senha"]');

  // Criando uma função interna para verificar os campos do formulário
  function verificarFormulario(exibirTodosErros) {
    // Validando o e-mail informado
    const emailValido = verificarCampo(
      email,
      validarEmail(email),
      "Informe um e-mail válido.",
      exibirTodosErros || campoInteragido(email),
    );

    // Validando a senha utilizando a mesma função do cadastro
    const senhaValida = verificarCampo(
      senha,
      validarSenha(senha.value),
      senha.value.length === 0
        ? "Informe sua senha."
        : "A senha deve possuir entre 12 e 128 caracteres.",
      exibirTodosErros || campoInteragido(senha),
    );

    // Verificando se todos os campos atendem às regras estabelecidas
    return emailValido && senhaValida && formulario.checkValidity();
  }

  // Reutilizando a função responsável pela configuração dos eventos
  configurarEventosFormulario(
    formulario,
    verificarFormulario,
    "Login realizado com sucesso!",
    true,
  );
}

// CONFIGURAÇÃO DO FORMULÁRIO DE DADOS PESSOAIS

// Criando uma função responsável pela validação dos dados pessoais
function configurarFormularioDadosPessoais(formulario) {
  // Identificando os campos de informações pessoais
  const foto = formulario.querySelector('[name="foto"]');
  const nome = formulario.querySelector('[name="nome_completo"]');
  const dataNascimento = formulario.querySelector('[name="data_nascimento"]');
  const genero = formulario.querySelector('[name="genero"]');
  const cpf = formulario.querySelector('[name="cpf"]');

  // Identificando os campos de contato
  const telefone = formulario.querySelector('[name="telefone"]');
  const email = formulario.querySelector('[name="email"]');

  // Identificando os campos de endereço
  const endereco = formulario.querySelector('[name="endereco"]');
  const cidade = formulario.querySelector('[name="cidade"]');
  const estado = formulario.querySelector('[name="estado"]');

  // Identificando o campo de informações complementares
  const observacoes = formulario.querySelector('[name="observacoes"]');

  // Configurando as funções de formatação dos campos
  configurarFormatacaoCampo(cpf, formatarCPF);
  configurarFormatacaoCampo(telefone, formatarTelefone);

  // Criando uma função interna para verificar os campos do formulário
  function verificarFormulario(exibirTodosErros) {
    // Validando a fotografia selecionada
    const fotoValida = verificarCampo(
      foto,
      validarFoto(foto),
      "Selecione um arquivo de imagem válido.",
      exibirTodosErros || campoInteragido(foto),
    );

    // Validando o nome completo
    const nomeValido = verificarCampo(
      nome,
      validarNomeCompleto(nome.value),
      "Informe seu nome completo.",
      exibirTodosErros || campoInteragido(nome),
    );

    // Validando a data de nascimento
    const nascimentoValido = verificarCampo(
      dataNascimento,
      validarDataNascimento(dataNascimento.value),
      "Informe uma data de nascimento válida.",
      exibirTodosErros || campoInteragido(dataNascimento),
    );

    // Verificando as regras do HTML relacionadas ao gênero
    const generoValido = verificarCampo(
      genero,
      true,
      "Verifique a opção selecionada.",
      exibirTodosErros || campoInteragido(genero),
    );

    // Validando o CPF
    const cpfValido = verificarCampo(
      cpf,
      validarCPF(cpf.value),
      "Informe um CPF válido.",
      exibirTodosErros || campoInteragido(cpf),
    );

    // Validando o telefone
    const telefoneValido = verificarCampo(
      telefone,
      validarTelefone(telefone.value),
      "Informe um telefone válido com DDD.",
      exibirTodosErros || campoInteragido(telefone),
    );

    // Validando o e-mail somente quando o campo possuir conteúdo
    // O preenchimento automático será realizado posteriormente pelo servidor
    const emailValido = verificarCampo(
      email,
      email.value.trim() === "" || validarEmail(email),
      "Verifique o e-mail vinculado ao cadastro.",
      exibirTodosErros || campoInteragido(email),
    );

    // Validando o endereço
    const enderecoValido = verificarCampo(
      endereco,
      validarCampoObrigatorio(endereco.value),
      "Informe seu endereço.",
      exibirTodosErros || campoInteragido(endereco),
    );

    // Validando a cidade
    const cidadeValida = verificarCampo(
      cidade,
      validarCampoObrigatorio(cidade.value),
      "Informe sua cidade.",
      exibirTodosErros || campoInteragido(cidade),
    );

    // Verificando as regras do HTML relacionadas ao estado
    const estadoValido = verificarCampo(
      estado,
      true,
      "Verifique o estado selecionado.",
      exibirTodosErros || campoInteragido(estado),
    );

    // Verificando o campo opcional de observações
    const observacoesValidas = verificarCampo(
      observacoes,
      true,
      "Verifique as informações complementares.",
      exibirTodosErros || campoInteragido(observacoes),
    );

    // Verificando se todos os campos atendem às regras estabelecidas
    return (
      fotoValida &&
      nomeValido &&
      nascimentoValido &&
      generoValido &&
      cpfValido &&
      telefoneValido &&
      emailValido &&
      enderecoValido &&
      cidadeValida &&
      estadoValido &&
      observacoesValidas &&
      formulario.checkValidity()
    );
  }

  // Reutilizando a função responsável pela configuração dos eventos
  configurarEventosFormulario(
    formulario,
    verificarFormulario,
    "Dados pessoais validados com sucesso. O armazenamento será disponibilizado após a integração com o banco de dados.",
  );
}

// CONFIGURAÇÃO DOS MENUS DE ACESSO

// Criando uma função responsável por controlar os menus da página inicial
function configurarMenusAcesso() {
  // Localizando os menus de acesso existentes na página
  const menus = document.querySelectorAll(".menu-acesso");

  // Interrompendo a função quando a página não possuir menus de acesso
  if (menus.length === 0) {
    return;
  }

  // Percorrendo os menus encontrados
  menus.forEach(function (menu) {
    // Executando a função quando o estado do menu for alterado
    menu.addEventListener("toggle", function () {
      // Verificando se o menu atual está aberto
      if (menu.open) {
        // Percorrendo os demais menus
        menus.forEach(function (outroMenu) {
          // Fechando os demais menus de acesso
          if (outroMenu !== menu) {
            outroMenu.open = false;
          }
        });
      }
    });
  });

  // Fechando os menus quando o usuário clicar fora da área de acesso
  document.addEventListener("click", function (evento) {
    if (!evento.target.closest(".menu-acesso")) {
      menus.forEach(function (menu) {
        menu.open = false;
      });
    }
  });

  // Permitindo fechar os menus utilizando a tecla Escape
  document.addEventListener("keydown", function (evento) {
    if (evento.key === "Escape") {
      menus.forEach(function (menu) {
        // Verificando se o menu está aberto
        if (menu.open) {
          menu.open = false;

          // Retornando o foco para o título clicável do menu
          const tituloMenu = menu.querySelector("summary");

          if (tituloMenu) {
            tituloMenu.focus();
          }
        }
      });
    }
  });
}

// CONFIGURAÇÃO DO PAINEL DO CANDIDATO

// Criando uma função responsável por atualizar o progresso visual do perfil
function atualizarProgressoPerfil() {
  // Localizando os elementos responsáveis pelo acompanhamento do perfil
  const listaEtapas = document.getElementById("lista-etapas");
  const percentualProgresso = document.getElementById("percentual-progresso");
  const barraProgresso = document.getElementById("barra-progresso");
  const descricaoProgresso = document.getElementById("descricao-progresso");

  // Verificando se os elementos necessários existem na página
  if (
    !listaEtapas ||
    !percentualProgresso ||
    !barraProgresso ||
    !descricaoProgresso
  ) {
    return;
  }

  // Localizando todas as etapas existentes no painel
  const etapas = listaEtapas.querySelectorAll(".item-etapa");

  // Localizando as etapas identificadas como concluídas
  const etapasConcluidas = listaEtapas.querySelectorAll(
    ".item-etapa .status-concluido",
  );

  // Recuperando a quantidade total de etapas
  const totalEtapas = etapas.length;
  const totalConcluidas = etapasConcluidas.length;

  // Calculando o percentual de conclusão do perfil
  const percentual =
    totalEtapas > 0 ? Math.round((totalConcluidas / totalEtapas) * 100) : 0;

  // Atualizando o percentual apresentado no painel
  percentualProgresso.textContent = percentual + "%";

  // Atualizando o preenchimento da barra de progresso
  barraProgresso.value = percentual;

  // Atualizando a descrição das etapas concluídas
  descricaoProgresso.textContent =
    totalConcluidas + " de " + totalEtapas + " etapas concluídas";
}

// Criando uma função responsável por configurar o painel do candidato
function configurarPainelCandidato() {
  // Verificando se a página possui a lista de etapas do perfil
  const listaEtapas = document.getElementById("lista-etapas");

  // Interrompendo a função quando a página não possuir o painel
  if (!listaEtapas) {
    return;
  }

  // Atualizando a representação visual do progresso
  atualizarProgressoPerfil();

  // Localizando os elementos relacionados às oportunidades profissionais
  const botaoOportunidades = document.getElementById("botao-oportunidades");
  const statusOportunidades = document.getElementById("status-oportunidades");
  const menuOportunidades = document.getElementById("menu-oportunidades");

  // Mantendo as oportunidades indisponíveis nesta etapa do desenvolvimento
  // A liberação dependerá da validação do perfil pelo servidor
  if (botaoOportunidades) {
    atualizarEstadoBotao(botaoOportunidades, false);
  }

  // Mantendo a identificação visual das oportunidades bloqueadas
  if (statusOportunidades) {
    statusOportunidades.classList.remove(
      "status-pendente",
      "status-em-andamento",
      "status-concluido",
    );

    statusOportunidades.classList.add("status-bloqueado");
    statusOportunidades.textContent = "Bloqueado";
  }

  // Mantendo o item de navegação indisponível
  if (menuOportunidades) {
    menuOportunidades.classList.add("item-bloqueado");
    menuOportunidades.setAttribute("aria-disabled", "true");
  }
}

// CARREGAMENTO DA SESSÃO NOS PAINÉIS INTERNOS

// Recuperando os dados do usuário autenticado a partir da sessão PHP
async function carregarSessaoPainel() {
  if (!document.body.classList.contains("pagina-painel")) {
    return;
  }

  const nomeUsuarioElemento = document.getElementById("nome-usuario");
  const caminhoAtual = window.location.pathname.toLowerCase();
  const ehAreaEmpresa = caminhoAtual.includes("/organizacao/");
  const tipoEsperado = ehAreaEmpresa ? "empresa" : "candidato";
  const paginaLogin = ehAreaEmpresa
    ? "login-empresa.html"
    : "login-candidato.html";

  try {
    const resposta = await fetch("/api/sessao", {
      headers: { Accept: "application/json" },
      credentials: "same-origin",
    });

    if (!resposta.ok) {
      window.location.href = paginaLogin;
      return;
    }

    const dados = await resposta.json();

    if (
      !dados ||
      !dados.autenticado ||
      !dados.usuario ||
      dados.usuario.tipo_usuario !== tipoEsperado
    ) {
      window.location.href = paginaLogin;
      return;
    }

    if (nomeUsuarioElemento) {
      nomeUsuarioElemento.textContent = ehAreaEmpresa
        ? dados.usuario.nome_fantasia ||
          dados.usuario.razao_social ||
          dados.usuario.nome_completo
        : dados.usuario.nome_completo;
    }
  } catch (erro) {
    // Mantém o conteúdo estático caso a página seja aberta fora do servidor HTTP
  }
}

// INICIALIZAÇÃO DA PÁGINA

// Executando o código após o carregamento da estrutura HTML
document.addEventListener("DOMContentLoaded", function () {
  // Configurando os menus de acesso da página inicial
  configurarMenusAcesso();

  // Carregando os dados da sessão quando estiver em uma página de painel
  carregarSessaoPainel();

  // Localizando os formulários de cadastro existentes na página
  const formulariosCadastro = document.querySelectorAll(
    "#formulario-candidato, #formulario-empresa",
  );

  // Percorrendo os formulários de cadastro encontrados
  formulariosCadastro.forEach(function (formulario) {
    configurarFormularioCadastro(formulario);
  });

  // Localizando os formulários de login existentes na página
  const formulariosLogin = document.querySelectorAll(
    "#formulario-login-candidato, #formulario-login-empresa",
  );

  // Percorrendo os formulários de login encontrados
  formulariosLogin.forEach(function (formulario) {
    configurarFormularioLogin(formulario);
  });

  // Localizando o formulário de dados pessoais
  const formularioDadosPessoais = document.getElementById(
    "formulario-dados-pessoais",
  );

  // Configurando o formulário de dados pessoais quando ele existir
  if (formularioDadosPessoais) {
    configurarFormularioDadosPessoais(formularioDadosPessoais);
  }

  // Configurando o painel do candidato quando ele existir
  configurarPainelCandidato();
});

/* DICIONÁRIO DE ELEMENTOS, MÉTODOS E OPERADORES JAVASCRIPT
    JavaScript: linguagem de programação utilizada para implementar comportamentos e interações.
    function: permite declarar uma função.
    const: declara uma variável que não pode receber uma nova atribuição.
    let: declara uma variável que pode receber novas atribuições.
    return: encerra uma função e pode retornar um resultado.
    if: executa um bloco de código quando uma condição é verdadeira.
    else: executa um bloco alternativo quando a condição anterior é falsa.
    else if: permite verificar uma condição alternativa.
    for: permite repetir um bloco de código.
    forEach(): executa uma função para cada elemento de uma coleção compatível.
    document: representa o documento HTML carregado no navegador.
    DOM: representação estruturada dos elementos do documento HTML.
    DOMContentLoaded: evento executado após o carregamento e a análise da estrutura HTML.
    addEventListener(): permite associar uma função a um evento.
    querySelector(): retorna o primeiro elemento correspondente ao seletor informado.
    querySelectorAll(): retorna os elementos correspondentes ao seletor informado.
    getElementById(): localiza um elemento por seu identificador.
    createElement(): cria um novo elemento HTML.
    appendChild(): insere um elemento como filho de outro elemento.
    closest(): localiza o próprio elemento ou seu ancestral mais próximo que corresponda ao seletor.
    matches(): verifica se um elemento corresponde ao seletor informado.
    remove(): remove um elemento do documento.
    trim(): remove espaços existentes no início e no final de um texto.
    split(): divide um texto em partes.
    filter(): cria uma coleção contendo os elementos que atendem à condição informada.
    Boolean: representa valores lógicos e permite converter valores para verdadeiro ou falso.
    length: retorna a quantidade de caracteres ou elementos de uma coleção.
    replace(): substitui caracteres ou partes de um texto.
    slice(): retorna uma parte de um texto ou de uma coleção.
    toUpperCase(): converte os caracteres de um texto para maiúsculas.
    charCodeAt(): retorna o código numérico UTF-16 de um caractere.
    startsWith(): verifica se um texto começa com determinado conteúdo.
    includes(): verifica se um valor está presente em um texto ou coleção.
    push(): acrescenta um elemento ao final de um array.
    join(): reúne os elementos de um array em um texto.
    test(): verifica se um texto corresponde a uma expressão regular.
    checkValidity(): verifica se um campo ou formulário atende às regras de validação do HTML.
    textContent: permite recuperar ou alterar o conteúdo textual de um elemento.
    classList: permite manipular as classes CSS de um elemento.
    classList.add(): acrescenta uma ou mais classes CSS.
    classList.remove(): remove uma ou mais classes CSS.
    setAttribute(): define ou altera um atributo HTML.
    getAttribute(): recupera o valor de um atributo HTML.
    removeAttribute(): remove um atributo HTML.
    dataset: permite acessar atributos personalizados iniciados por data-.
    value: representa o valor de um campo ou controle.
    checked: informa se uma caixa de seleção está marcada.
    disabled: informa ou altera o estado de habilitação de um elemento.
    noValidate: permite desativar a validação automática durante o envio de um formulário.
    files: representa a coleção de arquivos selecionados em um campo.
    type: representa o tipo de um elemento ou arquivo.
    open: informa ou altera o estado de abertura de um elemento details.
    focus(): direciona o foco para um elemento.
    input: evento executado durante a alteração do conteúdo de um campo.
    change: evento executado quando uma alteração é confirmada.
    focusout: evento executado quando um elemento perde o foco.
    submit: evento executado durante uma tentativa de envio do formulário.
    toggle: evento executado quando o estado de abertura de um elemento details é alterado.
    click: evento executado quando ocorre um clique.
    keydown: evento executado quando uma tecla é pressionada.
    key: identifica o valor da tecla pressionada.
    Escape: tecla utilizada neste código para fechar os menus.
    target: identifica o elemento que originou um evento.
    preventDefault(): impede o comportamento padrão associado a um evento.
    Date: objeto utilizado para trabalhar com datas e horários.
    new: permite criar uma instância de um objeto.
    getTime(): retorna a representação numérica de uma data em milissegundos.
    setHours(): permite alterar as informações de horário de uma data.
    Number.isNaN(): verifica se um valor numérico corresponde a NaN.
    Math.round(): arredonda um número para o inteiro mais próximo.
    array: estrutura utilizada para armazenar uma coleção de valores.
    expressão regular: padrão utilizado para localizar, verificar ou substituir caracteres.
    \d: representa um dígito numérico em uma expressão regular.
    \D: representa um caractere que não corresponde a um dígito numérico.
    \s: representa um caractere de espaço em branco.
    \1: referencia o conteúdo capturado pelo primeiro grupo da expressão regular.
    ^: identifica o início do texto ou a negação dentro de uma classe de caracteres.
    $: identifica o final do texto.
    []: define uma classe de caracteres ou permite acessar elementos de uma coleção.
    (): permite agrupar partes de uma expressão regular.
    {}: define a quantidade de repetições em uma expressão regular.
    g: permite realizar uma busca global em uma expressão regular.
    $1 e $2: representam grupos capturados durante uma substituição.
    ===: compara os valores e os tipos das informações.
    !==: verifica se os valores ou tipos são diferentes.
    >=: verifica se um valor é maior ou igual a outro.
    <=: verifica se um valor é menor ou igual a outro.
    >: verifica se um valor é maior que outro.
    <: verifica se um valor é menor que outro.
    &&: operador lógico que exige que as condições sejam verdadeiras.
    ||: operador lógico que retorna o primeiro valor verdadeiro ou o último valor avaliado.
    !: operador utilizado para inverter um valor lógico.
    +=: acrescenta um valor ao conteúdo de uma variável.
    ++: incrementa o valor de uma variável em uma unidade.
    %: retorna o resto de uma divisão.
    ?: operador condicional que permite selecionar um valor conforme uma condição.
    true: representa o valor lógico verdadeiro.
    false: representa o valor lógico falso.
    aria-invalid: informa aos recursos de acessibilidade que um campo está inválido.
    aria-describedby: relaciona um elemento às suas descrições complementares.
    aria-live: informa aos recursos de acessibilidade que determinado conteúdo pode ser atualizado.
    aria-disabled: informa aos recursos de acessibilidade que um elemento está indisponível.
*/
