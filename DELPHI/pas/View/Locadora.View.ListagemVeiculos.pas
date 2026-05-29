unit Locadora.View.ListagemVeiculos;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  System.Generics.Collections,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.Grids,
  Vcl.DBGrids,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Data.DB,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Option,
  FireDAC.Stan.Param,
  FireDAC.Stan.Error,
  FireDAC.Comp.Client,
  FireDAC.DApt,
  Locadora.Model.Veiculo,
  Locadora.Model.Carro,
  Locadora.Model.Moto,
  Locadora.Model.Caminhao,
  Locadora.Model.Factory,
  Locadora.Controller.Conexao,
  Locadora.Model.Conexao,
  Locadora.View.CadastroVeiculos,
  FireDAC.DatS,
  FireDAC.Phys.Intf,
  FireDAC.DApt.Intf,
  FireDAC.Stan.Async,
  FireDAC.Comp.DataSet,
  System.ImageList,
  Vcl.ImgList;

type
  TfrmListagemVeiculos = class(TForm)
    pnlHeader  : TPanel;
    lblTitle   : TLabel;
    pnlFilter  : TPanel;
    lblFiltroTipo: TLabel;
    cboFiltroTipo: TComboBox;
    pnlFooter  : TPanel;
    btnNovo    : TButton;
    btnEditar  : TButton;
    btnExcluir : TButton;
    btnFechar  : TButton;
    dbgVeiculos: TDBGrid;
    qryVeiculos: TFDQuery;
    dsVeiculos : TDataSource;
    ImageList1: TImageList;

    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure cboFiltroTipoChange(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure dbgVeiculosDblClick(Sender: TObject);
  private
    FController: TVeiculoController;
    procedure AtualizarGrid;
    procedure qryVeiculosCalcFields(DataSet: TDataSet);
    procedure AddCampoBCD(const ANome: string; ATamanho: Integer = 2);
  end;

var
  frmListagemVeiculos: TfrmListagemVeiculos;

implementation

{$R *.dfm}

procedure TfrmListagemVeiculos.FormCreate(Sender: TObject);

  procedure AddIntField(const ANome: string);
  var F: TIntegerField;
  begin
    F := TIntegerField.Create(qryVeiculos);
    F.FieldName := ANome;
    F.FieldKind := fkData;
    F.DataSet   := qryVeiculos;
  end;

  procedure AddStrField(const ANome: string; ATamanho: Integer);
  var F: TStringField;
  begin
    F := TStringField.Create(qryVeiculos);
    F.FieldName := ANome;
    F.FieldKind := fkData;
    F.Size      := ATamanho;
    F.DataSet   := qryVeiculos;
  end;

  procedure AddCalcStrField(const ANome: string; ATamanho: Integer);
  var F: TStringField;
  begin
    F := TStringField.Create(qryVeiculos);
    F.FieldName := ANome;
    F.FieldKind := fkCalculated;
    F.Size      := ATamanho;
    F.DataSet   := qryVeiculos;
  end;

  procedure AddCalcFloatField(const ANome: string);
  var F: TFloatField;
  begin
    F := TFloatField.Create(qryVeiculos);
    F.FieldName := ANome;
    F.FieldKind := fkCalculated;
    F.DataSet   := qryVeiculos;
    F.DisplayFormat := '#,##0.00';
  end;

begin
  FController := TVeiculoController.Create;
  qryVeiculos.Connection := dmVeiculo.FDConnection;

  AddIntField('ID_VEICULO');
  AddStrField('TIPO_VEICULO', 1);
  AddStrField('PLACA', 8);
  AddStrField('MARCA', 50);
  AddStrField('MODELO', 50);
  AddIntField('NO_ANO');
  AddCampoBCD('VL_DIARIA', 2);
  AddIntField('NO_PORTAS');
  AddIntField('NO_CILINDRADAS');
  AddCampoBCD('VL_CARGA_MAXIMA', 2);

  AddCalcStrField('TipoDescricao', 10);
  AddCalcStrField('Descricao', 200);
  AddCalcFloatField('ValorSeguro');

  qryVeiculos.OnCalcFields := qryVeiculosCalcFields;
end;

procedure TfrmListagemVeiculos.FormDestroy(Sender: TObject);
begin
  FController.Free;
end;

procedure TfrmListagemVeiculos.qryVeiculosCalcFields(DataSet: TDataSet);
var
  LVeiculo: TVeiculo;
  LTipoDesc: string;
begin
  LVeiculo := TVeiculoFactory.CriarVeiculo(
                DataSet.FieldByName('TIPO_VEICULO').AsString);
  try
    LVeiculo.Placa       := DataSet.FieldByName('PLACA').AsString;
    LVeiculo.Marca       := DataSet.FieldByName('MARCA').AsString;
    LVeiculo.Modelo      := DataSet.FieldByName('MODELO').AsString;
    LVeiculo.Ano         := DataSet.FieldByName('NO_ANO').AsInteger;
    LVeiculo.ValorDiaria := DataSet.FieldByName('VL_DIARIA').AsCurrency;

    if LVeiculo is TCarro then
    begin
      TCarro(LVeiculo).QtdPortas := DataSet.FieldByName('NO_PORTAS').AsInteger;
      LTipoDesc := 'Carro';
    end
    else if LVeiculo is TMoto then
    begin
      TMoto(LVeiculo).Cilindradas := DataSet.FieldByName('NO_CILINDRADAS').AsInteger;
      LTipoDesc := 'Moto';
    end
    else if LVeiculo is TCaminhao then
    begin
      TCaminhao(LVeiculo).CargaMaxima := DataSet.FieldByName('VL_CARGA_MAXIMA').AsFloat;
      LTipoDesc := 'Caminhão';
    end;

    DataSet.FieldByName('ValorSeguro').AsFloat  := LVeiculo.CalcularSeguro;
    DataSet.FieldByName('TipoDescricao').AsString := LTipoDesc;
  finally
    LVeiculo.Free;
  end;
end;

procedure TfrmListagemVeiculos.AddCampoBCD(const ANome: string; ATamanho: Integer = 2);
var F: TBCDField;
begin
  F := TBCDField.Create(qryVeiculos);
  F.FieldName := ANome;
  F.FieldKind := fkData;
  F.Size      := ATamanho;
  F.DisplayFormat := '#,##0.00';
  F.DataSet   := qryVeiculos;
end;
procedure TfrmListagemVeiculos.AtualizarGrid;
var
  LTipoFiltro: string;
  LSQL       : string;
begin
  qryVeiculos.Close;

  LTipoFiltro := '';
  case cboFiltroTipo.ItemIndex of
    1: LTipoFiltro := 'C';
    2: LTipoFiltro := 'M';
    3: LTipoFiltro := 'T';
  end;

  LSQL :=
    'SELECT ID_VEICULO, TIPO_VEICULO, PLACA, MARCA, MODELO, ' +
    'NO_ANO, VL_DIARIA, NO_PORTAS, NO_CILINDRADAS, VL_CARGA_MAXIMA ' +
    'FROM Veiculos ' +
    'WHERE SN_ATIVO = ''S'' ';

  if LTipoFiltro <> '' then
    LSQL := LSQL + 'AND TIPO_VEICULO = :TIPO_VEICULO ';

  LSQL := LSQL + 'ORDER BY ID_VEICULO';

  qryVeiculos.SQL.Text := LSQL;

  if LTipoFiltro <> '' then
    qryVeiculos.ParamByName('TIPO_VEICULO').AsString := LTipoFiltro;

  try
    qryVeiculos.Open;
  except
    on E: Exception do
      ShowMessage('Erro ao carregar veículos: ' + E.Message);
  end;
end;

procedure TfrmListagemVeiculos.FormShow(Sender: TObject);
begin
  cboFiltroTipo.ItemIndex := 0;
  AtualizarGrid;
end;

procedure TfrmListagemVeiculos.cboFiltroTipoChange(Sender: TObject);
begin
  AtualizarGrid;
end;

procedure TfrmListagemVeiculos.btnNovoClick(Sender: TObject);
var
  LFrm: TfrmCadastroVeiculos;
begin
  LFrm := TfrmCadastroVeiculos.Create(Self);
  try
    if LFrm.ShowModal = mrOk then
      AtualizarGrid;
  finally
    LFrm.Free;
  end;
end;

procedure TfrmListagemVeiculos.btnEditarClick(Sender: TObject);
var
  LFrm: TfrmCadastroVeiculos;
  LId : Integer;
begin
  if (qryVeiculos.RecordCount = 0) or qryVeiculos.IsEmpty then
  begin
    ShowMessage('Selecione um veículo para editar.');
    Exit;
  end;

  LId := qryVeiculos.FieldByName('ID_VEICULO').AsInteger;
  if LId <= 0 then
  begin
    ShowMessage('Registro inválido. Clique sobre um veículo na lista.');
    Exit;
  end;

  LFrm := TfrmCadastroVeiculos.Create(Self);
  try
    LFrm.CarregarVeiculo(LId);
    if LFrm.ShowModal = mrOk then
      AtualizarGrid;
  finally
    LFrm.Free;
  end;
end;

procedure TfrmListagemVeiculos.btnExcluirClick(Sender: TObject);
var
  LId: Integer;
begin
  if (qryVeiculos.RecordCount = 0) or qryVeiculos.IsEmpty then
  begin
    ShowMessage('Selecione um veículo para excluir.');
    Exit;
  end;

  LId := qryVeiculos.FieldByName('ID_VEICULO').AsInteger;
  if LId <= 0 then
  begin
    ShowMessage('Registro inválido. Clique sobre um veículo na lista.');
    Exit;
  end;

  if MessageDlg('Deseja realmente excluir o veículo selecionado?',
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      if FController.Excluir(LId) then
      begin
        ShowMessage('Veículo excluído com sucesso!');
        AtualizarGrid;
      end;
    except
      on E: Exception do
        ShowMessage(E.Message);
    end;
  end;
end;

procedure TfrmListagemVeiculos.btnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmListagemVeiculos.dbgVeiculosDblClick(Sender: TObject);
begin
  btnEditarClick(Sender);
end;

end.
