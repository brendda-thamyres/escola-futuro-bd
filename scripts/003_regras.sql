-- regras de negócio do banco


-------------------------------------------------------------
-- soma das provas com a recuperação já aplicada
CREATE OR REPLACE FUNCTION fn_soma_provas(p_cod_matricula INTEGER)
RETURN NUMERIC AS $$
DECLARE
    v_qtd INTEGER;
    v_soma NUMERIC;
    v_menor NUMERIC;
    v_recu NUMERIC;
BEGIN
    SELECT COUNT(*), SUM(nota_obtida), MIN(nota_obtida)
    INTO v_qtd, v_soma, v_menor
    FROM NOTA
    WHERE cod_matricula = p_cod_matricula AND tipo_avaliacao = 'Prova';
    
    IF v_qtd < 3 THEN
        RETURN NULL;
    END IF;

    SELECT nota_obtida
    INTO v_recu
    FROM nota_obtida
    WHERE cod_matricula = p_cod_matricula AND tipo_avaliacao = 'Recuperacao';

    IF v_recu IS NOT NULL AND v_recu > v_menor THEN
        v_soma := v_soma - v_menor + v_recu;
    END IF;

    RETURN v_soma;

END;

$$ LANGUAGE plpgsql;

-- média e situação de cada matrícula

CREATE OR REPLACE VIEW vw_situacao_matricula AS
SELECT m.cod_matricula,
       a.matricula_al,
       a.nome AS aluno,
       t.codigo_trm,
       c.nome_curso AS curso,
       md.descricao AS modulo,
       ROUND(s.soma / 3, 2) AS media_provas,
       f.nota_obtida AS nota_final,
       ROUND((s.soma + f.nota_obtida) / 4, 2) AS media_final,

       CASE 
            WHEN m.status_pagamento = 'Cancelado' THEN 'Cancelada'
            WHEN s.soma IS NULL THEN 'Cursando'
            WHEN s.soma >= 21 THEN 'Aprovado'
            WHEN f.nota_obtida IS NOT NULL THEN 
                CASE WHEN s.soma + f.nota_obtida >= 24 THEN 'Aprovado'
                    ELSE 'Reprovado'
                END
            WHEN t.data_termino >= CURRENT_DATE THEN 'Aguardando recuperacao/final'
            ELSE 'Reprovado'

        END AS situacao 

FROM MATRICULA m 
JOIN ALUNO a ON a.matricula_al = m.matricula_al
JOIN TURMA t ON t.codigo_trm = m.codigo_trm
JOIN CURSO c ON c.codigo_crs = t.codigo_crs
JOIN MODULO md ON md.codigo_mdl = t.codigo_mdl

CROSS JOIN LATERAL (SELECT fn_soma_provas(m.cod_matricula) AS soma) s 
LEFT JOIN NOTA f ON f.cod_matricula = m.cod_matricula AND f.tipo_avaliacao = 'Final';

---------------------------------------------------------------------
-- View acesso curso
CREATE OR REPLACE VIEW vw_acesso_curso AS
SELECT a.matricula_al,
       a.nome AS aluno,
       m.cod_matricula,
       t.codigo_trm,
       c.nome_curso AS curso,
       md.descricao AS modulo,
       m.status_pagamento,
       (m.status_pagamento = 'Aprovado') AS tem_acesso

  FROM MATRICULA m
  JOIN ALUNO a ON a.matricula_al = m.matricula_al
  JOIN TURMA t ON t.codigo_trm = m.codigo_trm
  JOIN CURSO c ON c.codigo_crs = t.codigo_crs
  JOIN MODULO md ON md.codigo_mdl = t.codigo_mdl;

--------------------------------------------
-- Regra de notas

CREATE OR REPLACE FUNCTION fn_nota_regras()
RETURNS TRIGGER AS $$

DECLARE
    v_status VARCHAR(20);
    v_qtd INTEGER;

BEGIN
    SELECT status_pagamento
      INTO v_status
      FROM MATRICULA
     WHERE cod_matricula = NEW.cod_matricula;
 
    -- matrícula inexistente: deixa a fk dar o erro
    IF v_status IS NULL THEN
        RETURN NEW;
    END IF;
 
    -- verifica o pagamento
    IF v_status != 'Aprovado' THEN
        RAISE EXCEPTION 'Matrícula % sem acesso ao curso: pagamento %.',
            NEW.cod_matricula, v_status;
    END IF;
 
    SELECT COUNT(*)
      INTO v_qtd
      FROM NOTA
      WHERE cod_matricula = NEW.cod_matricula AND tipo_avaliacao = 'Prova';
 
    -- permite apenas 3 provas (p1 p2 e p3) e deixa fazer rec/final só depois delas
    IF NEW.tipo_avaliacao = 'Prova' AND v_qtd >= 3 THEN
        RAISE EXCEPTION 'Matrícula % já tem as 3 provas.', NEW.cod_matricula;
    END IF;
 
    IF NEW.tipo_avaliacao IN ('Recuperacao', 'Final') THEN
        IF v_qtd < 3 THEN
            RAISE EXCEPTION '% só depois das 3 provas (matrícula % tem %).',
                NEW.tipo_avaliacao, NEW.cod_matricula, v_qtd;
        END IF;
 
        IF fn_soma_provas(NEW.cod_matricula) >= 21 THEN
            RAISE EXCEPTION 'Matrícula % já está aprovada',
                NEW.cod_matricula;
        END IF;   
    END IF;
 
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
 
CREATE TRIGGER trg_nota_regras
BEFORE INSERT ON NOTA
FOR EACH ROW
EXECUTE FUNCTION fn_nota_regras();

