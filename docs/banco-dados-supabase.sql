-- Banco de dados do sistema Ânamo Intelligence
-- Convertido para PostgreSQL / Supabase

DROP TABLE IF EXISTS revisoes_avaliacao CASCADE;
DROP TABLE IF EXISTS arquivos_avaliacao CASCADE;
DROP TABLE IF EXISTS respostas_avaliacao CASCADE;
DROP TABLE IF EXISTS tentativas_avaliacao CASCADE;
DROP TABLE IF EXISTS questoes_avaliacao CASCADE;
DROP TABLE IF EXISTS configuracoes_avaliacao CASCADE;
DROP TABLE IF EXISTS adaptacoes_avaliacao CASCADE;
DROP TABLE IF EXISTS candidato_comprovantes_competencia CASCADE;
DROP TABLE IF EXISTS solicitacoes_entrevista CASCADE;
DROP TABLE IF EXISTS candidaturas CASCADE;
DROP TABLE IF EXISTS vaga_certificacoes CASCADE;
DROP TABLE IF EXISTS vaga_idiomas CASCADE;
DROP TABLE IF EXISTS vaga_competencias_comportamentais CASCADE;
DROP TABLE IF EXISTS vaga_competencias_tecnicas CASCADE;
DROP TABLE IF EXISTS vagas CASCADE;
DROP TABLE IF EXISTS respostas_cultura_organizacional CASCADE;
DROP TABLE IF EXISTS mapeamentos_cultura_organizacional CASCADE;
DROP TABLE IF EXISTS respostas_comportamentais CASCADE;
DROP TABLE IF EXISTS mapeamentos_comportamentais CASCADE;
DROP TABLE IF EXISTS candidato_resultados_comportamentais CASCADE;
DROP TABLE IF EXISTS empresa_resultados_cultura CASCADE;
DROP TABLE IF EXISTS situacoes_comportamentais CASCADE;
DROP TABLE IF EXISTS competencias_comportamentais CASCADE;
DROP TABLE IF EXISTS candidato_contextos_competencia CASCADE;
DROP TABLE IF EXISTS candidato_competencias_tecnicas CASCADE;
DROP TABLE IF EXISTS competencias_tecnicas CASCADE;
DROP TABLE IF EXISTS categorias_competencias CASCADE;
DROP TABLE IF EXISTS candidato_idiomas CASCADE;
DROP TABLE IF EXISTS idiomas CASCADE;
DROP TABLE IF EXISTS projetos_pesquisa CASCADE;
DROP TABLE IF EXISTS certificacoes CASCADE;
DROP TABLE IF EXISTS cursos CASCADE;
DROP TABLE IF EXISTS formacoes_academicas CASCADE;
DROP TABLE IF EXISTS experiencias_profissionais CASCADE;
DROP TABLE IF EXISTS candidato_areas_interesse CASCADE;
DROP TABLE IF EXISTS candidato_cargos_interesse CASCADE;
DROP TABLE IF EXISTS candidato_modalidades_trabalho CASCADE;
DROP TABLE IF EXISTS candidato_tipos_contrato CASCADE;
DROP TABLE IF EXISTS perfis_profissionais CASCADE;
DROP TABLE IF EXISTS candidatos CASCADE;
DROP TABLE IF EXISTS perfil_institucional CASCADE;
DROP TABLE IF EXISTS dados_empresariais CASCADE;
DROP TABLE IF EXISTS empresas CASCADE;
DROP TABLE IF EXISTS areas_profissionais CASCADE;
DROP TABLE IF EXISTS usuarios CASCADE;

-- Função para atualizar automaticamente a coluna updated_at
CREATE OR REPLACE FUNCTION atualizar_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TABLE usuarios (
  id_usuario BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  tipo_usuario VARCHAR(20) NOT NULL CHECK (tipo_usuario IN ('candidato', 'empresa', 'administrador')),
  nome_completo VARCHAR(150) NOT NULL,
  email VARCHAR(254) NOT NULL,
  senha_hash VARCHAR(255) NOT NULL,
  aceite_termos BOOLEAN NOT NULL DEFAULT FALSE,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  ultimo_acesso TIMESTAMPTZ NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uk_usuarios_email UNIQUE (email)
);

CREATE TABLE areas_profissionais (
  id_area BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nome VARCHAR(150) NOT NULL,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT uk_areas_nome UNIQUE (nome)
);

