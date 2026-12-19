-- Museu Treze de Maio Melhorias
-- Eduardo Butzen e Vitor Dorneles — Implementação de Banco de Dados

USE museutrezemaio2;
SET NAMES utf8mb4;

-- M1. CHECK NO STATUS E NAS PÁGINAS
-- Situação Atual:status e número de páginas aceitam qualquer valor
-- Proposta:      CHECK com os três status do dicionário de dados e páginas maiores que zero.
-- Justificativa: restrição de integridade; a regra fica no banco e vale para qualquer um que grave.
-- Benefício:     status inválido ou páginas negativas não entram mais no banco.

ALTER TABLE item_acervo
    ADD CONSTRAINT ck_item_status
    CHECK (status IN ('Ativo', 'Inativo', 'Restauração')),
    ADD CONSTRAINT ck_item_paginas
    CHECK (numero_paginas > 0);

-- M2. TRIGGER DE HISTÓRICO DE STATUS
-- Situação Atual:quando o status de um item muda, o valor anterior se perde.
-- Proposta:      tabela historico_status preenchida por um trigger AFTER UPDATE.
-- Justificativa: trigger; o registro é automático, ninguém precisa lembrar de fazer.
-- Benefício:     dá para saber como o status mudou e quando.

CREATE TABLE historico_status(
    id_historico INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_item_acervo INT NOT NULL,
    status_antigo VARCHAR(255),
    status_novo VARCHAR(255),
    data_hora DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER trg_historico_status
AFTER UPDATE
ON item_acervo
FOR EACH ROW
INSERT INTO historico_status (id_item_acervo, status_antigo, status_novo)
VALUES (OLD.id_item_acervo, OLD.status, NEW.status);

-- M3. ÍNDICE NO TÍTULO
-- Situação Atual:a busca por título lê a tabela inteira e a listagem em ordem alfabética
--                precisa ordenar tudo na hora, porque titulo não tem índice.
-- Proposta:      índice em item_acervo(titulo).
-- Justificativa: índice; os títulos ficam guardados em ordem, então a busca vai direto
--                às linhas certas e a listagem já sai ordenada.
-- Benefício:     título exato lê 11 linhas e digitar o início de um título facilita a busca por estar mais organizado;
--                o ORDER BY titulo deixa de ordenar na hora.

CREATE INDEX idx_item_titulo
ON item_acervo (titulo);

-- M4. VIEW DO CATÁLOGO PÚBLICO
-- Situação Atual:para montar o catálogo, é preciso filtrar os ativos, escolher as colunas
--                e fazer o JOIN com a editora toda vez, a tabela também tem as notas internas.
-- Proposta:      view só com os itens ativos, as colunas públicas e o nome da editora.
-- Justificativa: view; a consulta fica salva no banco e é usada como uma tabela.
-- Benefício:     o catálogo vira um SELECT simples, com apenas itens ativos e sem as notas internas.

CREATE VIEW vw_catalogo_publico
AS
SELECT I.id_item_acervo, I.titulo, I.tipo, I.idioma, E.nome AS editora
FROM item_acervo AS I
LEFT JOIN editora AS E
ON E.id_editora = I.id_editora
WHERE I.status = 'Ativo';
