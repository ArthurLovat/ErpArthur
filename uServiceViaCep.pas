unit uServiceViaCep;
interface
uses
  REST.Client,
  REST.Types,
  System.JSON,
  System.SysUtils,
  Vcl.Dialogs,
  uUtils,
  Vcl.Forms, Winapi.Windows;
type TEnderecoRecord = record
  private
    FRua: String;
    FNumero: Integer;
    FBairro: String;
    FCidade: String;
    FCep: Integer;

  public
    constructor Create(ARua, ABairro, ACidade: String; ANumero, ACep: Integer);

    property Rua: String read FRua write FRua;
    property Numero: Integer read FNumero write FNumero;
    property Bairro: String read FBairro write FBairro;
    property Cidade: String read FCidade write FCidade;
    property Cep: Integer read FCep write FCep;
  end;

Type
  TServiceViaCep = class
    public
      class function Consultar(ACEP: String): TEnderecoRecord;
  end;

implementation

{ TEnderecoRecord }

constructor TEnderecoRecord.Create(ARua, ABairro, ACidade: String; ANumero,
  ACep: Integer);
begin
  FRua    := ARua;
  FBairro := ABairro;
  FCidade := ACidade;
  FNumero := ANumero;
  FCep    := ACep;
end;

{ TServiceViaCep }

class function TServiceViaCep.Consultar(ACEP: String): TEnderecoRecord;
begin
  var vClient: TRestClient;
  var vRequest: TRestRequest;
  var vJSon: TJSONObject;

  Result := TEnderecoRecord.Create('', '', '', 0, 0);

  vClient := TRestClient.Create('https://brasilapi.com.br/api/cep/v1/' + TUtils.SomenteNumeros(ACEP));
  vRequest := TRestRequest.Create(nil);
  try
    vRequest.Client := vClient;
    vRequest.Method := rmGET;
    vRequest.Execute;

    if (vRequest.Response.StatusCode = 200) then
    begin
      vJson := vRequest.Response.JSONValue as TJSONObject;
      if (Assigned(vJSON)) then
      begin
        Result := TEnderecoRecord.Create(
          vJSon.GetValue<String>('street', ''),
          vJSon.GetValue<String>('neighborhood', ''),
          vJSon.GetValue<String>('city', ''),
          0,
          StrToIntDef(Tutils.SomenteNumeros(ACEP), 0)
          );
      end;
    end
    else
    begin
      Application.MessageBox('CEP não encontrado ou indisponível', 'Aviso:', MB_ICONQUESTION + MB_OK);
    end;
  finally
    vRequest.Free;
    vClient.Free;
  end;
end;

end.
