unit uCameraCredentials;

interface

function StoreCameraCredential(const AName, AUserName,
  APassword: string): Boolean;
function ReadCameraCredential(const AName: string;
  out APassword: string): Boolean;
procedure DeleteCameraCredential(const AName: string);

implementation

uses
  System.SysUtils
{$IFDEF MSWINDOWS}
  , Winapi.Windows
{$ENDIF}
  ;

{$IFDEF MSWINDOWS}
const
  CRED_TYPE_GENERIC = 1;
  CRED_PERSIST_LOCAL_MACHINE = 2;

type
  PCredentialW = ^TCredentialW;
  TCredentialW = record
    Flags: DWORD;
    CredType: DWORD;
    TargetName: PWideChar;
    Comment: PWideChar;
    LastWritten: TFileTime;
    CredentialBlobSize: DWORD;
    CredentialBlob: PByte;
    Persist: DWORD;
    AttributeCount: DWORD;
    Attributes: Pointer;
    TargetAlias: PWideChar;
    UserName: PWideChar;
  end;

function CredWriteW(Credential: PCredentialW; Flags: DWORD): BOOL; stdcall;
  external 'advapi32.dll';
function CredReadW(TargetName: PWideChar; CredType, Flags: DWORD;
  out Credential: PCredentialW): BOOL; stdcall; external 'advapi32.dll';
function CredDeleteW(TargetName: PWideChar; CredType, Flags: DWORD): BOOL;
  stdcall; external 'advapi32.dll';
procedure CredFree(Buffer: Pointer); stdcall; external 'advapi32.dll';
{$ENDIF}

function StoreCameraCredential(const AName, AUserName,
  APassword: string): Boolean;
{$IFDEF MSWINDOWS}
var
  Credential: TCredentialW;
{$ENDIF}
begin
{$IFDEF MSWINDOWS}
  if Trim(AName) = '' then
    Exit(False);
  ZeroMemory(@Credential, SizeOf(Credential));
  Credential.CredType := CRED_TYPE_GENERIC;
  Credential.TargetName := PWideChar(AName);
  Credential.UserName := PWideChar(AUserName);
  Credential.CredentialBlob := PByte(PWideChar(APassword));
  Credential.CredentialBlobSize := Length(APassword) * SizeOf(Char);
  Credential.Persist := CRED_PERSIST_LOCAL_MACHINE;
  Result := CredWriteW(@Credential, 0);
{$ELSE}
  Result := False;
{$ENDIF}
end;

function ReadCameraCredential(const AName: string;
  out APassword: string): Boolean;
{$IFDEF MSWINDOWS}
var
  Credential: PCredentialW;
{$ENDIF}
begin
  APassword := '';
{$IFDEF MSWINDOWS}
  Credential := nil;
  Result := (Trim(AName) <> '') and
    CredReadW(PWideChar(AName), CRED_TYPE_GENERIC, 0, Credential);
  if Result then
    try
      SetString(APassword, PWideChar(Credential.CredentialBlob),
        Credential.CredentialBlobSize div SizeOf(Char));
    finally
      CredFree(Credential);
    end;
{$ELSE}
  Result := False;
{$ENDIF}
end;

procedure DeleteCameraCredential(const AName: string);
begin
{$IFDEF MSWINDOWS}
  if Trim(AName) <> '' then
    CredDeleteW(PWideChar(AName), CRED_TYPE_GENERIC, 0);
{$ENDIF}
end;

end.
