USE CLINICAVET;

-- Q1) O que é uma transação e as 4 propriedades ACID
-- Transação: conjunto de operações tratado como uma unidade, fechado por COMMIT (confirma) ou ROLLBACK (desfaz)
-- A = tudo ou nada: se uma parte falha, a transação inteira é desfeita
-- C = leva o banco de um estado válido a outro, respeitando as restrições (PK, FK, CHECK)
-- I = transações simultâneas não veem o que a outra ainda não confirmou (sem COMMIT)
-- D = depois do COMMIT a alteração é permanente, mesmo com falha do sistema


GO

-- Q2) Acertei completa 
-- Q3) Acertei completa 

-- Q4) Consulta só com animal e veterinário ativos
CREATE OR ALTER TRIGGER trg_Consulta_Ativos
ON Consulta
AFTER INSERT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted AS I
               JOIN Animal AS A ON A.AnimalID = I.AnimalID
               WHERE A.Ativo = 0)
    OR EXISTS (SELECT 1 FROM inserted AS I
               JOIN Veterinario AS V ON V.VeterinarioID = I.VeterinarioID
               WHERE V.Ativo = 0)
    BEGIN
        RAISERROR('Animal ou veterinário inativo, consulta não registrada', 16, 1);
        ROLLBACK TRAN;
    END
    
END;
GO

INSERT INTO Consulta (AnimalID, VeterinarioID, DataConsulta, Motivo)
VALUES (7, 3, '2026-11-20T10:00:00', 'Teste animal ');
GO

INSERT INTO Consulta (AnimalID, VeterinarioID, DataConsulta, Motivo)
VALUES (1, 1, '2026-11-20T10:00:00', 'Teste veterinário ');
GO

SELECT * FROM Consulta;
GO

-- Q5) ValorTotal da consulta somando os procedimentos inseridos
CREATE OR ALTER TRIGGER trg_ConsultaProcedimento_ValorTotal
ON ConsultaProcedimento
AFTER INSERT
AS
BEGIN
    UPDATE C
    SET C.ValorTotal = C.ValorTotal + (SELECT SUM(I.Quantidade * I.PrecoUnitario)
                                       FROM inserted AS I
                                       WHERE I.ConsultaID = C.ConsultaID)
    FROM Consulta AS C
    WHERE C.ConsultaID IN (SELECT I.ConsultaID FROM inserted AS I); 
END;
GO

BEGIN TRAN;
SELECT * FROM Consulta; 

INSERT INTO ConsultaProcedimento (ConsultaID, ProcedimentoID, Quantidade, PrecoUnitario)
VALUES (4, 'CONS', 1, 120.00),
       (4, 'VAC', 2, 85.00),
       (2, 'CURA', 1, 60.00);

SELECT * FROM Consulta;
ROLLBACK TRAN;
GO

-- Q6) Histórico de alteração do PrecoPadrao
CREATE TABLE dbo.HistoricoPrecoProcedimento (
    HistoricoID INT IDENTITY(1,1) PRIMARY KEY,
    ProcedimentoID VARCHAR(10) NOT NULL,
    PrecoAnterior DECIMAL(10,2) NOT NULL,
    PrecoNovo DECIMAL(10,2) NOT NULL,
    DataAlteracao DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE OR ALTER TRIGGER trg_Procedimento_Preco
ON Procedimento
AFTER UPDATE
AS
BEGIN
    IF UPDATE(PrecoPadrao)
    BEGIN
        INSERT INTO dbo.HistoricoPrecoProcedimento (ProcedimentoID, PrecoAnterior, PrecoNovo)
        SELECT I.ProcedimentoID, D.PrecoPadrao, I.PrecoPadrao
        FROM inserted AS I
        JOIN deleted AS D ON D.ProcedimentoID = I.ProcedimentoID
        WHERE I.PrecoPadrao <> D.PrecoPadrao;
    END
END;
GO

BEGIN TRAN;
UPDATE Procedimento SET PrecoPadrao = 30.00 WHERE ProcedimentoID = 'COLETA';
UPDATE Procedimento SET PrecoPadrao = PrecoPadrao * 1.10 WHERE ProcedimentoID IN ('VAC', 'CURA');
UPDATE Procedimento SET PrecoPadrao = 120.00 WHERE ProcedimentoID = 'CONS';
UPDATE Procedimento SET Descricao = 'Hemograma completo' WHERE ProcedimentoID = 'HEMO';

SELECT * FROM dbo.HistoricoPrecoProcedimento; 
ROLLBACK TRAN;
GO


-- Q7) DELETE em Animal vira desativação
CREATE OR ALTER TRIGGER trg_Animal_Desativar
ON Animal
INSTEAD OF DELETE
AS
BEGIN
    UPDATE A
    SET A.Ativo = 0
    FROM Animal AS A
    JOIN deleted AS D ON D.AnimalID = A.AnimalID;
