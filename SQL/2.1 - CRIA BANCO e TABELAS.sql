IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'Locadora')
BEGIN
    CREATE DATABASE Locadora;
END
GO

USE Locadora;
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE name = 'Veiculos')
BEGIN
    CREATE TABLE [dbo].[Veiculos] (
        [ID_VEICULO]       INT IDENTITY(1,1) NOT NULL,
        [PLACA]            VARCHAR(7)        NOT NULL,
        [MARCA]            VARCHAR(50)       NOT NULL,
        [MODELO]           VARCHAR(50)       NOT NULL,
        [NO_ANO]           INT               NOT NULL,
        [VL_DIARIA]        DECIMAL(10, 2)    NOT NULL,
        [TIPO_VEICULO]     CHAR(1)           NOT NULL,
        [NO_PORTAS]        INT               NULL,        
        [NO_CILINDRADAS]   INT               NULL,
        [VL_CARGA_MAXIMA]  DECIMAL(10, 2)    NULL,        
        [DT_CADASTRO]      DATETIME          DEFAULT GETDATE() NOT NULL,
        [SN_ATIVO]         CHAR(1)           DEFAULT 'S' NOT NULL,
        
        CONSTRAINT [PK_Veiculos] PRIMARY KEY CLUSTERED ([ID_VEICULO] ASC),
        CONSTRAINT [UQ_Veiculos_Placa] UNIQUE NONCLUSTERED ([PLACA] ASC),
        CONSTRAINT [CK_Veiculos_Tipo] CHECK ([TIPO_VEICULO] IN ('C', 'M', 'T')),
        CONSTRAINT [CK_Veiculos_Portas] CHECK ([NO_PORTAS] IN (2, 4) OR [NO_PORTAS] IS NULL),
        CONSTRAINT [CK_Veiculos_Ativo] CHECK ([SN_ATIVO] IN ('S', 'N'))
    );
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE name = 'Locacoes')
BEGIN
    CREATE TABLE [dbo].[Locacoes] (
        [ID_LOCACAO]             INT IDENTITY(1,1) NOT NULL,
        [ID_VEICULO]             INT               NOT NULL,
        [CLIENTE_NOME]           VARCHAR(100)      NOT NULL,
        [CLIENTE_CPF]            VARCHAR(11)       NOT NULL,
        [DT_RETIRADA]            DATETIME          NOT NULL,
        [DT_DEVOLUCAO_PREVISTA]  DATETIME          NOT NULL,
        [DT_DEVOLUCAO_REAL]      DATETIME          NULL,
        [VL_TOTAL]               DECIMAL(10, 2)    NOT NULL,
        [STATUS]                 CHAR(1)           NOT NULL, 
        
        CONSTRAINT [PK_Locacoes] PRIMARY KEY CLUSTERED ([ID_LOCACAO] ASC),
        CONSTRAINT [FK_Locacoes_Veiculos] FOREIGN KEY ([ID_VEICULO]) REFERENCES [dbo].[Veiculos] ([ID_VEICULO]),
        CONSTRAINT [CK_Locacoes_Status] CHECK ([STATUS] IN ('A', 'F', 'C'))
    );
END
GO
