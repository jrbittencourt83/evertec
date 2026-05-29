unit Locadora.Model.Repository;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  System.Variants,
  Data.DB,
  FireDAC.Comp.Client,
  Locadora.Model.Veiculo,
  Locadora.Model.Carro,
  Locadora.Model.Moto,
  Locadora.Model.Caminhao,
  Locadora.Model.Interfaces,
  Locadora.Model.Factory;

type
  TVeiculoRepository = class(TInterfacedObject, IVeiculo)
  private
    FConnection: TFDConnection;
  public
    constructor Create(AConnection: TFDConnection);
    
    procedure Salvar(AVeiculo: TVeiculo);
    procedure Excluir(const AId: Integer);
    function Listar(const ATipo: string = ''): TList<TVeiculo>;
    function ObterPorId(const AId: Integer): TVeiculo;
  end;

implementation

{ TVeiculoRepository }

constructor TVeiculoRepository.Create(AConnection: TFDConnection);
begin
  inherited Create;
  if not Assigned(AConnection) then
    raise Exception.Create('Conexão com o banco de dados não foi informada.');
  FConnection := AConnection;
end;

procedure TVeiculoRepository.Salvar(AVeiculo: TVeiculo);
var
  LQuery: TFDQuery;
  LSQL: string;
  LPlacaLimpa: string;
begin
  if not Assigned(AVeiculo) then
    raise Exception.Create('Não é possível salvar um veículo nulo.');

  if not AVeiculo.ValidarPlaca then
    raise Exception.CreateFmt('A placa "%s" é inválida para os padrões Brasileiro ou Mercosul.', [AVeiculo.Placa]);

  if AVeiculo.ValorDiaria <= 0 then
    raise Exception.Create('O valor da diária deve ser maior que zero.');

  if AVeiculo.Ano <= 1900 then
    raise Exception.Create('Ano de veículo inválido.');

  LPlacaLimpa := StringReplace(Trim(AVeiculo.Placa), '-', '', [rfReplaceAll]).ToUpper;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConnection;

    if AVeiculo.Id = 0 then
    begin
      LSQL := ' INSERT INTO Veiculos (TIPO_VEICULO, PLACA, MARCA, MODELO, NO_ANO, VL_DIARIA, NO_PORTAS, NO_CILINDRADAS, VL_CARGA_MAXIMA, SN_ATIVO) ' +
              ' VALUES (:TIPO_VEICULO, :PLACA, :MARCA, :MODELO, :NO_ANO, :VL_DIARIA, :NO_PORTAS, :NO_CILINDRADAS, :VL_CARGA_MAXIMA, ''S''); ';
      LQuery.SQL.Text := LSQL;
    end
    else
    begin
      LSQL := ' UPDATE Veiculos SET ' +
              ' TIPO_VEICULO = :TIPO_VEICULO, ' +
              ' PLACA = :PLACA, ' +
              ' MARCA = :MARCA, ' +
              ' MODELO = :MODELO, ' +
              ' NO_ANO = :NO_ANO, ' +
              ' VL_DIARIA = :VL_DIARIA, ' +
              ' NO_PORTAS = :NO_PORTAS, ' +
              ' NO_CILINDRADAS = :NO_CILINDRADAS, ' +
              ' VL_CARGA_MAXIMA = :VL_CARGA_MAXIMA ' +
              ' WHERE ID_VEICULO = :ID_VEICULO;';
      LQuery.SQL.Text := LSQL;
      LQuery.ParamByName('ID_VEICULO').AsInteger := AVeiculo.Id;
    end;

     LQuery.ParamByName('PLACA').AsString := LPlacaLimpa;
    LQuery.ParamByName('MARCA').AsString := AVeiculo.Marca;
    LQuery.ParamByName('MODELO').AsString := AVeiculo.Modelo;
    LQuery.ParamByName('NO_ANO').AsInteger := AVeiculo.Ano;
    LQuery.ParamByName('VL_DIARIA').AsCurrency := AVeiculo.ValorDiaria;

    if AVeiculo is TCarro then
    begin
      LQuery.ParamByName('TIPO_VEICULO').AsString := 'C';
      LQuery.ParamByName('NO_PORTAS').AsInteger := TCarro(AVeiculo).QtdPortas;
      LQuery.ParamByName('NO_CILINDRADAS').DataType := ftInteger;
      LQuery.ParamByName('NO_CILINDRADAS').Clear;
      LQuery.ParamByName('VL_CARGA_MAXIMA').DataType := ftFloat;
      LQuery.ParamByName('VL_CARGA_MAXIMA').Clear;
    end
    else if AVeiculo is TMoto then
    begin
      LQuery.ParamByName('TIPO_VEICULO').AsString := 'M';
      LQuery.ParamByName('NO_CILINDRADAS').AsInteger := TMoto(AVeiculo).Cilindradas;
      LQuery.ParamByName('NO_PORTAS').DataType := ftInteger;
      LQuery.ParamByName('NO_PORTAS').Clear;
      LQuery.ParamByName('VL_CARGA_MAXIMA').DataType := ftFloat;
      LQuery.ParamByName('VL_CARGA_MAXIMA').Clear;
    end
    else if AVeiculo is TCaminhao then
    begin
      LQuery.ParamByName('TIPO_VEICULO').AsString := 'T';
      LQuery.ParamByName('VL_CARGA_MAXIMA').AsFloat := TCaminhao(AVeiculo).CargaMaxima;
      LQuery.ParamByName('NO_PORTAS').DataType := ftInteger;
      LQuery.ParamByName('NO_PORTAS').Clear;
      LQuery.ParamByName('NO_CILINDRADAS').DataType := ftInteger;
      LQuery.ParamByName('NO_CILINDRADAS').Clear;
    end;

    if AVeiculo.Id = 0 then
    begin
      LQuery.ExecSQL;
      if not LQuery.IsEmpty then
        AVeiculo.Id := LQuery.FieldByName('NovoId').AsInteger;
    end
    else
    begin
      LQuery.ExecSQL;
    end;
  finally
    LQuery.Free;
  end;
