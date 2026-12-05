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
INSERT INTO MATRICULA(data_matricula, valor_pagamento, data_pagamento, status_pagamento, codigo_trm, matricula_al)
VALUES ('2026-02-20', 300.00, '2026-02-21', 'Aprovado', 1, 1);
 
-- T17: pagamento Aprovado sem data de pagamento: erro CHECK ck_matricula_se_pagamento_aprovado
INSERT INTO MATRICULA(data_matricula, valor_pagamento, data_pagamento, status_pagamento, codigo_trm, matricula_al)
VALUES ('2026-02-20', 300.00, NULL, 'Aprovado', 1, 4);
 
-- T18: status fora da lista: erro CHECK (status_pagamento IN ...)
INSERT INTO MATRICULA(data_matricula, valor_pagamento, data_pagamento, status_pagamento, codigo_trm, matricula_al)
VALUES ('2026-10-25', 400.00, '2026-10-25', 'Pago', 2, 4);
 
-- T19: pagamento antes da data da matrícula: erro CHECK (data_pagamento >= data_matricula)
INSERT INTO MATRICULA(data_matricula, valor_pagamento, data_pagamento, status_pagamento, codigo_trm, matricula_al)
VALUES ('2026-10-25', 250.00, '2026-10-20', 'Aprovado', 3, 4);
 
-- T20: nota acima de 10: erro CHECK (nota_obtida BETWEEN 0 AND 10)
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (1, 3, 11.0, '2026-04-22', 'Prova');
 
-- T21: avaliação n 1 de novo na matrícula 1: erro PK da entidade fraca (cod_matricula, num_avaliacao)
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (1, 1, 7.0, '2026-04-22', 'Prova');
 
-- T22: número de avaliação zero: erro CHECK (num_avaliacao > 0)
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (1, 0, 7.0, '2026-04-22', 'Prova');
 
-- T23: tipo de avaliação em minúsculo: erro CHECK (tipo_avaliacao IN ...)
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (1, 3, 7.0, '2026-04-22', 'prova');
 
-- T24: nota para uma matrícula que não existe: erro FK -> MATRICULA
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (99, 1, 7.0, '2026-04-22', 'Prova');
 
-- T25: segundo certificado para a matrícula 1: erro UNIQUE (cod_matricula)
INSERT INTO CERTIFICADO(data_emissao, cod_matricula)
VALUES ('2026-05-10', 1);
 
 --- ----------------------------------------------------------------------------
-- EXCLUSÕES

-- T26: apagar uma matrícula que tem notas e certificado (histórico protegido): erro FK (NOTA e CERTIFICADO referenciam a matrícula)
DELETE FROM MATRICULA WHERE cod_matricula = 1;
 
-- T27: apagar um aluno que tem matrículas: erro FK (MATRICULA referencia o aluno)
DELETE FROM ALUNO WHERE matricula_al = 1;
 
-- T28: apagar um professor que tem turmas: erro FK (TURMA referencia o professor)
DELETE FROM PROFESSOR WHERE matricula_pfs = 1;
 