CREATE TABLE candidatos (
  id_candidato BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_usuario BIGINT NOT NULL,
  foto_caminho VARCHAR(255) NULL,
  data_nascimento DATE NOT NULL,
  genero VARCHAR(30) NULL,
  cpf VARCHAR(14) NOT NULL,
  telefone VARCHAR(15) NOT NULL,
  endereco VARCHAR(255) NOT NULL,
  cidade VARCHAR(100) NOT NULL,
  estado CHAR(2) NOT NULL,
  observacoes TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uk_candidatos_usuario UNIQUE (id_usuario),
  CONSTRAINT uk_candidatos_cpf UNIQUE (cpf),
  CONSTRAINT fk_candidatos_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuarios (id_usuario) ON DELETE CASCADE
);

CREATE TABLE empresas (
  id_empresa BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_usuario BIGINT NOT NULL,
  razao_social VARCHAR(200) NOT NULL,
  nome_fantasia VARCHAR(150) NULL,
  cnpj VARCHAR(18) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uk_empresas_usuario UNIQUE (id_usuario),
  CONSTRAINT uk_empresas_cnpj UNIQUE (cnpj),
  CONSTRAINT fk_empresas_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuarios (id_usuario) ON DELETE CASCADE
);

CREATE TABLE dados_empresariais (
  id_dados_empresariais BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_empresa BIGINT NOT NULL,
  ano_fundacao SMALLINT NULL,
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
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uk_dados_empresa UNIQUE (id_empresa),
  CONSTRAINT fk_dados_empresa FOREIGN KEY (id_empresa)
    REFERENCES empresas (id_empresa) ON DELETE CASCADE
);

CREATE TABLE perfil_institucional (
  id_perfil_institucional BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_empresa BIGINT NOT NULL,
  logotipo_caminho VARCHAR(255) NULL,
  quem_somos TEXT NOT NULL,
  missao VARCHAR(1000) NOT NULL,
  visao VARCHAR(1000) NOT NULL,
  valores TEXT NOT NULL,
  link_glassdoor VARCHAR(2048) NULL,
  avaliacao_glassdoor DECIMAL(2,1) NULL,
  quantidade_avaliacoes INTEGER NULL,
  data_consulta_glassdoor DATE NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uk_perfil_institucional_empresa UNIQUE (id_empresa),
  CONSTRAINT fk_perfil_empresa FOREIGN KEY (id_empresa)
    REFERENCES empresas (id_empresa) ON DELETE CASCADE
);

CREATE TABLE perfis_profissionais (
  id_perfil_profissional BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_candidato BIGINT NOT NULL,
  titulo_profissional VARCHAR(150) NOT NULL,
  id_area_atuacao BIGINT NULL,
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
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uk_perfil_candidato UNIQUE (id_candidato),
  CONSTRAINT fk_perfil_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE,
  CONSTRAINT fk_perfil_area FOREIGN KEY (id_area_atuacao)
    REFERENCES areas_profissionais (id_area)
);

CREATE TABLE candidato_tipos_contrato (
  id_candidato BIGINT NOT NULL,
  tipo_contrato VARCHAR(20) NOT NULL CHECK (tipo_contrato IN ('clt','pj','estagio','aprendizagem','temporario','estatutario','autonomo','outros')),
  PRIMARY KEY (id_candidato, tipo_contrato),
  CONSTRAINT fk_contrato_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
);

CREATE TABLE candidato_modalidades_trabalho (
  id_candidato BIGINT NOT NULL,
  modalidade VARCHAR(20) NOT NULL CHECK (modalidade IN ('presencial','hibrido','remoto')),
  PRIMARY KEY (id_candidato, modalidade),
  CONSTRAINT fk_modalidade_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
);

CREATE TABLE candidato_cargos_interesse (
  id_candidato BIGINT NOT NULL,
  cargo VARCHAR(150) NOT NULL,
  PRIMARY KEY (id_candidato, cargo),
  CONSTRAINT fk_cargo_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
);

CREATE TABLE candidato_areas_interesse (
  id_candidato BIGINT NOT NULL,
  id_area BIGINT NOT NULL,
  PRIMARY KEY (id_candidato, id_area),
  CONSTRAINT fk_area_interesse_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE,
  CONSTRAINT fk_area_interesse_area FOREIGN KEY (id_area)
    REFERENCES areas_profissionais (id_area)
);

