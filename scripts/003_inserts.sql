INSERT INTO CURSO(nome_curso)
VALUES ('Redes de Computadores'),
       ('Design');

INSERT INTO MODULO(descricao)
VALUES ('Basico'),
       ('Intermediário'),
       ('Avançado');

INSERT INTO PROFESSOR(nome, cpf, rg, email, senha, telefone, data_admissao, logradouro, complemento, bairro, cidade, uf, cep)
VALUES ('Ricardo Diaz', '12345678900', '12345678901234567890', 'ricardodiaz@gmail.com', crypt('<senha>', gen_salt('bf')), '98988799220', '2020-01-01', 'Rua A', 'Casa 1', 'Bairro A', 'Cidade A', 'SP', '12345678'),
       ('Maria Silva', '98765432100', '98765432109876543210', 'mariasilva@gmail.com', crypt('<senha>', gen_salt('bf')), '98988799221', '2020-01-01', 'Rua B', 'Casa 2', 'Bairro B', 'Cidade B', 'RJ', '87654321'),
       ('Joseph Joestar', '12345678901', '12345678901234567891', 'josephjoestar@gmail.com', crypt('<senha>', gen_salt('bf')), '98988799222', '2020-01-01', 'Rua C', 'Casa 3', 'Bairro C', 'Cidade C', 'MA', '54321678');

INSERT INTO ALUNO(nome, cpf, rg, email, senha, logradouro, complemento, bairro, cidade, uf, cep)
VALUES ('Johnny Joestar', '12345678902', '12345678901234567892', 'johnnyjoestar@gmail.com', crypt('<senha>', gen_salt('bf')), 'Rua D', 'Casa 4', 'Bairro D', 'Cidade D', 'BA', '98765432'),
       ('Jane Doe', '98765432102', '98765432109876543212', 'janedoe@gmail.com', crypt('<senha>', gen_salt('bf')), 'Rua E', 'Casa 5', 'Bairro E', 'Cidade E', 'PE', '87654321'),
       ('Luís Filho', '12345678903', '12345678901234567893', 'filho3000@gmail.com', crypt('<senha>', gen_salt('bf')), 'Rua F', 'Casa 6', 'Bairro F', 'Cidade F', 'RS', '98765432'),
       ('Viktor Tsoi', '98765432103', '98765432109876543213', 'viktortsoi@gmail.com', crypt('<senha>', gen_salt('bf')), 'Rua G', 'Casa 7', 'Bairro G', 'Cidade G', 'SC', '87654321'),
       ('Francis Bacon', '12345678904', '12345678901234567894', 'francisbacon@gmail.com', crypt('<senha>', gen_salt('bf')), 'Rua H', 'Casa 8', 'Bairro H', 'Cidade H', 'MG', '98765432');

INSERT INTO EMPREGADO(nome, cpf, rg, email, senha, telefone, logradouro, complemento, bairro, cidade, uf, cep)
VALUES ('João Jimin', '12345678905', '12345678901234567895', 'joaojimin@gmail.com', crypt('senha123', gen_salt('bf')), '98988799223', 'Rua I', 'Casa 9', 'Bairro I', 'Cidade I', 'PR', '98765432'),
       ('Mariah Carey', '98765432104', '98765432109876543214', 'mariahcarey@gmail.com', crypt('senha123', gen_salt('bf')), '98988799224', 'Rua J', 'Casa 10', 'Bairro J', 'Cidade J', 'RS', '87654321'),
       ('John Lennon', '12345678906', '12345678901234567896', 'johnlennon@gmail.com', crypt('senha123', gen_salt('bf')), '98988799225', 'Rua K', 'Casa 11', 'Bairro K', 'Cidade K', 'BA', '98765432'),
       ('Luciano Hulk', '98765432105', '98765432109876543215', 'lucianohulk@gmail.com', crypt('senha123', gen_salt('bf')), '98988799226', 'Rua L', 'Casa 12', 'Bairro L', 'Cidade L', 'MG', '98765432');
 
 
---- CURSO_MODULO ----
-- Básico e intermediário são compartilhados pelos dois cursos, com cargas horárias diferentes
-- Design nao tem Avançado, o par (2, 3) fica de fora para o teste da fk composta
INSERT INTO CURSO_MODULO(codigo_crs, codigo_mdl, numero_modulo, carga_horaria)
VALUES (1, 1, 1, 40),
       (1, 2, 2, 60),
       (1, 3, 3, 80),
       (2, 1, 1, 30),
       (2, 2, 2, 50);

 
