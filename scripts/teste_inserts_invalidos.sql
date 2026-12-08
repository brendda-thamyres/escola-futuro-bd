 -- T1: Bruno com o cpf do Johnny: erro UNIQUE (cpf)
INSERT INTO ALUNO(nome, cpf, rg, email, senha, logradouro, complemento, bairro, cidade, uf, cep)
VALUES ('Bruno', '12345678902', '8653568908765235634', 'brunos@gmail.com', crypt('senha123', gen_salt('bf')), 'Logradouro A', 'Complemento B', 'Bairro C', 'Tuntum', 'MA', '23478990');
 
-- T2: Beatriz com o e-mail da Jane: erro UNIQUE (email)
INSERT INTO ALUNO(nome, cpf, rg, email, senha, logradouro, complemento, bairro, cidade, uf, cep)
VALUES ('Beatriz Lima', '67898765434', '89987654433456789765', 'janedoe@gmail.com', crypt('senha123', gen_salt('bf')), 'Logradouro 1', 'Complemento 2', 'Bairro 3', 'São Paulo', 'SP', '86423579');
 
-- T3: professor sem nome: erro NOT NULL (nome)
INSERT INTO PROFESSOR(nome, cpf, rg, email, senha, telefone, data_admissao, logradouro, complemento, bairro, cidade, uf, cep)
VALUES (NULL, '11122233344', '11122233344455566677', 'semnome@gmail.com', crypt('senha123', gen_salt('bf')), '98988790000', '2021-01-01', 'Rua X', NULL, 'Bairro X', 'Cidade X', 'MA', '65000000');
 
-- T4: mesmo telefone duas vezes para o Francis: erro PK (matricula_al, telefone)
INSERT INTO ALUNO_TELEFONE(matricula_al, telefone)
VALUES (5, '98991110005');
 
-- T5: telefone para um aluno que não existe: erro FK -> ALUNO
INSERT INTO ALUNO_TELEFONE(matricula_al, telefone)
VALUES (99, '98991119999');
 
 
-- T6: Redes Básico de novo: erro PK (codigo_crs, codigo_mdl)
INSERT INTO CURSO_MODULO(codigo_crs, codigo_mdl, numero_modulo, carga_horaria)
VALUES (1, 1, 4, 40);
 
-- T7: Design Avançado como módulo 1 (o 1 de Design já é o Básico): erro UNIQUE (codigo_crs, numero_modulo)
INSERT INTO CURSO_MODULO(codigo_crs, codigo_mdl, numero_modulo, carga_horaria)
VALUES (2, 3, 1, 70);
 
-- T8: carga horária zero: erro CHECK (carga_horaria > 0)
INSERT INTO CURSO_MODULO(codigo_crs, codigo_mdl, numero_modulo, carga_horaria)
VALUES (2, 3, 3, 0);
 
-- T9: formação 1 de novo para Ricardo: erro PK da entidade fraca (matricula_pfs, num_formacao)
INSERT INTO FORMACAO(matricula_pfs, num_formacao, nome_curso, area_conhecimento, ano_inicio, ano_conclusao, instituicao, nivel_titulacao)
VALUES (1, 1, 'Sistemas de Informação', 'Computação', 2015, 2019, 'UFMA', 'Graduação');
 
-- T10: formação que termina antes de começar: erro CHECK (ano_conclusao >= ano_inicio)
INSERT INTO FORMACAO(matricula_pfs, num_formacao, nome_curso, area_conhecimento, ano_inicio, ano_conclusao, instituicao, nivel_titulacao)
VALUES (2, 2, 'UX Design', 'Artes', 2020, 2018, 'UFMA', 'Especialização');
 
-- T11: turma de Design Avançado (o par não existe em CURSO_MODULO): erro FK composta -> CURSO_MODULO
INSERT INTO TURMA(numero_vagas, conteudo_programatico, data_inicio, data_termino, valor, codigo_crs, codigo_mdl, matricula_pfs)
VALUES (20, 'Conteúdo de teste.', '2027-02-01', '2027-03-30', 300.00, 2, 3, 2);
 
