CREATE EXTENSION IF NOT EXISTS pgcrypto;

---- CURSO -------------
CREATE TABLE CURSO
(
    codigo_crs SERIAL,
    nome_curso VARCHAR(100) NOT NULL,
    PRIMARY KEY(codigo_crs)
);

---- MODULO -------------
CREATE TABLE MODULO
(
    codigo_mdl SERIAL,
    descricao VARCHAR(20) NOT NULL,
    PRIMARY KEY(codigo_mdl)
);

---- PROFESSOR -------------
CREATE TABLE PROFESSOR
(
    matricula_pfs SERIAL,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(11) NOT NULL UNIQUE,
    rg VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    telefone VARCHAR(15) NOT NULL,
    data_admissao DATE NOT NULL,
    logradouro VARCHAR(150) NOT NULL,
    complemento VARCHAR(100) NULL,
    bairro VARCHAR(60) NOT NULL,
    cidade VARCHAR(60) NOT NULL,
    uf CHAR(2) NOT NULL,
    cep VARCHAR(8) NOT NULL,

    PRIMARY KEY(matricula_pfs)
);

---- ALUNO -----
CREATE TABLE ALUNO
(
    matricula_al SERIAL,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(11) NOT NULL UNIQUE,
    rg VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    logradouro VARCHAR(150) NOT NULL,
    complemento VARCHAR(100) NULL,
    bairro VARCHAR(60 ) NOT NULL,
    cidade VARCHAR(60) NOT NULL,
    uf CHAR(2) NOT NULL,
    cep VARCHAR(8) NOT NULL,

    PRIMARY KEY(matricula_al)
);

---- EMPREGADO ----
CREATE TABLE EMPREGADO
(
    matricula_emp SERIAL,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(11) NOT NULL UNIQUE,
    rg VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    telefone VARCHAR(15) NOT NULL,
    logradouro VARCHAR(150) NOT NULL,
    complemento VARCHAR(100) NULL,
    bairro VARCHAR(60) NOT NULL,
    cidade VARCHAR(60) NOT NULL,
    uf CHAR(2) NOT NULL,
    cep VARCHAR(8) NOT NULL,

    PRIMARY KEY(matricula_emp)
);

---- CURSO E MODULO ----
CREATE TABLE CURSO_MODULO
(
    codigo_crs INTEGER NOT NULL,
    codigo_mdl INTEGER NOT NULL,
    numero_modulo SMALLINT NOT NULL CHECK(numero_modulo > 0),
    carga_horaria SMALLINT NOT NULL CHECK(carga_horaria > 0),


    UNIQUE(codigo_crs, numero_modulo),
    PRIMARY KEY(codigo_crs, codigo_mdl),

    FOREIGN KEY(codigo_crs) REFERENCES CURSO(codigo_crs),
    FOREIGN KEY(codigo_mdl) REFERENCES MODULO(codigo_mdl)
);

----- FORMACAO ----
CREATE TABLE FORMACAO
(
    matricula_pfs INTEGER NOT NULL,
    num_formacao SMALLINT NOT NULL CHECK(num_formacao > 0),
    nome_curso VARCHAR(100) NOT NULL,
    area_conhecimento VARCHAR(60) NOT NULL,
    ano_inicio SMALLINT NOT NULL,
    ano_conclusao SMALLINT NULL,
    instituicao VARCHAR(100) NOT NULL,
    nivel_titulacao VARCHAR(30) NOT NULL,

    CHECK(ano_conclusao >= ano_inicio),
    PRIMARY KEY(matricula_pfs, num_formacao),
    FOREIGN KEY(matricula_pfs) REFERENCES PROFESSOR(matricula_pfs) 
        ON DELETE CASCADE --isso é, se apagar professor, formação some tbm!
);

--- ALUNO_TELEFONE ---
CREATE TABLE ALUNO_TELEFONE
(
    matricula_al INTEGER NOT NULL,
    telefone VARCHAR(15) NOT NULL,

    PRIMARY KEY(matricula_al, telefone),
    FOREIGN KEY(matricula_al) REFERENCES ALUNO(matricula_al)
        ON DELETE CASCADE
);

--- TURMA ----
CREATE TABLE TURMA
(
    codigo_trm SERIAL,
    numero_vagas SMALLINT NOT NULL CHECK(numero_vagas > 0),
    conteudo_programatico TEXT NOT NULL,
    data_inicio DATE NOT NULL,
    data_termino DATE NOT NULL,
    valor DECIMAL(10,2) NOT NULL CHECK(valor >= 0),
    codigo_crs INTEGER NOT NULL,
    codigo_mdl INTEGER NOT NULL,
    matricula_pfs INTEGER NOT NULL,

    CHECK(data_termino >= data_inicio),

    PRIMARY KEY(codigo_trm),
    FOREIGN KEY(codigo_crs, codigo_mdl) REFERENCES CURSO_MODULO(codigo_crs, codigo_mdl),
    FOREIGN KEY(matricula_pfs) REFERENCES PROFESSOR(matricula_pfs)
);

--- MATRICULA ---
CREATE TABLE MATRICULA
(
    cod_matricula SERIAL NOT NULL,
    data_matricula DATE NOT NULL,
    valor_pagamento DECIMAL(10,2) NOT NULL CHECK(valor_pagamento >= 0),
    data_pagamento DATE NULL,
    status_pagamento VARCHAR(20) 
        DEFAULT 'Pendente' 
        NOT NULL 
        CHECK(status_pagamento IN ('Aprovado', 'Pendente', 'Cancelado')),
    codigo_trm INTEGER NOT NULL,
    matricula_al INTEGER NOT NULL,

    UNIQUE(matricula_al, codigo_trm),

    CHECK(data_pagamento >= data_matricula),
    CONSTRAINT ck_matricula_se_pagamento_aprovado
        CHECK(status_pagamento != 'Aprovado' OR data_pagamento IS NOT NULL),

    PRIMARY KEY(cod_matricula),
    FOREIGN KEY(codigo_trm) REFERENCES TURMA(codigo_trm),
    FOREIGN KEY(matricula_al) REFERENCES ALUNO(matricula_al)
);

--- NOTA ---
CREATE TABLE NOTA 
(
    cod_matricula INTEGER NOT NULL,
    num_avaliacao SMALLINT NOT NULL CHECK(num_avaliacao > 0),
    nota_obtida DECIMAL (4,2) NOT NULL CHECK(nota_obtida BETWEEN 0 AND 10),
    data_avaliacao DATE NOT NULL,
    tipo_avaliacao VARCHAR(50) NOT NULL CHECK(tipo_avaliacao IN ('Prova', 'Recuperacao', 'Final')),

    PRIMARY KEY(cod_matricula, num_avaliacao),
    FOREIGN KEY(cod_matricula) REFERENCES MATRICULA(cod_matricula)
);

-- índices parciais para recuperação e final
-- maximo 1 rec e 1 final por matrícula
CREATE UNIQUE INDEX uq_nota_recuperacao
    ON NOTA(cod_matricula)
    WHERE tipo_avaliacao = 'Recuperacao';

CREATE UNIQUE INDEX uq_mota_final
    ON NOTA(cod_matricula)
    WHERE tipo_avaliacao = 'Final';

--- CERTIFICADO
CREATE TABLE CERTIFICADO
(
    cod_certificado SERIAL,
    data_emissao DATE NOT NULL,
    cod_matricula INTEGER NOT NULL UNIQUE,

    PRIMARY KEY(cod_certificado),

    FOREIGN KEY(cod_matricula) REFERENCES MATRICULA(cod_matricula)
);