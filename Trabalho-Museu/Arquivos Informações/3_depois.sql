-- Museu Treze de Maio — 3/3: TESTES DEPOIS das melhorias (provam que funcionam)
-- Eduardo Butzen e Vitor Dorneles — Implementação de Banco de Dados — UFN
-- Ordem: 1_antes.sql → 2_melhorias.sql → 3_depois.sql

USE museutrezemaio2;
SET NAMES utf8mb4;

-- M2. TRIGGER — o item 25 vai para restauração e volta → 2 registros no histórico
UPDATE item_acervo
SET status = 'teste'
WHERE id_item_acervo = 28;

UPDATE item_acervo
SET status = 'Ativo'
WHERE id_item_acervo = 27;

UPDATE item_acervo
SET status = 'Ativo'
WHERE id_item_acervo = 27;

SELECT * FROM historico_status; -- Ativo → Restauração e Restauração → Ativo

-- M3. ÍNDICE — as mesmas buscas do 1_antes.sql
SHOW INDEX FROM item_acervo; -- agora aparece idx_item_titulo

EXPLAIN
SELECT id_item_acervo, titulo
FROM item_acervo
WHERE titulo = 'Ecos da Ferrovia'; -- ref, idx_item_titulo, 11

EXPLAIN
SELECT id_item_acervo, titulo
FROM item_acervo
WHERE titulo LIKE 'Ecos%'; -- range, idx_item_titulo, 61: o começo do título é conhecido

EXPLAIN
SELECT id_item_acervo, titulo
FROM item_acervo
ORDER BY titulo; -- sem filesort: os títulos já saem em ordem pelo índice

EXPLAIN
SELECT id_item_acervo, titulo
FROM item_acervo
WHERE titulo LIKE '%Ferrovia'; -- limite: começo desconhecido, continua lendo 1000



















SELECT *
FROM vw_catalogo_publico; 
















































-- M1. TESTES DE ERRO — executar um por vez (o Workbench para no primeiro erro)

-- ERRO 3819: Check constraint 'ck_item_status' is violated
UPDATE item_acervo
SET status = 'nada a com nada'
WHERE id_item_acervo = 1;

-- ERRO 3819: Check constraint 'ck_item_paginas' is violated
UPDATE item_acervo
SET numero_paginas = -10
WHERE id_item_acervo = 1;

-- depois dos erros: nada mudou, os valores inválidos não entraram
SELECT id_item_acervo, status, numero_paginas
FROM item_acervo
WHERE id_item_acervo = 1; -- Ativo, 544
