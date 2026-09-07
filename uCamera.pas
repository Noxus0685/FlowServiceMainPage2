unit uCamera;

interface

uses
  FMX.Graphics, FMX.Media, IdAuthentication, IdHeaderList, IdHTTP,
  System.Classes,
  System.Generics.Collections, System.IniFiles, System.Math,
  System.StrUtils, System.SyncObjs, System.SysUtils, System.Variants,
  uCameraFFmpeg, uObservable
{$IFDEF MSWINDOWS}
  , System.Win.ComObj, Winapi.ActiveX, Winapi.DirectShow9, Winapi.Windows
{$ENDIF}
  ;

type
  TCameraSourceType = (cstLocalDevice, cstNetworkCamera,
    cstRecorderChannel);
  TRecorderProfile = (rpCustom, rpUniviewXVR301Q3);
  TCameraState = (csStopped, csConnecting, csStarting, csPreviewing,
    csCapturing, csReconnecting, csUnavailable, csError);

  TCameraFrame = class
  private
    FBitmap: FMX.Graphics.TBitmap;
    FRequestID: Int64;
  public
    constructor Create(const ABitmap: FMX.Graphics.TBitmap;
      const ARequestID: Int64);
    destructor Destroy; override;
    property Bitmap: FMX.Graphics.TBitmap read FBitmap;
    property RequestID: Int64 read FRequestID;
  end;

  TCameraFrameReadyProc = reference to procedure(const AFrame: TCameraFrame);

  TCameraHTTPMode = (chmNone, chmMJPEG, chmSnapshot);
  THTTPBitmapReadyProc = reference to procedure(
    const ABitmap: FMX.Graphics.TBitmap);

  TCameraHTTPBackend = class
  private
    FLock: TCriticalSection;
    FThread: TThread;
    FHTTP: TIdHTTP;
    FRunning: Boolean;
    FDestroying: Boolean;
    FDispatchQueued: Boolean;
    FMode: TCameraHTTPMode;
    FMJPEGURL: string;
    FSnapshotURL: string;
    FUserName: string;
    FPassword: string;
    FSnapshotInterval: Cardinal;
    FDigestChallenge: string;
    FDigestCNonce: string;
    FDigestNonceCount: Cardinal;
    FLatestJPEG: TBytes;
    FOnFrame: THTTPBitmapReadyProc;
    FLastError: string;
    procedure Execute;
    procedure SubmitJPEG(const AData: TBytes);
    procedure DeliverLatestFrame;
    procedure ConfigureHTTP(AHTTP: TIdHTTP);
    procedure HTTPAuthorization(Sender: TObject;
      Authentication: TIdAuthentication; var Handled: Boolean);
    procedure HTTPSelectAuthorization(Sender: TObject;
      var AuthenticationClass: TIdAuthenticationClass;
      AuthInfo: TIdHeaderList);
    function DownloadSnapshot(AHTTP: TIdHTTP;
      const AURL: string; out AData: TBytes): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Start(const AMJPEGURL, ASnapshotURL, AUserName,
      APassword: string; const ASnapshotInterval: Cardinal;
      const AOnFrame: THTTPBitmapReadyProc);
    procedure Stop;
    class function ProbeSnapshot(const AURL, AUserName,
      APassword: string; out AError: string): Boolean; static;
    class function ProbeMJPEG(const AURL, AUserName,
      APassword: string; out AError: string): Boolean; static;
    class function DiscoverONVIFSnapshot(const ADeviceServiceURL,
      AUserName, APassword: string; const AChannel, AStreamIndex,
      AChannelCount: Integer; out ASnapshotURL,
      AError: string): Boolean; static;
    class function DiscoverONVIFStream(const ADeviceServiceURL,
      AUserName, APassword: string; const AChannel, AStreamIndex,
      AChannelCount: Integer; out ARTSPURL,
      AError: string): Boolean; static;
    property Running: Boolean read FRunning;
    property Mode: TCameraHTTPMode read FMode;
    property LastError: string read FLastError;
  end;

  TCameraAction = (caApplySettings, caStartPreview, caStopPreview, caCapture);

  TCameraActionNotification = class(TActionNotification)
  public
    FrameReady: TCameraFrameReadyProc;
    constructor Create(const AAction: TCameraAction;
      const AFrameReady: TCameraFrameReadyProc = nil);
  end;

  TCameraDeviceInfo = class
  public
    DeviceID: string;
    DevicePath: string;
    FriendlyName: string;
  end;

  TCameraManager = class;
  TCameraRecorder = class;

  TCameraRecorder = class
  private
    FName: string;
    FCaption: string;
    FDeviceID: string;
    FHost: string;
    FHTTPPort: Integer;
    FUserName: string;
    FCredentialName: string;
    FSessionPassword: string;
    FProfile: TRecorderProfile;
    FChannelCount: Integer;
    FDefaultStreamIndex: Integer;
    FRTSPURLTemplate: string;
    FMJPEGURLTemplate: string;
    FSnapshotURLTemplate: string;
    FSnapshotInterval: Integer;
    FAvailable: Boolean;
    FLastError: string;
  public
    constructor Create(const AProfile: TRecorderProfile = rpCustom);
    procedure ApplyProfile(const AProfile: TRecorderProfile);
    property Name: string read FName write FName;
    property Caption: string read FCaption write FCaption;
    property DeviceID: string read FDeviceID write FDeviceID;
    property Host: string read FHost write FHost;
    property HTTPPort: Integer read FHTTPPort write FHTTPPort;
    property UserName: string read FUserName write FUserName;
    property CredentialName: string read FCredentialName write FCredentialName;
    property SessionPassword: string read FSessionPassword
      write FSessionPassword;
    property Profile: TRecorderProfile read FProfile write ApplyProfile;
    property ChannelCount: Integer read FChannelCount write FChannelCount;
    property DefaultStreamIndex: Integer read FDefaultStreamIndex write FDefaultStreamIndex;
    property RTSPURLTemplate: string read FRTSPURLTemplate
      write FRTSPURLTemplate;
    property MJPEGURLTemplate: string read FMJPEGURLTemplate
      write FMJPEGURLTemplate;
    property SnapshotURLTemplate: string read FSnapshotURLTemplate
      write FSnapshotURLTemplate;
    property SnapshotInterval: Integer read FSnapshotInterval
      write FSnapshotInterval;
    property Available: Boolean read FAvailable write FAvailable;
    property LastError: string read FLastError write FLastError;
  end;

  TCamera = class(TObservableObject)
  private
    FManager: TCameraManager;
    FSourceType: TCameraSourceType;
    FCaption: string;
    FDeviceID: string;
    FDevicePath: string;
    FRecorder: TCameraRecorder;
    FRecorderChannel: Integer;
    FStreamIndex: Integer;
    FRTSPURL: string;
    FMJPEGURL: string;
    FSnapshotURL: string;
    FAvailable: Boolean;
    FSignalAvailable: Boolean;
    FState: TCameraState;
    FLastCameraError: string;
    FCaptureWidth: Integer;
    FCaptureHeight: Integer;
    FFrameRate: Integer;
    FAutoFocus: Boolean;
    FFocusValue: Integer;
    FAutoSharpness: Boolean;
    FSharpnessValue: Integer;
    FCapture: TVideoCaptureDevice;
    FFFmpegBackend: TCameraFFmpegBackend;
    FNetworkBackend: TCameraHTTPBackend;
    FRequestID: Int64;
    FPreviewReady: TCameraFrameReadyProc;
    FPendingReady: TCameraFrameReadyProc;
    procedure RequireAvailable;
    procedure SampleBufferReady(Sender: TObject; const ATime: TMediaTime);
    procedure NetworkFrameReady(const ABitmap: FMX.Graphics.TBitmap);
    procedure NetworkStreamError(const AMessage: string);
  public
    constructor Create(AManager: TCameraManager); reintroduce;
    destructor Destroy; override;
    procedure DoChange(const AAction: TCameraAction;
      const AFrameReady: TCameraFrameReadyProc = nil);
    procedure DoApplySettings;
    procedure DoStartPreview; overload;
    procedure DoStartPreview(const AOnFrame: TCameraFrameReadyProc); overload;
    procedure DoStopPreview;
    procedure DoCapture(const AOnReady: TCameraFrameReadyProc);
    function GetAvailableCaptureSettings: TArray<TVideoCaptureSetting>;
    function TryGetFocusRange(out AMin, AMax, AStep,
      AValue: Integer): Boolean;
    procedure SetManualFocus(const AValue: Integer);
    function TryGetSharpnessRange(out AMin, AMax, AStep,
      AValue: Integer): Boolean;
    procedure SetManualSharpness(const AValue: Integer);
    property Caption: string read FCaption write FCaption;
    property SourceType: TCameraSourceType read FSourceType write FSourceType;
    property DeviceID: string read FDeviceID write FDeviceID;
    property DevicePath: string read FDevicePath write FDevicePath;
    property Recorder: TCameraRecorder read FRecorder write FRecorder;
    property RecorderChannel: Integer read FRecorderChannel write FRecorderChannel;
    property StreamIndex: Integer read FStreamIndex write FStreamIndex;
    property RTSPURL: string read FRTSPURL write FRTSPURL;
    property MJPEGURL: string read FMJPEGURL write FMJPEGURL;
    property SnapshotURL: string read FSnapshotURL write FSnapshotURL;
    property Available: Boolean read FAvailable write FAvailable;
    property SignalAvailable: Boolean read FSignalAvailable;
    property State: TCameraState read FState;
    property LastCameraError: string read FLastCameraError;
    property CaptureWidth: Integer read FCaptureWidth write FCaptureWidth;
    property CaptureHeight: Integer read FCaptureHeight write FCaptureHeight;
    property FrameRate: Integer read FFrameRate write FFrameRate;
    property AutoFocus: Boolean read FAutoFocus write FAutoFocus;
    property FocusValue: Integer read FFocusValue write FFocusValue;
    property AutoSharpness: Boolean read FAutoSharpness write FAutoSharpness;
    property SharpnessValue: Integer read FSharpnessValue write FSharpnessValue;
  end;

  TCameraManager = class
  private
    FCameras: TObjectList<TCamera>;
    FRecorders: TObjectList<TCameraRecorder>;
    FDetectedDevices: TObjectList<TCameraDeviceInfo>;
    FActionObserver: IEventObserver;
    procedure EnsureCapture(ACamera: TCamera);
    function FindDetected(const ADeviceID: string): TCameraDeviceInfo;
    function FindPhysicalDevice(const ADeviceID: string): TVideoCaptureDevice;
  public
    constructor Create;
    destructor Destroy; override;
    procedure SetActionObserver(const AObserver: IEventObserver);
    procedure RefreshDevices;
    procedure RefreshLocalDevices;
    procedure RefreshNetworkSources;
    function AddRecognizedCamera(const ADeviceID: string): TCamera;
    function AddRecognizedLocalCamera(const ADevicePath: string): TCamera;
    function AddRecorder(const AName, AHost: string;
      const AProfile: TRecorderProfile): TCameraRecorder;
    function AddRecorderChannel(ARecorder: TCameraRecorder;
      const AChannel, AStreamIndex: Integer): TCamera;
    procedure RemoveCamera(ACamera: TCamera);
    procedure RemoveRecorder(ARecorder: TCameraRecorder);
    function FindByName(const AName: string): TCamera;
    function FindCameraByName(const AName: string): TCamera;
    function FindByDeviceID(const ADeviceID: string): TCamera;
    function FindByDevicePath(const ADevicePath: string): TCamera;
    function FindRecorderByName(const AName: string): TCameraRecorder;
    function BuildMJPEGURI(ACamera: TCamera): string;
    function BuildRTSPURI(ACamera: TCamera): string;
    function BuildSnapshotURI(ACamera: TCamera): string;
    function DetectHTTPURLs(ACamera: TCamera; out AMJPEGURL,
      ASnapshotURL, AError: string): Boolean;
    function TestCameraConnection(ACamera: TCamera;
      out AError: string): Boolean;
    procedure ApplySettings(ACamera: TCamera);
    procedure StartPreview(ACamera: TCamera); overload;
    procedure StartPreview(ACamera: TCamera;
      const AOnFrame: TCameraFrameReadyProc); overload;
    procedure StopPreview(ACamera: TCamera);
    procedure Capture(ACamera: TCamera;
      const AOnReady: TCameraFrameReadyProc);
    function GetAvailableCaptureSettings(
      ACamera: TCamera): TArray<TVideoCaptureSetting>;
    function TryGetFocusRange(ACamera: TCamera; out AMin, AMax, AStep,
      AValue: Integer): Boolean;
    procedure SetManualFocus(ACamera: TCamera; const AValue: Integer);
    function TryGetSharpnessRange(ACamera: TCamera;
      out AMin, AMax, AStep, AValue: Integer): Boolean;
    procedure SetManualSharpness(ACamera: TCamera;
      const AValue: Integer);
    procedure LoadFromStorage;
    procedure SaveToStorage;
    property Cameras: TObjectList<TCamera> read FCameras;
    property Recorders: TObjectList<TCameraRecorder> read FRecorders;
    property DetectedDevices: TObjectList<TCameraDeviceInfo> read FDetectedDevices;
  end;


function NormalizeRecorderRTSPTemplate(const AURL: string): string;

var
  CameraManager: TCameraManager;

implementation

uses
  IdAuthenticationDigest, System.DateUtils, System.Hash, System.NetEncoding,
  Xml.XMLDoc, Xml.XMLIntf, uCameraCredentials, uProjectSettings, uProtocols;

const CAMERA_STORAGE = 'Cameras';

function NormalizeRecorderRTSPTemplate(const AURL: string): string;
var
  LowerURL: string;
  ChannelMarkerPos: Integer;
  StreamMarkerPos: Integer;
  LiveMarkerPos: Integer;
begin
  Result := Trim(AURL);
  if (Result = '') or ContainsText(Result, '{channel}') then
    Exit;

  { Uniview/XVR URLs returned for one channel contain literal c1/s2 parts.
    Convert that standard path back to a recorder-wide template regardless
    of the selected UI profile. }
  LowerURL := LowerCase(Result);
  ChannelMarkerPos := Pos('/unicast/c', LowerURL);
  if ChannelMarkerPos = 0 then
    Exit;
  StreamMarkerPos := PosEx('/s', LowerURL,
    ChannelMarkerPos + Length('/unicast/c'));
  if StreamMarkerPos = 0 then
    Exit;
  LiveMarkerPos := PosEx('/live', LowerURL, StreamMarkerPos + 2);
  if LiveMarkerPos = 0 then
    Exit;

  Result := Copy(Result, 1,
    ChannelMarkerPos + Length('/unicast/c') - 1) +
    '{channel}/s{stream}' + Copy(Result, LiveMarkerPos, MaxInt);
end;

procedure CameraProtocolLog(const ACategory: EProtocolCategory;
  const AName, ADescription, AParams: string);
begin
  if ProtocolManager <> nil then
    ProtocolManager.AddMessage(ACategory, psParameters, AName,
      ADescription, AParams);