-- T12: turma com professor que não existe: erro FK -> PROFESSOR
INSERT INTO TURMA(numero_vagas, conteudo_programatico, data_inicio, data_termino, valor, codigo_crs, codigo_mdl, matricula_pfs)
VALUES (20, 'Conteúdo de teste.', '2027-02-01', '2027-03-30', 300.00, 1, 1, 99);
 
-- T13: turma que termina antes de começar: erro CHECK (data_termino >= data_inicio)
INSERT INTO TURMA(numero_vagas, conteudo_programatico, data_inicio, data_termino, valor, codigo_crs, codigo_mdl, matricula_pfs)
VALUES (20, 'Conteúdo de teste.', '2027-03-30', '2027-02-01', 300.00, 1, 1, 1);
 
-- T14: turma com zero vagas: erro CHECK (numero_vagas > 0)
INSERT INTO TURMA(numero_vagas, conteudo_programatico, data_inicio, data_termino, valor, codigo_crs, codigo_mdl, matricula_pfs)
VALUES (0, 'Conteúdo de teste.', '2027-02-01', '2027-03-30', 300.00, 1, 1, 1);
 
-- T15: turma com valor negativo: erro CHECK (valor >= 0)
INSERT INTO TURMA(numero_vagas, conteudo_programatico, data_inicio, data_termino, valor, codigo_crs, codigo_mdl, matricula_pfs)
VALUES (20, 'Conteúdo de teste.', '2027-02-01', '2027-03-30', -100.00, 1, 1, 1);
 

-- T16: Johnny matriculado de novo na T1: erro UNIQUE (matricula_al, codigo_trm)
INSERT INTO MATRICULA(data_matricula, data_pagamento, status_pagamento, codigo_trm, matricula_al)
VALUES ('2026-02-20', '2026-02-21', 'Aprovado', 1, 1);
 
-- T17: pagamento Aprovado sem data de pagamento: erro CHECK ck_matricula_se_pagamento_aprovado
INSERT INTO MATRICULA(data_matricula, data_pagamento, status_pagamento, codigo_trm, matricula_al)
VALUES ('2026-02-20', NULL, 'Aprovado', 1, 4);
 
-- T18: status fora da lista: erro CHECK (status_pagamento IN ...)
INSERT INTO MATRICULA(data_matricula, data_pagamento, status_pagamento, codigo_trm, matricula_al)
VALUES ('2026-10-25', '2026-10-25', 'Pago', 3, 4);
 
-- T19: pagamento antes da data da matrícula: erro CHECK (data_pagamento >= data_matricula)
INSERT INTO MATRICULA(data_matricula, data_pagamento, status_pagamento, codigo_trm, matricula_al)
VALUES ('2026-10-25', '2026-10-20', 'Aprovado', 3, 4);
 
-- T20: nota acima de 10: erro CHECK (nota_obtida BETWEEN 0 AND 10)
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (5, 2, 11.0, '2026-12-15', 'Prova');
 
-- T21: avaliação n 1 de novo na matrícula 5: erro PK da entidade fraca (cod_matricula, num_avaliacao)
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (5, 1, 7.0, '2026-12-15', 'Prova');
 
-- T22: número de avaliação zero: erro CHECK (num_avaliacao > 0)
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (5, 0, 7.0, '2026-12-15', 'Prova');
 
-- T23: tipo de avaliação em minúsculo: erro CHECK (tipo_avaliacao IN ...)
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (5, 2, 7.0, '2026-12-15', 'prova');
 
-- T24: nota para uma matrícula que não existe: erro FK -> MATRICULA
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (99, 1, 7.0, '2026-12-15', 'Prova');
 
-- T25: segundo certificado para a matrícula 1: erro UNIQUE (cod_matricula)
INSERT INTO CERTIFICADO(data_emissao, cod_matricula)
VALUES ('2026-05-10', 1);

-- T26: segunda recuperação para Jane: erro índice único parcial uq_nota_recuperacao
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (2, 6, 6.0, '2026-04-20', 'Recuperacao');

