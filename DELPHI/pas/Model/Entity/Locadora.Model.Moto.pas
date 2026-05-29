unit Locadora.Model.Moto;

interface

uses
  Locadora.Model.Veiculo;

type
  TMoto = class(TVeiculo)
  private
    FCilindradas: Integer;
  public
    constructor Create; override;
    function CalcularSeguro: Currency; override;

    property Cilindradas: Integer read FCilindradas write FCilindradas;
  end;

implementation

constructor TMoto.Create;
begin
  inherited Create;
  FCilindradas := 125;
end;

function TMoto.CalcularSeguro: Currency;
begin
  Result := (ValorDiaria * 30) * 0.08;
end;

end.
