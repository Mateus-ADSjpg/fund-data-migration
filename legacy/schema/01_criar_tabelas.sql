-- =====================================================================
-- Sistema legado: Data Warehouse de fundos de investimento
-- Banco: legacy_funds | Schema: dw
-- Uma tabela por arquivo da CVM, colunas na mesma ordem do arquivo.
-- Sem chave primária de propósito: o legado aceita dado duplicado.
-- =====================================================================

CREATE SCHEMA IF NOT EXISTS dw;

-- ---------------------------------------------------------------------
-- Informe diário dos fundos (inf_diario_fi_AAAAMM.zip)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS dw.tb_inf_diario;

CREATE TABLE dw.tb_inf_diario (
    tp_fundo_classe     VARCHAR(50),
    cnpj_fundo_classe   VARCHAR(20),
    id_subclasse        VARCHAR(20),
    dt_comptc           DATE,
    vl_total            NUMERIC(20, 2),
    vl_quota            NUMERIC(27, 12),
    vl_patrim_liq       NUMERIC(20, 2),
    captc_dia           NUMERIC(20, 2),
    resg_dia            NUMERIC(20, 2),
    nr_cotst            INTEGER
);

-- ---------------------------------------------------------------------
-- Cadastro de fundos (registro_fundo.csv)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS dw.tb_cad_fundo;

CREATE TABLE dw.tb_cad_fundo (
    id_registro_fundo             INTEGER,
    cnpj_fundo                    VARCHAR(20),
    codigo_cvm                    INTEGER,
    data_registro                 DATE,
    data_constituicao             DATE,
    tipo_fundo                    VARCHAR(50),
    denominacao_social            TEXT,
    data_cancelamento             DATE,
    situacao                      VARCHAR(100),
    data_inicio_situacao          DATE,
    data_adaptacao_rcvm175        DATE,
    data_inicio_exercicio_social  VARCHAR(20),
    data_fim_exercicio_social     VARCHAR(20),
    patrimonio_liquido            NUMERIC(20, 2),
    data_patrimonio_liquido       DATE,
    diretor                       TEXT,
    cnpj_administrador            VARCHAR(20),
    administrador                 TEXT,
    tipo_pessoa_gestor            VARCHAR(10),
    cpf_cnpj_gestor               VARCHAR(20),
    gestor                        TEXT
);

-- ---------------------------------------------------------------------
-- Cadastro de classes de cotas (registro_classe.csv)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS dw.tb_cad_classe;

CREATE TABLE dw.tb_cad_classe (
    id_registro_fundo                         INTEGER,
    id_registro_classe                        INTEGER,
    cnpj_classe                               VARCHAR(20),
    codigo_cvm                                INTEGER,
    data_registro                             DATE,
    data_constituicao                         DATE,
    data_inicio                               DATE,
    tipo_classe                               TEXT,
    denominacao_social                        TEXT,
    situacao                                  VARCHAR(100),
    data_inicio_situacao                      DATE,
    classificacao                             TEXT,
    indicador_desempenho                      TEXT,
    classe_cotas                              TEXT,
    classificacao_anbima                      TEXT,
    tributacao_longo_prazo                    TEXT,
    entidade_investimento                     TEXT,
    permitido_aplicacao_cemporcento_exterior  TEXT,
    classe_esg                                TEXT,
    forma_condominio                          TEXT,
    exclusivo                                 TEXT,
    publico_alvo                              TEXT,
    patrimonio_liquido                        NUMERIC(20, 2),
    data_patrimonio_liquido                   DATE,
    cnpj_auditor                              VARCHAR(20),
    auditor                                   TEXT,
    cnpj_custodiante                          VARCHAR(20),
    custodiante                               TEXT,
    cnpj_controlador                          VARCHAR(20),
    controlador                               TEXT
);

-- ---------------------------------------------------------------------
-- Cadastro de subclasses de cotas (registro_subclasse.csv)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS dw.tb_cad_subclasse;

CREATE TABLE dw.tb_cad_subclasse (
    id_registro_classe                  INTEGER,
    id_subclasse                        VARCHAR(20),
    codigo_cvm                          INTEGER,
    data_constituicao                   DATE,
    data_inicio                         DATE,
    denominacao_social                  TEXT,
    situacao                            VARCHAR(100),
    data_inicio_situacao                DATE,
    forma_condominio                    TEXT,
    exclusivo                           TEXT,
    publico_alvo                        TEXT,
    previdenciario                      TEXT,
    exclusivo_inr                       TEXT,
    exclusivo_previdencia_complementar  TEXT
);