CREATE TABLE experiencias_profissionais (
  id_experiencia BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_candidato BIGINT NOT NULL,
  tipo_experiencia VARCHAR(30) NOT NULL,
  nome_empresa VARCHAR(200) NULL,
  cargo VARCHAR(150) NOT NULL,
  departamento VARCHAR(150) NULL,
  id_area_atuacao BIGINT NULL,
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
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_experiencia_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE,
  CONSTRAINT fk_experiencia_area FOREIGN KEY (id_area_atuacao)
    REFERENCES areas_profissionais (id_area)
);

CREATE INDEX idx_experiencias_candidato ON experiencias_profissionais (id_candidato);
CREATE INDEX idx_experiencias_empresa ON experiencias_profissionais (nome_empresa);

CREATE TABLE formacoes_academicas (
  id_formacao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_candidato BIGINT NOT NULL,
  tipo_registro VARCHAR(20) NOT NULL CHECK (tipo_registro IN ('formacao','curso')),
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
  ano_inicio SMALLINT NULL,
  ano_conclusao SMALLINT NULL,
  previsao_conclusao SMALLINT NULL,
  ano_interrupcao SMALLINT NULL,
  carga_horaria INTEGER NULL,
  titulo_trabalho VARCHAR(500) NULL,
  linha_pesquisa VARCHAR(200) NULL,
  palavras_chave VARCHAR(500) NULL,
  resumo_pesquisa TEXT NULL,
  conhecimentos_adquiridos TEXT NULL,
  link_trabalho VARCHAR(2048) NULL,
  comprovante_caminho VARCHAR(255) NULL,
  observacoes TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_formacao_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
);

CREATE INDEX idx_formacoes_candidato ON formacoes_academicas (id_candidato);

CREATE TABLE certificacoes (
  id_certificacao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_candidato BIGINT NOT NULL,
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
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_certificacao_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
);

CREATE INDEX idx_certificacao_candidato ON certificacoes (id_candidato);

CREATE TABLE projetos_pesquisa (
  id_projeto BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_candidato BIGINT NOT NULL,
  titulo VARCHAR(500) NOT NULL,
  tipo_pesquisa VARCHAR(50) NULL,
  instituicao_vinculada VARCHAR(200) NULL,
  area_conhecimento VARCHAR(100) NULL,
  linha_pesquisa VARCHAR(200) NULL,
  papel VARCHAR(50) NULL,
  orientador VARCHAR(200) NULL,
  agencia_financiadora VARCHAR(200) NULL,
  situacao VARCHAR(30) NOT NULL,
  ano_inicio SMALLINT NULL,
  ano_conclusao SMALLINT NULL,
  previsao_conclusao SMALLINT NULL,
  ano_interrupcao SMALLINT NULL,
  objetivo TEXT NOT NULL,
  metodologia TEXT NULL,
  resultados TEXT NULL,
  conhecimentos_desenvolvidos TEXT NULL,
  palavras_chave VARCHAR(500) NULL,
  link_projeto VARCHAR(2048) NULL,
  comprovante_caminho VARCHAR(255) NULL,
  observacoes TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_projeto_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
);

CREATE INDEX idx_projeto_candidato ON projetos_pesquisa (id_candidato);

CREATE TABLE idiomas (
  id_idioma BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  codigo VARCHAR(30) NOT NULL,
  nome VARCHAR(100) NOT NULL,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT uk_idiomas_codigo UNIQUE (codigo)
);

CREATE TABLE candidato_idiomas (
  id_candidato_idioma BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_candidato BIGINT NOT NULL,
  id_idioma BIGINT NOT NULL,
  outro_idioma VARCHAR(100) NULL,
  idioma_materno BOOLEAN NOT NULL DEFAULT FALSE,
  nivel_leitura VARCHAR(30) NULL,
  nivel_escrita VARCHAR(30) NULL,
  nivel_compreensao VARCHAR(30) NULL,
  nivel_conversacao VARCHAR(30) NULL,
  nivel_compreensao_libras VARCHAR(30) NULL,
  nivel_expressao_libras VARCHAR(30) NULL,
  video_proficiencia_caminho VARCHAR(255) NULL,
  status_validacao VARCHAR(20) NOT NULL DEFAULT 'nao_solicitada'
    CHECK (status_validacao IN ('nao_solicitada','em_avaliacao','validada','nao_validada')),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uk_candidato_idioma UNIQUE (id_candidato, id_idioma),
  CONSTRAINT fk_candidato_idioma_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE,
  CONSTRAINT fk_candidato_idioma FOREIGN KEY (id_idioma)
    REFERENCES idiomas (id_idioma)
);

