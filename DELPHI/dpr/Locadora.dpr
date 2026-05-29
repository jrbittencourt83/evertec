program Locadora;

uses
  Vcl.Forms,
  Locadora.View.ListagemVeiculos in '..\pas\View\Locadora.View.ListagemVeiculos.pas' {frmListagemVeiculos},
  Locadora.View.CadastroVeiculos in '..\pas\View\Locadora.View.CadastroVeiculos.pas' {frmCadastroVeiculos},
  Locadora.Model.Veiculo in '..\pas\Model\Entity\Locadora.Model.Veiculo.pas',
  Locadora.Model.Interfaces in '..\pas\Model\Locadora.Model.Interfaces.pas',
  Locadora.Model.Factory in '..\pas\Model\Entity\Locadora.Model.Factory.pas',
  Locadora.Model.Repository in '..\pas\Model\Entity\Locadora.Model.Repository.pas',
  Locadora.Controller.Conexao in '..\pas\Controller\Locadora.Controller.Conexao.pas',
  Locadora.Model.Conexao in '..\pas\Model\Conexao\Locadora.Model.Conexao.pas' {dmVeiculo: TDataModule},
  Locadora.Model.Carro in '..\pas\Model\Entity\Locadora.Model.Carro.pas',
  Locadora.Model.Moto in '..\pas\Model\Entity\Locadora.Model.Moto.pas',
  Locadora.Model.Caminhao in '..\pas\Model\Entity\Locadora.Model.Caminhao.pas';

{$R *.res}

begin
  ReportMemoryLeaksOnShutdown := True;
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TdmVeiculo, dmVeiculo);
  Application.CreateForm(TfrmListagemVeiculos, frmListagemVeiculos);
  Application.Run;
end.


