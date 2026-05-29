unit Locadora.Model.Conexao;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IniFiles,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Option,
  FireDAC.Stan.Error,
  FireDAC.UI.Intf,
  FireDAC.Phys.Intf,
  FireDAC.Stan.Def,
  FireDAC.Stan.Pool,
  FireDAC.Stan.Async,
  FireDAC.Phys,
  FireDAC.Phys.MSSQL,
  FireDAC.Phys.MSSQLDef,
  FireDAC.VCLUI.Wait,
  FireDAC.Comp.UI,
  Data.DB,
  FireDAC.Comp.Client,
  FireDAC.DApt,
  FireDAC.Phys.ODBCBase;

type
  TdmVeiculo = class(TDataModule)
    FDConnection: TFDConnection;
    FDPhysMSSQLDriverLink: TFDPhysMSSQLDriverLink;
    FDGUIxWaitCursor: TFDGUIxWaitCursor;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    procedure CarregarConfiguracao;
  public
  end;

var
  dmVeiculo: TdmVeiculo;

implementation

{$R *.dfm}

procedure TdmVeiculo.DataModuleCreate(Sender: TObject);
begin
  CarregarConfiguracao;
  try
    FDConnection.Connected := True;
  except
    on E: Exception do
      raise Exception.Create('Erro ao conectar ao banco de dados SQL Server: ' + E.Message);
  end;
end;

procedure TdmVeiculo.DataModuleDestroy(Sender: TObject);
begin
  FDConnection.Connected := False;
end;

procedure TdmVeiculo.CarregarConfiguracao;
var
  LIni: TIniFile;
  LPath: string;
begin
  LPath := ExtractFilePath(ParamStr(0)) + 'Locadora.ini';
  LIni := TIniFile.Create(LPath);
  try
    FDConnection.Params.Clear;
    FDConnection.Params.Values['DriverID'] := LIni.ReadString('CONEXAO', 'DriverID', 'MSSQL');
    FDConnection.Params.Values['Server'] := LIni.ReadString('CONEXAO', 'Server', 'localhost');
    FDConnection.Params.Values['Database'] := LIni.ReadString('CONEXAO', 'Database', 'LocadoraDB');
    
    if LIni.ReadBool('CONEXAO', 'WindowsAuth', True) then
    begin
      FDConnection.Params.Values['OSAuthent'] := 'Yes';
    end
    else
    begin
      FDConnection.Params.Values['User_Name'] := LIni.ReadString('CONEXAO', 'User', 'sa');
      FDConnection.Params.Values['Password'] := LIni.ReadString('CONEXAO', 'Password', '');
    end;

    if not FileExists(LPath) then
    begin
      LIni.WriteString('CONEXAO', 'DriverID', 'MSSQL');
      LIni.WriteString('CONEXAO', 'Server', 'localhost');
      LIni.WriteString('CONEXAO', 'Database', 'Locadora');
      LIni.WriteBool('CONEXAO', 'WindowsAuth', True);
      LIni.WriteString('CONEXAO', 'User', 'sa');
      LIni.WriteString('CONEXAO', 'Password', 'nbsnet2012');
    end;
  finally
    LIni.Free;
  end;
end;

end.