CREATE TABLE categorias_competencias (
  id_categoria BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nome VARCHAR(150) NOT NULL,
  tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('tecnica','comportamental')),
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT uk_categoria_nome_tipo UNIQUE (nome, tipo)
);

CREATE TABLE competencias_tecnicas (
  id_competencia BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_categoria BIGINT NOT NULL,
  nome VARCHAR(200) NOT NULL,
  descricao TEXT NULL,
  ativa BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT uk_competencia_categoria_nome UNIQUE (id_categoria, nome),
  CONSTRAINT fk_competencia_categoria FOREIGN KEY (id_categoria)
    REFERENCES categorias_competencias (id_categoria)
);

CREATE TABLE candidato_competencias_tecnicas (
  id_competencia_candidato BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_candidato BIGINT NOT NULL,
  id_competencia BIGINT NULL,
  nome_nao_catalogada VARCHAR(200) NULL,
  categoria_sugerida VARCHAR(150) NULL,
  descricao_nao_catalogada TEXT NULL,
  nivel_dominio SMALLINT NOT NULL,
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
  status_validacao VARCHAR(20) NOT NULL DEFAULT 'nao_solicitada'
    CHECK (status_validacao IN ('nao_solicitada','em_avaliacao','validada','nao_validada')),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_competencia_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE,
  CONSTRAINT fk_competencia_catalogada FOREIGN KEY (id_competencia)
    REFERENCES competencias_tecnicas (id_competencia),
  CONSTRAINT chk_nivel_dominio CHECK (nivel_dominio BETWEEN 1 AND 4)
);

CREATE INDEX idx_competencia_candidato ON candidato_competencias_tecnicas (id_candidato);

CREATE TABLE candidato_contextos_competencia (
  id_competencia_candidato BIGINT NOT NULL,
  contexto VARCHAR(20) NOT NULL
    CHECK (contexto IN ('profissional','academico','cursos','autodidata','projetos','voluntariado','outros')),
  PRIMARY KEY (id_competencia_candidato, contexto),
  CONSTRAINT fk_contexto_competencia FOREIGN KEY (id_competencia_candidato)
    REFERENCES candidato_competencias_tecnicas (id_competencia_candidato) ON DELETE CASCADE
);

CREATE TABLE candidato_comprovantes_competencia (
  id_comprovante BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_competencia_candidato BIGINT NOT NULL,
  caminho_arquivo VARCHAR(255) NOT NULL,
  nome_original VARCHAR(255) NOT NULL,
  tipo_mime VARCHAR(100) NOT NULL,
  tamanho_bytes BIGINT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_comprovante_competencia FOREIGN KEY (id_competencia_candidato)
    REFERENCES candidato_competencias_tecnicas (id_competencia_candidato) ON DELETE CASCADE
);

CREATE TABLE competencias_comportamentais (
  id_competencia_comportamental BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nome VARCHAR(150) NOT NULL,
  descricao TEXT NULL,
  orientacao_desenvolvimento TEXT NULL,
  ativa BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT uk_competencia_comportamental UNIQUE (nome)
);

CREATE TABLE situacoes_comportamentais (
  id_situacao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  codigo VARCHAR(30) NOT NULL,
  tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('candidato','organizacional')),
  versao_metodologia VARCHAR(30) NOT NULL,
  enunciado TEXT NOT NULL,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT uk_situacao_codigo_tipo UNIQUE (codigo, tipo)
);