---- FORMACAO ----
-- Ricardo: graduação concluída e mestrado em andamento (ano_conclusao = null)
INSERT INTO FORMACAO(matricula_pfs, num_formacao, nome_curso, area_conhecimento, ano_inicio, ano_conclusao, instituicao, nivel_titulacao)
VALUES (1, 1, 'Ciência da Computação', 'Computação', 2010, 2014, 'UFMA', 'Graduação'),
       (1, 2, 'Ciência da Computação', 'Computação', 2024, NULL, 'UFMA', 'Mestrado'),
       (2, 1, 'Design Gráfico', 'Artes', 2012, 2016, 'UEMA', 'Graduação'),
       (3, 1, 'Engenharia da Computação', 'Computação', 2008, 2012, 'IFMA', 'Graduação');
 
---- ALUNO_TELEFONE ---- 
--- (Francis tem 2 telefones)
INSERT INTO ALUNO_TELEFONE(matricula_al, telefone)
VALUES (1, '98991110001'),
       (2, '98991110002'),
       (3, '98991110003'),
       (4, '98991110004'),
       (5, '98991110005'),
       (5, '98991110006');
 

 
---- TURMA ----
-- T1 Redes Básico  (concluída)  Prof. Ricardo
-- T2 Redes Intermediário  (em andamento) Prof. Ricardo  - Ricardo em duas turmas
-- T3 Design Básico (em andamento) Prof. Maria  -  ao mesmo tempo com redes
-- T4 Redes Básico (nova)  (em andamento, 3 vagas) Prof. Ricardo  
INSERT INTO TURMA(numero_vagas, conteudo_programatico, data_inicio, data_termino, valor, codigo_crs, codigo_mdl, matricula_pfs)
VALUES (20, 'Modelo OSI, TCP/IP, endereçamento IP e cabeamento.', '2026-03-02', '2026-04-24', 300.00, 1, 1, 1),
       (20, 'Roteamento, VLANs, sub-redes e serviços de rede.', '2026-11-03', '2027-01-29', 400.00, 1, 2, 1),
       (20, 'Fundamentos do design, cores, tipografia e composição.', '2026-11-03', '2027-01-29', 250.00, 2, 1, 2),
       (3, 'Modelo OSI, TCP/IP, endereçamento IP e cabeamento.', '2026-11-03', '2027-01-29', 300.00, 1, 1, 1);
 
 
---- MATRICULA ----

INSERT INTO MATRICULA(data_matricula, valor_pagamento, data_pagamento, status_pagamento, codigo_trm, matricula_al)
VALUES ('2026-02-20', 300.00, '2026-02-21', 'Aprovado', 1, 1),  -- 1 Johnny na T1
       ('2026-02-22', 300.00, '2026-02-23', 'Aprovado', 1, 2),  -- 2 Jane na T1
       ('2026-02-25', 300.00, '2026-02-25', 'Aprovado', 1, 3),  -- 3 Luís na T1
       ('2026-10-20', 360.00, '2026-10-21', 'Aprovado', 2, 1),  -- 4 Johnny na T2 (400 - 10% de desconto)
       ('2026-10-22', 300.00, '2026-10-22', 'Aprovado', 4, 2),  -- 5 Jane refaz na T4 (mesmo módulo: sem desconto)
       ('2026-10-25', 300.00, NULL,         DEFAULT,    4, 4),  -- 6 Viktor na T4, pagamento Pendente
       ('2026-10-26', 300.00, '2026-10-26', 'Aprovado', 4, 5),  -- 7 Francis na T4 (Redes)
       ('2026-10-26', 250.00, '2026-10-27', 'Aprovado', 3, 5);  -- 8 Francis na T3 (Design, ao mesmo tempo)
 
 
---- NOTA ----
INSERT INTO NOTA(cod_matricula, num_avaliacao, nota_obtida, data_avaliacao, tipo_avaliacao)
VALUES (1, 1, 8.0, '2026-03-20', 'Prova'), -- Johnny: aprovado direto
       (1, 2, 9.0, '2026-04-20', 'Prova'),
       (2, 1, 4.0, '2026-03-20', 'Prova'), -- Jane: reprovada mesmo com recuperação
       (2, 2, 5.0, '2026-04-20', 'Prova'),
       (2, 3, 5.0, '2026-04-24', 'Recuperacao'),
       (3, 1, 6.0, '2026-03-20', 'Prova'), -- Luís: aprovado na recuperação
       (3, 2, 5.0, '2026-04-20', 'Prova'),
       (3, 3, 8.0, '2026-04-24', 'Recuperacao'),
       (4, 1, 7.5, '2026-12-01', 'Prova'), -- Johnny na T2 (turma em andamento)
       (7, 1, 6.5, '2026-12-01', 'Prova'), -- Francis na T4
       (8, 1, 9.0, '2026-12-02', 'Prova');  -- Francis na T3
 
---- CERTIFICADO ---- (só para os aprovados da T1)
INSERT INTO CERTIFICADO(data_emissao, cod_matricula)
VALUES ('2026-05-04', 1),
       ('2026-05-04', 3);
