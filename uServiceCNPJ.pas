unit uServiceCNPJ;
interface
uses
  Rest.Client,
  Rest.Types,
  System.Json,
  System.Sysutils,
  Vcl.Dialogs,
  Vcl.Forms,
  Winapi.Windows,
  uUtils;
Type
  TEmpresaDTO = Record
    private
      FRazaoSocial: String;
      FNomeFantasia: String;
      FCnpj: Integer;
    public
      property RazaoSocial: String read FRazaoSocial write FRazaoSocial;
      property NomeFantasia: String read FNomeFantasia write FNomeFantasia;
      property Cnpj: Integer read FCnpj write FCnpj;
      constructor Create(ARazaoSocial, ANomeFantasia: String; ACnpj: Integer);
  end;

type
  TServiceCNPJ = class
    public
      class function ConsultarCNPJ(ACNPJ: String): TEmpresaDTO;
  end;

implementation
{Endpoint: https://brasilapi.com.br/api/cnpj/v1/{cnpj}
{Prática de DTOs: Você poderá criar um novo Record (ex: TEmpresaDTO) para
transportar os dados, seguindo o padrão que acabamos de estudar. Separação de Camadas:
Você terá a chance de criar uma nova classe de serviço (ex: TServiceCNPJ), mantendo a
separação de responsabilidades. Integração Data-Aware: Você poderá aplicar a
mesma lógica de .Locate para sincronizar campos e tabelas relacionadas no seu
ERP [exemploProjErp.txt].}
{ TEmpresaDTO }

constructor TEmpresaDTO.Create(ARazaoSocial, ANomeFantasia: String; ACnpj: integer);
begin
  FNomeFantasia := ANomeFantasia;
  FRazaoSocial := ARazaoSocial;
  FCnpj := ACnpj;
end;

{ TServiceCNPJ }

class function TServiceCNPJ.ConsultarCNPJ(ACNPJ: String): TEmpresaDTO;
begin
  var vClient: TRestClient;
  var vRequest: TRestRequest;
  var vJson: TJsonObject;

  Result := TEmpresaDTO.Create('','',0);

  vClient := TRestClient.Create('https://brasilapi.com.br/api/cnpj/v1/' + TUtils.SomenteNumeros(ACNPJ));
  vRequest := TRestRequest.Create(nil);
  try
    vRequest.Client := vClient;
    vRequest.Method := rmGET;
    vRequest.Execute;

    if (vRequest.Response.StatusCode = 200) then
    begin
      vJson := vRequest.Response.JSONValue as TJsonObject;
      if (Assigned(vJson)) then
      begin
        Result := TEmpresaDTO.Create(
          vJson.GetValue<string>('razao_social', ''),
          vJson.GetValue<string>('nome_fantasia', ''),
          StrToIntDef(TUtils.SomenteNumeros(ACNPJ), 0)
        );
      end;
    end
    else
    begin
      Application.MessageBox('CNPJ não encontrado ou indisponível', 'Aviso:', MB_ICONQUESTION + MB_OK);
    end;
  finally
    vRequest.Free;
    vClient.Free;
  end;

end;

end.