CREATE TABLE mapeamentos_comportamentais (
  id_mapeamento BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_candidato BIGINT NOT NULL,
  versao_metodologia VARCHAR(30) NOT NULL,
  situacoes_respondidas SMALLINT NOT NULL DEFAULT 0,
  status VARCHAR(20) NOT NULL DEFAULT 'rascunho'
    CHECK (status IN ('rascunho','concluido','cancelado')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  completed_at TIMESTAMPTZ NULL,
  CONSTRAINT fk_mapeamento_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
);

CREATE INDEX idx_mapeamento_candidato ON mapeamentos_comportamentais (id_candidato);

CREATE TABLE candidato_resultados_comportamentais (
  id_resultado BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_mapeamento BIGINT NOT NULL,
  id_competencia_comportamental BIGINT NOT NULL,
  tendencia_identificada VARCHAR(100) NULL,
  contexto_aplicacao TEXT NULL,
  orientacao_desenvolvimento TEXT NULL,
  pontuacao DECIMAL(5,2) NULL,
  CONSTRAINT uk_resultado_mapeamento_competencia UNIQUE (id_mapeamento, id_competencia_comportamental),
  CONSTRAINT fk_resultado_mapeamento FOREIGN KEY (id_mapeamento)
    REFERENCES mapeamentos_comportamentais (id_mapeamento) ON DELETE CASCADE,
  CONSTRAINT fk_resultado_competencia FOREIGN KEY (id_competencia_comportamental)
    REFERENCES competencias_comportamentais (id_competencia_comportamental)
);

CREATE TABLE respostas_comportamentais (
  id_resposta BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_mapeamento BIGINT NOT NULL,
  id_situacao BIGINT NOT NULL,
  alternativa VARCHAR(1) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uk_resposta_mapeamento_situacao UNIQUE (id_mapeamento, id_situacao),
  CONSTRAINT fk_resposta_mapeamento FOREIGN KEY (id_mapeamento)
    REFERENCES mapeamentos_comportamentais (id_mapeamento) ON DELETE CASCADE,
  CONSTRAINT fk_resposta_situacao FOREIGN KEY (id_situacao)
    REFERENCES situacoes_comportamentais (id_situacao)
);

CREATE TABLE mapeamentos_cultura_organizacional (
  id_mapeamento_cultura BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_empresa BIGINT NOT NULL,
  versao_metodologia VARCHAR(30) NOT NULL,
  situacoes_respondidas SMALLINT NOT NULL DEFAULT 0,
  status VARCHAR(20) NOT NULL DEFAULT 'rascunho'
    CHECK (status IN ('rascunho','concluido','cancelado')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  completed_at TIMESTAMPTZ NULL,
  CONSTRAINT fk_mapeamento_cultura_empresa FOREIGN KEY (id_empresa)
    REFERENCES empresas (id_empresa) ON DELETE CASCADE
);

CREATE INDEX idx_mapeamento_cultura_empresa ON mapeamentos_cultura_organizacional (id_empresa);

CREATE TABLE empresa_resultados_cultura (
  id_resultado_cultura BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_mapeamento_cultura BIGINT NOT NULL,
  dimensao VARCHAR(150) NOT NULL,
  pontuacao DECIMAL(5,2) NULL,
  descricao TEXT NULL,
  CONSTRAINT fk_resultado_cultura_mapeamento FOREIGN KEY (id_mapeamento_cultura)
    REFERENCES mapeamentos_cultura_organizacional (id_mapeamento_cultura) ON DELETE CASCADE
);

CREATE INDEX idx_resultado_cultura_mapeamento ON empresa_resultados_cultura (id_mapeamento_cultura);

CREATE TABLE respostas_cultura_organizacional (
  id_resposta BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_mapeamento_cultura BIGINT NOT NULL,
  id_situacao BIGINT NOT NULL,
  alternativa SMALLINT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uk_resposta_cultura_situacao UNIQUE (id_mapeamento_cultura, id_situacao),
  CONSTRAINT fk_resposta_cultura_mapeamento FOREIGN KEY (id_mapeamento_cultura)
    REFERENCES mapeamentos_cultura_organizacional (id_mapeamento_cultura) ON DELETE CASCADE,
  CONSTRAINT fk_resposta_cultura_situacao FOREIGN KEY (id_situacao)
    REFERENCES situacoes_comportamentais (id_situacao)
);

CREATE TABLE vagas (
  id_vaga BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_empresa BIGINT NOT NULL,
  titulo VARCHAR(150) NOT NULL,
  departamento VARCHAR(150) NOT NULL,
  quantidade_vagas INTEGER NOT NULL DEFAULT 1,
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
  situacao_vaga VARCHAR(20) NOT NULL
    CHECK (situacao_vaga IN ('rascunho','publicada','pausada','encerrada','cancelada')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_vaga_empresa FOREIGN KEY (id_empresa)
    REFERENCES empresas (id_empresa) ON DELETE CASCADE
);

CREATE INDEX idx_vagas_empresa ON vagas (id_empresa);
CREATE INDEX idx_vagas_situacao ON vagas (situacao_vaga);

CREATE TABLE vaga_competencias_tecnicas (
  id_vaga_competencia BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_vaga BIGINT NOT NULL,
  id_competencia BIGINT NOT NULL,
  nivel_exigido SMALLINT NOT NULL,
  requisito VARCHAR(20) NOT NULL CHECK (requisito IN ('desejavel','importante','obrigatorio')),
  CONSTRAINT uk_vaga_competencia UNIQUE (id_vaga, id_competencia),
  CONSTRAINT fk_vaga_competencia_vaga FOREIGN KEY (id_vaga)
    REFERENCES vagas (id_vaga) ON DELETE CASCADE,
  CONSTRAINT fk_vaga_competencia FOREIGN KEY (id_competencia)
    REFERENCES competencias_tecnicas (id_competencia),
  CONSTRAINT chk_vaga_nivel_tecnico CHECK (nivel_exigido BETWEEN 1 AND 4)
);

CREATE TABLE vaga_competencias_comportamentais (
  id_vaga_competencia_comportamental BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_vaga BIGINT NOT NULL,
  id_competencia_comportamental BIGINT NOT NULL,
  nivel_exigido SMALLINT NOT NULL,
  requisito VARCHAR(20) NOT NULL CHECK (requisito IN ('desejavel','importante','obrigatorio')),
  CONSTRAINT uk_vaga_competencia_comportamental UNIQUE (id_vaga, id_competencia_comportamental),
  CONSTRAINT fk_vaga_comp_vaga FOREIGN KEY (id_vaga)
    REFERENCES vagas (id_vaga) ON DELETE CASCADE,
  CONSTRAINT fk_vaga_comp_comportamental FOREIGN KEY (id_competencia_comportamental)
    REFERENCES competencias_comportamentais (id_competencia_comportamental),
  CONSTRAINT chk_vaga_nivel_comportamental CHECK (nivel_exigido BETWEEN 1 AND 5)
);

CREATE TABLE vaga_idiomas (
  id_vaga_idioma BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_vaga BIGINT NOT NULL,
  id_idioma BIGINT NOT NULL,
  nivel_exigido VARCHAR(30) NOT NULL,
  requisito VARCHAR(20) NOT NULL CHECK (requisito IN ('desejavel','importante','obrigatorio')),
  CONSTRAINT uk_vaga_idioma UNIQUE (id_vaga, id_idioma),
  CONSTRAINT fk_vaga_idioma_vaga FOREIGN KEY (id_vaga)
    REFERENCES vagas (id_vaga) ON DELETE CASCADE,
  CONSTRAINT fk_vaga_idioma_catalogo FOREIGN KEY (id_idioma)
    REFERENCES idiomas (id_idioma)
);

CREATE TABLE vaga_certificacoes (
  id_vaga BIGINT NOT NULL,
  nome_certificacao VARCHAR(200) NOT NULL,
  requisito VARCHAR(20) NOT NULL CHECK (requisito IN ('desejavel','importante','obrigatorio')),
  PRIMARY KEY (id_vaga, nome_certificacao),
  CONSTRAINT fk_vaga_certificacao_vaga FOREIGN KEY (id_vaga)
    REFERENCES vagas (id_vaga) ON DELETE CASCADE
);

CREATE TABLE candidaturas (
  id_candidatura BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_vaga BIGINT NOT NULL,
  id_candidato BIGINT NOT NULL,
  mensagem_apresentacao TEXT NULL,
  adaptacao_processo_seletivo TEXT NULL,
  aceite_compartilhamento BOOLEAN NOT NULL DEFAULT FALSE,
  compatibilidade_tecnica DECIMAL(5,2) NULL,
  compatibilidade_comportamental DECIMAL(5,2) NULL,
  situacao VARCHAR(20) NOT NULL DEFAULT 'inscrita'
    CHECK (situacao IN ('inscrita','em_analise','pre_selecao','entrevista','aprovada','reprovada','desistiu','cancelada')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uk_candidatura_vaga_candidato UNIQUE (id_vaga, id_candidato),
  CONSTRAINT fk_candidatura_vaga FOREIGN KEY (id_vaga)
    REFERENCES vagas (id_vaga) ON DELETE CASCADE,
  CONSTRAINT fk_candidatura_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE
);

CREATE INDEX idx_candidaturas_candidato ON candidaturas (id_candidato);

CREATE TABLE solicitacoes_entrevista (
  id_entrevista BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_candidatura BIGINT NOT NULL,
  data_entrevista DATE NOT NULL,
  horario_entrevista TIME NOT NULL,
  modalidade VARCHAR(20) NOT NULL CHECK (modalidade IN ('presencial','online','telefonica')),
  local_entrevista VARCHAR(500) NULL,
  observacoes TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_entrevista_candidatura FOREIGN KEY (id_candidatura)
    REFERENCES candidaturas (id_candidatura) ON DELETE CASCADE
);

CREATE INDEX idx_entrevista_candidatura ON solicitacoes_entrevista (id_candidatura);

CREATE TABLE configuracoes_avaliacao (
  id_configuracao_avaliacao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_competencia BIGINT NULL,
  titulo VARCHAR(200) NOT NULL,
  descricao TEXT NULL,
  tipo_avaliacao VARCHAR(20) NOT NULL CHECK (tipo_avaliacao IN ('objetiva','discursiva','pratica','combinada')),
  tempo_limite_minutos INTEGER NULL,
  gravacao_obrigatoria BOOLEAN NOT NULL DEFAULT FALSE,
  ativa BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT fk_config_avaliacao_competencia FOREIGN KEY (id_competencia)
    REFERENCES competencias_tecnicas (id_competencia)
);

CREATE TABLE adaptacoes_avaliacao (
  id_adaptacao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_competencia_candidato BIGINT NOT NULL,
  necessita_adaptacao BOOLEAN NOT NULL,
  tipo_adaptacao VARCHAR(30) NULL,
  descricao_adaptacao TEXT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'pendente'
    CHECK (status IN ('pendente','aprovada','negada')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_adaptacao_competencia FOREIGN KEY (id_competencia_candidato)
    REFERENCES candidato_competencias_tecnicas (id_competencia_candidato) ON DELETE CASCADE
);

CREATE TABLE tentativas_avaliacao (
  id_tentativa BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_candidato BIGINT NOT NULL,
  id_competencia_candidato BIGINT NOT NULL,
  id_configuracao_avaliacao BIGINT NOT NULL,
  confirmar_orientacoes BOOLEAN NOT NULL DEFAULT FALSE,
  confirmar_autoria BOOLEAN NOT NULL DEFAULT FALSE,
  ciencia_gravacao BOOLEAN NOT NULL DEFAULT FALSE,
  observacoes_avaliacao TEXT NULL,
  status VARCHAR(25) NOT NULL DEFAULT 'iniciada'
    CHECK (status IN ('iniciada','em_andamento','aguardando_correcao','concluida','cancelada')),
  nota DECIMAL(5,2) NULL,
  gravacao_caminho VARCHAR(255) NULL,
  started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  completed_at TIMESTAMPTZ NULL,
  CONSTRAINT fk_tentativa_candidato FOREIGN KEY (id_candidato)
    REFERENCES candidatos (id_candidato) ON DELETE CASCADE,
  CONSTRAINT fk_tentativa_competencia FOREIGN KEY (id_competencia_candidato)
    REFERENCES candidato_competencias_tecnicas (id_competencia_candidato) ON DELETE CASCADE,
  CONSTRAINT fk_tentativa_configuracao FOREIGN KEY (id_configuracao_avaliacao)
    REFERENCES configuracoes_avaliacao (id_configuracao_avaliacao)
);

CREATE INDEX idx_tentativas_competencia ON tentativas_avaliacao (id_competencia_candidato);

CREATE TABLE questoes_avaliacao (
  id_questao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_configuracao_avaliacao BIGINT NOT NULL,
  tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('objetiva','discursiva','pratica')),
  enunciado TEXT NOT NULL,
  alternativas JSONB NULL,
  resposta_correta TEXT NULL,
  pontuacao DECIMAL(5,2) NOT NULL DEFAULT 1,
  ativa BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT fk_questao_configuracao FOREIGN KEY (id_configuracao_avaliacao)
    REFERENCES configuracoes_avaliacao (id_configuracao_avaliacao) ON DELETE CASCADE
);

CREATE TABLE respostas_avaliacao (
  id_resposta_avaliacao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_tentativa BIGINT NOT NULL,
  id_questao BIGINT NOT NULL,
  resposta_objetiva VARCHAR(10) NULL,
  resposta_discursiva TEXT NULL,
  nota DECIMAL(5,2) NULL,
  resposta_correta BOOLEAN NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uk_resposta_tentativa_questao UNIQUE (id_tentativa, id_questao),
  CONSTRAINT fk_resposta_avaliacao_tentativa FOREIGN KEY (id_tentativa)
    REFERENCES tentativas_avaliacao (id_tentativa) ON DELETE CASCADE,
  CONSTRAINT fk_resposta_avaliacao_questao FOREIGN KEY (id_questao)
    REFERENCES questoes_avaliacao (id_questao)
);

CREATE TABLE arquivos_avaliacao (
  id_arquivo BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_tentativa BIGINT NOT NULL,
  caminho_arquivo VARCHAR(255) NOT NULL,
  nome_original VARCHAR(255) NOT NULL,
  tipo_mime VARCHAR(100) NOT NULL,
  tamanho_bytes BIGINT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_arquivo_tentativa FOREIGN KEY (id_tentativa)
    REFERENCES tentativas_avaliacao (id_tentativa) ON DELETE CASCADE
);

CREATE TABLE revisoes_avaliacao (
  id_revisao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_tentativa BIGINT NOT NULL,
  id_questao BIGINT NULL,
  motivo VARCHAR(30) NOT NULL,
  justificativa TEXT NOT NULL,
  referencia_gravacao VARCHAR(100) NULL,
  confirmar_solicitacao BOOLEAN NOT NULL DEFAULT FALSE,
  status VARCHAR(20) NOT NULL DEFAULT 'solicitada'
    CHECK (status IN ('solicitada','em_analise','deferida','indeferida')),
  resposta_revisao TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_revisao_tentativa FOREIGN KEY (id_tentativa)
    REFERENCES tentativas_avaliacao (id_tentativa) ON DELETE CASCADE,
  CONSTRAINT fk_revisao_questao FOREIGN KEY (id_questao)
    REFERENCES questoes_avaliacao (id_questao)
);

-- Triggers para atualização automática de updated_at
CREATE TRIGGER trg_usuarios_updated_at BEFORE UPDATE ON usuarios
  FOR EACH ROW EXECUTE FUNCTION atualizar_updated_at();

CREATE TRIGGER trg_candidatos_updated_at BEFORE UPDATE ON candidatos
  FOR EACH ROW EXECUTE FUNCTION atualizar_updated_at();

CREATE TRIGGER trg_empresas_updated_at BEFORE UPDATE ON empresas
  FOR EACH ROW EXECUTE FUNCTION atualizar_updated_at();

CREATE TRIGGER trg_dados_empresariais_updated_at BEFORE UPDATE ON dados_empresariais
  FOR EACH ROW EXECUTE FUNCTION atualizar_updated_at();

CREATE TRIGGER trg_perfil_institucional_updated_at BEFORE UPDATE ON perfil_institucional
  FOR EACH ROW EXECUTE FUNCTION atualizar_updated_at();

CREATE TRIGGER trg_perfis_profissionais_updated_at BEFORE UPDATE ON perfis_profissionais
  FOR EACH ROW EXECUTE FUNCTION atualizar_updated_at();

CREATE TRIGGER trg_experiencias_updated_at BEFORE UPDATE ON experiencias_profissionais
  FOR EACH ROW EXECUTE FUNCTION atualizar_updated_at();

CREATE TRIGGER trg_candidato_idiomas_updated_at BEFORE UPDATE ON candidato_idiomas
  FOR EACH ROW EXECUTE FUNCTION atualizar_updated_at();

CREATE TRIGGER trg_candidato_comp_tec_updated_at BEFORE UPDATE ON candidato_competencias_tecnicas
  FOR EACH ROW EXECUTE FUNCTION atualizar_updated_at();

CREATE TRIGGER trg_vagas_updated_at BEFORE UPDATE ON vagas
  FOR EACH ROW EXECUTE FUNCTION atualizar_updated_at();

CREATE TRIGGER trg_candidaturas_updated_at BEFORE UPDATE ON candidaturas
  FOR EACH ROW EXECUTE FUNCTION atualizar_updated_at();

CREATE TRIGGER trg_revisoes_avaliacao_updated_at BEFORE UPDATE ON revisoes_avaliacao
  FOR EACH ROW EXECUTE FUNCTION atualizar_updated_at();

-- Catálogos iniciais utilizados pelas páginas
INSERT INTO idiomas (codigo, nome) VALUES
  ('portugues', 'Português'), ('ingles', 'Inglês'),
  ('espanhol', 'Espanhol'), ('frances', 'Francês'),
  ('alemao', 'Alemão'), ('italiano', 'Italiano'),
  ('mandarim', 'Mandarim'), ('japones', 'Japonês'),
  ('libras', 'Libras'), ('outros', 'Outros')
ON CONFLICT (codigo) DO NOTHING;

INSERT INTO areas_profissionais (nome) VALUES
  ('Tecnologia da Informação'), ('Administração'), ('Engenharia'),
  ('Saúde'), ('Educação'), ('Marketing'), ('Recursos Humanos'),
  ('Finanças'), ('Jurídico'), ('Comercial'), ('Logística'),
  ('Produção'), ('Design'), ('Serviços'), ('Pesquisa'),
  ('Multidisciplinar'), ('Outros')
ON CONFLICT (nome) DO NOTHING;
