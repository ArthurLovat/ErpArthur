unit uCadClientes;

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
  cxGraphics,
  cxLookAndFeels,
  cxLookAndFeelPainters,
  Vcl.Menus,
  cxControls,
  cxContainer,
  cxEdit,
  Vcl.DBCtrls,
  cxMemo,
  cxDBEdit,
  Vcl.StdCtrls,
  cxTextEdit,
  cxButtons,
  Data.DB,
  uDMMain,
  Vcl.ExtCtrls,
  uUtils,
  uFrmModeloCadPadrao,
  Generics.Collections,
  uValidacao,
  cxMaskEdit,
  cxDropDownEdit,
  cxCalendar,
  dxBarBuiltInMenu,
  cxStyles,
  cxCustomData,
  cxFilter,
  cxData,
  cxDataStorage,
  cxNavigator,
  dxDateRanges,
  dxScrollbarAnnotations,
  cxDBData,
  cxGridLevel,
  cxClasses,
  cxGridCustomView,
  cxGridCustomTableView,
  cxGridTableView,
  cxGridDBTableView,
  cxGrid,
  dxGDIPlusClasses,
  cxPC,
  cxButtonEdit,
  ufrmCadClientesDependentes,
  cxCheckBox,
  uServiceViaCep,
  uServiceCNPJ;

