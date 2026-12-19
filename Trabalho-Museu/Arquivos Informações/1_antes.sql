-- Museu Treze de Maio — 1/3: TESTES ANTES das melhorias (mostram o problema)
-- Eduardo Butzen e Vitor Dorneles — Implementação de Banco de Dados — UFN
-- Ordem: 1_antes.sql → 2_melhorias.sql → 3_depois.sql

USE museutrezemaio2;
SET NAMES utf8mb4;

-- M1. CHECK — problema: o banco aceita valores que não existem
UPDATE item_acervo
SET status = 'nada a com nada', numero_paginas = -10
WHERE id_item_acervo = 1;

SELECT id_item_acervo, status, numero_paginas
FROM item_acervo
WHERE id_item_acervo = 1; -- 'nada a com nada', -10: foi gravado

UPDATE item_acervo
SET status = 'Ativo', numero_paginas = 544
WHERE id_item_acervo = 1; -- desfazemos o teste à mão; com valores inválidos, o CHECK não seria criado

-- M2. TRIGGER — problema: quando o status muda, o valor anterior se perde
SHOW TRIGGERS; -- vazio: nada registra as mudanças

-- M3. ÍNDICE — problema: a busca por título lê a tabela inteira (type = ALL, rows = 1000)
SHOW INDEX FROM item_acervo; -- só PRIMARY e o índice da chave estrangeira id_editora

EXPLAIN
SELECT id_item_acervo, titulo
FROM item_acervo
WHERE titulo = 'Ecos da Ferrovia'; -- ALL, 1000

EXPLAIN
SELECT id_item_acervo, titulo
FROM item_acervo
WHERE titulo LIKE 'Ecos%'; -- ALL, 1000

EXPLAIN
SELECT id_item_acervo, titulo
FROM item_acervo
ORDER BY titulo; -- Using filesort: lê tudo e ordena na hora

-- M4. VIEW — problema: a consulta do catálogo é longa e a tabela tem dados internos
SELECT I.id_item_acervo, I.titulo, I.tipo, I.idioma, E.nome AS editora
FROM item_acervo AS I
LEFT JOIN editora AS E
ON E.id_editora = I.id_editora
WHERE I.status = 'Ativo'; -- 849 linhas; é preciso repetir tudo isso a cada vez

SELECT COUNT(*) AS notas_internas
FROM item_acervo
WHERE visibilidade_notas = 0 AND notas IS NOT NULL; -- 499 notas da equipe na mesma tabela
