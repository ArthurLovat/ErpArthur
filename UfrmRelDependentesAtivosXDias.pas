unit UfrmRelDependentesAtivosXDias;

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
  uFrmModeloRelatorioPadrao,
  cxGraphics,
  cxControls,
  cxLookAndFeels,
  cxLookAndFeelPainters,
  cxGeometry,
  dxFramedControl,
  cxContainer,
  cxEdit,
  cxStyles,
  cxCustomData,
  cxFilter,
  cxData,
  cxDataStorage,
  cxNavigator,
  dxDateRanges,
  dxScrollbarAnnotations,
  Data.DB,
  cxDBData,
  cxGridLevel,
  cxClasses,
  cxGridCustomView,
  cxGridCustomTableView,
  cxGridTableView,
  cxGridDBTableView,
  cxGrid,
  AdvGlowButton,
  cxGroupBox,
  dxGDIPlusClasses,
  Vcl.ExtCtrls,
  Vcl.StdCtrls,
  dxPanel,
  AdvSearchList,
  AdvSearchEdit,
  uDMMain,
  Vcl.Buttons,
  cxTextEdit, uUtils;

type
  TFrmRelDependentesAtivosXDias = class(TFrmModeloRelatorioPadrao)
    lblNome: TLabel;
    lblCPF: TLabel;
    lblCliente: TLabel;
    dsListagem: TDataSource;
    dsListagemClientes: TDataSource;
    edtNome: TcxTextEdit;
    edtCpf: TcxTextEdit;
    edtCliente: TcxTextEdit;
    btnSelecionar: TSpeedButton;
    grdListagemVwnome: TcxGridDBColumn;
    grdListagemVwcpf_cnpj: TcxGridDBColumn;
    grdListagemVwtelefone: TcxGridDBColumn;
    grdListagemVwcliente: TcxGridDBColumn;
    Label1: TLabel;
    edtDias: TcxTextEdit;
    Label2: TLabel;
    procedure btnSelecionarClick(Sender: TObject);


  private

  protected
    function FazerPesquisa: boolean; override;
    function GetDatasource: TDataSource; override;
    function GetNomeArquivoFr3: String; override;
    procedure VincularDadosRelatorio; override;


  public

  end;


implementation

{$R *.dfm}

procedure TFrmRelDependentesAtivosXDias.btnSelecionarClick(Sender: TObject);
begin
  inherited;
  //abrir tela Listagem Dependentes
end;

function TFrmRelDependentesAtivosXDias.FazerPesquisa: boolean;
begin
  DMMain.qryRelDependentesAtivos.Close;
  var vSql := TStringbuilder.Create;
  vSql.Append('select dep.nome, dep.cpf_cnpj, dep.telefone, cli.nome_fantasia as Cliente '+
              'from tclientes_dependentes as dep '+
              'inner join tclientes as cli on cli.id = dep.tclientes_id '+
              'Where dep.ativo = true');

  if (Trim(edtNome.Text) <> '') then
  begin
    vSql.Append(' and ' + MontarSqlILike('dep.nome', edtNome.Text));
  end;
  if (Trim(edtCpf.Text) <> '') then
  begin
    vSql.Append(Format(' and dep.cpf_cnpj = %s', [QuotedStr(TUtils.SomenteNumeros(edtCpf.Text))]));
  end;
  if (Trim(edtCliente.Text) <> '') then
  begin
    vSql.Append(' and ' + MontarSqlILike('cli.nome_fantasia', edtCliente.Text));
  end;
  if (Trim(edtDias.Text) <> '') then
  begin
    vSql.Append(' and (CURRENT_DATE - CAST(dep.data_cadastro AS DATE)) >' + TUtils.SomenteNumeros(edtDias.Text));
  end;

  DMMain.qryRelDependentesAtivos.Sql.Text := vSql.ToString;
  DMMain.qryrelDependentesAtivos.Open;
  Result := not DMMain.qryRelDependentesAtivos.IsEmpty;
end;

function TFrmRelDependentesAtivosXDias.GetDatasource: TDataSource;
begin
  Result := Self.dsListagem;
end;

function TFrmRelDependentesAtivosXDias.GetNomeArquivoFr3: String;
begin
  Result := 'RelDependentesAtivosXDias.fr3';
end;

procedure TFrmRelDependentesAtivosXDias.VincularDadosRelatorio;
begin
  Relatorios.frxDBDataSet.DataSource := GetDataSource;
end;

end.
