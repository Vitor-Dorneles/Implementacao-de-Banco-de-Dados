Roteiro do pitch (≈ 6–7 min). Eduardo: contexto, M1 e M2. Vitor: M3, M4 e fechamento.

Slide 2: o texto "Banco: MySQL 8 gerado." está incompleto; na fala, dizer "gerado pelo Hibernate".

## Roteiro

**1. Capa · Eduardo · 20 s**
- Nomes, disciplina, professor
- "4 melhorias simples no banco do acervo"

**2. O sistema · Eduardo · 40 s**
- Museu Treze de Maio: memória negra de Santa Maria
- Sistema web, MySQL gerado pelo Hibernate
- **Gatilho:** "regras só na aplicação"
- 1.000 itens: 500 livros, 300 revistas, 200 jornais

**3. Os 4 problemas · Eduardo · 50 s**
- Valores sem validação
- Status sem histórico
- Título sem índice: lê as 1.000 linhas
- Catálogo trabalhoso: 499 notas internas na mesma tabela
- **Gatilho:** "tudo se resolve no banco, sem mexer na aplicação"

**4. As 4 melhorias · Vitor · 30 s**
- CHECK → trigger → índice → view
- **Gatilho:** "integridade, rastreabilidade, desempenho, organização"
- "Cada uma com teste antes e teste depois"
- Devolve a palavra: "o Eduardo mostra as duas primeiras"

**5. M1 · CHECK · Eduardo · 50 s**
- Antes: `'nada'` e −10 páginas eram aceitos
- Depois: **erro 3819**, e o item continua Ativo, 544
- Status só Ativo, Inativo ou Restauração, como manda o dicionário de dados
- **Gatilho:** "o banco recusa antes de gravar"

**6. M2 · Trigger · Eduardo · 50 s**
- Antes: o status mudava e o valor antigo se perdia
- Trigger AFTER UPDATE grava antigo, novo e data
- Teste: item 25 → Restauração → Ativo = 2 linhas
- **Gatilho:** "dá para saber quais peças passaram por restauração e quando"
- Devolve a palavra: "o Vitor segue com desempenho"

**7. M3 · Índice · Vitor · 60 s**
- Antes: EXPLAIN com ALL, 1000 linhas
- Depois: título exato lê 11 linhas, início do título lê 61
- Árvore B ordenada: a lista já sai em ordem, sem filesort
- **Gatilho:** "1000 → 11"
- Limite: `LIKE '%meio%'` não usa o índice

**8. M4 · View · Vitor · 50 s**
- Antes: filtro, colunas e JOIN em toda consulta
- Depois: `SELECT * FROM vw_catalogo_publico` devolve 849 itens
- LEFT JOIN mantém os 47 itens ativos sem editora
- **Gatilho:** "a view nem seleciona as notas internas"

**9. Resultado · Vitor · 30 s**
- 4 de 4 testes passaram
- Poucas linhas de SQL, zero mudança na aplicação
- Futuro: mais CHECKs a partir do dicionário e um usuário só de leitura na view

**10. Obrigado · os dois · 10 s**

## Se o professor perguntar

| Pergunta | Resposta em uma linha |
|---|---|
| Por que no banco e não na aplicação? | O banco vale para qualquer programa e para importações diretas. |
| Limite do CHECK? | A comparação ignora maiúsculas, então "ativo" passa. Uma comparação binária resolveria. |
| Limite do trigger? | Registra qualquer UPDATE, mesmo sem mudar o status. Um `IF OLD.status <> NEW.status` filtraria. |
| Custo do índice? | Ocupa espaço e deixa a gravação do título um pouco mais lenta. |
| Por que 11 linhas e não 1? | O acervo tem só 322 títulos distintos (dados gerados), então o mesmo título se repete. |
| Por que LEFT JOIN? | Com INNER, os 47 itens ativos sem editora sumiriam do catálogo. |
| Versão mínima? | O CHECK só é aplicado a partir do MySQL 8.0.16. |

Ensaiar só com os gatilhos. Se travar num slide, a fala ainda não está decorada.