end;

procedure TVeiculoRepository.Excluir(const AId: Integer);
var
  LQuery: TFDQuery;
begin
  if AId <= 0 then
    raise Exception.Create('ID de exclusão inválido.');

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConnection;
    LQuery.SQL.Text := 'UPDATE Veiculos SET SN_ATIVO = ''N'' WHERE ID_VEICULO = :ID_VEICULO';
    LQuery.ParamByName('ID_VEICULO').AsInteger := AId;
    LQuery.ExecSQL;
  finally
    LQuery.Free;
  end;
end;

function TVeiculoRepository.Listar(const ATipo: string = ''): TList<TVeiculo>;
var
  LQuery: TFDQuery;
  LList: TList<TVeiculo>;
  LVeiculo: TVeiculo;
  LFilterType: string;
begin
  LList := TList<TVeiculo>.Create;
  try
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConnection;
      LFilterType := Trim(ATipo);

      if SameText(LFilterType, 'Carro') then
        LFilterType := 'C'
      else if SameText(LFilterType, 'Moto') then
        LFilterType := 'M'
      else if SameText(LFilterType, 'Caminhao') or SameText(LFilterType, 'Caminhão') then
        LFilterType := 'T';

      if LFilterType <> '' then
      begin
        LQuery.SQL.Text := 'SELECT * FROM Veiculos WHERE TIPO_VEICULO = :TIPO_VEICULO AND SN_ATIVO = ''S'' ORDER BY MARCA, MODELO';
        LQuery.ParamByName('TIPO_VEICULO').AsString := LFilterType;
      end
      else
        LQuery.SQL.Text := 'SELECT * FROM Veiculos WHERE SN_ATIVO = ''S'' ORDER BY MARCA, MODELO';

      LQuery.Open;

      while not LQuery.Eof do
      begin
        LVeiculo := TVeiculoFactory.CriarVeiculo(LQuery.FieldByName('TIPO_VEICULO').AsString);
        try
          LVeiculo.Id          := LQuery.FieldByName('ID_VEICULO').AsInteger;
          LVeiculo.Placa       := LQuery.FieldByName('PLACA').AsString;
          LVeiculo.Marca       := LQuery.FieldByName('MARCA').AsString;
          LVeiculo.Modelo      := LQuery.FieldByName('MODELO').AsString;
          LVeiculo.Ano         := LQuery.FieldByName('NO_ANO').AsInteger;
          LVeiculo.ValorDiaria := LQuery.FieldByName('VL_DIARIA').AsCurrency;

          if LVeiculo is TCarro then
            TCarro(LVeiculo).QtdPortas      := LQuery.FieldByName('NO_PORTAS').AsInteger
          else if LVeiculo is TMoto then
            TMoto(LVeiculo).Cilindradas     := LQuery.FieldByName('NO_CILINDRADAS').AsInteger
          else if LVeiculo is TCaminhao then
            TCaminhao(LVeiculo).CargaMaxima := LQuery.FieldByName('VL_CARGA_MAXIMA').AsFloat;

          LList.Add(LVeiculo);
        except
          LVeiculo.Free;
          raise;
        end;
        LQuery.Next;
      end;
    finally
      LQuery.Free;
    end;

    Result := LList;
  except
    for LVeiculo in LList do
      LVeiculo.Free;
    LList.Free;
    raise;
  end;
end;

function TVeiculoRepository.ObterPorId(const AId: Integer): TVeiculo;
var
  LQuery: TFDQuery;
  LVeiculo: TVeiculo;
begin
  if AId <= 0 then
    Exit(nil);

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConnection;
    LQuery.SQL.Text := 'SELECT * FROM Veiculos WHERE ID_VEICULO = :ID_VEICULO AND SN_ATIVO = ''S''';
    LQuery.ParamByName('ID_VEICULO').AsInteger := AId;
    LQuery.Open;
    
    if LQuery.IsEmpty then
      Exit(nil);
      
    LVeiculo := TVeiculoFactory.CriarVeiculo(LQuery.FieldByName('TIPO_VEICULO').AsString);
    try
      LVeiculo.Id := LQuery.FieldByName('ID_VEICULO').AsInteger;
      LVeiculo.Placa := LQuery.FieldByName('PLACA').AsString;
      LVeiculo.Marca := LQuery.FieldByName('MARCA').AsString;
      LVeiculo.Modelo := LQuery.FieldByName('MODELO').AsString;
      LVeiculo.Ano := LQuery.FieldByName('NO_ANO').AsInteger;
      LVeiculo.ValorDiaria := LQuery.FieldByName('VL_DIARIA').AsCurrency;

      if LVeiculo is TCarro then
        TCarro(LVeiculo).QtdPortas := LQuery.FieldByName('NO_PORTAS').AsInteger
      else if LVeiculo is TMoto then
        TMoto(LVeiculo).Cilindradas := LQuery.FieldByName('NO_CILINDRADAS').AsInteger
      else if LVeiculo is TCaminhao then
        TCaminhao(LVeiculo).CargaMaxima := LQuery.FieldByName('VL_CARGA_MAXIMA').AsFloat;
        
      Result := LVeiculo;
    except
      on E: Exception do
      begin
        LVeiculo.Free;
        raise;
      end;
    end;
  finally
    LQuery.Free;
  end;
end;

end.