END;
GO

BEGIN TRAN;
DELETE FROM Animal WHERE AnimalID = 1;
DELETE FROM Animal WHERE TutorID = 3;

SELECT * FROM Animal;
ROLLBACK TRAN;
GO


-- Q8) Integridade de domínio x referencial; declarativa x procedural
-- O QUE protege:
--   Domínio = o valor faz sentido para a coluna? Ex.: PrecoPadrao não pode ser -50
--   Referencial = o que a linha aponta existe na outra tabela? Ex.: Consulta com AnimalID 99 inexistente (FK_Consulta_Animal barra)
-- COMO é feita:
--   Declarativa = regra escrita na tabela, o banco valida sozinho. Ex.: CHECK (PrecoPadrao > 0)
--   Procedural = regra programada quando a constraint não alcança. Ex.: trg_Consulta_Ativos (Q4), Ativo está em outra tabela
GO


-- Q9) Trocar a FK por uma com ON UPDATE CASCADE
-- a) não existe ALTER de FK: remove a antiga e cria de novo com o mesmo nome
ALTER TABLE ConsultaProcedimento
DROP CONSTRAINT FK_ConsultaProcedimento_Procedimento;
GO

ALTER TABLE ConsultaProcedimento
ADD CONSTRAINT FK_ConsultaProcedimento_Procedimento FOREIGN KEY (ProcedimentoID)
    REFERENCES Procedimento (ProcedimentoID)
    ON UPDATE CASCADE; 
GO

BEGIN TRAN;
SELECT * FROM ConsultaProcedimento; 

UPDATE Procedimento
SET ProcedimentoID = 'VACINA'
WHERE ProcedimentoID = 'VAC'; 

SELECT * FROM ConsultaProcedimento; 
DELETE FROM Procedimento WHERE ProcedimentoID = 'VACINA';
ROLLBACK TRAN;
GO

-- Q10) Acertei completa

-- Q11) Relatório de consultas com os procedimentos
CREATE OR ALTER VIEW vw_RelatorioConsultas
AS
SELECT C.ConsultaID, C.DataConsulta, T.Nome AS 'NomeTutor', A.Nome AS 'NomeAnimal',
    V.Nome AS 'NomeVeterinario', C.Situacao,
    ISNULL(P.Descricao, 'Sem procedimento') AS 'NomeProcedimento',
    CP.Quantidade, CP.PrecoUnitario,
    ISNULL(CP.Quantidade * CP.PrecoUnitario, 0) AS 'SubtotalItem'
FROM Consulta AS C
JOIN Animal AS A ON A.AnimalID = C.AnimalID
JOIN Tutor AS T ON T.TutorID = A.TutorID
JOIN Veterinario AS V ON V.VeterinarioID = C.VeterinarioID
LEFT JOIN ConsultaProcedimento AS CP ON CP.ConsultaID = C.ConsultaID
LEFT JOIN Procedimento AS P ON P.ProcedimentoID = CP.ProcedimentoID;
GO

SELECT * FROM vw_RelatorioConsultas;
GO


-- Q12) Acertei completa

-- Q13) Animais e seus tutores
CREATE OR ALTER VIEW vw_AnimalOwners
AS
SELECT A.Nome AS 'AnimalName', A.Especie AS 'Species', T.Nome AS 'OwnerName'
FROM Animal AS A
LEFT JOIN Tutor AS T ON T.TutorID = A.TutorID;
GO

SELECT * FROM vw_AnimalOwners;
GO
