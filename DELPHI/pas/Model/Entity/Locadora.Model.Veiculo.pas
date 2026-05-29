unit Locadora.Model.Veiculo;

interface

uses
  System.SysUtils,
  System.RegularExpressions;

type
  TVeiculo = class
  private
    FId         : Integer;
    FPlaca      : string;
    FMarca      : string;
    FModelo     : string;
    FAno        : Integer;
    FValorDiaria: Currency;
  public
    constructor Create; virtual;
    function CalcularSeguro: Currency; virtual; abstract;
    function ValidarPlaca: Boolean;

    property Id         : Integer  read FId          write FId;
    property Placa      : string   read FPlaca        write FPlaca;
    property Marca      : string   read FMarca        write FMarca;
    property Modelo     : string   read FModelo       write FModelo;
    property Ano        : Integer  read FAno          write FAno;
    property ValorDiaria: Currency read FValorDiaria  write FValorDiaria;
  end;

implementation

constructor TVeiculo.Create;
begin
  inherited Create;
  FId          := 0;
  FPlaca       := '';
  FMarca       := '';
  FModelo      := '';
  FAno         := 0;
  FValorDiaria := 0;
end;

function TVeiculo.ValidarPlaca: Boolean;
var
  LPlacaLimpa: string;
begin
  LPlacaLimpa := StringReplace(Trim(FPlaca), '-', '', [rfReplaceAll]).ToUpper;

  if TRegEx.IsMatch(LPlacaLimpa, '^[A-Z]{3}[0-9]{4}$') then
    Exit(True);

  if TRegEx.IsMatch(LPlacaLimpa, '^[A-Z]{3}[0-9][A-Z][0-9]{2}$') then
    Exit(True);

  Result := False;
end;

end.