type
  TfrmCadClientes = class(TfrmModeloCadPadrao)
    dsListagemCidades: TDataSource;
    dsListagemBairros: TDataSource;
    cxPageControl1: TcxPageControl;
    tbsCliente: TcxTabSheet;
    lblRazaoSocial: TLabel;
    lblCpfCnpj: TLabel;
    lblNomeFantasia: TLabel;
    lblNumero: TLabel;
    lblEndereco: TLabel;
    lblComplemento: TLabel;
    lblPontoReferencia: TLabel;
    Label1: TLabel;
    Label2: TLabel;
    lblCidade: TLabel;
    lblBairros: TLabel;
    lblDtCad: TLabel;

    [TValidarRequerido('Razão Social')]
    edtRazaoSocial: TcxDBTextEdit;

    [TValidarRequerido('CPF/CNPJ')]
    [TValidarDocumento('CPF/CNPJ')]
    edtCpfCnpj: TcxDBTextEdit;

    [TValidarRequerido('Nome Fantasia')]
    edtNomeFantasia: TcxDBTextEdit;

    [TValidarRequerido('Rua')]
    edtRua: TcxDBTextEdit;

    [TValidarRequerido('Cidade')]
    lkCidade: TDBLookupComboBox;

    edtComplemento: TcxDBTextEdit;
    edtPontoReferencia: TcxDBTextEdit;
    edtCep: TcxDBTextEdit;

    [TValidarRequerido('Numero')]
    edtNumero: TcxDBTextEdit;

    [TValidarRequerido('Bairro')]
    lkBairro: TDBLookupComboBox;

    pnlFoto: TPanel;
    dptDataCadastro: TcxDBDateEdit;
    tbsDependente: TcxTabSheet;
    lblComplementos: TLabel;
    imgComplementos: TImage;
    btnAdicionar: TcxButton;
    dsListagemClientesDependentes: TDataSource;
    grdListagem: TcxGrid;
    tbvListagem: TcxGridDBTableView;
    tbvListagemExcluir: TcxGridDBColumn;
    tbvListagemEditar: TcxGridDBColumn;
    lvlListagem: TcxGridLevel;
    tbvListagemativo: TcxGridDBColumn;
    tbvListagemnome: TcxGridDBColumn;
    tbvListagemcpf_cnpj: TcxGridDBColumn;
    tbvListagemtelefone: TcxGridDBColumn;
    tbvListagemdata_cadastro: TcxGridDBColumn;
    chkAtivo: TcxDBCheckBox;


    procedure btnCadastrarClick(Sender: TObject); virtual;
    procedure FormShow(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnAdicionarClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure tbvListagemExcluirPropertiesButtonClick(Sender: TObject;
      AButtonIndex: Integer);
    procedure tbvListagemEditarPropertiesButtonClick(Sender: TObject;
      AButtonIndex: Integer);
    procedure edtCepExit(Sender: TObject);
    procedure edtCpfCnpjExit(Sender: TObject);

  private
  protected
    function GetDataSet: TDataSet; override;
    function GetFormularioCadastro: TFormClass; override;
    function GetDataSource: TDataSource; override;
     
  public
  end;

implementation

{$R *.dfm}

procedure TfrmCadClientes.btnAdicionarClick(Sender: TObject);
begin
  if (not DMMain.qryCadClientesDependentes.Active) then
  begin
    DMMain.qryCadClientesDependentes.Open;
  end;
  DMMain.qryCadClientesDependentes.Append;
  TUtils.AbrirTela(TfrmCadClientesDependentes)
end;

procedure TfrmCadClientes.btnCadastrarClick(Sender: TObject);
begin
  var vValidacao: TValidacao := TValidacao.Create;
  try
    vValidacao.ValidarFormularioAutomatico(Self);
    vValidacao.ExibirMensagens;

    if (vValidacao.TemErro = False) then
    begin
      try
        if (Trim(dptDataCadastro.Text) = '') then
        begin
          DMMain.FDQListagemClientes.FieldByName('data_cadastro').AsDateTime := Now;
        end;

        DMMain.FDQListagemClientes.FieldByName('data_alteracao').AsDateTime := Now;
        DMMAin.FDConnection.StartTransaction;
        GetDataSet.Post;
        var vIdCliente := DMMain.FDQListagemClientes.FieldByName('id').AsInteger;
        DMMain.FDQListagemClientes.ApplyUpdates(0);


        ShowMessage('ID do cliente gerado: ' + IntToStr(vIdCliente));
        DMMain.FDQListagemClientes.CommitUpdates;


        DMMain.qryCadClientesDependentes.Edit;
        DMMain.qryCadClientesDependentes.FieldByName('tclientes_id').AsInteger := vIdCliente;
        DMMain.qryCadClientesDependentes.Post;
        DMMain.qryCadClientesDependentes.ApplyUpdates(0);

        DMMain.qryCadClientesDependentes.CommitUpdates;
        DMMain.FDConnection.Commit;
        
        DMMain.FDQListagemClientes.Refresh;
        ModalResult := mrOk;
      except on E: Exception do
        begin
          DMMAin.FDConnection.Rollback;
          ShowMessage('Erro ao salvar: ' + E.Message);
        end;
      end;
    end;
  finally
    vValidacao.Free;
    if (ModalResult = mrOk) then
    begin
      DMMain.qryCadClientesDependentes.Close;
    end;
  end;
end;

procedure TfrmCadClientes.edtCepExit(Sender: TObject);
begin
  var vEndereco: TEnderecoRecord;
  if (Length(TUtils.SomenteNumeros(edtCep.Text)) = 8) then
  begin
    vEndereco := TServiceViaCep.Consultar(edtCep.Text);
  end;
  if (vEndereco.Rua <> '') then
  begin
    GetDataSet.Edit;
    GetDataSet.FieldByName('endereco').AsString := vEndereco.Rua;

    if (DMMain.FDTCidades.Locate('nome_cidade', vEndereco.Cidade, [loCaseInsensitive])) then
    begin
      GetDataSet.FieldByName('tcidades_id').AsInteger := DMMain.FDTCidades.FieldByName('id').AsInteger;
    end
    else
    begin
      Application.MessageBox('Cidade não encontrada', 'Aviso:', MB_ICONQUESTION + MB_OK);
    end;

    if (DMMAin.FDTBairros.Locate('nome_bairro', vEndereco.Bairro, [loCaseInsensitive])) then
    begin
      GetDataSet.FieldByName('tbairros_id').AsInteger := DMMain.FDTBairros.FieldByName('id').AsInteger;
    end
    else
    begin
      Application.MessageBox('Bairro não encontrado', 'Aviso:', MB_ICONQUESTION + MB_OK);
    end;
    TUtils.DarSetFocus(edtNumero);
  end;
end;

procedure TfrmCadClientes.edtCpfCnpjExit(Sender: TObject);
begin
  var vCnpj: TEmpresaDTO;
  if (Length(TUtils.SomenteNumeros(edtCpfCnpj.Text)) = 14) then
  begin
    vCnpj := TServiceCNPJ.ConsultarCnpj(edtCpfCnpj.Text);
  end;
  if (vCnpj.RazaoSocial <> '') then
  begin
    GetDataSet.Edit;
    GetDataSet.FieldByName('razao_social').AsString := vCnpj.RazaoSocial;
  end
  else
  begin
    Application.MessageBox('Razão Social não encontrada', 'Aviso:', MB_ICONQUESTION + MB_OK);
    TUtils.DarSetFocus(edtRazaoSocial);
  end;
  if (vCnpj.NomeFantasia <> '') then
  begin
    GetDataSet.Edit;
    GEtDataSet.FieldByName('nome_fantasia').AsString := vCnpj.NomeFantasia;
  end
  else
  begin
    Application.MessageBox('Nome fantasía não encontrado', 'Aviso:', MB_ICONQUESTION + MB_OK);
    TUtils.DarSetFocus(edtNomeFantasia);
  end;
end;

procedure TfrmCadClientes.FormCreate(Sender: TObject);
begin
  inherited;
  DMMain.qryCadClientesDependentes.Open;
end;

procedure TfrmCadClientes.FormDestroy(Sender: TObject);
begin
  inherited;
  DMMain.FDTCidades.Close;
  DMMAin.FDTBairros.Close;
  DMMain.qryCadClientesDependentes.Close;
end;

procedure TfrmCadClientes.FormShow(Sender: TObject);
begin
  inherited;
  DMMain.FDTCidades.Open;
  DMMAin.FDTBairros.Open;
end;

function TfrmCadClientes.GetDataSet: TDataSet;
begin
  Result := DMMain.FDQListagemClientes;
end;

function TfrmCadClientes.GetDataSource: TDataSource;
begin
  Result := dsListagemClientesDependentes;
end;

function TfrmCadClientes.GetFormularioCadastro: TFormClass;
begin
  Result := TfrmCadClientesDependentes;
end;

procedure TfrmCadClientes.tbvListagemEditarPropertiesButtonClick(
  Sender: TObject; AButtonIndex: Integer);
begin
  NovoOuEditar(True);
end;

procedure TfrmCadClientes.tbvListagemExcluirPropertiesButtonClick(
  Sender: TObject; AButtonIndex: Integer);
begin
  inherited;
  tbvListagem.DataController.DeleteFocused;
end;

end.
