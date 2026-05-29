unit Locadora.Model.Caminhao;

interface

uses
  Locadora.Model.Veiculo;

type
  TCaminhao = class(TVeiculo)
  private
    FCargaMaxima: Double;
  public
    constructor Create; override;
    function CalcularSeguro: Currency; override;

    property CargaMaxima: Double read FCargaMaxima write FCargaMaxima;
  end;

implementation

constructor TCaminhao.Create;
begin
  inherited Create;
  FCargaMaxima := 0.0;
end;

function TCaminhao.CalcularSeguro: Currency;
begin
  Result := (ValorDiaria * 30) * 0.10;
end;

end.