end;

function DigestHeaderValue(const AHeader, AName: string): string;
var
  HeaderLower: string;
  NameLower: string;
  P: Integer;
  StartPos: Integer;
begin
  Result := '';
  HeaderLower := LowerCase(AHeader);
  NameLower := LowerCase(AName) + '=';
  P := Pos(NameLower, HeaderLower);
  if P = 0 then
    Exit;
  StartPos := P + Length(NameLower);
  if (StartPos <= Length(AHeader)) and (AHeader[StartPos] = '"') then
  begin
    Inc(StartPos);
    P := StartPos;
    while (P <= Length(AHeader)) and (AHeader[P] <> '"') do
      Inc(P);
    Result := Copy(AHeader, StartPos, P - StartPos);
  end
  else
  begin
    P := StartPos;
    while (P <= Length(AHeader)) and not CharInSet(AHeader[P], [',', ' ']) do
      Inc(P);
    Result := Copy(AHeader, StartPos, P - StartPos);
  end;
end;

function DigestRequestTarget(const AURL: string): string;
var
  P: Integer;
begin
  P := Pos('://', AURL);
  if P > 0 then
    P := PosEx('/', AURL, P + 3)
  else
    P := Pos('/', AURL);
  if P > 0 then
    Result := Copy(AURL, P, MaxInt)
  else
    Result := '/';
end;

function MD5Hex(const AValue: string): string;
begin
  Result := LowerCase(THashMD5.GetHashString(AValue));
end;

function BuildDigestAuthorization(const AChallenge, AMethod, AURL,
  AUserName, APassword, ACNonce: string; const ANonceCount: Cardinal;
  out AAuthorization,
  AError: string): Boolean;
var
  Realm: string;
  Nonce: string;
  Qop: string;
  Opaque: string;
  Algorithm: string;
  URI: string;
  CNonce: string;
  NonceCount: string;
  HA1: string;
  HA2: string;
  Response: string;
begin
  Result := False;
  AAuthorization := '';
  AError := '';
  Realm := DigestHeaderValue(AChallenge, 'realm');
  Nonce := DigestHeaderValue(AChallenge, 'nonce');
  Qop := DigestHeaderValue(AChallenge, 'qop');
  Opaque := DigestHeaderValue(AChallenge, 'opaque');
  Algorithm := DigestHeaderValue(AChallenge, 'algorithm');
  if Realm = '' then
  begin
    AError := 'В Digest challenge отсутствует realm';
    Exit;
  end;
  if Nonce = '' then
  begin
    AError := 'В Digest challenge отсутствует nonce';
    Exit;
  end;
  if (Algorithm <> '') and not SameText(Algorithm, 'MD5') then
  begin
    AError := 'Неподдерживаемый Digest algorithm: ' + Algorithm;
    Exit;
  end;
  if (Qop <> '') and not ContainsText(Qop, 'auth') then
  begin
    AError := 'Неподдерживаемый Digest qop: ' + Qop;
    Exit;
  end;

  URI := DigestRequestTarget(AURL);
  CNonce := ACNonce;
  if CNonce = '' then
  begin
    AError := 'Не задан Digest cnonce';
    Exit;
  end;
  NonceCount := LowerCase(IntToHex(ANonceCount, 8));
  HA1 := MD5Hex(AUserName + ':' + Realm + ':' + APassword);
  HA2 := MD5Hex(AMethod + ':' + URI);
  if Qop <> '' then
    Response := MD5Hex(HA1 + ':' + Nonce + ':' + NonceCount + ':' +
      CNonce + ':auth:' + HA2)
  else
    Response := MD5Hex(HA1 + ':' + Nonce + ':' + HA2);

  AAuthorization := 'Digest username="' + AUserName + '", realm="' +
    Realm + '", nonce="' + Nonce + '", uri="' + URI +
    '", response="' + Response + '"';
  if Algorithm <> '' then
    AAuthorization := AAuthorization + ', algorithm=' + Algorithm;
  if Qop <> '' then
    AAuthorization := AAuthorization + ', qop=auth, nc=' + NonceCount +
      ', cnonce="' + CNonce + '"';
  if Opaque <> '' then
    AAuthorization := AAuthorization + ', opaque="' + Opaque + '"';
  Result := True;
end;

function NewDigestCNonce: string;
var
  G: TGUID;
begin
  CreateGUID(G);
  Result := StringReplace(StringReplace(GUIDToString(G), '{', '',
    [rfReplaceAll]), '}', '', [rfReplaceAll]);
  Result := StringReplace(Result, '-', '', [rfReplaceAll]);
end;

function ONVIFActionName(const AAction: string): string;
var
  P: Integer;
begin
  Result := AAction;
  P := LastDelimiter('/#', Result);
  if P > 0 then
    Delete(Result, 1, P);
end;

