-- Banco de dados do sistema Ânamo Intelligence
-- Compatível com MySQL 8.0+ / MariaDB 10.5+

CREATE DATABASE IF NOT EXISTS projeto_sgc
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE projeto_sgc;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS revisoes_avaliacao;
DROP TABLE IF EXISTS arquivos_avaliacao;
DROP TABLE IF EXISTS respostas_avaliacao;
DROP TABLE IF EXISTS tentativas_avaliacao;
DROP TABLE IF EXISTS questoes_avaliacao;
DROP TABLE IF EXISTS configuracoes_avaliacao;
DROP TABLE IF EXISTS adaptacoes_avaliacao;
DROP TABLE IF EXISTS candidato_comprovantes_competencia;
DROP TABLE IF EXISTS solicitacoes_entrevista;
DROP TABLE IF EXISTS candidaturas;
DROP TABLE IF EXISTS vaga_certificacoes;
DROP TABLE IF EXISTS vaga_idiomas;
DROP TABLE IF EXISTS vaga_competencias_comportamentais;
DROP TABLE IF EXISTS vaga_competencias_tecnicas;
DROP TABLE IF EXISTS vagas;
DROP TABLE IF EXISTS respostas_cultura_organizacional;
DROP TABLE IF EXISTS mapeamentos_cultura_organizacional;
DROP TABLE IF EXISTS respostas_comportamentais;
DROP TABLE IF EXISTS mapeamentos_comportamentais;
DROP TABLE IF EXISTS candidato_resultados_comportamentais;
DROP TABLE IF EXISTS empresa_resultados_cultura;
DROP TABLE IF EXISTS situacoes_comportamentais;
DROP TABLE IF EXISTS competencias_comportamentais;
DROP TABLE IF EXISTS candidato_contextos_competencia;
DROP TABLE IF EXISTS candidato_competencias_tecnicas;
DROP TABLE IF EXISTS competencias_tecnicas;
DROP TABLE IF EXISTS categorias_competencias;
DROP TABLE IF EXISTS candidato_idiomas;
DROP TABLE IF EXISTS idiomas;
DROP TABLE IF EXISTS projetos_pesquisa;
DROP TABLE IF EXISTS certificacoes;
DROP TABLE IF EXISTS cursos;
DROP TABLE IF EXISTS formacoes_academicas;
DROP TABLE IF EXISTS experiencias_profissionais;
DROP TABLE IF EXISTS candidato_areas_interesse;
DROP TABLE IF EXISTS candidato_cargos_interesse;
DROP TABLE IF EXISTS candidato_modalidades_trabalho;
DROP TABLE IF EXISTS candidato_tipos_contrato;
DROP TABLE IF EXISTS perfis_profissionais;
DROP TABLE IF EXISTS candidatos;
DROP TABLE IF EXISTS perfil_institucional;
DROP TABLE IF EXISTS dados_empresariais;
DROP TABLE IF EXISTS empresas;
DROP TABLE IF EXISTS areas_profissionais;
DROP TABLE IF EXISTS usuarios;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE usuarios (
  id_usuario BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tipo_usuario ENUM('candidato', 'empresa', 'administrador') NOT NULL,
  nome_completo VARCHAR(150) NOT NULL,
  email VARCHAR(254) NOT NULL,
  senha_hash VARCHAR(255) NOT NULL,
  aceite_termos BOOLEAN NOT NULL DEFAULT FALSE,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  ultimo_acesso DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_usuario),
  UNIQUE KEY uk_usuarios_email (email)
) ENGINE=InnoDB;

CREATE TABLE areas_profissionais (
  id_area BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(150) NOT NULL,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (id_area),
  UNIQUE KEY uk_areas_nome (nome)
) ENGINE=InnoDB;