--------------------------------------------------------------------------
-- Regra da criação decertificado apenas para alunos aprovados
CREATE OR REPLACE FUNCTION fn_certificado_so_aprovado()
RETURNS TRIGGER AS $$
DECLARE
    v_situacao TEXT;
BEGIN
    SELECT situacao
    INTO v_situacao
    FROM vw_situacao_matricula
    WHERE cod_matricula = NEW.cod_matricula;
 
    -- matrícula inexistente: deixa a FK dar o erro
    IF v_situacao IS NOT NULL AND v_situacao != 'Aprovado' THEN
        RAISE EXCEPTION 'Certificado negado: matrícula % está "%".',
            NEW.cod_matricula, v_situacao;
    END IF;
 
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
 
CREATE TRIGGER trg_certificado_so_aprovado
BEFORE INSERT ON CERTIFICADO
FOR EACH ROW
EXECUTE FUNCTION fn_certificado_so_aprovado();

--------------------------------------------------------------------
-- Pré-requisito

CREATE OR REPLACE FUNCTION fn_matricula_prerequisito()
RETURNS TRIGGER AS $$

DECLARE
    v_curso  INTEGER;
    v_numero SMALLINT;

BEGIN
    SELECT cm.codigo_crs, cm.numero_modulo
    INTO v_curso, v_numero
    FROM TURMA t
    JOIN CURSO_MODULO cm ON cm.codigo_crs = t.codigo_crs AND cm.codigo_mdl = t.codigo_mdl
    WHERE t.codigo_trm = NEW.codigo_trm;
 
    IF v_numero > 1 AND NOT EXISTS 
    (
    SELECT 1
    FROM vw_situacao_matricula v
    JOIN MATRICULA m ON m.cod_matricula = v.cod_matricula
    JOIN TURMA t ON t.codigo_trm = m.codigo_trm
    JOIN CURSO_MODULO cm ON cm.codigo_crs = t.codigo_crs AND cm.codigo_mdl   = t.codigo_mdl
    WHERE m.matricula_al = NEW.matricula_al AND cm.codigo_crs = v_curso AND cm.numero_modulo = v_numero - 1 AND v.situacao = 'Aprovado'
    ) THEN
        RAISE EXCEPTION 'Aluno % não foi aprovado no módulo % deste curso', NEW.matricula_al, v_numero - 1;
    END IF;
 
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
 
CREATE TRIGGER trg_matricula_1_prerequisito
BEFORE INSERT ON MATRICULA
FOR EACH ROW
EXECUTE FUNCTION fn_matricula_prerequisito();

--------------------------------------------------------------
-- limite de vagas
CREATE OR REPLACE FUNCTION fn_matricula_vagas()
RETURNS TRIGGER AS $$
DECLARE
    v_vagas SMALLINT;
    v_ocupadas INTEGER;

BEGIN
    IF NEW.status_pagamento = 'Cancelado' THEN
        RETURN NEW;
    END IF;
 
    SELECT numero_vagas
      INTO v_vagas
      FROM TURMA
     WHERE codigo_trm = NEW.codigo_trm;
 
    SELECT COUNT(*)
      INTO v_ocupadas
      FROM MATRICULA
     WHERE codigo_trm = NEW.codigo_trm AND status_pagamento != 'Cancelado';
 
    IF v_ocupadas >= v_vagas THEN
        RAISE EXCEPTION 'Turma % sem vagas (% de % ocupadas).', NEW.codigo_trm, v_ocupadas, v_vagas;
    END IF;
 
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
 
CREATE TRIGGER trg_matricula_3_vagas
BEFORE INSERT ON MATRICULA
FOR EACH ROW
EXECUTE FUNCTION fn_matricula_vagas();
---------------------------------------------------------------------------
-- nao pode cursar dois modulos do mesmo curso ao mesmo tempo
CREATE OR REPLACE FUNCTION fn_matricula_mesmo_curso()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1
          FROM MATRICULA m
          JOIN TURMA t ON t.codigo_trm = m.codigo_trm
          JOIN TURMA nt ON nt.codigo_trm = NEW.codigo_trm
          WHERE m.matricula_al = NEW.matricula_al
           AND m.status_pagamento != 'Cancelado'
           AND t.codigo_trm != NEW.codigo_trm
           AND t.codigo_crs = nt.codigo_crs
           AND t.data_inicio <= nt.data_termino  
           AND t.data_termino >= nt.data_inicio    -- se sobrepõem
    ) THEN
        RAISE EXCEPTION 'Aluno % já cursa outro módulo deste curso no mesmo período.',
            NEW.matricula_al;
    END IF;
 
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
 
CREATE TRIGGER trg_matricula_2_mesmo_curso
BEFORE INSERT ON MATRICULA
FOR EACH ROW
EXECUTE FUNCTION fn_matricula_mesmo_curso();

--------------------------------------------------------------
-- Desconto de 10% para aluno antigo

CREATE OR REPLACE FUNCTION fn_matricula_desconto()
RETURNS TRIGGER AS $$
DECLARE
    v_valor DECIMAL(10,2);
BEGIN
    SELECT valor
      INTO v_valor
      FROM TURMA
     WHERE codigo_trm = NEW.codigo_trm;
 
    IF EXISTS 
    (
    SELECT 1
    FROM MATRICULA
    WHERE matricula_al = NEW.matricula_al AND status_pagamento != 'Cancelado' AND data_matricula < NEW.data_matricula
    ) THEN
        NEW.valor_pagamento := ROUND(v_valor * 0.90, 2);
    ELSE
        NEW.valor_pagamento := v_valor;
    END IF;
 
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
 
CREATE TRIGGER trg_matricula_4_desconto
BEFORE INSERT ON MATRICULA
FOR EACH ROW
EXECUTE FUNCTION fn_matricula_desconto();