-- T27: segunda final para Jane: erro índice único parcial uq_nota_final
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (2, 6, 6.0, '2026-04-27', 'Final');
 
 --- ----------------------------------------------------------------------------
-- EXCLUSÕES

-- T28: apagar uma matrícula que tem notas e certificado (histórico protegido): erro FK (NOTA e CERTIFICADO referenciam a matrícula)
DELETE FROM MATRICULA WHERE cod_matricula = 1;
 
-- T29: apagar um aluno que tem matrículas: erro fk (matricula referencia o aluno)
DELETE FROM ALUNO WHERE matricula_al = 1;
 
-- T30: apagar um professor que tem turmas: erro FK (turma referencia o professor)
DELETE FROM PROFESSOR WHERE matricula_pfs = 1;
 
 --- ----------------------------------------------------------------------------
-- REGRAS

-- T31: quarta prova para o Johnny na T1: erro "Matrícula 1 já tem as 3 provas."
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (1, 4, 8.0, '2026-04-20', 'Prova');

-- T32: recuperação para quem já foi aprovado: erro "Matrícula 1 já está aprovada (média >= 7)..."
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (1, 4, 8.0, '2026-04-20', 'Recuperacao');

-- T33: final antes de terminar as 3 provas: erro "Final só depois das 3 provas..."
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (5, 2, 8.0, '2026-12-15', 'Final');

-- T34: nota para o Viktor, com pagamento Pendente: erro "Matrícula 9 sem acesso ao curso: pagamento Pendente."
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (9, 1, 8.0, '2026-12-01', 'Prova');

-- T35: certificado para a Jane, reprovada na T1: erro "Certificado negado: matrícula 2 está com situação "Reprovado"."
INSERT INTO CERTIFICADO(data_emissao, cod_matricula)
VALUES ('2026-05-04', 2);

-- T36: certificado para quem ainda está cursando: erro "Certificado negado: matrícula 5 está com situação "Cursando"."
INSERT INTO CERTIFICADO(data_emissao, cod_matricula)
VALUES ('2026-12-10', 5);

-- T37: Viktor no Intermediário sem ter passado no Básico: erro "Aluno 4 não foi aprovado no módulo 1 deste curso (pré-requisito)."
INSERT INTO MATRICULA(data_matricula, data_pagamento, status_pagamento, codigo_trm, matricula_al)
VALUES ('2026-10-30', '2026-10-30', 'Aprovado', 2, 4);

-- T38: Johnny na T4 enquanto cursa a T2 (mesmo curso): erro "Aluno 1 já cursa outro módulo deste curso no mesmo período."
INSERT INTO MATRICULA(data_matricula, data_pagamento, status_pagamento, codigo_trm, matricula_al)
VALUES ('2026-10-30', '2026-10-30', 'Aprovado', 4, 1);

-- T39: Luís na T4, que já está cheia (Jane e Viktor): erro "Turma 4 sem vagas (2 de 2 ocupadas)."
INSERT INTO MATRICULA(data_matricula, data_pagamento, status_pagamento, codigo_trm, matricula_al)
VALUES ('2026-10-30', '2026-10-30', 'Aprovado', 4, 3);

 --- ----------------------------------------------------------------------------
-- É pra funcionars : 

-- T40: cancelar a matrícula do Viktor libera a vaga, Luís entra na T4 pagando 270
UPDATE MATRICULA SET status_pagamento = 'Cancelado' WHERE cod_matricula = 9;

INSERT INTO MATRICULA(data_matricula, data_pagamento, status_pagamento, codigo_trm, matricula_al)
VALUES ('2026-10-30', '2026-10-30', 'Aprovado', 4, 3);

SELECT cod_matricula, matricula_al, codigo_trm, valor_pagamento, status_pagamento
  FROM MATRICULA
 WHERE codigo_trm = 4;

-- T41: apagar o Joseph (sem turmas), a formação dele some junto (ON DELETE CASCADE)
SELECT * FROM FORMACAO WHERE matricula_pfs = 3;
DELETE FROM PROFESSOR WHERE matricula_pfs = 3;
SELECT * FROM FORMACAO WHERE matricula_pfs = 3;
