unit Locadora.Model.Carro;

interface

uses
  Locadora.Model.Veiculo;

type
  TCarro = class(TVeiculo)
  private
    FQtdPortas: Integer;
  public
    constructor Create; override;
    function CalcularSeguro: Currency; override;

    property QtdPortas: Integer read FQtdPortas write FQtdPortas;
  end;

implementation

constructor TCarro.Create;
begin
  inherited Create;
  FQtdPortas := 4;
end;

function TCarro.CalcularSeguro: Currency;
begin
  Result := (ValorDiaria * 30) * 0.05;
end;

end.
