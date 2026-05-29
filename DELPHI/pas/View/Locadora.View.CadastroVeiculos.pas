unit Locadora.View.CadastroVeiculos;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Locadora.Model.Veiculo,
  Locadora.Model.Carro,
  Locadora.Model.Moto,
  Locadora.Model.Caminhao,
  Locadora.Controller.Conexao,
  Locadora.Model.Factory,
  System.ImageList,
  Vcl.ImgList;

type
  TfrmCadastroVeiculos = class(TForm)
    pnlHeader: TPanel;
    lblTitle: TLabel;
    pnlFooter: TPanel;
    btnSalvar: TButton;
    btnExcluir: TButton;
    btnCancelar: TButton;
    pnlContent: TPanel;
    lblId: TLabel;
    edtId: TEdit;
    lblTipo: TLabel;
    cboTipo: TComboBox;
    lblPlaca: TLabel;
    edtPlaca: TEdit;
    lblMarca: TLabel;
    edtMarca: TEdit;
    lblModelo: TLabel;
    edtModelo: TEdit;
    lblAno: TLabel;
    edtAno: TEdit;
    lblValorDiaria: TLabel;
    edtValorDiaria: TEdit;

    gbCarro: TGroupBox;
    lblQtdPortas: TLabel;
    cboQtdPortas: TComboBox;
    
    gbMoto: TGroupBox;
    lblCilindradas: TLabel;
    edtCilindradas: TEdit;
    
    gbCaminhao: TGroupBox;
    lblCargaMaxima: TLabel;
    edtCargaMaxima: TEdit;
    ImageList1: TImageList;
    
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure cboTipoChange(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    FController: TVeiculoController;
    FVeiculo: TVeiculo;
    FModoEdicao: Boolean;
    procedure AjustarPaineisEspecificos;
    procedure LimparCampos;
    procedure SetModoEdicao(const AEditando: Boolean);
    procedure CarregarDadosParaCampos;
    procedure GravarCamposParaObjeto;
  public
    procedure CarregarVeiculo(const AId: Integer);
  end;

var
  frmCadastroVeiculos: TfrmCadastroVeiculos;

implementation

{$R *.dfm}

procedure TfrmCadastroVeiculos.FormCreate(Sender: TObject);
begin
  FController := TVeiculoController.Create;
  FVeiculo := nil;
  FModoEdicao := False;
end;

procedure TfrmCadastroVeiculos.FormDestroy(Sender: TObject);
begin
  FController.Free;
  if Assigned(FVeiculo) then
    FVeiculo.Free;
end;

procedure TfrmCadastroVeiculos.FormShow(Sender: TObject);
begin
  if not Assigned(FVeiculo) then
  begin
    LimparCampos;
    SetModoEdicao(True);
    edtPlaca.SetFocus;
  end;
end;

procedure TfrmCadastroVeiculos.cboTipoChange(Sender: TObject);
begin
  AjustarPaineisEspecificos;
end;

procedure TfrmCadastroVeiculos.AjustarPaineisEspecificos;
var
  LTipo: string;
begin
  gbCarro.Visible := False;
  gbMoto.Visible := False;
  gbCaminhao.Visible := False;

  LTipo := cboTipo.Text;
  if SameText(LTipo, 'Carro') then
    gbCarro.Visible := True
  else if SameText(LTipo, 'Moto') then
    gbMoto.Visible := True
  else if SameText(LTipo, 'Caminhão') or SameText(LTipo, 'Caminhao') then
    gbCaminhao.Visible := True;
end;

procedure TfrmCadastroVeiculos.LimparCampos;
begin
  edtId.Text := 'Novo';
  cboTipo.ItemIndex := 0;
  edtPlaca.Clear;
  edtMarca.Clear;
  edtModelo.Clear;
  edtAno.Clear;
  edtValorDiaria.Clear;
  cboQtdPortas.ItemIndex := 1;
  edtCilindradas.Clear;
  edtCargaMaxima.Clear;
  
  AjustarPaineisEspecificos;
end;

procedure TfrmCadastroVeiculos.SetModoEdicao(const AEditando: Boolean);
begin
  FModoEdicao := AEditando;

  cboTipo.Enabled := AEditando and (edtId.Text = 'Novo');
  edtPlaca.Enabled := AEditando;
  edtMarca.Enabled := AEditando;
  edtModelo.Enabled := AEditando;
  edtAno.Enabled := AEditando;
  edtValorDiaria.Enabled := AEditando;
  
  cboQtdPortas.Enabled := AEditando;
  edtCilindradas.Enabled := AEditando;
  edtCargaMaxima.Enabled := AEditando;

  btnSalvar.Enabled := AEditando;
  btnCancelar.Enabled := AEditando;
  btnExcluir.Enabled := (not AEditando) and (edtId.Text <> 'Novo') and (edtId.Text <> '');
end;

procedure TfrmCadastroVeiculos.CarregarVeiculo(const AId: Integer);
begin
  if Assigned(FVeiculo) then
    FreeAndNil(FVeiculo);

  try
    FVeiculo := FController.ObterPorId(AId);
    if Assigned(FVeiculo) then
    begin
      CarregarDadosParaCampos;
      SetModoEdicao(True);
    end
    else
    begin
      ShowMessage('Veículo não encontrado.');
      Close;
    end;
  except
    on E: Exception do
    begin
      ShowMessage(E.Message);
      Close;
    end;
  end;
end;

procedure TfrmCadastroVeiculos.CarregarDadosParaCampos;
begin
  if not Assigned(FVeiculo) then
    Exit;

  edtId.Text := IntToStr(FVeiculo.Id);
  edtPlaca.Text := FVeiculo.Placa;
  edtMarca.Text := FVeiculo.Marca;
  edtModelo.Text := FVeiculo.Modelo;
  edtAno.Text := IntToStr(FVeiculo.Ano);
  edtValorDiaria.Text := FormatFloat('#,##0.00', FVeiculo.ValorDiaria);

  if FVeiculo is TCarro then
  begin
    cboTipo.ItemIndex := cboTipo.Items.IndexOf('Carro');
    cboQtdPortas.ItemIndex := cboQtdPortas.Items.IndexOf(IntToStr(TCarro(FVeiculo).QtdPortas));
  end
  else if FVeiculo is TMoto then
  begin
    cboTipo.ItemIndex := cboTipo.Items.IndexOf('Moto');
    edtCilindradas.Text := IntToStr(TMoto(FVeiculo).Cilindradas);
  end
  else if FVeiculo is TCaminhao then
  begin
    cboTipo.ItemIndex := cboTipo.Items.IndexOf('Caminhão');
    edtCargaMaxima.Text := FormatFloat('0.00', TCaminhao(FVeiculo).CargaMaxima);
  end;

  AjustarPaineisEspecificos;
end;

procedure TfrmCadastroVeiculos.GravarCamposParaObjeto;
var
  LTipo: string;
  LValorStr: string;
  LCargaStr: string;

  function NormalizarDecimal(const AValor: string): string;
  begin
    if FormatSettings.DecimalSeparator = ',' then
      Result := StringReplace(AValor, '.', ',', [rfReplaceAll])
    else
      Result := StringReplace(AValor, ',', '.', [rfReplaceAll]);
  end;

begin
  LTipo := cboTipo.Text;

  if not Assigned(FVeiculo) then
    FVeiculo := TVeiculoFactory.CriarVeiculo(LTipo);

  FVeiculo.Placa  := Trim(edtPlaca.Text);
  FVeiculo.Marca  := Trim(edtMarca.Text);
  FVeiculo.Modelo := Trim(edtModelo.Text);
  FVeiculo.Ano    := StrToIntDef(Trim(edtAno.Text), 0);

  LValorStr := NormalizarDecimal(Trim(edtValorDiaria.Text));
  FVeiculo.ValorDiaria := StrToCurrDef(LValorStr, 0);

  if FVeiculo is TCarro then
    TCarro(FVeiculo).QtdPortas := StrToIntDef(cboQtdPortas.Text, 4)
  else if FVeiculo is TMoto then
    TMoto(FVeiculo).Cilindradas := StrToIntDef(Trim(edtCilindradas.Text), 0)
  else if FVeiculo is TCaminhao then
  begin
    LCargaStr := NormalizarDecimal(Trim(edtCargaMaxima.Text));
    TCaminhao(FVeiculo).CargaMaxima := StrToFloatDef(LCargaStr, 0);
  end;
end;

procedure TfrmCadastroVeiculos.btnSalvarClick(Sender: TObject);
begin
  if Trim(edtPlaca.Text) = '' then
  begin
    ShowMessage('Informe a placa do veículo.');
    edtPlaca.SetFocus;
    Exit;
  end;

  if Trim(edtMarca.Text) = '' then
  begin
    ShowMessage('Informe a marca do veículo.');
    edtMarca.SetFocus;
    Exit;
  end;

  if Trim(edtModelo.Text) = '' then
  begin
    ShowMessage('Informe o modelo do veículo.');
    edtModelo.SetFocus;
    Exit;
  end;

  try
    GravarCamposParaObjeto;
    
    if FController.Salvar(FVeiculo) then
    begin
      ShowMessage('Veículo salvo com sucesso!');
      edtId.Text := IntToStr(FVeiculo.Id);
      SetModoEdicao(False);

      if Self.FormStyle = fsNormal then
        Self.ModalResult := mrOk;
    end;
  except
    on E: Exception do
    begin
      ShowMessage(E.Message);
    end;
  end;
end;

procedure TfrmCadastroVeiculos.btnExcluirClick(Sender: TObject);
begin
  if (edtId.Text = 'Novo') or (edtId.Text = '') then
    Exit;

  if MessageDlg('Deseja realmente excluir este veículo?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      if FController.Excluir(StrToInt(edtId.Text)) then
      begin
        ShowMessage('Veículo excluído com sucesso!');
        if Assigned(FVeiculo) then
          FreeAndNil(FVeiculo);
        LimparCampos;
        SetModoEdicao(False);
        
        if Self.FormStyle = fsNormal then
          Self.ModalResult := mrOk;
      end;
    except
      on E: Exception do
      begin
        ShowMessage(E.Message);
      end;
    end;
  end;
end;

procedure TfrmCadastroVeiculos.btnCancelarClick(Sender: TObject);
begin
  if MessageDlg('Deseja cancelar as alterações?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    if edtId.Text = 'Novo' then
    begin
      if Assigned(FVeiculo) then
        FreeAndNil(FVeiculo);
      LimparCampos;
      SetModoEdicao(False);
    end
    else
    begin
      CarregarVeiculo(StrToInt(edtId.Text));
    end;
  end;
  Close;
end;

end.
