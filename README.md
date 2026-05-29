# Locadora de Veículos

Sistema de gerenciamento de locadora de veículos desenvolvido em **Delphi 10** com banco de dados **SQL Server**.

---

## Requisitos

### Ambiente de desenvolvimento
- Delphi 10 Seattle ou superior
- SQL Server 2008 R2 ou superior
- SQL Server Management Studio (SSMS)

### Bibliotecas e componentes
- FireDAC (incluso no Delphi 10)
- VCL (incluso no Delphi 10)

---

## Estrutura do Projeto

```
locadora-veiculos/
│
├── Delphi/
│   ├── DCU/          # Arquivos compilados (gerados automaticamente)
│   ├── DPR/          # Arquivo de projeto Delphi
│   ├── EXE/          # Executável gerado (gerado automaticamente)
│   └── PAS/          # Código-fonte
│       ├── Locadora.Model.Veiculo.pas
│       ├── Locadora.Model.Carro.pas
│       ├── Locadora.Model.Moto.pas
│       ├── Locadora.Model.Caminhao.pas
│       ├── Locadora.Model.Interfaces.pas
│       ├── Locadora.Model.Repository.pas
│       ├── Locadora.Model.Factory.pas
│       ├── Locadora.Model.Conexao.pas
│       ├── Locadora.Controller.Conexao.pas
│       ├── Locadora.View.ListagemVeiculos.pas
│       └── Locadora.View.CadastroVeiculos.pas
│
└── SQL/
    ├── 01_criar_banco.sql
    ├── 02_criar_indices.sql
    ├── 03_procedures.sql
    └── 04_dados_iniciais.sql
```

---

## Configuração do Banco de Dados

### 1. Crie o banco e as tabelas

Abra o **SSMS**, conecte-se à sua instância do SQL Server e execute os scripts na ordem abaixo:

```sql
-- 1. Cria o banco de dados e as tabelas
SQL/01_criar_banco.sql

-- 2. Cria os índices de performance
SQL/02_criar_indices.sql

-- 3. Cria as stored procedures
SQL/03_procedures.sql

-- 4. Popula com dados iniciais (opcional)
SQL/04_dados_iniciais.sql
```

### 2. Crie o login de acesso (opcional)

Caso queira usar autenticação SQL em vez de autenticação Windows, execute:

```sql
USE master;
GO

CREATE LOGIN locadora_user
    WITH PASSWORD    = 'SuaSenha@123',
         CHECK_POLICY = ON;
GO

USE Locadora;
GO

CREATE USER locadora_user FOR LOGIN locadora_user;
GO

ALTER ROLE db_datareader ADD MEMBER locadora_user;
ALTER ROLE db_datawriter ADD MEMBER locadora_user;
GO
```

---

## Configuração da Conexão no Delphi

Abra o arquivo `Locadora.Model.Conexao.pas` e ajuste os parâmetros de conexão do `TFDConnection` conforme sua instância:

| Parâmetro | Descrição | Exemplo |
|---|---|---|
| `Server` | Nome ou IP do servidor SQL Server | `localhost\SQLEXPRESS` |
| `Database` | Nome do banco de dados | `Locadora` |
| `User_Name` | Usuário (se autenticação SQL) | `locadora_user` |
| `Password` | Senha (se autenticação SQL) | `SuaSenhaForte@123` |
| `OSAuthent` | Autenticação Windows | `True` ou `False` |

---

## Compilação

### Pelo Delphi IDE

1. Abra o Delphi 10
2. Vá em **File → Open → Project**
3. Navegue até `Delphi/DPR/` e abra `Locadora.dpr`
4. Confirme que os caminhos das units estão configurados:
   - Vá em **Project → Options → Delphi Compiler → Search Path**
   - Adicione o caminho `../PAS` se necessário
5. Compile com **Shift + F9** ou pelo menu **Project → Build LocadoraVeiculos**
6. O executável será gerado em `Delphi/EXE/LocadoraVeiculos.exe`

### Pela linha de comando (MSBuild)

```bash
# Navegue até a pasta do projeto
cd Delphi/DPR

# Compile com MSBuild (ajuste o caminho do MSBuild conforme sua instalação)
"C:\Program Files (x86)\Embarcadero\Studio\17.0\bin\MSBuild.exe" ^
    LocadoraVeiculos.dproj ^
    /t:Build ^
    /p:Config=Release ^
    /p:Platform=Win32
```

---

## Execução

1. Certifique-se de que o SQL Server está em execução
2. Confirme que o banco de dados foi criado conforme a seção anterior
3. Execute `Delphi/EXE/Locadora.exe`

> **Atenção:** verifique se os parâmetros de conexão foram configurados corretamente antes de executar.

---

## Arquitetura

O projeto segue o padrão **MVC (Model-View-Controller)**:

```
┌─────────────────────────────────────────────────────┐
│                        VIEW                         │
│  Locadora.View.ListagemVeiculos                     │
│  Locadora.View.CadastroVeiculos                     │
└───────────────────────┬─────────────────────────────┘
                        │
┌───────────────────────▼─────────────────────────────┐
│                    CONTROLLER                        │
│  Locadora.Controller.Conexao                        │
└───────────────────────┬─────────────────────────────┘
                        │
┌───────────────────────▼─────────────────────────────┐
│                      MODEL                           │
│  Locadora.Model.Veiculo    (classe base)            │
│  Locadora.Model.Carro      (subclasse)              │
│  Locadora.Model.Moto       (subclasse)              │
│  Locadora.Model.Caminhao   (subclasse)              │
│  Locadora.Model.Factory    (criação de objetos)     │
│  Locadora.Model.Repository (acesso ao banco)        │
│  Locadora.Model.Interfaces (contratos)              │
│  Locadora.Model.Conexao    (DataModule/FireDAC)     │
└─────────────────────────────────────────────────────┘
```

---

## Verificação de Vazamento de Memória

O projeto está configurado para reportar vazamentos de memória ao fechar a aplicação em modo **Debug**. Para ativar, certifique-se de que a seguinte linha está no arquivo `Locadora.dpr`:

```delphi
ReportMemoryLeaksOnShutdown := True;
```

> Esta verificação só funciona em modo **Debug**. Em modo **Release** não exibe relatório.

---

## Problemas Comuns

**Erro de conexão com o banco:**
- Verifique se o serviço SQL Server está ativo em `services.msc`
- Confirme o nome da instância (ex: `localhost\SQLEXPRESS`)
- Verifique se a porta 1433 não está bloqueada pelo firewall

**Erro `Field not found` ao abrir a listagem:**
- Confirme que todos os scripts SQL foram executados na ordem correta
- Verifique se o banco `Locadora` foi selecionado antes de executar os scripts

**Erro de compilação `Unit not found`:**
- Vá em **Project → Options → Delphi Compiler → Search Path**
- Adicione o caminho completo da pasta `Delphi/PAS`

---

## Contribuindo

1. Faça um fork do repositório
2. Crie uma branch para sua feature: `git checkout -b feat/nova-funcionalidade`
3. Faça o commit das alterações: `git commit -m "feat: descrição da funcionalidade"`
4. Envie para o repositório remoto: `git push origin feat/nova-funcionalidade`
5. Abra um **Pull Request**

---

## Licença

Este projeto está sob a licença MIT. Consulte o arquivo `LICENSE` para mais detalhes.
