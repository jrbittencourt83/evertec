unit Locadora.Model.Interfaces;

interface

uses
  System.Generics.Collections,
  Locadora.Model.Veiculo;

type
  IVeiculo = interface
    ['{8F4E40AF-C447-4948-BE67-E682229553C0}']
    procedure Salvar(AVeiculo: TVeiculo);
    procedure Excluir(const AId: Integer);
    function Listar(const ATipo: string = ''): TList<TVeiculo>;
    function ObterPorId(const AId: Integer): TVeiculo;
  end;

implementation

end.
