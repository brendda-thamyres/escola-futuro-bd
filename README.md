# Sistema de Controle da Escola Futuro

Grupo: Marina Nascimento Veiga, Brendda Thamyres Mendes Rodrigues, Ericksen Renan Araujo Fernandes, Gabriel Serra Bastos, Mika Marques do Santos Junior.


Banco de dados do trabalho de **Banco de Dados I**: controle de cursos EAD da escola Futuro, com cursos, módulos, turmas, professores, alunos, matrículas, notas e certificados.

- **SGBD:** PostgreSQL
- **Banco:** `sistema_controle_curso`
- **Ferramenta:** DBeaver (ou qualquer cliente PostgreSQL)

---

## Como rodar

Execute os scripts da pasta `scripts/` nesta ordem:

| Ordem | Script | O que faz | Onde rodar |
|---|---|---|---|
| 1 | `001_create_database.sql` | cria o banco `sistema_controle_curso` (só na primeira vez) | conexão `postgres` |
| 2 | `000_drop_table.sql` | apaga views, tabelas e funções (para recriar do zero) | `sistema_controle_curso` |
| 3 | `002_ddl.sql` | cria as 12 tabelas, chaves e restrições | `sistema_controle_curso` |
| 4 | `003_regras.sql` | cria as views e os triggers das regras de negócio | `sistema_controle_curso` |
| 5 | `004_inserts.sql` | insere os dados de teste | `sistema_controle_curso` |
| 6 | `teste_inserts_invalidos.sql` | testes que devem falhar (rodar **um por vez**) | `sistema_controle_curso` |

> Para recriar o banco do zero: **drop → ddl → regras → inserts**.
> O drop apaga **todos os dados**.

---

## Entidades

| Tabela | Guarda | Chave primária |
|---|---|---|
| `curso` | cursos oferecidos | `codigo_crs` |
| `modulo` | níveis (Básico, Intermediário, Avançado) | `codigo_mdl` |
| `curso_modulo` | quais módulos cada curso tem, com ordem e carga horária | (`codigo_crs`, `codigo_mdl`) |
| `turma` | oferta de um módulo de um curso, com período, valor, vagas e professor | `codigo_trm` |
| `professor` | dados dos professores | `matricula_pfs` |
| `formacao` | formações de cada professor (**entidade fraca**) | (`matricula_pfs`, `num_formacao`) |
| `aluno` | dados dos alunos | `matricula_al` |
| `aluno_telefone` | telefones do aluno (**atributo multivalorado**) | (`matricula_al`, `telefone`) |
| `matricula` | inscrição de um aluno em uma turma, com pagamento | `cod_matricula` |
| `nota` | avaliações de cada matrícula (**entidade fraca**) | (`cod_matricula`, `num_avaliacao`) |
| `certificado` | certificado de quem foi aprovado | `cod_certificado` |
| `empregado` | pessoal administrativo | `matricula_emp` |

Todas as matrículas (`matricula_al`, `matricula_pfs`, `matricula_emp`) e códigos são gerados automaticamente (`SERIAL`).
As senhas são guardadas com hash **bcrypt** (extensão `pgcrypto`).

---

## Relacionamentos

| Relacionamento | Cardinalidade | Como foi implementado |
|---|---|---|
| Curso – Módulo | N:N | tabela `curso_modulo` |
| Curso_Modulo – Turma | 1:N | FK **composta** (`codigo_crs`, `codigo_mdl`) em `turma` |
| Professor – Turma | 1:N | FK `matricula_pfs` em `turma` |
| Professor – Formação | 1:N | FK em `formacao` (faz parte da PK), `ON DELETE CASCADE` |
| Aluno – Telefone | 1:N | FK em `aluno_telefone`, `ON DELETE CASCADE` |
| Aluno – Matrícula | 1:N | FK `matricula_al` em `matricula` |
| Turma – Matrícula | 1:N | FK `codigo_trm` em `matricula` |
| Matrícula – Nota | 1:N | FK em `nota` (faz parte da PK) |
| Matrícula – Certificado | 1:0..1 | FK `cod_matricula` **UNIQUE** em `certificado` |

`Empregado` não se relaciona com as outras tabelas.

