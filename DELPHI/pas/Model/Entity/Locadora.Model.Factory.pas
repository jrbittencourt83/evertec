unit Locadora.Model.Factory;

interface

uses
  System.SysUtils,
  Locadora.Model.Veiculo,
  Locadora.Model.Carro,
  Locadora.Model.Moto,
  Locadora.Model.Caminhao;

type
  TVeiculoFactory = class
  public
    class function CriarVeiculo(const ATipo: string): TVeiculo;
  end;

implementation

{ TVeiculoFactory }

class function TVeiculoFactory.CriarVeiculo(const ATipo: string): TVeiculo;
begin
  if SameText(ATipo, 'Carro') or SameText(ATipo, 'C') then
    Result := TCarro.Create
  else if SameText(ATipo, 'Moto') or SameText(ATipo, 'M') then
    Result := TMoto.Create
  else if SameText(ATipo, 'Caminhao') or SameText(ATipo, 'Caminhão') or SameText(ATipo, 'T') then
    Result := TCaminhao.Create
  else
    raise Exception.CreateFmt('Tipo de veículo inválido ou desconhecido: "%s"', [ATipo]);
end;

end.