function ProtocolExcerpt(const AText: string): string;
begin
  Result := StringReplace(AText, #13, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #10, ' ', [rfReplaceAll]);
  Result := Trim(Result);
  if Length(Result) > 1000 then
    Result := Copy(Result, 1, 1000) + '...';
end;

type
  { Internal silent signal used only to stop an MJPEG probe after its first
    complete frame. EAbort prevents the debugger treating normal probe
    completion as an application failure. }
  EJPEGReceived = class(EAbort);
  TJPEGDataProc = reference to procedure(const AData: TBytes);

  TMJPEGStream = class(TStream)
  private
    FBuffer: TBytes;
    FOnJPEG: TJPEGDataProc;
    FStopAfterFirst: Boolean;
    function FindMarker(const AFirst, ASecond: Byte;
      const AStart: Integer): Integer;
    procedure RemovePrefix(const ACount: Integer);
    procedure ProcessBuffer;
  public
    constructor Create(const AOnJPEG: TJPEGDataProc;
      const AStopAfterFirst: Boolean);
    function Read(var Buffer; Count: Longint): Longint; override;
    function Write(const Buffer; Count: Longint): Longint; override;
    function Seek(const Offset: Int64;
      Origin: TSeekOrigin): Int64; override;
  end;

  TONVIFClient = class
  private
    FDeviceServiceURL: string;
    FUserName: string;
    FPassword: string;
    function SecurityHeader: string;
    function PostSOAP(const AURL, ASOAPAction, ABody: string;
      out AResponse, AError: string): Boolean;
    function GetMediaServiceURL(out AURL, AError: string): Boolean;
    function GetProfileTokens(const AMediaURL: string;
      AProfiles: TStrings; out AError: string): Boolean;
    function GetSnapshotURL(const AMediaURL, AProfileToken: string;
      out AURL, AError: string): Boolean;
    function GetStreamURL(const AMediaURL, AProfileToken: string;
      out AURL, AError: string): Boolean;
  public
    constructor Create(const ADeviceServiceURL, AUserName,
      APassword: string);
    function DiscoverSnapshot(const AChannel, AStreamIndex,
      AChannelCount: Integer; out AURL, AError: string): Boolean;
    function DiscoverStream(const AChannel, AStreamIndex,
      AChannelCount: Integer; out AURL, AError: string): Boolean;
  end;

constructor TMJPEGStream.Create(const AOnJPEG: TJPEGDataProc;
  const AStopAfterFirst: Boolean);
begin
  inherited Create;
  FOnJPEG := AOnJPEG;
  FStopAfterFirst := AStopAfterFirst;
end;

function TMJPEGStream.Read(var Buffer; Count: Longint): Longint;
begin
  Result := 0;
end;

function TMJPEGStream.Seek(const Offset: Int64;
  Origin: TSeekOrigin): Int64;
begin
  Result := 0;
end;

function TMJPEGStream.FindMarker(const AFirst, ASecond: Byte;
  const AStart: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := Max(0, AStart) to Length(FBuffer) - 2 do
    if (FBuffer[I] = AFirst) and (FBuffer[I + 1] = ASecond) then
      Exit(I);
end;

procedure TMJPEGStream.RemovePrefix(const ACount: Integer);
var
  Remaining: Integer;
begin
  if ACount <= 0 then
    Exit;
  Remaining := Length(FBuffer) - ACount;
  if Remaining <= 0 then
  begin
    SetLength(FBuffer, 0);
    Exit;
  end;
  Move(FBuffer[ACount], FBuffer[0], Remaining);
  SetLength(FBuffer, Remaining);
end;

procedure TMJPEGStream.ProcessBuffer;
const
  CMaxBuffer = 16 * 1024 * 1024;
var
  StartPos, EndPos, FrameLength: Integer;
  JPEG: TBytes;
begin
  while True do
  begin
    StartPos := FindMarker($FF, $D8, 0);
    if StartPos < 0 then
    begin
      if Length(FBuffer) > CMaxBuffer then
        SetLength(FBuffer, 0);
      Exit;
    end;
    EndPos := FindMarker($FF, $D9, StartPos + 2);
    if EndPos < 0 then
    begin
      if StartPos > 0 then
        RemovePrefix(StartPos);
      if Length(FBuffer) > CMaxBuffer then
        SetLength(FBuffer, 0);
      Exit;
    end;
    FrameLength := EndPos - StartPos + 2;
    SetLength(JPEG, FrameLength);
    Move(FBuffer[StartPos], JPEG[0], FrameLength);
    RemovePrefix(EndPos + 2);
    if Assigned(FOnJPEG) then
      FOnJPEG(JPEG);
    if FStopAfterFirst then
      raise EJPEGReceived.Create('JPEG received');
  end;
end;

function TMJPEGStream.Write(const Buffer; Count: Longint): Longint;
var
  OldLength: Integer;
begin
  Result := Count;
  if Count <= 0 then
    Exit;
  OldLength := Length(FBuffer);
  SetLength(FBuffer, OldLength + Count);
  Move(Buffer, FBuffer[OldLength], Count);
  ProcessBuffer;
end;

function XMLLocalName(const ANode: IXMLNode): string;
var
  P: Integer;
begin
  Result := '';
  if ANode = nil then
    Exit;
  Result := ANode.NodeName;
  P := Pos(':', Result);
  if P > 0 then
    Delete(Result, 1, P);
end;

function FindXMLNode(const ARoot: IXMLNode;
  const ALocalName: string): IXMLNode;
var
  I: Integer;
begin
  Result := nil;
  if ARoot = nil then
    Exit;
  if SameText(XMLLocalName(ARoot), ALocalName) then
    Exit(ARoot);
  for I := 0 to ARoot.ChildNodes.Count - 1 do
  begin
    Result := FindXMLNode(ARoot.ChildNodes[I], ALocalName);
    if Result <> nil then
      Exit;
  end;
end;

function XMLText(const AXML, ALocalName: string): string;
var
  Doc: IXMLDocument;
  Node: IXMLNode;
begin
  Result := '';
  if Trim(AXML) = '' then
    Exit;
  Doc := LoadXMLData(AXML);
  Node := FindXMLNode(Doc.DocumentElement, ALocalName);
  if Node <> nil then
    Result := Trim(Node.Text);
end;

function XMLEscape(const AValue: string): string;
begin
  Result := StringReplace(AValue, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
  Result := StringReplace(Result, '''', '&apos;', [rfReplaceAll]);
end;

constructor TONVIFClient.Create(const ADeviceServiceURL, AUserName,
  APassword: string);
begin
  inherited Create;
  FDeviceServiceURL := Trim(ADeviceServiceURL);
  FUserName := AUserName;
  FPassword := APassword;
end;

function TONVIFClient.SecurityHeader: string;
var
  Nonce, CreatedBytes, PasswordBytes, DigestInput, Digest: TBytes;
  G: TGUID;
  Created, Nonce64, Digest64: string;
  P: Integer;
  HashStream: TBytesStream;
begin
  Result := '';
  if FUserName = '' then
    Exit;
  CreateGUID(G);
  SetLength(Nonce, SizeOf(G));
  Move(G, Nonce[0], SizeOf(G));
  Created := FormatDateTime('yyyy"-"mm"-"dd"T"hh":"nn":"ss"Z"',
    TTimeZone.Local.ToUniversalTime(Now));
  CreatedBytes := TEncoding.UTF8.GetBytes(Created);
  PasswordBytes := TEncoding.UTF8.GetBytes(FPassword);
  SetLength(DigestInput, Length(Nonce) + Length(CreatedBytes) +
    Length(PasswordBytes));
  P := 0;
  if Length(Nonce) > 0 then
  begin
    Move(Nonce[0], DigestInput[P], Length(Nonce));
    Inc(P, Length(Nonce));
  end;
  if Length(CreatedBytes) > 0 then
  begin
    Move(CreatedBytes[0], DigestInput[P], Length(CreatedBytes));
    Inc(P, Length(CreatedBytes));
  end;
  if Length(PasswordBytes) > 0 then
    Move(PasswordBytes[0], DigestInput[P], Length(PasswordBytes));
  HashStream := TBytesStream.Create(DigestInput);
  try
    Digest := THashSHA1.GetHashBytes(HashStream);
  finally
    HashStream.Free;
  end;
  Nonce64 := TNetEncoding.Base64.EncodeBytesToString(Nonce);
  Digest64 := TNetEncoding.Base64.EncodeBytesToString(Digest);
  Result :=
    '<s:Header><wsse:Security s:mustUnderstand="1">' +
    '<wsse:UsernameToken><wsse:Username>' + XMLEscape(FUserName) +
    '</wsse:Username><wsse:Password Type="http://docs.oasis-open.org/' +
    'wss/2004/01/oasis-200401-wss-username-token-profile-1.0' +
    '#PasswordDigest">' + Digest64 + '</wsse:Password>' +
    '<wsse:Nonce EncodingType="http://docs.oasis-open.org/wss/2004/' +
    '01/oasis-200401-wss-soap-message-security-1.0#Base64Binary">' +
    Nonce64 + '</wsse:Nonce><wsu:Created>' + Created +
    '</wsu:Created></wsse:UsernameToken></wsse:Security></s:Header>';
end;

function TONVIFClient.PostSOAP(const AURL, ASOAPAction, ABody: string;
  out AResponse, AError: string): Boolean;
const
  EnvelopeStart =
    '<s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/" ' +
    'xmlns:wsse="http://docs.oasis-open.org/wss/2004/01/oasis-200401-' +
    'wss-wssecurity-secext-1.0.xsd" xmlns:wsu="http://docs.oasis-' +
    'open.org/wss/2004/01/oasis-200401-wss-wssecurity-utility-1.0.xsd">';
var
  HTTP: TIdHTTP;
  RequestStream, ResponseStream: TStringStream;
  SOAP, FaultText, FaultCode: string;
  Doc: IXMLDocument;
  FaultNode, FaultTextNode, FaultCodeNode: IXMLNode;
begin
  Result := False;
  AResponse := '';
  AError := '';
  CameraProtocolLog(pcProc, 'ONVIF.Request',
    'Отправка SOAP-запроса',
    Format('Action=%s; URL=%s; User=%s; Password=%s; Auth=%s',
      [ONVIFActionName(ASOAPAction), AURL,
       IfThen(FUserName <> '', 'задан', 'не задан'),
       IfThen(FPassword <> '', 'задан', 'не задан'),
       IfThen(FUserName <> '', 'WSSE+HTTP', 'нет')]));
  SOAP := EnvelopeStart + SecurityHeader + '<s:Body>' + ABody +
    '</s:Body></s:Envelope>';
  HTTP := TIdHTTP.Create(nil);
  RequestStream := TStringStream.Create(SOAP, TEncoding.UTF8, False);
  ResponseStream := TStringStream.Create('', TEncoding.UTF8, False);
  try
    HTTP.ConnectTimeout := 4000;
    HTTP.ReadTimeout := 5000;
    HTTP.HandleRedirects := True;
    HTTP.HTTPOptions := HTTP.HTTPOptions +
      [hoInProcessAuth, hoNoProtocolErrorException];
    HTTP.Request.ContentType := 'text/xml; charset=utf-8';
    HTTP.Request.Accept := 'text/xml, application/soap+xml';
    HTTP.Request.CustomHeaders.Values['SOAPAction'] :=
      '"' + ASOAPAction + '"';
    HTTP.Request.UserAgent := 'FlowServiceX/ONVIF';
    HTTP.Request.Username := FUserName;
    HTTP.Request.Password := FPassword;
    try
      HTTP.Post(AURL, RequestStream, ResponseStream);
      AResponse := ResponseStream.DataString;
      CameraProtocolLog(pcProc, 'ONVIF.Response',
        'Получен SOAP-ответ',
        Format('Action=%s; HTTP=%d %s; Bytes=%d',
          [ONVIFActionName(ASOAPAction), HTTP.ResponseCode,
           HTTP.ResponseText, Length(AResponse)]));
      FaultText := '';
      FaultCode := '';
      FaultNode := nil;
      if Trim(AResponse) <> '' then
      begin
        try
          Doc := LoadXMLData(AResponse);
          FaultNode := FindXMLNode(Doc.DocumentElement, 'Fault');
          if FaultNode <> nil then
          begin
            FaultTextNode := FindXMLNode(FaultNode, 'faultstring');
            if FaultTextNode = nil then
              FaultTextNode := FindXMLNode(FaultNode, 'Text');
            if FaultTextNode <> nil then
              FaultText := Trim(FaultTextNode.Text);
            FaultCodeNode := FindXMLNode(FaultNode, 'faultcode');
            if FaultCodeNode = nil then
              FaultCodeNode := FindXMLNode(FaultNode, 'Value');
            if FaultCodeNode <> nil then
              FaultCode := Trim(FaultCodeNode.Text);
          end;
        except
          { A non-XML HTTP error is handled by ResponseCode below. }
          FaultNode := nil;
        end;
      end;
      if FaultNode <> nil then
      begin
        if FaultText = '' then
          FaultText := 'неизвестная SOAP-ошибка';
        if FaultCode <> '' then
          AError := Format('ONVIF SOAP Fault %s: %s',
            [FaultCode, FaultText])
        else
          AError := 'ONVIF SOAP Fault: ' + FaultText;
        CameraProtocolLog(pcError, 'ONVIF.Fault',
          'Регистратор вернул SOAP Fault',
          Format('Action=%s; HTTP=%d; Code=%s; Text=%s; Response=%s',
            [ONVIFActionName(ASOAPAction), HTTP.ResponseCode,
             FaultCode, FaultText, ProtocolExcerpt(AResponse)]));
        Exit;
      end;
      if HTTP.ResponseCode <> 200 then
      begin
        AError := Format('ONVIF HTTP %d %s',
          [HTTP.ResponseCode, HTTP.ResponseText]);
        CameraProtocolLog(pcError, 'ONVIF.HTTPError',
          'Ошибка HTTP при ONVIF-запросе',
          Format('Action=%s; URL=%s; HTTP=%d %s; ResponseBytes=%d; Response=%s',
            [ONVIFActionName(ASOAPAction), AURL, HTTP.ResponseCode,
             HTTP.ResponseText, Length(AResponse),
             ProtocolExcerpt(AResponse)]));
        Exit;
      end;
      Result := True;
    except
      on E: Exception do
      begin
        AError := 'ONVIF: ' + E.Message;
        CameraProtocolLog(pcError, 'ONVIF.Exception',
          'Исключение при ONVIF-запросе',
          Format('Action=%s; URL=%s; Class=%s; Message=%s',
            [ONVIFActionName(ASOAPAction), AURL,
             E.ClassName, E.Message]));
      end;
    end;
  finally
    ResponseStream.Free;
    RequestStream.Free;
    HTTP.Free;
  end;
end;

function TONVIFClient.GetMediaServiceURL(out AURL,
  AError: string): Boolean;
var
  Response: string;
  Doc: IXMLDocument;
  MediaNode, XAddrNode: IXMLNode;
begin
  AURL := '';
  Result := PostSOAP(FDeviceServiceURL,
    'http://www.onvif.org/ver10/device/wsdl/GetCapabilities',
    '<tds:GetCapabilities xmlns:tds="http://www.onvif.org/ver10/device/' +
    'wsdl"><tds:Category>Media</tds:Category></tds:GetCapabilities>',
    Response, AError);
  if not Result then
    Exit;
  Doc := LoadXMLData(Response);
  MediaNode := FindXMLNode(Doc.DocumentElement, 'Media');
  XAddrNode := FindXMLNode(MediaNode, 'XAddr');
  if XAddrNode <> nil then
    AURL := Trim(XAddrNode.Text);
  Result := AURL <> '';
  if not Result then
  begin
    AError := 'ONVIF не вернул адрес Media Service';
    CameraProtocolLog(pcError, 'ONVIF.MediaService',
      'Адрес Media Service отсутствует',
      'DeviceService=' + FDeviceServiceURL);
  end
  else
    CameraProtocolLog(pcProc, 'ONVIF.MediaService',
      'Получен адрес Media Service', 'URL=' + AURL);
end;

procedure CollectProfileTokens(const ANode: IXMLNode; AProfiles: TStrings);
var
  I: Integer;
  Token: string;
begin
  if ANode = nil then
    Exit;
  if SameText(XMLLocalName(ANode), 'Profiles') then
  begin
    Token := VarToStr(ANode.Attributes['token']);
    if Token <> '' then
      AProfiles.Add(Token);
  end;
  for I := 0 to ANode.ChildNodes.Count - 1 do
    CollectProfileTokens(ANode.ChildNodes[I], AProfiles);
end;

function TONVIFClient.GetProfileTokens(const AMediaURL: string;
  AProfiles: TStrings; out AError: string): Boolean;
var
  Response: string;
  Doc: IXMLDocument;
begin
  AProfiles.Clear;
  Result := PostSOAP(AMediaURL,
    'http://www.onvif.org/ver10/media/wsdl/GetProfiles',
    '<trt:GetProfiles xmlns:trt="http://www.onvif.org/ver10/media/wsdl"/>',
    Response, AError);
  if not Result then
    Exit;
  Doc := LoadXMLData(Response);
  CollectProfileTokens(Doc.DocumentElement, AProfiles);
  Result := AProfiles.Count > 0;
  if not Result then
  begin
    AError := 'ONVIF не вернул профили видеоканалов';
    CameraProtocolLog(pcError, 'ONVIF.Profiles',
      'Регистратор не вернул профили', 'MediaURL=' + AMediaURL);
  end
  else
    CameraProtocolLog(pcProc, 'ONVIF.Profiles',
      'Получены профили видеоканалов',
      Format('Count=%d; Tokens=%s',
        [AProfiles.Count, AProfiles.CommaText]));
end;

function TONVIFClient.GetSnapshotURL(const AMediaURL,
  AProfileToken: string; out AURL, AError: string): Boolean;
var
  Response: string;
begin
  AURL := '';
  Result := PostSOAP(AMediaURL,
    'http://www.onvif.org/ver10/media/wsdl/GetSnapshotUri',
    '<trt:GetSnapshotUri xmlns:trt="http://www.onvif.org/ver10/media/' +
    'wsdl"><trt:ProfileToken>' + XMLEscape(AProfileToken) +
    '</trt:ProfileToken></trt:GetSnapshotUri>', Response, AError);
  if not Result then
    Exit;
  AURL := XMLText(Response, 'Uri');
  Result := AURL <> '';
  if not Result then
  begin
    AError := 'ONVIF GetSnapshotUri не вернул ссылку';
    CameraProtocolLog(pcError, 'ONVIF.SnapshotUri',
      'GetSnapshotUri не вернул URI',
      Format('MediaURL=%s; ProfileToken=%s',
        [AMediaURL, AProfileToken]));
  end
  else
    CameraProtocolLog(pcProc, 'ONVIF.SnapshotUri',
      'Получен Snapshot URI',
      Format('ProfileToken=%s; URI=%s', [AProfileToken, AURL]));
end;

function TONVIFClient.GetStreamURL(const AMediaURL,
  AProfileToken: string; out AURL, AError: string): Boolean;
var
  Response: string;
begin
  AURL := '';
  Result := PostSOAP(AMediaURL,
    'http://www.onvif.org/ver10/media/wsdl/GetStreamUri',
    '<trt:GetStreamUri xmlns:trt="http://www.onvif.org/ver10/media/' +
    'wsdl" xmlns:tt="http://www.onvif.org/ver10/schema">' +
    '<trt:StreamSetup><tt:Stream>RTP-Unicast</tt:Stream>' +
    '<tt:Transport><tt:Protocol>RTSP</tt:Protocol></tt:Transport>' +
    '</trt:StreamSetup><trt:ProfileToken>' +
    XMLEscape(AProfileToken) + '</trt:ProfileToken></trt:GetStreamUri>',
    Response, AError);
  if not Result then
    Exit;
  AURL := XMLText(Response, 'Uri');
  Result := StartsText('rtsp://', AURL);
  if not Result then
  begin
    AError := 'ONVIF GetStreamUri не вернул RTSP-ссылку';
    CameraProtocolLog(pcError, 'ONVIF.StreamUri',
      'GetStreamUri не вернул RTSP URI',
      Format('MediaURL=%s; ProfileToken=%s; URI=%s',
        [AMediaURL, AProfileToken, AURL]));
  end
  else
    CameraProtocolLog(pcInfo, 'ONVIF.StreamUri',
      'Получен RTSP URI',
      Format('ProfileToken=%s; URI=%s', [AProfileToken, AURL]));
end;

function TONVIFClient.DiscoverSnapshot(const AChannel, AStreamIndex,
  AChannelCount: Integer; out AURL, AError: string): Boolean;
var
  MediaURL: string;
  Profiles: TStringList;
  ProfileIndex, StreamsPerChannel, StreamNumber: Integer;
begin
  Result := False;
  AURL := '';
  CameraProtocolLog(pcAction, 'ONVIF.DiscoverSnapshot',
    'Начато обнаружение Snapshot URI',
    Format('DeviceService=%s; Channel=%d; Stream=%d; ChannelCount=%d; User=%s; Password=%s',
      [FDeviceServiceURL, AChannel, AStreamIndex, AChannelCount,
       IfThen(FUserName <> '', 'задан', 'не задан'),
       IfThen(FPassword <> '', 'задан', 'не задан')]));
  if not GetMediaServiceURL(MediaURL, AError) then
  begin
    CameraProtocolLog(pcError, 'ONVIF.DiscoverSnapshot',
      'Не удалось получить Media Service', 'Error=' + AError);
    Exit;
  end;
  Profiles := TStringList.Create;
  try
    if not GetProfileTokens(MediaURL, Profiles, AError) then
    begin
      CameraProtocolLog(pcError, 'ONVIF.DiscoverSnapshot',
        'Не удалось получить профили', 'Error=' + AError);
      Exit;
    end;
    StreamsPerChannel := 1;
    if AChannelCount > 0 then
      StreamsPerChannel := Max(1, Profiles.Count div AChannelCount);
    StreamNumber := EnsureRange(AStreamIndex, 1, StreamsPerChannel);
    ProfileIndex := (EnsureRange(AChannel, 1, Max(1, AChannelCount)) - 1) *
      StreamsPerChannel + StreamNumber - 1;
    if ProfileIndex >= Profiles.Count then
      ProfileIndex := EnsureRange(AChannel - 1, 0, Profiles.Count - 1);
    CameraProtocolLog(pcProc, 'ONVIF.ProfileSelected',
      'Выбран профиль видеоканала',
      Format('Channel=%d; Stream=%d; StreamsPerChannel=%d; Index=%d; Token=%s',
        [AChannel, AStreamIndex, StreamsPerChannel, ProfileIndex,
         Profiles[ProfileIndex]]));
    Result := GetSnapshotURL(MediaURL, Profiles[ProfileIndex],
      AURL, AError);
    if Result then
      CameraProtocolLog(pcInfo, 'ONVIF.DiscoverSnapshot',
        'Snapshot URI успешно обнаружен',
        Format('Channel=%d; Stream=%d; URI=%s',
          [AChannel, AStreamIndex, AURL]))
    else
      CameraProtocolLog(pcError, 'ONVIF.DiscoverSnapshot',
        'Не удалось получить Snapshot URI',
        Format('Channel=%d; Stream=%d; Error=%s',
          [AChannel, AStreamIndex, AError]));
  finally
    Profiles.Free;
  end;
end;

function TONVIFClient.DiscoverStream(const AChannel, AStreamIndex,
  AChannelCount: Integer; out AURL, AError: string): Boolean;
var
  MediaURL: string;
  Profiles: TStringList;
  ProfileIndex, StreamsPerChannel, StreamNumber: Integer;
begin
  Result := False;
  AURL := '';
  CameraProtocolLog(pcAction, 'ONVIF.DiscoverStream',
    'Начато обнаружение RTSP URI',
    Format('DeviceService=%s; Channel=%d; Stream=%d; ChannelCount=%d',
      [FDeviceServiceURL, AChannel, AStreamIndex, AChannelCount]));
  if not GetMediaServiceURL(MediaURL, AError) then
    Exit;
  Profiles := TStringList.Create;
  try
    if not GetProfileTokens(MediaURL, Profiles, AError) then
      Exit;
    StreamsPerChannel := 1;
    if AChannelCount > 0 then
      StreamsPerChannel := Max(1, Profiles.Count div AChannelCount);
    StreamNumber := EnsureRange(AStreamIndex, 1, StreamsPerChannel);
    ProfileIndex := (EnsureRange(AChannel, 1, Max(1, AChannelCount)) - 1) *
      StreamsPerChannel + StreamNumber - 1;
    if ProfileIndex >= Profiles.Count then
      ProfileIndex := EnsureRange(AChannel - 1, 0, Profiles.Count - 1);
    CameraProtocolLog(pcProc, 'ONVIF.StreamProfileSelected',
      'Выбран ONVIF-профиль RTSP',
      Format('Channel=%d; Stream=%d; Index=%d; Token=%s',
        [AChannel, AStreamIndex, ProfileIndex, Profiles[ProfileIndex]]));
    Result := GetStreamURL(MediaURL, Profiles[ProfileIndex], AURL, AError);
  finally
    Profiles.Free;
  end;
end;

constructor TCameraHTTPBackend.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FSnapshotInterval := 500;
  FMode := chmNone;
end;

destructor TCameraHTTPBackend.Destroy;
begin
  FDestroying := True;
  Stop;
  FLock.Free;
  inherited;
end;

procedure TCameraHTTPBackend.ConfigureHTTP(AHTTP: TIdHTTP);
begin
  // Snapshot polling must never hold preview shutdown for many seconds.
  // A normal XVR301 response arrives in less than one second; a request
  // exceeding this limit is abandoned and retried with a clean client.
  AHTTP.ConnectTimeout := 2000;
  AHTTP.ReadTimeout := 2000;
  AHTTP.HandleRedirects := True;
  AHTTP.Request.UserAgent := 'FlowServiceX/CameraHTTP';
  AHTTP.Request.Username := FUserName;
  AHTTP.Request.Password := FPassword;
  AHTTP.OnAuthorization := HTTPAuthorization;
  AHTTP.OnSelectAuthorization := HTTPSelectAuthorization;
  AHTTP.HTTPOptions := AHTTP.HTTPOptions +
    [hoInProcessAuth, hoNoProtocolErrorException];
end;

procedure TCameraHTTPBackend.HTTPSelectAuthorization(Sender: TObject;
  var AuthenticationClass: TIdAuthenticationClass;
  AuthInfo: TIdHeaderList);
var
  Scheme: string;
  SelectedScheme: string;
begin
  Scheme := '';
  if AuthInfo <> nil then
    Scheme := Trim(AuthInfo.Text);
  if ContainsText(Scheme, 'Digest') then
    AuthenticationClass := TIdDigestAuthentication;
  if Assigned(AuthenticationClass) then
    SelectedScheme := AuthenticationClass.ClassName
  else
    SelectedScheme := 'не выбрана';
  CameraProtocolLog(pcProc, 'Camera.HTTPAuthScheme',
    'Выбрана схема HTTP-аутентификации Snapshot',
    Format('Offered=%s; Selected=%s; User=%s; Password=%s',
      [StringReplace(Scheme, sLineBreak, ' ', [rfReplaceAll]),
       SelectedScheme,
       IfThen(Trim(FUserName) <> '', 'задан', 'не задан'),
       IfThen(FPassword <> '', 'задан', 'не задан')]));
end;

procedure TCameraHTTPBackend.HTTPAuthorization(Sender: TObject;
  Authentication: TIdAuthentication; var Handled: Boolean);
begin
  Authentication.Username := FUserName;
  Authentication.Password := FPassword;
  Handled := Trim(FUserName) <> '';
  CameraProtocolLog(pcProc, 'Camera.HTTPAuthorization',
    'Обработан запрос HTTP-аутентификации',
    Format('AuthenticationClass=%s; User=%s; Password=%s; Handled=%s',
      [Authentication.ClassName,
       IfThen(Trim(FUserName) <> '', 'задан', 'не задан'),
       IfThen(FPassword <> '', 'задан', 'не задан'),
       BoolToStr(Handled, True)]));
end;

function TCameraHTTPBackend.DownloadSnapshot(AHTTP: TIdHTTP;
  const AURL: string; out AData: TBytes): Boolean;
var
  Stream: TMemoryStream;
  Bitmap: FMX.Graphics.TBitmap;
  SavedOptions: TIdHTTPOptions;
  Challenge: string;
  Authorization: string;
  DigestError: string;
begin
  Result := False;
  SetLength(AData, 0);
  if Trim(AURL) = '' then
    Exit;
  Stream := TMemoryStream.Create;
  Bitmap := FMX.Graphics.TBitmap.Create;
  try
    SavedOptions := AHTTP.HTTPOptions;
    AHTTP.HTTPOptions := AHTTP.HTTPOptions - [hoInProcessAuth];
    try
      // XVR301 marks the previous nonce as stale for the next Snapshot.
      // Start without the cached Authorization header and keep this socket
      // alive for the authenticated retry.  Thus one frame needs only one
      // TCP connection instead of two consecutive connections.
      AHTTP.Request.CustomHeaders.Values['Authorization'] := '';
      AHTTP.Request.Connection := 'keep-alive';
      AHTTP.Get(AURL, Stream);
      if not FRunning then
        Exit;
      if (AHTTP.ResponseCode = 401) and (Trim(FUserName) <> '') then
      begin
        Challenge := Trim(AHTTP.Response.WWWAuthenticate.Text);
        FDigestChallenge := Challenge;
        FDigestCNonce := NewDigestCNonce;
        FDigestNonceCount := 1;
        DigestError := '';
        if ContainsText(Challenge, 'Digest') and
           BuildDigestAuthorization(Challenge, 'GET', AURL, FUserName,
             FPassword, FDigestCNonce, FDigestNonceCount, Authorization,
             DigestError) then
        begin
          CameraProtocolLog(pcProc, 'Camera.HTTPDigestRequest',
            'Snapshot-запрос повторён с новой Digest-авторизацией',
            Format('URL=%s; Realm=%s; Qop=%s; Algorithm=%s; User=%s',
              [AURL, DigestHeaderValue(Challenge, 'realm'),
               DigestHeaderValue(Challenge, 'qop'),
               DigestHeaderValue(Challenge, 'algorithm'), FUserName]));
          Stream.Clear;
          AHTTP.Request.CustomHeaders.Values['Authorization'] :=
            Authorization;
          // Close only after the authenticated image response.  The next
          // frame must obtain a fresh nonce and will open a clean socket.
          AHTTP.Request.Connection := 'close';
          if not FRunning then
            Exit;
          AHTTP.Get(AURL, Stream);
          CameraProtocolLog(pcProc, 'Camera.HTTPDigestResult',
            'Получен ответ на Digest Snapshot-запрос',
            Format('URL=%s; HTTP=%d %s; Bytes=%d',
              [AURL, AHTTP.ResponseCode, AHTTP.ResponseText, Stream.Size]));
        end
        else if DigestError <> '' then
          CameraProtocolLog(pcWarning, 'Camera.HTTPDigestError',
            'Не удалось сформировать Digest-авторизацию Snapshot',
            Format('URL=%s; Error=%s', [AURL, DigestError]));
      end;
    finally
      AHTTP.Request.CustomHeaders.Values['Authorization'] := '';
      AHTTP.Request.Connection := '';
      AHTTP.HTTPOptions := SavedOptions;
    end;
    if AHTTP.ResponseCode <> 200 then
    begin
      FLastError := Format('HTTP %d %s',
        [AHTTP.ResponseCode, AHTTP.ResponseText]);
      if AHTTP.ResponseCode = 401 then
        CameraProtocolLog(pcWarning, 'Camera.HTTPUnauthorized',
          'Регистратор отклонил авторизацию Snapshot',
          Format('URL=%s; WWW-Authenticate=%s; User=%s; Password=%s',
            [AURL,
             StringReplace(Trim(AHTTP.Response.WWWAuthenticate.Text),
               sLineBreak, ' ', [rfReplaceAll]),
             IfThen(Trim(FUserName) <> '', 'задан', 'не задан'),
             IfThen(FPassword <> '', 'задан', 'не задан')]));
      Exit;
    end;
    if Stream.Size = 0 then
      raise EInvalidOpException.Create('Сервер вернул пустой снимок');
    if Stream.Size > MaxInt then
      raise EInvalidOpException.Create('Снимок слишком большой');
    Stream.Position := 0;
    Bitmap.LoadFromStream(Stream);
    if Bitmap.IsEmpty then
      raise EInvalidOpException.Create('Ответ не является изображением');
    SetLength(AData, Integer(Stream.Size));
    Stream.Position := 0;
    Stream.ReadBuffer(AData[0], Length(AData));
    Result := True;
  finally
    Bitmap.Free;
    Stream.Free;
  end;
end;

procedure TCameraHTTPBackend.SubmitJPEG(const AData: TBytes);
var
  NeedQueue: Boolean;
begin
  if Length(AData) = 0 then
    Exit;
  NeedQueue := False;
  FLock.Acquire;
  try
    if FRunning and not FDestroying then
    begin
      FLatestJPEG := System.Copy(AData, 0, Length(AData));
      if not FDispatchQueued then
      begin
        FDispatchQueued := True;
        NeedQueue := True;
      end;
    end;
  finally
    FLock.Release;
  end;
  if NeedQueue then
    TThread.ForceQueue(nil, DeliverLatestFrame);
end;

procedure TCameraHTTPBackend.DeliverLatestFrame;
var
  Data: TBytes;
  Callback: THTTPBitmapReadyProc;
  Stream: TBytesStream;
  Bitmap: FMX.Graphics.TBitmap;
begin
  FLock.Acquire;
  try
    FDispatchQueued := False;
    if FDestroying or not FRunning or (Length(FLatestJPEG) = 0) then
      Exit;
    Data := System.Copy(FLatestJPEG, 0, Length(FLatestJPEG));
    Callback := FOnFrame;
  finally
    FLock.Release;
  end;
  if not Assigned(Callback) then
    Exit;
  Stream := TBytesStream.Create(Data);
  Bitmap := FMX.Graphics.TBitmap.Create;
  try
    Bitmap.LoadFromStream(Stream);
    if not Bitmap.IsEmpty then
      Callback(Bitmap);
  finally
    Bitmap.Free;
    Stream.Free;
  end;
end;

procedure TCameraHTTPBackend.Execute;
var
  HTTP: TIdHTTP;
  MJPEGStream: TMJPEGStream;
  Snapshot: TBytes;
  SleepInterval: Cardinal;
begin
  HTTP := TIdHTTP.Create(nil);
  FLock.Acquire;
  try
    FHTTP := HTTP;
  finally
    FLock.Release;
  end;
  try
    ConfigureHTTP(HTTP);
    if Trim(FMJPEGURL) <> '' then
    begin
      FMode := chmMJPEG;
      MJPEGStream := TMJPEGStream.Create(
        procedure(const AData: TBytes)
        begin
          SubmitJPEG(AData);
        end, False);
      try
        try
          HTTP.Get(FMJPEGURL, MJPEGStream);
        except
          on E: Exception do
            if FRunning then
              FLastError := 'MJPEG: ' + E.Message;
        end;
      finally
        MJPEGStream.Free;
      end;
    end;

    if FRunning and (Trim(FSnapshotURL) <> '') then
    begin
      FMode := chmSnapshot;
      while FRunning do
      begin
        SleepInterval := FSnapshotInterval;
        try
          if DownloadSnapshot(HTTP, FSnapshotURL, Snapshot) then
          begin
            FLastError := '';
            SubmitJPEG(Snapshot);
          end;
        except
          on E: Exception do
          begin
            FLastError := 'Snapshot: ' + E.Message;
            // A failed socket must not cause a tight reconnect loop.  The
            // configured fast interval is restored immediately after the
            // next successful frame.
            if SleepInterval < 500 then
              SleepInterval := 500;
            CameraProtocolLog(pcWarning, 'Camera.SnapshotError',
              'Ошибка получения Snapshot; будет выполнена повторная попытка',
              Format('URL=%s; ErrorClass=%s; Error=%s; RetryAfter=%d',
                [FSnapshotURL, E.ClassName, E.Message, SleepInterval]));

            // Do not reuse an Indy client whose socket was closed by the
            // recorder in the middle of a response.  Detach it first so
            // Stop cannot access an object being recreated by this thread.
            FLock.Acquire;
            try
              if FHTTP = HTTP then
                FHTTP := nil;
            finally
              FLock.Release;
            end;
            HTTP.Free;
            HTTP := TIdHTTP.Create(nil);
            ConfigureHTTP(HTTP);
            FLock.Acquire;
            try
              if FRunning then
                FHTTP := HTTP;
            finally
              FLock.Release;
            end;
          end;
        end;
        if not FRunning then
          Break;
        TThread.Sleep(SleepInterval);
      end;
    end;
  finally
    FLock.Acquire;
    try
      FHTTP := nil;
    finally
      FLock.Release;
    end;
    HTTP.Free;
  end;
end;

procedure TCameraHTTPBackend.Start(const AMJPEGURL, ASnapshotURL,
  AUserName, APassword: string; const ASnapshotInterval: Cardinal;
  const AOnFrame: THTTPBitmapReadyProc);
begin
  Stop;
  FDigestChallenge := '';
  FDigestCNonce := '';
  FDigestNonceCount := 0;
  if (Trim(AMJPEGURL) = '') and (Trim(ASnapshotURL) = '') then
    raise EArgumentException.Create(
      'Не задан ни MJPEG URL, ни Snapshot URL');
  if not Assigned(AOnFrame) then
    raise EArgumentNilException.Create('AOnFrame');
  FMJPEGURL := Trim(AMJPEGURL);
  FSnapshotURL := Trim(ASnapshotURL);
  FUserName := AUserName;
  FPassword := APassword;
  if ASnapshotInterval < 100 then
    FSnapshotInterval := 100
  else
    FSnapshotInterval := ASnapshotInterval;
  FOnFrame := AOnFrame;
  FLastError := '';
  FMode := chmNone;
  FRunning := True;
  FThread := TThread.CreateAnonymousThread(
    procedure
    begin
      Execute;
    end);
  FThread.FreeOnTerminate := False;
  FThread.Start;
end;

procedure TCameraHTTPBackend.Stop;
begin
  FRunning := False;
  FOnFrame := nil;
  if FThread <> nil then
    FThread.Terminate;
  if FThread <> nil then
  begin
    FThread.WaitFor;
    FreeAndNil(FThread);
  end;
  TThread.RemoveQueuedEvents(nil, DeliverLatestFrame);
  FLock.Acquire;
  try
    FDispatchQueued := False;
    SetLength(FLatestJPEG, 0);
    FMode := chmNone;
  finally
    FLock.Release;
  end;
end;

class function TCameraHTTPBackend.ProbeSnapshot(const AURL,
  AUserName, APassword: string; out AError: string): Boolean;
var
  Backend: TCameraHTTPBackend;
  HTTP: TIdHTTP;
  Data: TBytes;
begin
  Result := False;
  AError := '';
  Backend := TCameraHTTPBackend.Create;
  HTTP := TIdHTTP.Create(nil);
  try
    Backend.FUserName := AUserName;
    Backend.FPassword := APassword;
    Backend.ConfigureHTTP(HTTP);
    try
      Result := Backend.DownloadSnapshot(HTTP, AURL, Data);
      if not Result then
        AError := Backend.FLastError;
    except
      on E: Exception do
        AError := E.Message;
    end;
  finally
    HTTP.Free;
    Backend.Free;
  end;
end;

class function TCameraHTTPBackend.ProbeMJPEG(const AURL,
  AUserName, APassword: string; out AError: string): Boolean;
var
  Backend: TCameraHTTPBackend;
  HTTP: TIdHTTP;
  Stream: TMJPEGStream;
  FrameReceived: Boolean;
begin
  Result := False;
  FrameReceived := False;
  AError := '';
  Backend := TCameraHTTPBackend.Create;
  HTTP := TIdHTTP.Create(nil);
  Stream := TMJPEGStream.Create(
    procedure(const AData: TBytes)
    begin
      FrameReceived := Length(AData) > 0;
    end, True);
  try
    Backend.FUserName := AUserName;
    Backend.FPassword := APassword;
    Backend.ConfigureHTTP(HTTP);
    try
      HTTP.Get(AURL, Stream);
      if HTTP.ResponseCode = 200 then
        Result := FrameReceived
      else
        AError := Format('HTTP %d %s',
          [HTTP.ResponseCode, HTTP.ResponseText]);
    except
      on E: EJPEGReceived do
        Result := FrameReceived;
      on E: Exception do
        if not Result then
          AError := E.Message;
    end;
  finally
    Stream.Free;
    HTTP.Free;
    Backend.Free;
  end;
end;

class function TCameraHTTPBackend.DiscoverONVIFSnapshot(
  const ADeviceServiceURL, AUserName, APassword: string;
  const AChannel, AStreamIndex, AChannelCount: Integer;
  out ASnapshotURL, AError: string): Boolean;
var
  Client: TONVIFClient;
begin
  ASnapshotURL := '';
  AError := '';
  Client := TONVIFClient.Create(ADeviceServiceURL, AUserName, APassword);
  try
    try
      Result := Client.DiscoverSnapshot(AChannel, AStreamIndex,
        AChannelCount, ASnapshotURL, AError);
    except
      on E: Exception do
      begin
        Result := False;
        AError := 'ONVIF: ' + E.Message;
        CameraProtocolLog(pcError, 'ONVIF.DiscoveryException',
          'Исключение при обнаружении Snapshot URI',
          Format('DeviceService=%s; Class=%s; Message=%s',
            [ADeviceServiceURL, E.ClassName, E.Message]));
      end;
    end;
  finally
    Client.Free;
  end;
end;

class function TCameraHTTPBackend.DiscoverONVIFStream(
  const ADeviceServiceURL, AUserName, APassword: string;
  const AChannel, AStreamIndex, AChannelCount: Integer;
  out ARTSPURL, AError: string): Boolean;
var
  Client: TONVIFClient;
begin
  Result := False;
  ARTSPURL := '';
  AError := '';
  Client := TONVIFClient.Create(ADeviceServiceURL, AUserName, APassword);
  try
    try
      Result := Client.DiscoverStream(AChannel, AStreamIndex,
        AChannelCount, ARTSPURL, AError);
    except
      on E: Exception do
      begin
        Result := False;
        AError := 'ONVIF RTSP: ' + E.Message;
        CameraProtocolLog(pcError, 'ONVIF.StreamDiscoveryException',
          'Исключение при обнаружении RTSP URI',
          Format('DeviceService=%s; Class=%s; Message=%s',
            [ADeviceServiceURL, E.ClassName, E.Message]));
      end;
    end;
  finally
    Client.Free;
  end;
end;

constructor TCameraRecorder.Create(const AProfile: TRecorderProfile);
begin
  inherited Create;
  ApplyProfile(AProfile);
end;

procedure TCameraRecorder.ApplyProfile(const AProfile: TRecorderProfile);
begin
  FProfile := AProfile;
  if AProfile = rpUniviewXVR301Q3 then
  begin
    FHTTPPort := 80;
    FChannelCount := 4;
    FDefaultStreamIndex := 2;
    FRTSPURLTemplate :=
      'rtsp://{host}:554/unicast/c{channel}/s{stream}/live';
    FMJPEGURLTemplate :=
      'http://{host}:{port}/video/mjpeg/stream{stream}';
    FSnapshotURLTemplate :=
      'http://{host}:{port}/onvif-http/snapshot?channel={channel}';
    FSnapshotInterval := 500;
  end
  else
  begin
    if FHTTPPort = 0 then
      FHTTPPort := 80;
    if FRTSPURLTemplate = '' then
      FRTSPURLTemplate :=
        'rtsp://{host}:554/unicast/c{channel}/s{stream}/live';
    if FChannelCount = 0 then
      FChannelCount := 1;
    if FSnapshotInterval = 0 then
      FSnapshotInterval := 500;
  end;
end;

constructor TCameraActionNotification.Create(const AAction: TCameraAction;
  const AFrameReady: TCameraFrameReadyProc);
begin
  inherited Create(Ord(AAction));
  FrameReady := AFrameReady;
end;

constructor TCameraFrame.Create(const ABitmap: FMX.Graphics.TBitmap;
  const ARequestID: Int64);
begin
  inherited Create;
  FBitmap := FMX.Graphics.TBitmap.Create;
  FBitmap.Assign(ABitmap);
  FRequestID := ARequestID;
end;

destructor TCameraFrame.Destroy;
begin
  FBitmap.Free;
  inherited;
end;

constructor TCamera.Create(AManager: TCameraManager);
begin
  inherited Create;
  FManager := AManager;
  FSourceType := cstLocalDevice;
  FCaptureWidth := 1280;
  FCaptureHeight := 720;
  FFrameRate := 30;
  FAutoFocus := True;
  FAutoSharpness := True;
  FState := csStopped;
  FSignalAvailable := False;
  FCapture := nil;
  FFFmpegBackend := nil;
  FNetworkBackend := nil;
end;

destructor TCamera.Destroy;
begin
  FPreviewReady := nil;
  FPendingReady := nil;
  FreeAndNil(FFFmpegBackend);
  FreeAndNil(FNetworkBackend);
  if FCapture <> nil then
  begin
    FCapture.OnSampleBufferReady := nil;
    try
      FCapture.StopCapture;
    except
      { Освобождение камеры не должно прерываться ошибкой драйвера. }
    end;
  end;
  FCapture := nil;
  inherited;
end;

procedure TCamera.RequireAvailable;
begin
  if FSourceType = cstLocalDevice then
  begin
    if not FAvailable then
      raise EInvalidOpException.Create('Камера отключена или недоступна');
    Exit;
  end;

  { A network source is allowed to connect while Available=False: its
    availability is established after the first complete HTTP image. }
  if (FRecorder = nil) or (Trim(FRecorder.Host) = '') then
    raise EInvalidOpException.Create(
      'Для сетевой камеры не настроен регистратор');
end;

procedure TCamera.DoChange(const AAction: TCameraAction;
  const AFrameReady: TCameraFrameReadyProc);
begin
  NotifySyncOwned(notifyAction,
    TCameraActionNotification.Create(AAction, AFrameReady));
end;

procedure TCamera.DoApplySettings;
begin
  RequireAvailable;
  DoChange(caApplySettings);
end;

procedure TCamera.DoStartPreview;
begin
  DoStartPreview(nil);
end;

procedure TCamera.DoStartPreview(const AOnFrame: TCameraFrameReadyProc);
begin
  RequireAvailable;
  DoChange(caStartPreview, AOnFrame);
end;

procedure TCamera.DoStopPreview;
begin
  DoChange(caStopPreview);
end;

procedure TCamera.DoCapture(const AOnReady: TCameraFrameReadyProc);
begin
  RequireAvailable;
  if not Assigned(AOnReady) then
    raise EArgumentNilException.Create('AOnReady');
  DoChange(caCapture, AOnReady);
end;

function TCamera.GetAvailableCaptureSettings: TArray<TVideoCaptureSetting>;
begin
  RequireAvailable;
  Result := FManager.GetAvailableCaptureSettings(Self);
end;

function TCamera.TryGetFocusRange(out AMin, AMax, AStep,
  AValue: Integer): Boolean;
begin
  Result := FManager.TryGetFocusRange(Self, AMin, AMax, AStep, AValue);
end;

procedure TCamera.SetManualFocus(const AValue: Integer);
begin
  RequireAvailable;
  FManager.SetManualFocus(Self, AValue);
end;

function TCamera.TryGetSharpnessRange(out AMin, AMax, AStep,
  AValue: Integer): Boolean;
begin
  Result := FManager.TryGetSharpnessRange(
    Self, AMin, AMax, AStep, AValue);
end;

procedure TCamera.SetManualSharpness(const AValue: Integer);
begin
  RequireAvailable;
  FManager.SetManualSharpness(Self, AValue);
end;

constructor TCameraManager.Create;
begin
  inherited;
  FCameras := TObjectList<TCamera>.Create(True);
  FRecorders := TObjectList<TCameraRecorder>.Create(True);
  FDetectedDevices := TObjectList<TCameraDeviceInfo>.Create(True);
  FActionObserver := nil;
end;

destructor TCameraManager.Destroy;
var
  Camera: TCamera;
begin
  if Assigned(FActionObserver) then
    for Camera in FCameras do
      Camera.Unsubscribe(FActionObserver);
  FActionObserver := nil;
  FDetectedDevices.Free;
  FCameras.Free;
  FRecorders.Free;
  inherited;
end;

procedure TCameraManager.SetActionObserver(
  const AObserver: IEventObserver);
var
  Camera: TCamera;
begin
  if FActionObserver = AObserver then
    Exit;

  if Assigned(FActionObserver) then
    for Camera in FCameras do
      Camera.Unsubscribe(FActionObserver);

  FActionObserver := AObserver;

  if Assigned(FActionObserver) then
    for Camera in FCameras do
      Camera.Subscribe(FActionObserver);
end;

procedure TCameraManager.RefreshDevices;
var
  C: TCamera;
  Device: TCaptureDevice;
  Devices: TCaptureDeviceList;
  Info: TCameraDeviceInfo;
begin
  FDetectedDevices.Clear;
  Devices := TCaptureDeviceManager.Current.GetDevicesByMediaType(
    TMediaType.Video);
  for Device in Devices do
  begin
    if not (Device is TVideoCaptureDevice) or
      (Trim(Device.UniqueID) = '') then
      Continue;
    Info := TCameraDeviceInfo.Create;
    Info.DeviceID := Device.UniqueID;
    Info.DevicePath := Device.UniqueID;
    Info.FriendlyName := Device.Name;
    if Trim(Info.FriendlyName) = '' then
      Info.FriendlyName := Device.Description;
    FDetectedDevices.Add(Info);
  end;
  for C in FCameras do
    if C.SourceType = cstLocalDevice then
    begin
      if Trim(C.DevicePath) = '' then
        C.DevicePath := C.DeviceID;
      C.Available := FindDetected(C.DevicePath) <> nil;
    end;
end;

procedure TCameraManager.RefreshLocalDevices;
begin
  RefreshDevices;
end;

procedure TCameraManager.RefreshNetworkSources;
var
  Camera: TCamera;
begin
  { Network availability is established by an HTTP probe/decoded frame. }
  for Camera in FCameras do
    if Camera.SourceType <> cstLocalDevice then
    begin
      { A reachable recorder does not prove that an individual channel has
        a video signal. Never promote a channel to Available here; that is
        done only after an HTTP probe has decoded an actual frame. }
      if (Camera.Recorder = nil) or not Camera.Recorder.Available then
        Camera.Available := False;
    end;
end;

function TCameraManager.FindDetected(const ADeviceID: string): TCameraDeviceInfo;
var D: TCameraDeviceInfo;
begin
  Result := nil;
  for D in FDetectedDevices do
    if SameText(D.DevicePath, ADeviceID) or
       SameText(D.DeviceID, ADeviceID) then
      Exit(D);
end;

function TCameraManager.AddRecognizedCamera(const ADeviceID: string): TCamera;
var D: TCameraDeviceInfo; N: Integer;
begin
  Result := FindByDevicePath(ADeviceID);
  if Result = nil then
    Result := FindByDeviceID(ADeviceID);
  if Result <> nil then Exit;
  D := FindDetected(ADeviceID);
  if D = nil then raise EArgumentException.Create('Устройство отсутствует в последнем списке обнаруженных камер');
  Result := TCamera.Create(Self);
  N := 1;
  repeat Result.Name := Format('Camera%d', [N]); Inc(N) until FindByName(Result.Name) = nil;
  Result.Caption := D.FriendlyName;
  Result.DeviceID := D.DeviceID;
  Result.DevicePath := D.DevicePath;
  Result.Available := True;
  if Assigned(FActionObserver) then
    Result.Subscribe(FActionObserver);
  FCameras.Add(Result);
end;

function TCameraManager.AddRecognizedLocalCamera(
  const ADevicePath: string): TCamera;
begin
  Result := AddRecognizedCamera(ADevicePath);
end;

function TCameraManager.AddRecorder(const AName, AHost: string;
  const AProfile: TRecorderProfile): TCameraRecorder;
begin
  if Trim(AName) = '' then
    raise EArgumentException.Create('Не задано техническое имя регистратора');
  if FindRecorderByName(AName) <> nil then
    raise EArgumentException.CreateFmt('Регистратор "%s" уже существует',
      [AName]);
  Result := TCameraRecorder.Create(AProfile);
  Result.Name := AName;
  Result.Caption := AName;
  Result.Host := Trim(AHost);
  Result.DeviceID := AName;
  FRecorders.Add(Result);
end;

function TCameraManager.AddRecorderChannel(ARecorder: TCameraRecorder;
  const AChannel, AStreamIndex: Integer): TCamera;
var
  CameraName: string;
  RTSPTemplate: string;
  IsNewCamera: Boolean;
begin
  if ARecorder = nil then
    raise EArgumentNilException.Create('ARecorder');
  if (AChannel < 1) or (AChannel > ARecorder.ChannelCount) then
    raise EArgumentOutOfRangeException.Create('AChannel');

  CameraName := Format('%s_CH%d', [ARecorder.Name, AChannel]);
  Result := FindByName(CameraName);
  IsNewCamera := Result = nil;
  if IsNewCamera then
  begin
    Result := TCamera.Create(Self);
    Result.Name := CameraName;
    if Assigned(FActionObserver) then
      Result.Subscribe(FActionObserver);
  end;

  { Always refresh the channel-specific fields. This also repairs cameras
    created with the old fixed-c1 recorder URL. }
  Result.Caption := Format('%s - канал %d', [ARecorder.Caption, AChannel]);
  Result.SourceType := cstRecorderChannel;
  Result.Recorder := ARecorder;
  Result.RecorderChannel := AChannel;
  Result.StreamIndex := AStreamIndex;
  RTSPTemplate := NormalizeRecorderRTSPTemplate(
    ARecorder.RTSPURLTemplate);
  Result.RTSPURL := StringReplace(StringReplace(
    RTSPTemplate, '{host}', ARecorder.Host,
      [rfReplaceAll]), '{channel}', AChannel.ToString, [rfReplaceAll]);
  Result.RTSPURL := StringReplace(Result.RTSPURL, '{stream}',
    AStreamIndex.ToString, [rfReplaceAll]);
  Result.MJPEGURL := StringReplace(StringReplace(
    StringReplace(ARecorder.MJPEGURLTemplate, '{host}', ARecorder.Host,
      [rfReplaceAll]), '{channel}', AChannel.ToString, [rfReplaceAll]),
      '{stream}', AStreamIndex.ToString, [rfReplaceAll]);
  Result.MJPEGURL := StringReplace(Result.MJPEGURL, '{port}',
    ARecorder.HTTPPort.ToString, [rfReplaceAll]);
  Result.SnapshotURL := StringReplace(StringReplace(
    StringReplace(ARecorder.SnapshotURLTemplate, '{host}', ARecorder.Host,
      [rfReplaceAll]), '{channel}', AChannel.ToString, [rfReplaceAll]),
      '{stream}', AStreamIndex.ToString, [rfReplaceAll]);
  Result.SnapshotURL := StringReplace(Result.SnapshotURL, '{port}',
    ARecorder.HTTPPort.ToString, [rfReplaceAll]);

  if IsNewCamera then
  begin
    { A logical recorder channel exists before a camera is connected to its
      input. It becomes available only after a real frame is decoded. }
    Result.Available := False;
    FCameras.Add(Result);
  end;
end;

procedure TCameraManager.RemoveCamera(ACamera: TCamera);
begin
  if (ACamera <> nil) and Assigned(FActionObserver) then
    ACamera.Unsubscribe(FActionObserver);
  FCameras.Remove(ACamera);
end;

procedure TCameraManager.RemoveRecorder(ARecorder: TCameraRecorder);
var
  Camera: TCamera;
begin
  if ARecorder = nil then
    Exit;
  for Camera in FCameras do
    if Camera.Recorder = ARecorder then
      raise EInvalidOpException.Create(
        'Регистратор используется каналами. Сначала снимите назначение его камер.');
  FRecorders.Remove(ARecorder);
end;

function TCameraManager.FindByName(const AName: string): TCamera;
var C: TCamera; begin Result := nil; for C in FCameras do if SameText(C.Name,AName) then Exit(C); end;
function TCameraManager.FindCameraByName(const AName: string): TCamera;
begin
  Result := FindByName(AName);
end;
function TCameraManager.FindByDeviceID(const ADeviceID: string): TCamera;
var C: TCamera; begin Result := nil; for C in FCameras do if SameText(C.DeviceID,ADeviceID) then Exit(C); end;

function TCameraManager.FindByDevicePath(const ADevicePath: string): TCamera;
var
  C: TCamera;
begin
  Result := nil;
  for C in FCameras do
    if SameText(C.DevicePath, ADevicePath) then
      Exit(C);
end;

function TCameraManager.FindRecorderByName(
  const AName: string): TCameraRecorder;
var
  Recorder: TCameraRecorder;
begin
  Result := nil;
  for Recorder in FRecorders do
    if SameText(Recorder.Name, AName) then
      Exit(Recorder);
end;

function ExpandCameraURL(const ATemplate: string; ACamera: TCamera): string;
begin
  Result := Trim(ATemplate);
  if (Result = '') or (ACamera = nil) then
    Exit;
  if ACamera.Recorder <> nil then
  begin
    Result := StringReplace(Result, '{host}', ACamera.Recorder.Host,
      [rfReplaceAll]);
    Result := StringReplace(Result, '{port}',
      ACamera.Recorder.HTTPPort.ToString, [rfReplaceAll]);
  end;
  Result := StringReplace(Result, '{channel}',
    ACamera.RecorderChannel.ToString, [rfReplaceAll]);
  Result := StringReplace(Result, '{stream}',
    ACamera.StreamIndex.ToString, [rfReplaceAll]);
end;

function TCameraManager.BuildMJPEGURI(ACamera: TCamera): string;
begin
  if (ACamera = nil) or (ACamera.Recorder = nil) then
    raise EInvalidOpException.Create('Для камеры не задан регистратор');
  Result := ACamera.MJPEGURL;
  if Trim(Result) = '' then
    Result := ACamera.Recorder.MJPEGURLTemplate;
  Result := ExpandCameraURL(Result, ACamera);
end;

function TCameraManager.BuildRTSPURI(ACamera: TCamera): string;
begin
  if (ACamera = nil) or (ACamera.Recorder = nil) then
    raise EInvalidOpException.Create('Для камеры не задан регистратор');
  Result := ACamera.RTSPURL;
  if Trim(Result) = '' then
    Result := ACamera.Recorder.RTSPURLTemplate;
  Result := ExpandCameraURL(Result, ACamera);
end;

function TCameraManager.BuildSnapshotURI(ACamera: TCamera): string;
begin
  if (ACamera = nil) or (ACamera.Recorder = nil) then
    raise EInvalidOpException.Create('Для камеры не задан регистратор');
  Result := ACamera.SnapshotURL;
  if Trim(Result) = '' then
    Result := ACamera.Recorder.SnapshotURLTemplate;
  Result := ExpandCameraURL(Result, ACamera);
end;

function TCameraManager.DetectHTTPURLs(ACamera: TCamera;
  out AMJPEGURL, ASnapshotURL, AError: string): Boolean;
var
  Candidate, Password, ErrorText, ONVIFError, RTSPURL, RTSPError: string;
  LogicalChannelFound: Boolean;
begin
  Result := False;
  AMJPEGURL := '';
  ASnapshotURL := '';
  AError := '';
  if (ACamera = nil) or (ACamera.Recorder = nil) then
  begin
    AError := 'Для камеры не задан регистратор';
    Exit;
  end;
  Password := ACamera.Recorder.SessionPassword;
  if (Password = '') then
    ReadCameraCredential(ACamera.Recorder.CredentialName, Password);

  { A configured RTSP URI is sufficient to add the logical channel. The
    actual video signal is checked asynchronously by FFmpeg during preview;
    do not block channel creation with unrelated HTTP/ONVIF probes. }
  RTSPURL := BuildRTSPURI(ACamera);
  if StartsText('rtsp://', RTSPURL) then
  begin
    ACamera.Recorder.Available := True;
    ACamera.Available := True;
    ACamera.FSignalAvailable := False;
    AError := 'RTSP настроен; видеосигнал будет проверен при открытии видео';
    CameraProtocolLog(pcInfo, 'Camera.RTSPConfigured',
      'Канал добавлен по настроенному RTSP URI без HTTP-проверки',
      Format('Camera=%s; Channel=%d; Host=%s',
        [ACamera.Name, ACamera.RecorderChannel,
         ACamera.Recorder.Host]));
    Exit(True);
  end;

  { ONVIF is authoritative for sources without a configured RTSP URI. The
    recorder returns the URI belonging to the selected profile/channel. }
  Candidate := Format('http://%s:%d/onvif/device_service',
    [ACamera.Recorder.Host, ACamera.Recorder.HTTPPort]);
  RTSPURL := '';
  RTSPError := '';
  LogicalChannelFound := TCameraHTTPBackend.DiscoverONVIFStream(Candidate,
    ACamera.Recorder.UserName, Password, ACamera.RecorderChannel,
    ACamera.StreamIndex, ACamera.Recorder.ChannelCount, RTSPURL, RTSPError);
  if LogicalChannelFound then
  begin
    ACamera.RTSPURL := RTSPURL;
    ACamera.Recorder.Available := True;
    ACamera.Available := True;
    CameraProtocolLog(pcInfo, 'Camera.RTSPDiscovered',
      'ONVIF вернул RTSP URI видеоканала',
      Format('Camera=%s; Channel=%d; Host=%s',
        [ACamera.Name, ACamera.RecorderChannel,
         ACamera.Recorder.Host]));
  end;
  if TCameraHTTPBackend.DiscoverONVIFSnapshot(Candidate,
    ACamera.Recorder.UserName, Password, ACamera.RecorderChannel,
    ACamera.StreamIndex, ACamera.Recorder.ChannelCount,
    ASnapshotURL, ONVIFError) then
  begin
    ACamera.SnapshotURL := ASnapshotURL;
    { GetSnapshotUri only confirms that the logical recorder channel exists.
      It does not confirm that this channel currently has a video signal or
      that the returned HTTP endpoint can produce an image. }
    ACamera.Recorder.Available := True;
    ACamera.Available := True;
    if TCameraHTTPBackend.ProbeSnapshot(ASnapshotURL,
      ACamera.Recorder.UserName, Password, ErrorText) then
    begin
      ACamera.FSignalAvailable := True;
      CameraProtocolLog(pcInfo, 'Camera.SnapshotAvailable',
        'Snapshot URI вернул изображение',
        Format('Camera=%s; Channel=%d; URI=%s',
          [ACamera.Name, ACamera.RecorderChannel, ASnapshotURL]));
      Exit(True);
    end;
    ACamera.FSignalAvailable := False;
    AError := 'Snapshot URI получен, но видеосигнал недоступен: ' +
      ErrorText;
    CameraProtocolLog(pcWarning, 'Camera.SnapshotUnavailable',
      'Snapshot URI получен, но изображение недоступно',
      Format('Camera=%s; Channel=%d; URI=%s; Error=%s',
        [ACamera.Name, ACamera.RecorderChannel, ASnapshotURL,
         ErrorText]));
    { The URL and logical recorder channel are valid even when there is no
      physical video signal yet. Preview will keep polling this URI. }
    Exit(True);
  end;

  { A valid GetStreamUri response is sufficient to add and assign the
    logical recorder channel. Signal availability is determined later from
    actual FFmpeg frames, not by blocking this settings dialog. }
  if LogicalChannelFound then
  begin
    ACamera.FSignalAvailable := False;
    AError := 'RTSP URI получен; видеосигнал будет проверен при открытии видео';
    Exit(True);
  end;

  { Compatibility fallback for devices without ONVIF GetSnapshotUri. }
  Candidate := BuildMJPEGURI(ACamera);
  if (Candidate <> '') and TCameraHTTPBackend.ProbeMJPEG(Candidate,
    ACamera.Recorder.UserName, Password, ErrorText) then
    AMJPEGURL := Candidate;

  Candidate := BuildSnapshotURI(ACamera);
  if (Candidate <> '') and TCameraHTTPBackend.ProbeSnapshot(Candidate,
    ACamera.Recorder.UserName, Password, ErrorText) then
    ASnapshotURL := Candidate
  else
  begin
    Candidate := Format(
      'http://%s:%d/cgi-bin/snapshot.cgi?channel=%d',
      [ACamera.Recorder.Host, ACamera.Recorder.HTTPPort,
       ACamera.RecorderChannel]);
    if TCameraHTTPBackend.ProbeSnapshot(Candidate,
      ACamera.Recorder.UserName, Password, ErrorText) then
      ASnapshotURL := Candidate
    else
    begin
      Candidate := Format('http://%s:%d/cgi-bin/snapshot.cgi',
        [ACamera.Recorder.Host, ACamera.Recorder.HTTPPort]);
      if TCameraHTTPBackend.ProbeSnapshot(Candidate,
        ACamera.Recorder.UserName, Password, ErrorText) then
        ASnapshotURL := Candidate;
    end;
  end;
  Result := (AMJPEGURL <> '') or (ASnapshotURL <> '');
  if Result then
  begin
    ACamera.Available := True;
    ACamera.FSignalAvailable := True;
    ACamera.Recorder.Available := True;
  end;
  if not Result then
  begin
    if RTSPError <> '' then
      AError := RTSPError
    else if ONVIFError <> '' then
      AError := ONVIFError
    else
      AError := ErrorText;
  end;
end;

function TCameraManager.TestCameraConnection(ACamera: TCamera;
  out AError: string): Boolean;
var
  MJPEGURL: string;
  SnapshotURL: string;
begin
  AError := '';
  Result := False;
  if ACamera = nil then
  begin
    AError := 'Камера не задана';
    Exit;
  end
  else if ACamera.SourceType = cstLocalDevice then
    Result := FindDetected(ACamera.DevicePath) <> nil
  else if ACamera.Recorder = nil then
    AError := 'Для камеры не задан регистратор'
  else if Trim(ACamera.Recorder.Host) = '' then
    AError := 'Не задан адрес регистратора'
  else
  begin
    Result := DetectHTTPURLs(ACamera, MJPEGURL, SnapshotURL, AError);
  end;
  ACamera.Available := Result;
  if not Result then
    ACamera.FLastCameraError := AError;
end;

function TCameraManager.FindPhysicalDevice(
  const ADeviceID: string): TVideoCaptureDevice;
var
  Device: TCaptureDevice;
  Devices: TCaptureDeviceList;
begin
  Result := nil;
  Devices := TCaptureDeviceManager.Current.GetDevicesByMediaType(
    TMediaType.Video);
  for Device in Devices do
    if (Device is TVideoCaptureDevice) and
      SameText(Device.UniqueID, ADeviceID) then
      Exit(TVideoCaptureDevice(Device));
end;

procedure TCameraManager.EnsureCapture(ACamera: TCamera);
var
  NewCapture: TVideoCaptureDevice;
  PhysicalPath: string;
begin
  if ACamera = nil then
    raise EArgumentNilException.Create('ACamera');
  if ACamera.SourceType <> cstLocalDevice then
    raise EInvalidOpException.Create(
      'Сетевой источник должен обслуживаться HTTP backend');
  if ACamera.FCapture <> nil then
    Exit;

  PhysicalPath := ACamera.DevicePath;
  if Trim(PhysicalPath) = '' then
    PhysicalPath := ACamera.DeviceID;
  NewCapture := FindPhysicalDevice(PhysicalPath);
  if NewCapture = nil then
    raise EInvalidOpException.CreateFmt(
      'Камера "%s" не найдена', [ACamera.Caption]);

  ACamera.FCapture := NewCapture;
  ACamera.FCapture.OnSampleBufferReady := ACamera.SampleBufferReady;
end;

{$IFDEF MSWINDOWS}
{ Binds DirectShow controls to the same physical device selected by FMX UniqueID. }
function TryBindWindowsCameraFilter(const ADeviceID: string;
  out AFilter: IBaseFilter): Boolean;
var
  DeviceEnumerator: ICreateDevEnum;
  MonikerEnumerator: IEnumMoniker;
  CameraMoniker: IMoniker;
  PropertyBag: IPropertyBag;
  Fetched: Longint;
  DisplayName: PWideChar;
  DisplayNameText: string;
  DevicePath: OleVariant;

  function MatchesDevice(const ACandidate: string): Boolean;
  begin
    Result := (Trim(ADeviceID) <> '') and (Trim(ACandidate) <> '') and
      (SameText(Trim(ACandidate), Trim(ADeviceID)) or
       ContainsText(Trim(ACandidate), Trim(ADeviceID)) or
       ContainsText(Trim(ADeviceID), Trim(ACandidate)));
  end;

begin
  Result := False;
  AFilter := nil;
  DeviceEnumerator := CreateComObject(CLSID_SystemDeviceEnum) as
    ICreateDevEnum;
  if DeviceEnumerator.CreateClassEnumerator(
    CLSID_VideoInputDeviceCategory, MonikerEnumerator, 0) <> S_OK then
    Exit;

  Fetched := 0;
  while MonikerEnumerator.Next(1, CameraMoniker, @Fetched) = S_OK do
  begin
    DisplayName := nil;
    DisplayNameText := '';
    if Succeeded(CameraMoniker.GetDisplayName(nil, nil, DisplayName)) then
      try
        DisplayNameText := DisplayName;
      finally
        CoTaskMemFree(DisplayName);
      end;

    DevicePath := Unassigned;
    PropertyBag := nil;
    if CameraMoniker.BindToStorage(nil, nil, IPropertyBag,
      PropertyBag) = S_OK then
      PropertyBag.Read('DevicePath', DevicePath, nil);

    if MatchesDevice(DisplayNameText) or
       (not VarIsEmpty(DevicePath) and
        MatchesDevice(VarToStr(DevicePath))) then
    begin
      Result := Succeeded(CameraMoniker.BindToObject(
        nil, nil, IID_IBaseFilter, AFilter));
      Exit;
    end;

    CameraMoniker := nil;
    PropertyBag := nil;
    Fetched := 0;
  end;
end;
{$ENDIF}

procedure TCameraManager.ApplySettings(ACamera: TCamera);
var
  S: TVideoCaptureSetting;
{$IFDEF MSWINDOWS}
  CaptureFilter: IBaseFilter;
  CameraControl: IAMCameraControl;
  VideoProcAmp: IAMVideoProcAmp;
  CurrentValue: Longint;
  CameraFlags: TCameraControlFlags;
  ProcAmpFlags: TVideoProcAmpFlags;
{$ENDIF}
begin
  if ACamera = nil then
    raise EArgumentNilException.Create('ACamera');
  if ACamera.SourceType <> cstLocalDevice then
    Exit;

  EnsureCapture(ACamera);
  S := ACamera.FCapture.CaptureSetting;
  S.Width := ACamera.CaptureWidth;
  S.Height := ACamera.CaptureHeight;
  S.FrameRate := ACamera.FrameRate;
  ACamera.FCapture.Quality := TVideoCaptureQuality.CaptureSettings;
  if not ACamera.FCapture.SetCaptureSetting(S) then
    raise EInvalidOpException.CreateFmt(
      'Камера "%s" не поддерживает выбранный режим',
      [ACamera.Caption]);
{$IFDEF MSWINDOWS}
  if TryBindWindowsCameraFilter(ACamera.DevicePath, CaptureFilter) then
  begin
    if Supports(CaptureFilter, IAMCameraControl, CameraControl) then
    begin
      CurrentValue := ACamera.FocusValue;
      CameraFlags := CameraControl_Flags_Manual;
      CameraControl.Get(CameraControl_Focus, CurrentValue, CameraFlags);
      if ACamera.AutoFocus then
        CameraControl.Set_(CameraControl_Focus, CurrentValue,
          CameraControl_Flags_Auto)
      else
        CameraControl.Set_(CameraControl_Focus, ACamera.FocusValue,
          CameraControl_Flags_Manual);
    end;
    if Supports(CaptureFilter, IAMVideoProcAmp, VideoProcAmp) then
    begin
      CurrentValue := ACamera.SharpnessValue;
      ProcAmpFlags := VideoProcAmp_Flags_Manual;
      VideoProcAmp.Get(VideoProcAmp_Sharpness, CurrentValue, ProcAmpFlags);
      if ACamera.AutoSharpness then
        VideoProcAmp.Set_(VideoProcAmp_Sharpness, CurrentValue,
          VideoProcAmp_Flags_Auto)
      else
        VideoProcAmp.Set_(VideoProcAmp_Sharpness,
          ACamera.SharpnessValue, VideoProcAmp_Flags_Manual);
    end;
  end;
{$ENDIF}
end;

procedure TCameraManager.StartPreview(ACamera: TCamera);
begin
  StartPreview(ACamera, nil);
end;

procedure TCameraManager.StartPreview(ACamera: TCamera;
  const AOnFrame: TCameraFrameReadyProc);
var
  RTSPURL, MJPEGURL, SnapshotURL, Password, RuntimeError: string;
begin
  if ACamera = nil then
    raise EArgumentNilException.Create('ACamera');
  if (ACamera.SourceType = cstLocalDevice) and not ACamera.Available then
    raise EInvalidOpException.Create(
      'Назначенная каналу локальная камера недоступна');
  try
    ACamera.FPreviewReady := AOnFrame;
    if ACamera.SourceType <> cstLocalDevice then
    begin
      if (ACamera.Recorder = nil) or
         (Trim(ACamera.Recorder.Host) = '') then
        raise EInvalidOpException.Create(
          'Для сетевой камеры не настроен регистратор');
      RTSPURL := BuildRTSPURI(ACamera);
      MJPEGURL := BuildMJPEGURI(ACamera);
      SnapshotURL := BuildSnapshotURI(ACamera);
      Password := ACamera.Recorder.SessionPassword;
      if (Password = '') then
        ReadCameraCredential(ACamera.Recorder.CredentialName, Password);
      ACamera.FState := csConnecting;
      ACamera.FSignalAvailable := False;
      if RTSPURL <> '' then
      begin
        if not TCameraFFmpegBackend.RuntimeAvailable(RuntimeError) then
        begin
          CameraProtocolLog(pcError, 'Camera.RTSPRuntimeUnavailable',
            'RTSP-предпросмотр не запущен: FFmpeg недоступен',
            Format('Camera=%s; Host=%s; Error=%s',
              [ACamera.Name, ACamera.Recorder.Host, RuntimeError]));
          raise EInvalidOpException.Create(RuntimeError);
        end;
        if ACamera.FNetworkBackend <> nil then
          ACamera.FNetworkBackend.Stop;
        if ACamera.FFFmpegBackend = nil then
          ACamera.FFFmpegBackend := TCameraFFmpegBackend.Create;
        CameraProtocolLog(pcAction, 'Camera.RTSPPreviewStart',
          'Запущен RTSP-поток через FFmpeg',
          Format('Camera=%s; Channel=%d; Host=%s; Decoder=%s',
            [ACamera.Name, ACamera.RecorderChannel,
             ACamera.Recorder.Host,
             TCameraFFmpegBackend.ResolveExecutable]));
        ACamera.FFFmpegBackend.Start(RTSPURL,
          ACamera.Recorder.UserName, Password, 5,
          ACamera.NetworkFrameReady, ACamera.NetworkStreamError);
        ACamera.FLastCameraError := '';
        Exit;
      end;

      { HTTP/MJPEG/Snapshot is retained only for legacy sources that have no
        RTSP URI. Never silently replace a configured RTSP stream with rapid
        Snapshot polling: besides being inefficient, stopping a pending Indy
        connection can produce WSAENOTSOCK/10038 first-chance exceptions. }
      if ACamera.FNetworkBackend = nil then
        ACamera.FNetworkBackend := TCameraHTTPBackend.Create;
      CameraProtocolLog(pcAction, 'Camera.PreviewStart',
        'Запущено ожидание видеосигнала сетевого канала',
        Format('Camera=%s; Channel=%d; MJPEG=%s; Snapshot=%s; Interval=%d',
          [ACamera.Name, ACamera.RecorderChannel, MJPEGURL, SnapshotURL,
           ACamera.Recorder.SnapshotInterval]));
      ACamera.FNetworkBackend.Start(MJPEGURL, SnapshotURL,
        ACamera.Recorder.UserName, Password,
        ACamera.Recorder.SnapshotInterval, ACamera.NetworkFrameReady);
      ACamera.FLastCameraError := '';
      Exit;
    end;

    EnsureCapture(ACamera);
    ApplySettings(ACamera);
    ACamera.FState := csStarting;
    ACamera.FCapture.StartCapture;
    ACamera.FState := csPreviewing;
    ACamera.FLastCameraError := '';
  except
    on E: Exception do
    begin
      ACamera.FState := csError;
      ACamera.FLastCameraError := E.Message;
      if ACamera.Recorder <> nil then
      begin
        ACamera.Recorder.Available := False;
        ACamera.Recorder.LastError := E.Message;
      end;
      raise;
    end;
  end;
end;

procedure TCameraManager.StopPreview(ACamera: TCamera);
begin
  if ACamera = nil then
    Exit;
  ACamera.FPreviewReady := nil;
  ACamera.FPendingReady := nil;
  if ACamera.FFFmpegBackend <> nil then
    ACamera.FFFmpegBackend.Stop;
  if ACamera.FNetworkBackend <> nil then
    ACamera.FNetworkBackend.Stop;
  if ACamera.FCapture <> nil then
  begin
    ACamera.FCapture.OnSampleBufferReady := nil;
    ACamera.FCapture.StopCapture;
  end;
  ACamera.FState := csStopped;
  ACamera.FCapture := nil;
end;

procedure TCameraManager.Capture(ACamera: TCamera;
  const AOnReady: TCameraFrameReadyProc);
begin
  if ACamera = nil then
    raise EArgumentNilException.Create('ACamera');
  if not Assigned(AOnReady) then
    raise EArgumentNilException.Create('AOnReady');

  Inc(ACamera.FRequestID);
  ACamera.FPendingReady := AOnReady;

  if ACamera.SourceType <> cstLocalDevice then
  begin
    if ((ACamera.FFFmpegBackend = nil) or
        not ACamera.FFFmpegBackend.Running) and
       ((ACamera.FNetworkBackend = nil) or
        not ACamera.FNetworkBackend.Running) then
      StartPreview(ACamera, ACamera.FPreviewReady);
    ACamera.FState := csCapturing;
    Exit;
  end;

  EnsureCapture(ACamera);
  if ACamera.FState <> csPreviewing then
    StartPreview(ACamera, ACamera.FPreviewReady);
  ACamera.FState := csCapturing;
end;

function TCameraManager.GetAvailableCaptureSettings(
  ACamera: TCamera): TArray<TVideoCaptureSetting>;
begin
  if (ACamera = nil) or
     (ACamera.SourceType <> cstLocalDevice) then
  begin
    SetLength(Result, 0);
    Exit;
  end;
  EnsureCapture(ACamera);
  Result := ACamera.FCapture.AvailableCaptureSettings;
end;

function TCameraManager.TryGetFocusRange(ACamera: TCamera;
  out AMin, AMax, AStep, AValue: Integer): Boolean;
{$IFDEF MSWINDOWS}
var
  CaptureFilter: IBaseFilter;
  CameraControl: IAMCameraControl;
  MinValue, MaxValue, StepValue, DefaultValue: Longint;
  Caps: Longint;
  CurrentValue: Longint;
  CurrentFlags: TCameraControlFlags;
{$ENDIF}
begin
  Result := False;
  AMin := 0;
  AMax := 0;
  AStep := 1;
  AValue := 0;
{$IFDEF MSWINDOWS}
  if not TryBindWindowsCameraFilter(ACamera.DevicePath, CaptureFilter) or
     not Supports(CaptureFilter, IAMCameraControl, CameraControl) or
     Failed(CameraControl.GetRange(CameraControl_Focus, MinValue,
       MaxValue, StepValue, DefaultValue, Caps)) or
     ((Caps and Ord(CameraControl_Flags_Manual)) = 0) then
    Exit;
  CurrentValue := DefaultValue;
  if Failed(CameraControl.Get(CameraControl_Focus, CurrentValue,
    CurrentFlags)) then
    CurrentValue := DefaultValue;
  AMin := MinValue;
  AMax := MaxValue;
  AStep := Max(1, StepValue);
  AValue := EnsureRange(CurrentValue, MinValue, MaxValue);
  Result := True;
{$ENDIF}
end;

procedure TCameraManager.SetManualFocus(ACamera: TCamera;
  const AValue: Integer);
{$IFDEF MSWINDOWS}
var
  CaptureFilter: IBaseFilter;
  CameraControl: IAMCameraControl;
  MinValue, MaxValue, StepValue, CurrentValue: Integer;
  SnappedValue: Integer;
{$ENDIF}
begin
{$IFDEF MSWINDOWS}
  if not TryGetFocusRange(ACamera, MinValue, MaxValue, StepValue,
       CurrentValue) or
     not TryBindWindowsCameraFilter(ACamera.DevicePath, CaptureFilter) or
     not Supports(CaptureFilter, IAMCameraControl, CameraControl) then
    raise EInvalidOpException.Create('Ручной фокус не поддерживается');
  SnappedValue := MinValue +
    Round((EnsureRange(AValue, MinValue, MaxValue) - MinValue) /
      StepValue) * StepValue;
  if Failed(CameraControl.Set_(CameraControl_Focus, SnappedValue,
    CameraControl_Flags_Manual)) then
    raise EInvalidOpException.Create('Не удалось установить фокус');
  ACamera.FAutoFocus := False;
  ACamera.FFocusValue := SnappedValue;
{$ELSE}
  raise ENotSupportedException.Create(
    'Ручной фокус поддерживается только в Windows');
{$ENDIF}
end;

function TCameraManager.TryGetSharpnessRange(ACamera: TCamera;
  out AMin, AMax, AStep, AValue: Integer): Boolean;
{$IFDEF MSWINDOWS}
var
  CaptureFilter: IBaseFilter;
  VideoProcAmp: IAMVideoProcAmp;
  MinValue, MaxValue, StepValue, DefaultValue: Longint;
  Caps: TVideoProcAmpFlags;
  CurrentValue: Longint;
  CurrentFlags: TVideoProcAmpFlags;
{$ENDIF}
begin
  Result := False;
  AMin := 0;
  AMax := 0;
  AStep := 1;
  AValue := 0;
{$IFDEF MSWINDOWS}
  if not TryBindWindowsCameraFilter(ACamera.DevicePath, CaptureFilter) or
     not Supports(CaptureFilter, IAMVideoProcAmp, VideoProcAmp) or
     Failed(VideoProcAmp.GetRange(VideoProcAmp_Sharpness, MinValue,
       MaxValue, StepValue, DefaultValue, Caps)) or
     ((Ord(Caps) and Ord(VideoProcAmp_Flags_Manual)) = 0) then
    Exit;
  CurrentValue := DefaultValue;
  if Failed(VideoProcAmp.Get(VideoProcAmp_Sharpness, CurrentValue,
    CurrentFlags)) then
    CurrentValue := DefaultValue;
  AMin := MinValue;
  AMax := MaxValue;
  AStep := Max(1, StepValue);
  AValue := EnsureRange(CurrentValue, MinValue, MaxValue);
  Result := True;
{$ENDIF}
end;

procedure TCameraManager.SetManualSharpness(ACamera: TCamera;
  const AValue: Integer);
{$IFDEF MSWINDOWS}
var
  CaptureFilter: IBaseFilter;
  VideoProcAmp: IAMVideoProcAmp;
  MinValue, MaxValue, StepValue, CurrentValue: Integer;
  SnappedValue: Integer;
{$ENDIF}
begin
{$IFDEF MSWINDOWS}
  if not TryGetSharpnessRange(ACamera, MinValue, MaxValue, StepValue,
       CurrentValue) or
     not TryBindWindowsCameraFilter(ACamera.DevicePath, CaptureFilter) or
     not Supports(CaptureFilter, IAMVideoProcAmp, VideoProcAmp) then
    raise EInvalidOpException.Create('Ручная резкость не поддерживается');
  SnappedValue := MinValue +
    Round((EnsureRange(AValue, MinValue, MaxValue) - MinValue) /
      StepValue) * StepValue;
  if Failed(VideoProcAmp.Set_(VideoProcAmp_Sharpness, SnappedValue,
    VideoProcAmp_Flags_Manual)) then
    raise EInvalidOpException.Create('Не удалось установить резкость');
  ACamera.FAutoSharpness := False;
  ACamera.FSharpnessValue := SnappedValue;
{$ELSE}
  raise ENotSupportedException.Create(
    'Ручная резкость поддерживается только в Windows');
{$ENDIF}
end;

procedure TCamera.SampleBufferReady(Sender: TObject;
  const ATime: TMediaTime);
var
  B: FMX.Graphics.TBitmap;
  Frame: TCameraFrame;
  PreviewReady: TCameraFrameReadyProc;
  CaptureReady: TCameraFrameReadyProc;
  ID: Int64;
begin
  if (FCapture = nil) or
     (not Assigned(FPreviewReady) and not Assigned(FPendingReady)) then
    Exit;
  PreviewReady := FPreviewReady;
  CaptureReady := FPendingReady;
  if Assigned(CaptureReady) then
    FPendingReady := nil;
  ID := FRequestID;
  B := FMX.Graphics.TBitmap.Create;
  try
    FCapture.SampleBufferToBitmap(B, True);
    { A successfully converted local-camera sample is the authoritative
      signal check, just as a decoded network frame is for RTSP cameras. }
    FAvailable := True;
    FSignalAvailable := True;
    FLastCameraError := '';
    Frame := TCameraFrame.Create(B, ID);
    try
      if Assigned(PreviewReady) then
        PreviewReady(Frame);
      if Assigned(CaptureReady) then
        CaptureReady(Frame);
    finally
      Frame.Free;
    end;
    if Assigned(CaptureReady) and (Self <> nil) then
      Self.FState := csPreviewing;
  except
    on E: Exception do
      if Self <> nil then
      begin
        Self.FState := csError;
        Self.FLastCameraError := E.Message;
      end;
  end;
  B.Free;
end;

procedure TCamera.NetworkFrameReady(
  const ABitmap: FMX.Graphics.TBitmap);
var
  Frame: TCameraFrame;
  PreviewReady: TCameraFrameReadyProc;
  CaptureReady: TCameraFrameReadyProc;
  FirstSignalFrame: Boolean;
begin
  if ABitmap = nil then
    Exit;

  try
    FirstSignalFrame := not FSignalAvailable;
    FAvailable := True;
    FSignalAvailable := True;
    FLastCameraError := '';
    if FRecorder <> nil then
    begin
      FRecorder.Available := True;
      FRecorder.LastError := '';
    end;

    PreviewReady := FPreviewReady;
    CaptureReady := FPendingReady;
    if Assigned(CaptureReady) then
      FPendingReady := nil;

    Frame := TCameraFrame.Create(ABitmap, FRequestID);
    try
      if Assigned(PreviewReady) then
        PreviewReady(Frame);
      if Assigned(CaptureReady) then
        CaptureReady(Frame);
    finally
      Frame.Free;
    end;

    FState := csPreviewing;
    if FirstSignalFrame then
      CameraProtocolLog(pcInfo, 'Camera.FrameReceived',
        'Получен и декодирован первый кадр сетевой камеры',
        Format('Camera=%s; Channel=%d; Width=%d; Height=%d',
          [Name, FRecorderChannel, ABitmap.Width, ABitmap.Height]));
  except
    on E: Exception do
    begin
      FState := csError;
      FLastCameraError := E.Message;
      if FRecorder <> nil then
      begin
        FRecorder.Available := False;
        FRecorder.LastError := E.Message;
      end;
    end;
  end;
end;

procedure TCamera.NetworkStreamError(const AMessage: string);
begin
  FState := csReconnecting;
  FSignalAvailable := False;
  FLastCameraError := AMessage;
  if FRecorder <> nil then
  begin
    FRecorder.Available := True;
    FRecorder.LastError := AMessage;
  end;
  CameraProtocolLog(pcWarning, 'Camera.RTSPError',
    'Ошибка RTSP/FFmpeg; выполняется переподключение',
    Format('Camera=%s; Channel=%d; Error=%s',
      [Name, FRecorderChannel, AMessage]));
end;

procedure TCameraManager.SaveToStorage;
var
  Ini: TProjectSettingsIni;
  I: Integer;
  C: TCamera;
  R: TCameraRecorder;
  S: string;
begin
  Ini := OpenProjectSettings(CAMERA_STORAGE);
  try
    Ini.Clear;
    Ini.WriteInteger('Recorders', 'Count', FRecorders.Count);
    for I := 0 to FRecorders.Count - 1 do
    begin
      R := FRecorders[I];
      S := 'Recorder.' + I.ToString;
      Ini.WriteString(S, 'Name', R.Name);
      Ini.WriteString(S, 'Caption', R.Caption);
      Ini.WriteString(S, 'DeviceID', R.DeviceID);
      Ini.WriteString(S, 'Host', R.Host);
      Ini.WriteInteger(S, 'HTTPPort', R.HTTPPort);
      Ini.WriteString(S, 'UserName', R.UserName);
      Ini.WriteString(S, 'CredentialName', R.CredentialName);
      Ini.WriteInteger(S, 'Profile', Ord(R.Profile));
      Ini.WriteInteger(S, 'ChannelCount', R.ChannelCount);
      Ini.WriteInteger(S, 'DefaultStreamIndex', R.DefaultStreamIndex);
      Ini.WriteString(S, 'RTSPURLTemplate', R.RTSPURLTemplate);
      Ini.WriteString(S, 'MJPEGURLTemplate', R.MJPEGURLTemplate);
      Ini.WriteString(S, 'SnapshotURLTemplate', R.SnapshotURLTemplate);
      Ini.WriteInteger(S, 'SnapshotInterval', R.SnapshotInterval);
    end;
    Ini.WriteInteger('Cameras', 'Count', FCameras.Count);
    for I := 0 to FCameras.Count - 1 do
    begin
      C := FCameras[I];
      S := 'Camera.' + I.ToString;
      Ini.WriteString(S, 'Name', C.Name);
      Ini.WriteString(S, 'Caption', C.Caption);
      Ini.WriteInteger(S, 'SourceType', Ord(C.SourceType));
      Ini.WriteString(S, 'DeviceID', C.DeviceID);
      Ini.WriteString(S, 'DevicePath', C.DevicePath);
      if C.Recorder <> nil then
        Ini.WriteString(S, 'RecorderName', C.Recorder.Name);
      Ini.WriteInteger(S, 'RecorderChannel', C.RecorderChannel);
      Ini.WriteInteger(S, 'StreamIndex', C.StreamIndex);
      Ini.WriteString(S, 'RTSPURL', C.RTSPURL);
      Ini.WriteString(S, 'MJPEGURL', C.MJPEGURL);
      Ini.WriteString(S, 'SnapshotURL', C.SnapshotURL);
      Ini.WriteInteger(S, 'CaptureWidth', C.CaptureWidth);
      Ini.WriteInteger(S, 'CaptureHeight', C.CaptureHeight);
      Ini.WriteInteger(S, 'FrameRate', C.FrameRate);
      Ini.WriteBool(S, 'AutoFocus', C.AutoFocus);
      Ini.WriteInteger(S, 'FocusValue', C.FocusValue);
      Ini.WriteBool(S, 'AutoSharpness', C.AutoSharpness);
      Ini.WriteInteger(S, 'SharpnessValue', C.SharpnessValue);
    end;
  finally
    Ini.Free;
  end;
end;

procedure TCameraManager.LoadFromStorage;
var
  Ini: TProjectSettingsIni;
  I, N, Value: Integer;
  C: TCamera;
  R: TCameraRecorder;
  S: string;
  RTSPTemplate: string;
begin
  FCameras.Clear;
  FRecorders.Clear;
  Ini := OpenProjectSettings(CAMERA_STORAGE);
  try
    N := Ini.ReadInteger('Recorders', 'Count', 0);
    for I := 0 to N - 1 do
    begin
      S := 'Recorder.' + I.ToString;
      Value := EnsureRange(Ini.ReadInteger(S, 'Profile', 0),
        Ord(Low(TRecorderProfile)), Ord(High(TRecorderProfile)));
      R := TCameraRecorder.Create(TRecorderProfile(Value));
      R.Name := Ini.ReadString(S, 'Name', 'Recorder' + (I + 1).ToString);
      R.Caption := Ini.ReadString(S, 'Caption', R.Name);
      R.DeviceID := Ini.ReadString(S, 'DeviceID', R.Name);
      R.Host := Ini.ReadString(S, 'Host', '');
      R.HTTPPort := Ini.ReadInteger(S, 'HTTPPort',
        Ini.ReadInteger(S, 'RTSPPort', R.HTTPPort));
      R.UserName := Ini.ReadString(S, 'UserName', '');
      R.CredentialName := Ini.ReadString(S, 'CredentialName', '');
      R.ChannelCount := Ini.ReadInteger(S, 'ChannelCount', R.ChannelCount);
      R.DefaultStreamIndex := Ini.ReadInteger(S, 'DefaultStreamIndex',
        R.DefaultStreamIndex);
      R.RTSPURLTemplate := Ini.ReadString(S, 'RTSPURLTemplate',
        R.RTSPURLTemplate);
      { Repair concrete c1/s2 URLs saved by old versions even when the
        recorder was configured as "Custom HTTP". }
      if R.ChannelCount > 1 then
        R.RTSPURLTemplate := NormalizeRecorderRTSPTemplate(
          R.RTSPURLTemplate);
      R.MJPEGURLTemplate := Ini.ReadString(S, 'MJPEGURLTemplate',
        R.MJPEGURLTemplate);
      R.SnapshotURLTemplate := Ini.ReadString(S, 'SnapshotURLTemplate',
        R.SnapshotURLTemplate);
      { Migrate templates written by the first HTTP-camera implementation.
        Port 85 was hard-coded there and ignored the recorder's HTTPPort. }
      if SameText(R.MJPEGURLTemplate,
        'http://{host}/video/mjpeg/stream{stream}') then
        R.MJPEGURLTemplate :=
          'http://{host}:{port}/video/mjpeg/stream{stream}';
      if SameText(R.SnapshotURLTemplate,
        'http://{host}:85/images/snapshot.jpg') then
        R.SnapshotURLTemplate :=
          'http://{host}:{port}/onvif-http/snapshot?channel={channel}';
      if SameText(R.SnapshotURLTemplate,
        'http://{host}:{port}/images/snapshot.jpg') then
        R.SnapshotURLTemplate :=
          'http://{host}:{port}/onvif-http/snapshot?channel={channel}';
      R.SnapshotInterval := Ini.ReadInteger(S, 'SnapshotInterval', 500);
      // 1000 ms was the fixed default before the interval was made faster.
      // Migrate existing recorder settings that still contain that default.
      if R.SnapshotInterval = 1000 then
        R.SnapshotInterval := 500;
      FRecorders.Add(R);
    end;
    N := Ini.ReadInteger('Cameras', 'Count', 0);
    for I := 0 to N - 1 do
    begin
      S := 'Camera.' + I.ToString;
      C := TCamera.Create(Self);
      C.Name := Ini.ReadString(S, 'Name', 'Camera' + (I + 1).ToString);
      C.Caption := Ini.ReadString(S, 'Caption', C.Name);
      Value := EnsureRange(Ini.ReadInteger(S, 'SourceType', 0),
        Ord(Low(TCameraSourceType)), Ord(High(TCameraSourceType)));
      C.SourceType := TCameraSourceType(Value);
      C.DeviceID := Ini.ReadString(S, 'DeviceID', '');
      C.DevicePath := Ini.ReadString(S, 'DevicePath', C.DeviceID);
      C.Recorder := FindRecorderByName(Ini.ReadString(S, 'RecorderName', ''));
      C.RecorderChannel := Ini.ReadInteger(S, 'RecorderChannel', 0);
      C.StreamIndex := Ini.ReadInteger(S, 'StreamIndex', 0);
      C.RTSPURL := Ini.ReadString(S, 'RTSPURL', '');
      C.MJPEGURL := Ini.ReadString(S, 'MJPEGURL', '');
      C.SnapshotURL := Ini.ReadString(S, 'SnapshotURL', '');
      if (C.Recorder <> nil) and (C.Recorder.ChannelCount > 1) then
      begin
        RTSPTemplate := NormalizeRecorderRTSPTemplate(C.RTSPURL);
        if not SameText(RTSPTemplate, C.RTSPURL) then
          C.RTSPURL := ExpandCameraURL(RTSPTemplate, C);
      end;
      if (C.Recorder <> nil) and
         (C.Recorder.Profile = rpUniviewXVR301Q3) then
      begin
        if SameText(C.MJPEGURL,
          Format('http://%s/video/mjpeg/stream%d',
            [C.Recorder.Host, C.StreamIndex])) then
          C.MJPEGURL := Format('http://%s:%d/video/mjpeg/stream%d',
            [C.Recorder.Host, C.Recorder.HTTPPort, C.StreamIndex]);
        if SameText(C.SnapshotURL,
          Format('http://%s:85/images/snapshot.jpg',
            [C.Recorder.Host])) then
          C.SnapshotURL := Format(
            'http://%s:%d/onvif-http/snapshot?channel=%d',
            [C.Recorder.Host, C.Recorder.HTTPPort,
             C.RecorderChannel]);
        if SameText(C.SnapshotURL,
          Format('http://%s:%d/images/snapshot.jpg',
            [C.Recorder.Host, C.Recorder.HTTPPort])) then
          C.SnapshotURL := Format(
            'http://%s:%d/onvif-http/snapshot?channel=%d',
            [C.Recorder.Host, C.Recorder.HTTPPort,
             C.RecorderChannel]);
      end;
      if (C.SourceType = cstLocalDevice) and (C.DevicePath = '') then
      begin
        C.Free;
        Continue;
      end;
      if (C.SourceType = cstLocalDevice) and (C.DeviceID = '') then
        C.DeviceID := C.DevicePath;
      C.CaptureWidth := Ini.ReadInteger(S, 'CaptureWidth', 1280);
      C.CaptureHeight := Ini.ReadInteger(S, 'CaptureHeight', 720);
      C.FrameRate := Ini.ReadInteger(S, 'FrameRate', 30);
      C.AutoFocus := Ini.ReadBool(S, 'AutoFocus', True);
      C.FocusValue := Ini.ReadInteger(S, 'FocusValue', 0);
      C.AutoSharpness := Ini.ReadBool(S, 'AutoSharpness', True);
      C.SharpnessValue := Ini.ReadInteger(S, 'SharpnessValue', 0);
      if Assigned(FActionObserver) then
        C.Subscribe(FActionObserver);
      FCameras.Add(C);
    end;
  finally
    Ini.Free;
  end;
end;

initialization CameraManager := nil;
finalization FreeAndNil(CameraManager);
end.