A **Matrícula** liga Aluno e Turma (um aluno faz várias turmas, uma turma tem vários alunos): **Aluno 1:N Matrícula N:1 Turma**.

**Exclusões:** só `formacao` e `aluno_telefone` são apagadas junto com o dono (`CASCADE`). Nas outras tabelas a exclusão é **bloqueada**, para preservar o histórico (matrículas, notas e certificados).

---

## Regras de negócio (`003_regras.sql`)

| Regra | Como funciona |
|---|---|
| **Média e aprovação** | view `vw_situacao_matricula` (ver abaixo) |
| **Avaliações** | no máximo 3 provas, 1 recuperação e 1 final por matrícula; recuperação e final só depois das 3 provas e só para quem está abaixo de 7 |
| **Certificado** | só para matrícula com situação "Aprovado" |
| **Pré-requisito** | só faz um módulo quem foi aprovado no módulo anterior do mesmo curso |
| **Mesmo curso** | não pode cursar dois módulos do mesmo curso ao mesmo tempo (cursos diferentes pode) |
| **Desconto** | 10% para quem tem matrícula anterior não cancelada (inclusive quem refaz o módulo); o valor é calculado automaticamente |
| **Acesso** | só tem acesso ao curso (e recebe nota) quem tem pagamento "Aprovado"; view `vw_acesso_curso` |
| **Vagas** | a turma não aceita mais matrículas que o número de vagas; matrícula cancelada não ocupa vaga |

**Regra da média:**
1. Média das 3 provas **≥ 7** → aprovado.
2. Senão, a **recuperação substitui a menor prova** (só se for maior). Nova média **≥ 7** → aprovado.
3. Senão, **final**: média das 4 notas (3 provas + final) **≥ 6** → aprovado. Senão, reprovado.

---

## Dados de teste (`004_inserts.sql`)

| Aluno | Cenário |
|---|---|
| Johnny Joestar | aprovado direto no Básico; faz o Intermediário com desconto |
| Jane Doe | reprovada no Básico (mesmo com recuperação e final); refaz com desconto |
| Luís Filho | aprovado na recuperação |
| Viktor Tsoi | pagamento pendente: sem acesso ao curso |
| Francis Bacon | aprovado na final; depois cursa Redes e Design ao mesmo tempo |

O professor **Ricardo** dá aula em duas turmas ao mesmo tempo, e o professor **Joseph** não tem turmas (usado no teste de `CASCADE`).

Para ver o resultado: `SELECT * FROM vw_situacao_matricula;`

---

## Testes (`teste_inserts_invalidos.sql`)

Cada teste tenta quebrar **uma** regra e tem um comentário com o resultado esperado.
Rode **um por vez** (`Ctrl+Enter` no DBeaver), porque o script para no primeiro erro.

| Testes | O que testam | Esperado |
|---|---|---|
| T1 – T27 | restrições da estrutura: `UNIQUE`, `NOT NULL`, `PRIMARY KEY`, `FOREIGN KEY` (inclusive a composta), `CHECK` e os índices de 1 recuperação e 1 final | **erro** |
| T28 – T30 | exclusões bloqueadas (matrícula com notas, aluno com matrículas, professor com turmas) | **erro** |
| T31 – T39 | regras de negócio (3 provas, recuperação e final, acesso, certificado, pré-requisito, mesmo curso, vagas) | **erro** |
| T40 | matrícula cancelada libera a vaga | **funciona** |
| T41 | apagar professor sem turmas leva a formação junto (`CASCADE`) | **funciona** |

T40 e T41 alteram os dados. Rode-os entre `BEGIN;` e `ROLLBACK;` para desfazer, ou recrie o banco depois (**drop → ddl → regras → inserts**).

---

## Decisões de modelagem

- **Formação** e **Nota** são entidades fracas (não têm identificador próprio no enunciado). **Certificado** é forte (tem número próprio para validação).
- `tipo_avaliacao` e `num_avaliacao` na Nota não estão no enunciado: foram criados para aplicar a regra de média definida pela equipe.
- O desconto vale também para quem **refaz** o mesmo módulo (o enunciado fala em "módulo novo").
- Status do pagamento: `Pendente` (padrão), `Aprovado` ou `Cancelado`.
- CPF, CEP e telefone são guardados como texto, só com dígitos.
