# O que fazer

Trabalho em dupla: analisar o banco `museutrezemaio2` (MySQL 8), implementar **no mínimo 3 melhorias** e provar cada uma com teste antes/depois. Qualidade e fundamentação valem mais que quantidade.

## Entregas

| Entrega | O que é | Peso |
|---|---|---|
| 1. Scripts `.sql` | Melhorias + testes, comentados, reproduzíveis a partir do banco original | 30% análise + 20% testes |
| 2. Pitch | 5–10 min, os dois falam e mostram domínio | 20% |
| 3. Resumo expandido | Modelo SEPE: Introdução, Metodologia, Resultados e Discussão, Conclusões | 30% |

## 0. Ambiente

- [ ] `sudo systemctl start docker`
- [ ] `docker run -d --name mysql-museu -e MYSQL_ROOT_PASSWORD=root -p 3306:3306 mysql:8 --local-infile=1`
- [ ] Workbench: conexão `127.0.0.1:3306`, Advanced → Others: `OPT_LOCAL_INFILE=1`
- [ ] Copiar `dados_museu.json` para caminho sem acento/espaço (ex.: `~/museu/`) e ajustar o `LOAD DATA` do `popular_banco.sql`
- [ ] Rodar `criar_banco.sql` → `popular_banco.sql` → conferir contagem final (`livro` = 500)

## 1. Análise (Etapa 1)

- [ ] Ler `criar_banco.sql` junto com o `DicionarioDeDados.pdf`
- [ ] Para cada problema, escrever a **consulta que o evidencia** (vira o "antes" da validação e a demo do pitch)

Oportunidades levantadas nos dados:

| Tema | Situação | Evidência |
|---|---|---|
| Integridade (PK) | `item_acervo_assunto` e `item_acervo_colaborador` sem PK: aceitam par repetido | Dicionário admite; dados atuais sem repetição |
| Integridade (CHECK) | `status`, `tipo`, `idioma`, `mes`, `ano`, `numero_paginas` validados só pela aplicação | Dados atuais dentro do domínio → CHECK entra sem erro |
| Regra de negócio | Dois conceitos de "ativo": `item_acervo.status` × `ativo` das filhas | **62 itens** com `ativo = 1` e `status = 'Inativo'` |
| Herança | Nada garante que `item_acervo.tipo` bate com a tabela filha (ou que a filha exista) | Consistente hoje, mas sem garantia no banco |
| Transação / Procedure | Cadastrar livro = 2 `INSERT`s; falha no segundo deixa `item_acervo` órfão | Herança JOINED |
| Views | Toda consulta precisa lembrar de filtrar `ativo`/`status`/`visibilidade_notas` | **78 itens ativos** ligados a editora inativa |
| Triggers (auditoria) | Sem histórico de mudanças (ex.: item indo para "Restauração") | — |
| Índices | `UNIQUE (codigo, id_acervo)` em `exemplar` é redundante; faltam índices para buscas (`titulo`, `status`) | Com 1000 itens o `EXPLAIN` mal mostra ganho → gerar volume |
| Acessos | Aplicação provavelmente conecta como `root` | Usuário da app só DML + usuário de leitura; testar permissão negada |

## 2. Escolha (Etapa 2)

- [ ] Escolher 3–4 melhorias de **temas diferentes** (sugestão: 1 integridade + 1 trigger/view/procedure + 1 índice ou acesso)
- [ ] Incluir a inconsistência `ativo` × `status` (achado real nos dados)

Escolhidas:

- [ ] Melhoria 1:
- [ ] Melhoria 2:
- [ ] Melhoria 3:

## 3. Implementação (Etapa 3) — para cada melhoria

- [ ] 1. Situação identificada
- [ ] 2. Proposta de solução
- [ ] 3. Justificativa técnica (qual conteúdo da disciplina)
- [ ] 4. Implementação (SQL)
- [ ] 5. Validação: teste antes e depois
- [ ] 6. Benefícios esperados
- [ ] Impacto na aplicação (Spring/Hibernate), se a mudança for estrutural
- [ ] Script roda do zero sobre o banco original

## 4. Entregas finais

- [ ] Scripts `.sql` organizados e comentados + instruções de execução
- [ ] Resumo SEPE (`XXX_SEPE_2026_Resumo_Expandido.docx`), respeitando limite de caracteres do modelo
- [ ] Slides do pitch + demonstração ao vivo das consultas antes/depois
- [ ] Ensaio com a dupla (5–10 min, os dois falando)

## SQL Server (aula) → MySQL 8 (trabalho)

| SQL Server | MySQL 8 |
|---|---|
| `GETDATE()` | `NOW()` |
| `TOP 10` | `LIMIT 10` |
| `SET STATISTICS IO/TIME` | `EXPLAIN` / `EXPLAIN ANALYZE` |
| trigger com `inserted`/`deleted` | trigger `FOR EACH ROW` com `NEW`/`OLD` |
| `THROW` / `RAISERROR` | `SIGNAL SQLSTATE '45000'` |
| procedure sem delimitador | `DELIMITER $$ ... $$` no Workbench |
| `BEGIN TRAN` | `START TRANSACTION` |
| `WHILE` solto no script | `WHILE` só dentro de procedure |

`CHECK` só é aplicado de fato a partir do MySQL 8.0.16 (antes era ignorado).
