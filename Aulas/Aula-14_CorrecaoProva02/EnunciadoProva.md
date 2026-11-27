// Data: 27/11/2026

Enunciado da Prova 02, transcrito das fotos. Banco: `CLINICAVET.sql` (na prova, ClinicaVetDB).

## Questão 1

Explique o que é uma transação em um banco de dados relacional e descreva brevemente as quatro propriedades ACID: Atomicidade, Consistência, Isolamento e Durabilidade.

## Questão 2

A clínica precisa reajustar o `PrecoPadrao` do procedimento cujo `ProcedimentoID` é `'HEMO'` para 105,00. A alteração somente poderá ser confirmada se exatamente um registro da tabela `Procedimento` for atualizado. Escreva um bloco T-SQL que:

- a. Inicie explicitamente uma transação.
- b. Atualize o campo `PrecoPadrao` para 105.00, identificando o procedimento por `ProcedimentoID = 'HEMO'`.
- c. Verifique e armazene a quantidade de registros afetados imediatamente após o `UPDATE`.
- d. Execute `COMMIT` se exatamente um registro for afetado; caso contrário (zero ou mais de um), execute `ROLLBACK`.

## Questão 3

Explique, em bancos de dados ativos, o que são gatilhos (triggers); descreva seus principais tipos quanto ao momento de execução e indique a quais comandos podem ser vinculados.

## Questão 4

Crie o trigger `trg_Consulta_Ativos` na tabela `Consulta`, que seja executado após a inserção de uma nova consulta e que:

- a. Verifique se o animal associado à consulta está ativo (`Animal.Ativo = 1`) e se o veterinário responsável também está ativo (`Veterinario.Ativo = 1`).
- b. Caso o animal ou o veterinário esteja inativo, apresente uma mensagem de erro e reverta a operação de inserção.
- c. Permita normalmente o cadastro da consulta quando ambos estiverem ativos.
- d. Teste o trigger criado.

```sql
INSERT INTO Consulta (AnimalID, VeterinarioID, DataConsulta, Motivo)
VALUES (1, 1, '2026-11-20 09:00:00', 'Consulta de rotina');
```

## Questão 5

O campo `ValorTotal` da tabela `Consulta` deve armazenar a soma dos valores dos procedimentos realizados durante o atendimento. Crie o trigger `trg_ConsultaProcedimento_ValoTotal`, que seja executado após a inserção de um novo registro na tabela `ConsultaProcedimento` e que:

- a. Identifique a consulta à qual o procedimento inserido pertence.
- b. Atualize o campo `Consulta.ValorTotal`, somando o valor do novo procedimento (`Quantidade * PrecoUnitario`) ao valor total já registrado na consulta.
- c. Não altere o valor total das demais consultas.
- d. Teste o trigger criado.

## Questão 6

A clínica deseja manter um histórico das alterações no preço padrão dos procedimentos. Inicialmente, crie a tabela `HistoricoPrecoProcedimento`, com os seguintes campos:

- `HistoricoID INT IDENTITY(1,1) PRIMARY KEY`
- `ProcedimentoID VARCHAR(10) NOT NULL`
- `PrecoAnterior DECIMAL(10,2) NOT NULL`
- `PrecoNovo DECIMAL(10,2) NOT NULL`
- `DataAlteracao DATETIME2(0) NOT NULL`, com `DEFAULT SYSDATETIME()`

Crie o trigger `trg_Procedimento_Preco` na tabela `Procedimento`, que seja executado após um `UPDATE` no campo `PrecoPadrao` e registre automaticamente na tabela `HistoricoPrecoProcedimento` o código do procedimento, o preço anterior e o novo preço.

## Questão 7

Para preservar o histórico clínico, os animais não devem ser excluídos fisicamente. Crie o trigger `trg_Animal_Desativar`, executado em substituição a `DELETE` na tabela `Animal`, que altere ativo `'1'` para desativado `'0'` no registro afetado.

## Questão 8

Diferencie integridade de domínio e integridade referencial. Em seguida, explique a diferença entre restrições declarativas e validações procedurais, utilizando um exemplo de cada abordagem no contexto da ClinicaVetDB.