CREATE TABLE candidatos (
  id_candidato BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario BIGINT UNSIGNED NOT NULL,
  foto_caminho VARCHAR(255) NULL,
  data_nascimento DATE NOT NULL,
  genero VARCHAR(30) NULL,
  cpf VARCHAR(14) NOT NULL,
  telefone VARCHAR(15) NOT NULL,
  endereco VARCHAR(255) NOT NULL,
  cidade VARCHAR(100) NOT NULL,
  estado CHAR(2) NOT NULL,
  observacoes TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_candidato),
  UNIQUE KEY uk_candidatos_usuario (id_usuario),
  UNIQUE KEY uk_candidatos_cpf (cpf),
  CONSTRAINT fk_candidatos_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuarios (id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE empresas (
  id_empresa BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario BIGINT UNSIGNED NOT NULL,
  razao_social VARCHAR(200) NOT NULL,
  nome_fantasia VARCHAR(150) NULL,
  cnpj VARCHAR(18) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_empresa),
  UNIQUE KEY uk_empresas_usuario (id_usuario),
  UNIQUE KEY uk_empresas_cnpj (cnpj),
  CONSTRAINT fk_empresas_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuarios (id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE dados_empresariais (
  id_dados_empresariais BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_empresa BIGINT UNSIGNED NOT NULL,
  ano_fundacao SMALLINT UNSIGNED NULL,
  segmento_atuacao VARCHAR(150) NULL,
  porte_empresa VARCHAR(50) NULL,
  numero_colaboradores VARCHAR(50) NULL,
  site_institucional VARCHAR(2048) NULL,
  telefone VARCHAR(15) NOT NULL,
  email_institucional VARCHAR(254) NOT NULL,
  cep VARCHAR(9) NOT NULL,
  endereco VARCHAR(200) NOT NULL,
  numero VARCHAR(20) NOT NULL,
  complemento VARCHAR(100) NULL,
  bairro VARCHAR(100) NOT NULL,
  cidade VARCHAR(100) NOT NULL,
  estado CHAR(2) NOT NULL,
  nome_responsavel VARCHAR(150) NOT NULL,
  cargo_responsavel VARCHAR(150) NOT NULL,
  email_responsavel VARCHAR(254) NOT NULL,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_dados_empresariais),
  UNIQUE KEY uk_dados_empresa (id_empresa),
  CONSTRAINT fk_dados_empresa FOREIGN KEY (id_empresa)
    REFERENCES empresas (id_empresa) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE perfil_institucional (
  id_perfil_institucional BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_empresa BIGINT UNSIGNED NOT NULL,
  logotipo_caminho VARCHAR(255) NULL,
  quem_somos TEXT NOT NULL,
  missao VARCHAR(1000) NOT NULL,
  visao VARCHAR(1000) NOT NULL,
  valores TEXT NOT NULL,
  link_glassdoor VARCHAR(2048) NULL,
  avaliacao_glassdoor DECIMAL(2,1) NULL,
  quantidade_avaliacoes INTEGER UNSIGNED NULL,
  data_consulta_glassdoor DATE NULL,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_perfil_institucional),
  UNIQUE KEY uk_perfil_institucional_empresa (id_empresa),
  CONSTRAINT fk_perfil_empresa FOREIGN KEY (id_empresa)
    REFERENCES empresas (id_empresa) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE perfis_profissionais (
  id_perfil_profissional BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_candidato BIGINT UNSIGNED NOT NULL,
  titulo_profissional VARCHAR(150) NOT NULL,
  id_area_atuacao BIGINT UNSIGNED NULL,
  nivel_profissional VARCHAR(30) NULL,
  situacao_profissional VARCHAR(30) NULL,
  resumo_profissional TEXT NOT NULL,
  objetivo_profissional VARCHAR(2000) NULL,
  jornada_minima DECIMAL(5,1) NULL,
  jornada_maxima DECIMAL(5,1) NULL,
  disponibilidade_inicio VARCHAR(30) NULL,
  disponibilidade_viagens VARCHAR(30) NULL,
  disponibilidade_mudanca VARCHAR(30) NULL,
  abrangencia_geografica VARCHAR(30) NULL,
  regioes_interesse VARCHAR(1000) NULL,
  salario_minimo DECIMAL(10,2) NULL,
  salario_desejado DECIMAL(10,2) NULL,
  salario_negociavel BOOLEAN NULL,
  link_linkedin VARCHAR(2048) NULL,
  link_portfolio VARCHAR(2048) NULL,
  link_github VARCHAR(2048) NULL,
  link_lattes VARCHAR(2048) NULL,
  interesse_oportunidades VARCHAR(30) NOT NULL,
  receber_notificacoes BOOLEAN NOT NULL DEFAULT FALSE,
  observacoes VARCHAR(2000) NULL,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_perfil_profissional),
  UNIQUE KEY uk_perfil_candidato (id_candidato),
  CONSTRAINT fk_perfil_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE,
  CONSTRAINT fk_perfil_area FOREIGN KEY (id_area_atuacao)
    REFERENCES areas_profissionais (id_area)
) ENGINE=InnoDB;

CREATE TABLE candidato_tipos_contrato (
  id_candidato BIGINT UNSIGNED NOT NULL,
  tipo_contrato ENUM('clt','pj','estagio','aprendizagem','temporario','estatutario','autonomo','outros') NOT NULL,
  PRIMARY KEY (id_candidato, tipo_contrato),
  CONSTRAINT fk_contrato_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE candidato_modalidades_trabalho (
  id_candidato BIGINT UNSIGNED NOT NULL,
  modalidade ENUM('presencial','hibrido','remoto') NOT NULL,
  PRIMARY KEY (id_candidato, modalidade),
  CONSTRAINT fk_modalidade_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE candidato_cargos_interesse (
  id_candidato BIGINT UNSIGNED NOT NULL,
  cargo VARCHAR(150) NOT NULL,
  PRIMARY KEY (id_candidato, cargo),
  CONSTRAINT fk_cargo_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE candidato_areas_interesse (
  id_candidato BIGINT UNSIGNED NOT NULL,
  id_area BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (id_candidato, id_area),
  CONSTRAINT fk_area_interesse_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE,
  CONSTRAINT fk_area_interesse_area FOREIGN KEY (id_area)
    REFERENCES areas_profissionais (id_area)
) ENGINE=InnoDB;

CREATE TABLE experiencias_profissionais (
  id_experiencia BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_candidato BIGINT UNSIGNED NOT NULL,
  tipo_experiencia VARCHAR(30) NOT NULL,
  nome_empresa VARCHAR(200) NULL,
  cargo VARCHAR(150) NOT NULL,
  departamento VARCHAR(150) NULL,
  id_area_atuacao BIGINT UNSIGNED NULL,
  nivel_profissional VARCHAR(30) NULL,
  tipo_contrato VARCHAR(30) NULL,
  modalidade_trabalho VARCHAR(30) NULL,
  jornada_semanal DECIMAL(5,1) NULL,
  pais VARCHAR(100) NOT NULL DEFAULT 'Brasil',
  estado VARCHAR(150) NULL,
  cidade VARCHAR(150) NULL,
  experiencia_atual BOOLEAN NOT NULL,
  data_inicio CHAR(7) NULL,
  data_termino CHAR(7) NULL,
  atividades TEXT NOT NULL,
  responsabilidades TEXT NULL,
  processos_trabalho TEXT NULL,
  ferramentas_tecnologias TEXT NULL,
  conhecimentos_adquiridos TEXT NULL,
  projetos_relevantes TEXT NULL,
  resultados_alcancados TEXT NULL,
  palavras_chave VARCHAR(500) NULL,
  link_experiencia VARCHAR(2048) NULL,
  comprovante_caminho VARCHAR(255) NULL,
  observacoes TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_experiencia),
  KEY idx_experiencias_candidato (id_candidato),
  KEY idx_experiencias_empresa (nome_empresa),
  CONSTRAINT fk_experiencia_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE,
  CONSTRAINT fk_experiencia_area FOREIGN KEY (id_area_atuacao)
    REFERENCES areas_profissionais (id_area)
) ENGINE=InnoDB;

CREATE TABLE formacoes_academicas (
  id_formacao BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_candidato BIGINT UNSIGNED NOT NULL,
  tipo_registro ENUM('formacao','curso') NOT NULL,
  nome_curso VARCHAR(200) NULL,
  escolaridade VARCHAR(30) NULL,
  tipo_graduacao VARCHAR(30) NULL,
  tipo_especializacao VARCHAR(30) NULL,
  tipo_pos_graduacao VARCHAR(30) NULL,
  tipo_curso VARCHAR(50) NULL,
  instituicao VARCHAR(200) NOT NULL,
  area_conhecimento VARCHAR(100) NULL,
  pais VARCHAR(100) NULL,
  modalidade VARCHAR(30) NULL,
  situacao VARCHAR(30) NOT NULL,
  ano_inicio SMALLINT UNSIGNED NULL,
  ano_conclusao SMALLINT UNSIGNED NULL,
  previsao_conclusao SMALLINT UNSIGNED NULL,
  ano_interrupcao SMALLINT UNSIGNED NULL,
  carga_horaria INTEGER UNSIGNED NULL,
  titulo_trabalho VARCHAR(500) NULL,
  linha_pesquisa VARCHAR(200) NULL,
  palavras_chave VARCHAR(500) NULL,
  resumo_pesquisa TEXT NULL,
  conhecimentos_adquiridos TEXT NULL,
  link_trabalho VARCHAR(2048) NULL,
  comprovante_caminho VARCHAR(255) NULL,
  observacoes TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_formacao),
  KEY idx_formacoes_candidato (id_candidato),
  CONSTRAINT fk_formacao_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE certificacoes (
  id_certificacao BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_candidato BIGINT UNSIGNED NOT NULL,
  nome VARCHAR(200) NOT NULL,
  instituicao_certificadora VARCHAR(200) NOT NULL,
  area_conhecimento VARCHAR(100) NULL,
  data_emissao DATE NULL,
  possui_validade BOOLEAN NOT NULL DEFAULT FALSE,
  data_validade DATE NULL,
  codigo_credencial VARCHAR(150) NULL,
  link_credencial VARCHAR(2048) NULL,
  conhecimentos_certificados TEXT NULL,
  comprovante_caminho VARCHAR(255) NULL,
  observacoes TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_certificacao),
  KEY idx_certificacao_candidato (id_candidato),
  CONSTRAINT fk_certificacao_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE projetos_pesquisa (
  id_projeto BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_candidato BIGINT UNSIGNED NOT NULL,
  titulo VARCHAR(500) NOT NULL,
  tipo_pesquisa VARCHAR(50) NULL,
  instituicao_vinculada VARCHAR(200) NULL,
  area_conhecimento VARCHAR(100) NULL,
  linha_pesquisa VARCHAR(200) NULL,
  papel VARCHAR(50) NULL,
  orientador VARCHAR(200) NULL,
  agencia_financiadora VARCHAR(200) NULL,
  situacao VARCHAR(30) NOT NULL,
  ano_inicio SMALLINT UNSIGNED NULL,
  ano_conclusao SMALLINT UNSIGNED NULL,
  previsao_conclusao SMALLINT UNSIGNED NULL,
  ano_interrupcao SMALLINT UNSIGNED NULL,
  objetivo TEXT NOT NULL,
  metodologia TEXT NULL,
  resultados TEXT NULL,
  conhecimentos_desenvolvidos TEXT NULL,
  palavras_chave VARCHAR(500) NULL,
  link_projeto VARCHAR(2048) NULL,
  comprovante_caminho VARCHAR(255) NULL,
  observacoes TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_projeto),
  KEY idx_projeto_candidato (id_candidato),
  CONSTRAINT fk_projeto_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE idiomas (
  id_idioma BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  codigo VARCHAR(30) NOT NULL,
  nome VARCHAR(100) NOT NULL,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (id_idioma),
  UNIQUE KEY uk_idiomas_codigo (codigo)
) ENGINE=InnoDB;

CREATE TABLE candidato_idiomas (
  id_candidato_idioma BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_candidato BIGINT UNSIGNED NOT NULL,
  id_idioma BIGINT UNSIGNED NOT NULL,
  outro_idioma VARCHAR(100) NULL,
  idioma_materno BOOLEAN NOT NULL DEFAULT FALSE,
  nivel_leitura VARCHAR(30) NULL,
  nivel_escrita VARCHAR(30) NULL,
  nivel_compreensao VARCHAR(30) NULL,
  nivel_conversacao VARCHAR(30) NULL,
  nivel_compreensao_libras VARCHAR(30) NULL,
  nivel_expressao_libras VARCHAR(30) NULL,
  video_proficiencia_caminho VARCHAR(255) NULL,
  status_validacao ENUM('nao_solicitada','em_avaliacao','validada','nao_validada') NOT NULL DEFAULT 'nao_solicitada',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_candidato_idioma),
  UNIQUE KEY uk_candidato_idioma (id_candidato, id_idioma),
  CONSTRAINT fk_candidato_idioma_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE,
  CONSTRAINT fk_candidato_idioma FOREIGN KEY (id_idioma)
    REFERENCES idiomas (id_idioma)
) ENGINE=InnoDB;

CREATE TABLE categorias_competencias (
  id_categoria BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(150) NOT NULL,
  tipo ENUM('tecnica','comportamental') NOT NULL,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (id_categoria),
  UNIQUE KEY uk_categoria_nome_tipo (nome, tipo)
) ENGINE=InnoDB;

CREATE TABLE competencias_tecnicas (
  id_competencia BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_categoria BIGINT UNSIGNED NOT NULL,
  nome VARCHAR(200) NOT NULL,
  descricao TEXT NULL,
  ativa BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (id_competencia),
  UNIQUE KEY uk_competencia_categoria_nome (id_categoria, nome),
  CONSTRAINT fk_competencia_categoria FOREIGN KEY (id_categoria)
    REFERENCES categorias_competencias (id_categoria)
) ENGINE=InnoDB;

CREATE TABLE candidato_competencias_tecnicas (
  id_competencia_candidato BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_candidato BIGINT UNSIGNED NOT NULL,
  id_competencia BIGINT UNSIGNED NULL,
  nome_nao_catalogada VARCHAR(200) NULL,
  categoria_sugerida VARCHAR(150) NULL,
  descricao_nao_catalogada TEXT NULL,
  nivel_dominio TINYINT UNSIGNED NOT NULL,
  tempo_experiencia VARCHAR(30) NULL,
  ultima_utilizacao VARCHAR(30) NULL,
  contexto_aplicacao TEXT NULL,
  ferramentas_tecnologias TEXT NULL,
  projetos_relacionados TEXT NULL,
  resultados_alcancados TEXT NULL,
  interesse_aprimoramento VARCHAR(30) NULL,
  interesse_aplicacao_profissional VARCHAR(30) NULL,
  objetivos_desenvolvimento TEXT NULL,
  link_evidencia VARCHAR(2048) NULL,
  descricao_evidencia TEXT NULL,
  interesse_validacao VARCHAR(30) NULL,
  observacoes TEXT NULL,
  status_validacao ENUM('nao_solicitada','em_avaliacao','validada','nao_validada') NOT NULL DEFAULT 'nao_solicitada',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_competencia_candidato),
  KEY idx_competencia_candidato (id_candidato),
  CONSTRAINT fk_competencia_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE,
  CONSTRAINT fk_competencia_catalogada FOREIGN KEY (id_competencia)
    REFERENCES competencias_tecnicas (id_competencia),
  CONSTRAINT chk_nivel_dominio CHECK (nivel_dominio BETWEEN 1 AND 4)
) ENGINE=InnoDB;

CREATE TABLE candidato_contextos_competencia (
  id_competencia_candidato BIGINT UNSIGNED NOT NULL,
  contexto ENUM('profissional','academico','cursos','autodidata','projetos','voluntariado','outros') NOT NULL,
  PRIMARY KEY (id_competencia_candidato, contexto),
  CONSTRAINT fk_contexto_competencia FOREIGN KEY (id_competencia_candidato)
    REFERENCES candidato_competencias_tecnicas (id_competencia_candidato) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE candidato_comprovantes_competencia (
  id_comprovante BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_competencia_candidato BIGINT UNSIGNED NOT NULL,
  caminho_arquivo VARCHAR(255) NOT NULL,
  nome_original VARCHAR(255) NOT NULL,
  tipo_mime VARCHAR(100) NOT NULL,
  tamanho_bytes BIGINT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_comprovante),
  CONSTRAINT fk_comprovante_competencia FOREIGN KEY (id_competencia_candidato)
    REFERENCES candidato_competencias_tecnicas (id_competencia_candidato) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE competencias_comportamentais (
  id_competencia_comportamental BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(150) NOT NULL,
  descricao TEXT NULL,
  orientacao_desenvolvimento TEXT NULL,
  ativa BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (id_competencia_comportamental),
  UNIQUE KEY uk_competencia_comportamental (nome)
) ENGINE=InnoDB;

CREATE TABLE situacoes_comportamentais (
  id_situacao BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  codigo VARCHAR(30) NOT NULL,
  tipo ENUM('candidato','organizacional') NOT NULL,
  versao_metodologia VARCHAR(30) NOT NULL,
  enunciado TEXT NOT NULL,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (id_situacao),
  UNIQUE KEY uk_situacao_codigo_tipo (codigo, tipo)
) ENGINE=InnoDB;

CREATE TABLE mapeamentos_comportamentais (
  id_mapeamento BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_candidato BIGINT UNSIGNED NOT NULL,
  versao_metodologia VARCHAR(30) NOT NULL,
  situacoes_respondidas SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  status ENUM('rascunho','concluido','cancelado') NOT NULL DEFAULT 'rascunho',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  completed_at DATETIME NULL,
  PRIMARY KEY (id_mapeamento),
  KEY idx_mapeamento_candidato (id_candidato),
  CONSTRAINT fk_mapeamento_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE candidato_resultados_comportamentais (
  id_resultado BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_mapeamento BIGINT UNSIGNED NOT NULL,
  id_competencia_comportamental BIGINT UNSIGNED NOT NULL,
  tendencia_identificada VARCHAR(100) NULL,
  contexto_aplicacao TEXT NULL,
  orientacao_desenvolvimento TEXT NULL,
  pontuacao DECIMAL(5,2) NULL,
  PRIMARY KEY (id_resultado),
  UNIQUE KEY uk_resultado_mapeamento_competencia (id_mapeamento, id_competencia_comportamental),
  CONSTRAINT fk_resultado_mapeamento FOREIGN KEY (id_mapeamento)
    REFERENCES mapeamentos_comportamentais (id_mapeamento) ON DELETE CASCADE,
  CONSTRAINT fk_resultado_competencia FOREIGN KEY (id_competencia_comportamental)
    REFERENCES competencias_comportamentais (id_competencia_comportamental)
) ENGINE=InnoDB;

CREATE TABLE respostas_comportamentais (
  id_resposta BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_mapeamento BIGINT UNSIGNED NOT NULL,
  id_situacao BIGINT UNSIGNED NOT NULL,
  alternativa VARCHAR(1) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_resposta),
  UNIQUE KEY uk_resposta_mapeamento_situacao (id_mapeamento, id_situacao),
  CONSTRAINT fk_resposta_mapeamento FOREIGN KEY (id_mapeamento)
    REFERENCES mapeamentos_comportamentais (id_mapeamento) ON DELETE CASCADE,
  CONSTRAINT fk_resposta_situacao FOREIGN KEY (id_situacao)
    REFERENCES situacoes_comportamentais (id_situacao)
) ENGINE=InnoDB;

CREATE TABLE mapeamentos_cultura_organizacional (
  id_mapeamento_cultura BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_empresa BIGINT UNSIGNED NOT NULL,
  versao_metodologia VARCHAR(30) NOT NULL,
  situacoes_respondidas SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  status ENUM('rascunho','concluido','cancelado') NOT NULL DEFAULT 'rascunho',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  completed_at DATETIME NULL,
  PRIMARY KEY (id_mapeamento_cultura),
  KEY idx_mapeamento_cultura_empresa (id_empresa),
  CONSTRAINT fk_mapeamento_cultura_empresa FOREIGN KEY (id_empresa)
    REFERENCES empresas (id_empresa) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE empresa_resultados_cultura (
  id_resultado_cultura BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_mapeamento_cultura BIGINT UNSIGNED NOT NULL,
  dimensao VARCHAR(150) NOT NULL,
  pontuacao DECIMAL(5,2) NULL,
  descricao TEXT NULL,
  PRIMARY KEY (id_resultado_cultura),
  KEY idx_resultado_cultura_mapeamento (id_mapeamento_cultura),
  CONSTRAINT fk_resultado_cultura_mapeamento FOREIGN KEY (id_mapeamento_cultura)
    REFERENCES mapeamentos_cultura_organizacional (id_mapeamento_cultura) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE respostas_cultura_organizacional (
  id_resposta BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_mapeamento_cultura BIGINT UNSIGNED NOT NULL,
  id_situacao BIGINT UNSIGNED NOT NULL,
  alternativa TINYINT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_resposta),
  UNIQUE KEY uk_resposta_cultura_situacao (id_mapeamento_cultura, id_situacao),
  CONSTRAINT fk_resposta_cultura_mapeamento FOREIGN KEY (id_mapeamento_cultura)
    REFERENCES mapeamentos_cultura_organizacional (id_mapeamento_cultura) ON DELETE CASCADE,
  CONSTRAINT fk_resposta_cultura_situacao FOREIGN KEY (id_situacao)
    REFERENCES situacoes_comportamentais (id_situacao)
) ENGINE=InnoDB;

CREATE TABLE vagas (
  id_vaga BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_empresa BIGINT UNSIGNED NOT NULL,
  titulo VARCHAR(150) NOT NULL,
  departamento VARCHAR(150) NOT NULL,
  quantidade_vagas INTEGER UNSIGNED NOT NULL DEFAULT 1,
  nivel_profissional VARCHAR(30) NOT NULL,
  tipo_contrato VARCHAR(30) NOT NULL,
  modalidade_trabalho VARCHAR(30) NOT NULL,
  jornada_semanal DECIMAL(5,1) NULL,
  salario_minimo DECIMAL(10,2) NULL,
  salario_maximo DECIMAL(10,2) NULL,
  divulgar_salario BOOLEAN NOT NULL DEFAULT FALSE,
  beneficios TEXT NULL,
  cidade VARCHAR(100) NULL,
  estado CHAR(2) NULL,
  abrangencia_remoto VARCHAR(30) NULL,
  objetivo_funcao TEXT NOT NULL,
  responsabilidades TEXT NULL,
  requisitos_complementares TEXT NULL,
  escolaridade VARCHAR(30) NOT NULL,
  situacao_formacao VARCHAR(30) NULL,
  area_formacao VARCHAR(150) NULL,
  tempo_experiencia VARCHAR(30) NOT NULL,
  area_experiencia TEXT NULL,
  curso_certificacao VARCHAR(200) NULL,
  requisito_certificacao VARCHAR(30) NULL,
  tipo_oportunidade VARCHAR(30) NOT NULL,
  recursos_acessibilidade TEXT NULL,
  data_abertura DATE NOT NULL,
  data_encerramento DATE NULL,
  observacoes TEXT NULL,
  situacao_vaga ENUM('rascunho','publicada','pausada','encerrada','cancelada') NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_vaga),
  KEY idx_vagas_empresa (id_empresa),
  KEY idx_vagas_situacao (situacao_vaga),
  CONSTRAINT fk_vaga_empresa FOREIGN KEY (id_empresa)
    REFERENCES empresas (id_empresa) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE vaga_competencias_tecnicas (
  id_vaga_competencia BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_vaga BIGINT UNSIGNED NOT NULL,
  id_competencia BIGINT UNSIGNED NOT NULL,
  nivel_exigido TINYINT UNSIGNED NOT NULL,
  requisito ENUM('desejavel','importante','obrigatorio') NOT NULL,
  PRIMARY KEY (id_vaga_competencia),
  UNIQUE KEY uk_vaga_competencia (id_vaga, id_competencia),
  CONSTRAINT fk_vaga_competencia_vaga FOREIGN KEY (id_vaga)
    REFERENCES vagas (id_vaga) ON DELETE CASCADE,
  CONSTRAINT fk_vaga_competencia FOREIGN KEY (id_competencia)
    REFERENCES competencias_tecnicas (id_competencia),
  CONSTRAINT chk_vaga_nivel_tecnico CHECK (nivel_exigido BETWEEN 1 AND 4)
) ENGINE=InnoDB;

CREATE TABLE vaga_competencias_comportamentais (
  id_vaga_competencia_comportamental BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_vaga BIGINT UNSIGNED NOT NULL,
  id_competencia_comportamental BIGINT UNSIGNED NOT NULL,
  nivel_exigido TINYINT UNSIGNED NOT NULL,
  requisito ENUM('desejavel','importante','obrigatorio') NOT NULL,
  PRIMARY KEY (id_vaga_competencia_comportamental),
  UNIQUE KEY uk_vaga_competencia_comportamental (id_vaga, id_competencia_comportamental),
  CONSTRAINT fk_vaga_comp_vaga FOREIGN KEY (id_vaga)
    REFERENCES vagas (id_vaga) ON DELETE CASCADE,
  CONSTRAINT fk_vaga_comp_comportamental FOREIGN KEY (id_competencia_comportamental)
    REFERENCES competencias_comportamentais (id_competencia_comportamental),
  CONSTRAINT chk_vaga_nivel_comportamental CHECK (nivel_exigido BETWEEN 1 AND 5)
) ENGINE=InnoDB;

CREATE TABLE vaga_idiomas (
  id_vaga_idioma BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_vaga BIGINT UNSIGNED NOT NULL,
  id_idioma BIGINT UNSIGNED NOT NULL,
  nivel_exigido VARCHAR(30) NOT NULL,
  requisito ENUM('desejavel','importante','obrigatorio') NOT NULL,
  PRIMARY KEY (id_vaga_idioma),
  UNIQUE KEY uk_vaga_idioma (id_vaga, id_idioma),
  CONSTRAINT fk_vaga_idioma_vaga FOREIGN KEY (id_vaga)
    REFERENCES vagas (id_vaga) ON DELETE CASCADE,
  CONSTRAINT fk_vaga_idioma_catalogo FOREIGN KEY (id_idioma)
    REFERENCES idiomas (id_idioma)
) ENGINE=InnoDB;

CREATE TABLE vaga_certificacoes (
  id_vaga BIGINT UNSIGNED NOT NULL,
  nome_certificacao VARCHAR(200) NOT NULL,
  requisito ENUM('desejavel','importante','obrigatorio') NOT NULL,
  PRIMARY KEY (id_vaga, nome_certificacao),
  CONSTRAINT fk_vaga_certificacao_vaga FOREIGN KEY (id_vaga)
    REFERENCES vagas (id_vaga) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE candidaturas (
  id_candidatura BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_vaga BIGINT UNSIGNED NOT NULL,
  id_candidato BIGINT UNSIGNED NOT NULL,
  mensagem_apresentacao TEXT NULL,
  adaptacao_processo_seletivo TEXT NULL,
  aceite_compartilhamento BOOLEAN NOT NULL DEFAULT FALSE,
  compatibilidade_tecnica DECIMAL(5,2) NULL,
  compatibilidade_comportamental DECIMAL(5,2) NULL,
  situacao ENUM('inscrita','em_analise','pre_selecao','entrevista','aprovada','reprovada','desistiu','cancelada') NOT NULL DEFAULT 'inscrita',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_candidatura),
  UNIQUE KEY uk_candidatura_vaga_candidato (id_vaga, id_candidato),
  KEY idx_candidaturas_candidato (id_candidato),
  CONSTRAINT fk_candidatura_vaga FOREIGN KEY (id_vaga)
    REFERENCES vagas (id_vaga) ON DELETE CASCADE,
  CONSTRAINT fk_candidatura_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE solicitacoes_entrevista (
  id_entrevista BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_candidatura BIGINT UNSIGNED NOT NULL,
  data_entrevista DATE NOT NULL,
  horario_entrevista TIME NOT NULL,
  modalidade ENUM('presencial','online','telefonica') NOT NULL,
  local_entrevista VARCHAR(500) NULL,
  observacoes TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_entrevista),
  KEY idx_entrevista_candidatura (id_candidatura),
  CONSTRAINT fk_entrevista_candidatura FOREIGN KEY (id_candidatura)
    REFERENCES candidaturas (id_candidatura) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE configuracoes_avaliacao (
  id_configuracao_avaliacao BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_competencia BIGINT UNSIGNED NULL,
  titulo VARCHAR(200) NOT NULL,
  descricao TEXT NULL,
  tipo_avaliacao ENUM('objetiva','discursiva','pratica','combinada') NOT NULL,
  tempo_limite_minutos INTEGER UNSIGNED NULL,
  gravacao_obrigatoria BOOLEAN NOT NULL DEFAULT FALSE,
  ativa BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (id_configuracao_avaliacao),
  CONSTRAINT fk_config_avaliacao_competencia FOREIGN KEY (id_competencia)
    REFERENCES competencias_tecnicas (id_competencia)
) ENGINE=InnoDB;

CREATE TABLE adaptacoes_avaliacao (
  id_adaptacao BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_competencia_candidato BIGINT UNSIGNED NOT NULL,
  necessita_adaptacao BOOLEAN NOT NULL,
  tipo_adaptacao VARCHAR(30) NULL,
  descricao_adaptacao TEXT NULL,
  status ENUM('pendente','aprovada','negada') NOT NULL DEFAULT 'pendente',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_adaptacao),
  CONSTRAINT fk_adaptacao_competencia FOREIGN KEY (id_competencia_candidato)
    REFERENCES candidato_competencias_tecnicas (id_competencia_candidato) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE tentativas_avaliacao (
  id_tentativa BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_candidato BIGINT UNSIGNED NOT NULL,
  id_competencia_candidato BIGINT UNSIGNED NOT NULL,
  id_configuracao_avaliacao BIGINT UNSIGNED NOT NULL,
  confirmar_orientacoes BOOLEAN NOT NULL DEFAULT FALSE,
  confirmar_autoria BOOLEAN NOT NULL DEFAULT FALSE,
  ciencia_gravacao BOOLEAN NOT NULL DEFAULT FALSE,
  observacoes_avaliacao TEXT NULL,
  status ENUM('iniciada','em_andamento','aguardando_correcao','concluida','cancelada') NOT NULL DEFAULT 'iniciada',
  nota DECIMAL(5,2) NULL,
  gravacao_caminho VARCHAR(255) NULL,
  started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  completed_at DATETIME NULL,
  PRIMARY KEY (id_tentativa),
  KEY idx_tentativas_competencia (id_competencia_candidato),
  CONSTRAINT fk_tentativa_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE,
  CONSTRAINT fk_tentativa_competencia FOREIGN KEY (id_competencia_candidato)
    REFERENCES candidato_competencias_tecnicas (id_competencia_candidato) ON DELETE CASCADE,
  CONSTRAINT fk_tentativa_configuracao FOREIGN KEY (id_configuracao_avaliacao)
    REFERENCES configuracoes_avaliacao (id_configuracao_avaliacao)
) ENGINE=InnoDB;

CREATE TABLE questoes_avaliacao (
  id_questao BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_configuracao_avaliacao BIGINT UNSIGNED NOT NULL,
  tipo ENUM('objetiva','discursiva','pratica') NOT NULL,
  enunciado TEXT NOT NULL,
  alternativas JSON NULL,
  resposta_correta TEXT NULL,
  pontuacao DECIMAL(5,2) NOT NULL DEFAULT 1,
  ativa BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (id_questao),
  CONSTRAINT fk_questao_configuracao FOREIGN KEY (id_configuracao_avaliacao)
    REFERENCES configuracoes_avaliacao (id_configuracao_avaliacao) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE respostas_avaliacao (
  id_resposta_avaliacao BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_tentativa BIGINT UNSIGNED NOT NULL,
  id_questao BIGINT UNSIGNED NOT NULL,
  resposta_objetiva VARCHAR(10) NULL,
  resposta_discursiva TEXT NULL,
  nota DECIMAL(5,2) NULL,
  resposta_correta BOOLEAN NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_resposta_avaliacao),
  UNIQUE KEY uk_resposta_tentativa_questao (id_tentativa, id_questao),
  CONSTRAINT fk_resposta_avaliacao_tentativa FOREIGN KEY (id_tentativa)
    REFERENCES tentativas_avaliacao (id_tentativa) ON DELETE CASCADE,
  CONSTRAINT fk_resposta_avaliacao_questao FOREIGN KEY (id_questao)
    REFERENCES questoes_avaliacao (id_questao)
) ENGINE=InnoDB;

CREATE TABLE arquivos_avaliacao (
  id_arquivo BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_tentativa BIGINT UNSIGNED NOT NULL,
  caminho_arquivo VARCHAR(255) NOT NULL,
  nome_original VARCHAR(255) NOT NULL,
  tipo_mime VARCHAR(100) NOT NULL,
  tamanho_bytes BIGINT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_arquivo),
  CONSTRAINT fk_arquivo_tentativa FOREIGN KEY (id_tentativa)
    REFERENCES tentativas_avaliacao (id_tentativa) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE revisoes_avaliacao (
  id_revisao BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_tentativa BIGINT UNSIGNED NOT NULL,
  id_questao BIGINT UNSIGNED NULL,
  motivo VARCHAR(30) NOT NULL,
  justificativa TEXT NOT NULL,
  referencia_gravacao VARCHAR(100) NULL,
  confirmar_solicitacao BOOLEAN NOT NULL DEFAULT FALSE,
  status ENUM('solicitada','em_analise','deferida','indeferida') NOT NULL DEFAULT 'solicitada',
  resposta_revisao TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_revisao),
  CONSTRAINT fk_revisao_tentativa FOREIGN KEY (id_tentativa)
    REFERENCES tentativas_avaliacao (id_tentativa) ON DELETE CASCADE,
  CONSTRAINT fk_revisao_questao FOREIGN KEY (id_questao)
    REFERENCES questoes_avaliacao (id_questao)
) ENGINE=InnoDB;

-- Catálogos iniciais utilizados pelas páginas
INSERT INTO idiomas (codigo, nome) VALUES
  ('portugues', 'Português'), ('ingles', 'Inglês'),
  ('espanhol', 'Espanhol'), ('frances', 'Francês'),
  ('alemao', 'Alemão'), ('italiano', 'Italiano'),
  ('mandarim', 'Mandarim'), ('japones', 'Japonês'),
  ('libras', 'Libras'), ('outros', 'Outros');

INSERT INTO areas_profissionais (nome) VALUES
  ('Tecnologia da Informação'), ('Administração'), ('Engenharia'),
  ('Saúde'), ('Educação'), ('Marketing'), ('Recursos Humanos'),
  ('Finanças'), ('Jurídico'), ('Comercial'), ('Logística'),
  ('Produção'), ('Design'), ('Serviços'), ('Pesquisa'),
  ('Multidisciplinar'), ('Outros');
