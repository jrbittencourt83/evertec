unit Locadora.Controller.Conexao;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Locadora.Model.Veiculo,
  Locadora.Model.Interfaces,
  Locadora.Model.Repository,
  Locadora.Model.Conexao;

type
  TVeiculoController = class
  private
    FRepository: IVeiculo;
  public
    constructor Create;
    destructor Destroy; override;

    function Salvar(AVeiculo: TVeiculo): Boolean;
    function Excluir(const AId: Integer): Boolean;
    function Listar(const ATipo: string = ''): TList<TVeiculo>;
    function ObterPorId(const AId: Integer): TVeiculo;
  end;

implementation

{ TVeiculoController }

constructor TVeiculoController.Create;
begin
  inherited Create;
  if not Assigned(dmVeiculo) then
    raise Exception.Create('DataModule de veículos não foi carregado.');
    
  FRepository := TVeiculoRepository.Create(dmVeiculo.FDConnection);
end;

destructor TVeiculoController.Destroy;
begin
  inherited Destroy;
end;

function TVeiculoController.Salvar(AVeiculo: TVeiculo): Boolean;
begin
  Result := False;
  if not Assigned(AVeiculo) then
    Exit;

  try
    FRepository.Salvar(AVeiculo);
    Result := True;
  except
    on E: Exception do
      raise Exception.CreateFmt('Erro ao salvar o veículo: %s', [E.Message]);
  end;
end;

function TVeiculoController.Excluir(const AId: Integer): Boolean;
begin
  Result := False;
  try
    FRepository.Excluir(AId);
    Result := True;
  except
    on E: Exception do
      raise Exception.CreateFmt('Erro ao excluir o veículo com ID %d: %s', [AId, E.Message]);
  end;
end;

function TVeiculoController.Listar(const ATipo: string = ''): TList<TVeiculo>;
begin
  try
    Result := FRepository.Listar(ATipo);
  except
    on E: Exception do
      raise Exception.CreateFmt('Erro ao listar os veículos: %s', [E.Message]);
  end;
end;

function TVeiculoController.ObterPorId(const AId: Integer): TVeiculo;
begin
  try
    Result := FRepository.ObterPorId(AId);
  except
    on E: Exception do
      raise Exception.CreateFmt('Erro ao obter veículo com ID %d: %s', [AId, E.Message]);
  end;
end;

end.
