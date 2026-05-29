
-- INDICES DA TABELA Veiculos

-- Filtragem por tipo de veículo (Carro/Moto/Caminhão) com SN_ATIVO.
-- Índice composto: SN_ATIVO na frente pois filtra mais registros.
CREATE NONCLUSTERED INDEX [IX_Veiculos_Ativo_Tipo]
    ON [dbo].[Veiculos] ([SN_ATIVO], [TIPO_VEICULO])
    INCLUDE (PLACA, MARCA, MODELO, NO_ANO, VL_DIARIA);
GO

-- Busca por placa (consulta frequente no cadastro e validação de duplicidade).
-- Este índice cobre a busca sem precisar voltar à tabela principal.
CREATE NONCLUSTERED INDEX [IX_Veiculos_Placa]
    ON [dbo].[Veiculos] ([PLACA])
    INCLUDE (ID_VEICULO, TIPO_VEICULO, MARCA, MODELO, SN_ATIVO);
GO

-------------------------------------------------------------------------------------

-- INDICES DA TABELA Locacoes

-- Chave estrangeira para Veiculos.
-- SQL Server NÃO cria índice automático em FK, sem ele cada JOIN ou DELETE
-- em Veiculos varre a tabela Locacoes.
CREATE NONCLUSTERED INDEX [IX_Locacoes_IdVeiculo]
    ON [dbo].[Locacoes] ([ID_VEICULO])
    INCLUDE (STATUS, DT_RETIRADA, DT_DEVOLUCAO_PREVISTA, VL_TOTAL);
GO

-- Busca por CPF do cliente (histórico de locações de um cliente específico).
CREATE NONCLUSTERED INDEX [IX_Locacoes_ClienteCpf]
    ON [dbo].[Locacoes] ([CLIENTE_CPF])
    INCLUDE (ID_VEICULO, DT_RETIRADA, DT_DEVOLUCAO_PREVISTA, STATUS, VL_TOTAL);
GO