## Questão 9

A tabela `ConsultaProcedimento` referencia `Procedimento.ProcedimentoID` por meio da restrição `FK_ConsultaProcedimento_Procedimento`. Eventualmente, a clínica precisa corrigir o código alfanumérico de um procedimento.

- a. Escreva os comandos necessários para substituir a chave estrangeira existente por outra com `ON UPDATE CASCADE`, mantendo o comportamento padrão de exclusão (sem cascata).
- b. Atualize o `ProcedimentoID` de `'VAC'` para `'VACINA'` e explique o efeito dessa alteração nos registros relacionados em `ConsultaProcedimento`.

## Questão 10

O que é uma view e quais são as vantagens de utilizá-la em sistemas de banco de dados?

## Questão 11

Crie a view `vw_RelatorioConsultas`, que reúna os dados da consulta e dos procedimentos realizados. A view deve apresentar exatamente as colunas abaixo, nesta ordem:

| Coluna | Conteúdo |
|---|---|
| `ConsultaID` | identificador da consulta |
| `DataConsulta` | data e hora do atendimento |
| `NomeTutor` | nome do responsável pelo animal |
| `NomeAnimal` | nome do animal |
| `NomeVeterinario` | nome do veterinário responsável |
| `Situacao` | situação da consulta |
| `NomeProcedimento` | descrição do procedimento ou `'Sem procedimento'`, quando não houver nenhum |
| `Quantidade` | quantidade registrada (`NULL` quando não houver procedimento) |
| `PrecoUnitario` | valor cobrado (`NULL` quando não houver procedimento) |
| `SubtotalItem` | `Quantidade × PrecoUnitario`, ou 0 quando a consulta não possuir procedimentos |

A view deve incluir também consultas agendadas ou canceladas, mesmo que não possuam registros em `ConsultaProcedimento`. Cada procedimento registrado deverá aparecer em uma linha própria.

## Questão 12

No banco ClinicaVetDB, crie o usuário `usuarioRecepcao` e configure as permissões abaixo:

- a. Permitir `SELECT` na view `vw_RelatorioConsultas`.
- b. Permitir `INSERT` na tabela `Consulta`.
- c. Negar explicitamente `UPDATE` e `DELETE` na tabela `Consulta`.

## Questão 13 (bônus)

The veterinary clinic needs a simple report showing the animals registered in its database and their owners. Write an SQL statement to create a view named `vw_AnimalOwners` that displays the following columns:

- a. `AnimalName`: The name of the animal from the `Animal` table.
- b. `Species`: The species of the animal from the `Animal` table.
- c. `OwnerName`: The owner's name from the `Tutor` table.

The view must include all registered animals, including inactive ones.

## Diagrama Entidade-Relacionamento (esquema das tabelas)

**Tutor**
- `TutorID` (PK)
- `Nome`
- `Telefone`
- `Email`
- `Ativo`

**Animal**
- `AnimalID` (PK)
- `TutorID` (FK → `Tutor.TutorID`)
- `Nome`
- `Especie`
- `Raca`
- `DataNascimento`
- `Ativo`

**Veterinario**
- `VeterinarioID` (PK)
- `Nome`
- `CRMV`
- `Especialidade`
- `Ativo`

**Procedimento**
- `ProcedimentoID` (PK)
- `Descricao`
- `PrecoPadrao`
- `Ativo`

**Consulta**
- `ConsultaID` (PK)
- `AnimalID` (FK → `Animal.AnimalID`)
- `VeterinarioID` (FK → `Veterinario.VeterinarioID`)
- `DataConsulta`
- `Motivo`
- `Diagnostico`
- `Situacao`
- `ValorTotal`

**ConsultaProcedimento**
- `ConsultaProcedimentoID` (PK)
- `ConsultaID` (FK → `Consulta.ConsultaID`)
- `ProcedimentoID` (FK → `Procedimento.ProcedimentoID`)
- `Quantidade`
- `PrecoUnitario`
