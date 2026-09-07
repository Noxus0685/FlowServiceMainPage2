unit frmCameraSettings;

interface

uses
  FMX.Controls, FMX.Dialogs, FMX.Edit, FMX.Forms, FMX.Layouts,
  FMX.ListBox, FMX.StdCtrls, FMX.TabControl, FMX.Types,
  System.Classes, System.Math, System.StrUtils, System.SyncObjs,
  System.SysUtils, System.UITypes, Winapi.Windows, uCamera, uCameraCredentials, uClasses, uWorkTable;

type
  TFormCameraSettings = class(TForm)
    TabControlMain: TTabControl;
    TabLocal: TTabItem;
    TabNetwork: TTabItem;
    TabCatalog: TTabItem;
    LayoutLocalTop: TLayout;
    ComboDetectedCamera: TComboBox;
    ButtonRefreshLocal: TButton;
    ButtonAddLocal: TButton;
    LabelLocalInfo: TLabel;
    ScrollNetwork: TScrollBox;
    LabelRecorder: TLabel;
    ComboRecorder: TComboBox;
    LabelRTSPUrl: TLabel;
    EditRTSPUrl: TEdit;
    ButtonParseURL: TButton;
    LabelRecorderName: TLabel;
    EditRecorderName: TEdit;
    LabelRecorderCaption: TLabel;
    EditRecorderCaption: TEdit;
    LabelHost: TLabel;
    EditHost: TEdit;
    LabelPort: TLabel;
    EditPort: TEdit;
    LabelUserName: TLabel;
    EditUserName: TEdit;
    LabelPassword: TLabel;
    EditPassword: TEdit;
    LabelProfile: TLabel;
    ComboProfile: TComboBox;
    LabelChannelCount: TLabel;
    EditChannelCount: TEdit;
    LabelPathTemplate: TLabel;
    EditPathTemplate: TEdit;
    ButtonSaveRecorder: TButton;
    LabelRecorderChannel: TLabel;
    EditRecorderChannel: TEdit;
    LabelStreamIndex: TLabel;
    EditStreamIndex: TEdit;
    ButtonAddRecorderChannel: TButton;
    LabelNetworkState: TLabel;
    ListCameraCatalog: TListBox;
    LabelAssignedCamera: TLabel;
    LabelStatusCheck: TLabel;
    LayoutBottom: TLayout;
    ButtonClose: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ButtonCloseClick(Sender: TObject);
    procedure ButtonRefreshLocalClick(Sender: TObject);
    procedure ButtonAddLocalClick(Sender: TObject);
    procedure ComboRecorderChange(Sender: TObject);
    procedure ComboProfileChange(Sender: TObject);
    procedure ButtonParseURLClick(Sender: TObject);
    procedure ButtonSaveRecorderClick(Sender: TObject);
    procedure ButtonAddRecorderChannelClick(Sender: TObject);
  private
    FChannel: TChannel;
    FWorkTable: TWorkTable;
    FStatusTimer: TTimer;
    FStatusCheckThread: TThread;
    FStatusCheckEvent: TEvent;
    FStatusCheckRunning: Integer;
    FStatusCheckCancel: Integer;
    FStatusCheckDotCount: Integer;
    FLastCatalogSignature: string;
    FLoading: Boolean;
    FChanged: Boolean;
    procedure RequireManager;
    procedure RefreshDetectedDevices;
    procedure RefreshRecorders(ASelected: TCameraRecorder = nil);
    function CameraCatalogSignature: string;
    procedure RefreshCameraCatalog(ASelected: TCamera = nil);
    procedure RefreshAssignedCamera;
    procedure LoadRecorder(ARecorder: TCameraRecorder);
    function SelectedDetectedDevice: TCameraDeviceInfo;
    function SelectedRecorder: TCameraRecorder;
    function SelectedCatalogCamera: TCamera;
    function SelectedProfile: TRecorderProfile;
    function ReadInteger(AEdit: TEdit; const ACaption: string;
      const AMin, AMax: Integer): Integer;
    procedure ParseHTTPURL(const AURL: string);
    function ExpandHTTPTemplate(const ATemplate: string): string;
    procedure SaveManagers;
    procedure AssignCamera(ACamera: TCamera);
    procedure StartStatusCheck;
    procedure StartStatusPreview(ACamera: TCamera);
    procedure StopStatusPreview(ACamera: TCamera);
    procedure RunStatusCheck;
    procedure StopStatusCheck;
    procedure StatusCheckFrame(const AFrame: TCameraFrame);
    procedure StatusTimerTimer(Sender: TObject);
  public
    destructor Destroy; override;
    class function Execute(AOwner: TComponent;
      AChannel: TChannel): Boolean; overload; static;
    class function Execute(AOwner: TComponent;
      AWorkTable: TWorkTable): Boolean; overload; static;
  end;

implementation

uses
  uProtocols;

{$R *.fmx}

// Writes camera-settings diagnostics without exposing stored credentials.
procedure CameraSettingsProtocolLog(const ACategory: EProtocolCategory;
  const AName, ADescription, AParams: string);
begin
  if ProtocolManager <> nil then
    ProtocolManager.AddMessage(ACategory, psParameters, AName,
      ADescription, AParams);
end;

class function TFormCameraSettings.Execute(AOwner: TComponent;
  AChannel: TChannel): Boolean;
var
  Form: TFormCameraSettings;
begin
  Form := TFormCameraSettings.Create(AOwner);
  try
    Form.FChannel := AChannel;
    Form.ShowModal;
    Result := Form.FChanged;
  finally
    Form.Free;
  end;
end;

class function TFormCameraSettings.Execute(AOwner: TComponent;
  AWorkTable: TWorkTable): Boolean;
var
  Form: TFormCameraSettings;
begin
  Form := TFormCameraSettings.Create(AOwner);
  try
    Form.FWorkTable := AWorkTable;
    Form.ShowModal;
    Result := Form.FChanged;
  finally
    Form.Free;
  end;
end;

procedure TFormCameraSettings.FormCreate(Sender: TObject);
begin
  FChannel := nil;
  FWorkTable := nil;
  FChanged := False;
  FLoading := False;
  FStatusCheckThread := nil;
  FStatusCheckEvent := TEvent.Create(nil, True, False, '');
  FStatusCheckRunning := 0;
  FStatusCheckCancel := 0;
  FStatusCheckDotCount := 0;

  Caption := 'Настройка камер';
  TabLocal.Visible := False;
  TabNetwork.Text := 'Сетевые камеры';
  TabCatalog.Text := 'Каталог камер';
  TabControlMain.ActiveTab := TabNetwork;
  ButtonParseURL.Text := 'Определить';
  ButtonSaveRecorder.Text := 'Сохранить и добавить все каналы';
  LabelRecorderChannel.Visible := False;
  EditRecorderChannel.Visible := False;
  ButtonAddRecorderChannel.Visible := False;
  LabelStreamIndex.Visible := False;
  EditStreamIndex.Visible := False;
  LabelNetworkState.Position.Y := 326;
  LabelStatusCheck.Visible := False;
  LabelStatusCheck.Text := 'Проверка';
  ButtonClose.Text := 'Закрыть';

  LabelRecorder.Text := 'Регистратор';
  LabelRTSPUrl.Text := 'RTSP URL или шаблон';
  LabelRecorderName.Text := 'Техническое имя';
  LabelRecorderCaption.Text := 'Название';
  LabelHost.Text := 'IP-адрес или DNS';
  LabelPort.Text := 'HTTP-порт';
  LabelUserName.Text := 'Логин';
  LabelPassword.Text := 'Пароль';
  LabelProfile.Text := 'Профиль';
  LabelChannelCount.Text := 'Количество каналов';
  LabelPathTemplate.Text := 'Snapshot URL или шаблон';
  LabelRecorderChannel.Text := 'Номер видеоканала';
  LabelStreamIndex.Text := 'Номер потока';

  ComboProfile.Items.Clear;
  ComboProfile.Items.Add('Произвольный HTTP');
  ComboProfile.Items.Add('Uniview XVR301-04Q3');
  ComboProfile.ItemIndex := 0;

  EditPort.Text := '80';
  EditChannelCount.Text := '1';
  EditRecorderChannel.Text := '1';
  EditStreamIndex.Text := '2';
  EditRTSPUrl.Text := '';
  EditPathTemplate.Text := '';
  EditPassword.Password := True;

  FStatusTimer := TTimer.Create(Self);
  FStatusTimer.Interval := 1000;
  FStatusTimer.OnTimer := StatusTimerTimer;
  FStatusTimer.Enabled := True;
end;

procedure TFormCameraSettings.FormShow(Sender: TObject);
begin
  RequireManager;
  { FMX device enumeration must run on the UI thread. It restores the
    Available flag of saved USB cameras before the background signal test. }
  CameraManager.RefreshLocalDevices;
  RefreshRecorders;
  RefreshCameraCatalog;
  RefreshAssignedCamera;
  StartStatusCheck;
end;

procedure TFormCameraSettings.RequireManager;
begin
  if CameraManager = nil then
    raise EInvalidOpException.Create('Менеджер камер не инициализирован');
end;

procedure TFormCameraSettings.ButtonCloseClick(Sender: TObject);
begin
  Close;
end;

function TFormCameraSettings.SelectedDetectedDevice: TCameraDeviceInfo;
begin
  Result := nil;
  if (ComboDetectedCamera.ItemIndex >= 0) and
     (ComboDetectedCamera.ItemIndex < ComboDetectedCamera.Items.Count) and
     (ComboDetectedCamera.Items.Objects[ComboDetectedCamera.ItemIndex]
       is TCameraDeviceInfo) then
    Result := TCameraDeviceInfo(
      ComboDetectedCamera.Items.Objects[ComboDetectedCamera.ItemIndex]);
end;

function TFormCameraSettings.SelectedRecorder: TCameraRecorder;
begin
  Result := nil;
  if (ComboRecorder.ItemIndex >= 0) and
     (ComboRecorder.ItemIndex < ComboRecorder.Items.Count) and
     (ComboRecorder.Items.Objects[ComboRecorder.ItemIndex]
       is TCameraRecorder) then
    Result := TCameraRecorder(
      ComboRecorder.Items.Objects[ComboRecorder.ItemIndex]);
end;

function TFormCameraSettings.SelectedCatalogCamera: TCamera;
begin
  Result := nil;
  if (ListCameraCatalog.ItemIndex >= 0) and
     (ListCameraCatalog.ItemIndex < ListCameraCatalog.Items.Count) and
     (ListCameraCatalog.Items.Objects[ListCameraCatalog.ItemIndex]
       is TCamera) then
    Result := TCamera(
      ListCameraCatalog.Items.Objects[ListCameraCatalog.ItemIndex]);
end;

function TFormCameraSettings.SelectedProfile: TRecorderProfile;
begin
  if ComboProfile.ItemIndex = 1 then
    Result := rpUniviewXVR301Q3
  else
    Result := rpCustom;
end;

procedure TFormCameraSettings.RefreshDetectedDevices;
var
  Device: TCameraDeviceInfo;
begin
  RequireManager;
  CameraManager.RefreshLocalDevices;
  ComboDetectedCamera.Items.BeginUpdate;
  try
    ComboDetectedCamera.Items.Clear;
    for Device in CameraManager.DetectedDevices do
      if Device <> nil then
        ComboDetectedCamera.Items.AddObject(Device.FriendlyName, Device);
    if ComboDetectedCamera.Items.Count > 0 then
      ComboDetectedCamera.ItemIndex := 0
    else
      ComboDetectedCamera.ItemIndex := -1;
  finally
    ComboDetectedCamera.Items.EndUpdate;
  end;
  ButtonAddLocal.Enabled := ComboDetectedCamera.ItemIndex >= 0;
  if ComboDetectedCamera.Items.Count = 0 then
    LabelLocalInfo.Text := 'Windows не вернула доступных видеоустройств'
  else
    LabelLocalInfo.Text := Format('Обнаружено камер: %d',
      [ComboDetectedCamera.Items.Count]);
end;

procedure TFormCameraSettings.ButtonRefreshLocalClick(Sender: TObject);
begin
  try
    RefreshDetectedDevices;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TFormCameraSettings.ButtonAddLocalClick(Sender: TObject);
var
  Device: TCameraDeviceInfo;
  Camera: TCamera;
begin
  try
    RequireManager;
    Device := SelectedDetectedDevice;
    if Device = nil then
      raise EInvalidOpException.Create('Выберите обнаруженную камеру');
    Camera := CameraManager.AddRecognizedLocalCamera(Device.DevicePath);
    AssignCamera(Camera);
    SaveManagers;
    FChanged := True;
    RefreshCameraCatalog(Camera);
    LabelLocalInfo.Text := 'Камера добавлена и назначена каналу';
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TFormCameraSettings.RefreshRecorders(ASelected: TCameraRecorder);
var
  Recorder: TCameraRecorder;
  Index: Integer;
begin
  RequireManager;
  FLoading := True;
  try
    ComboRecorder.Items.Clear;
    ComboRecorder.Items.AddObject('<Новый регистратор>', nil);
    Index := 0;
    for Recorder in CameraManager.Recorders do
      if Recorder <> nil then
      begin
        ComboRecorder.Items.AddObject(Recorder.Caption, Recorder);
        if Recorder = ASelected then
          Index := ComboRecorder.Items.Count - 1;
      end;
    ComboRecorder.ItemIndex := Index;
    LoadRecorder(SelectedRecorder);
  finally
    FLoading := False;
  end;
end;

procedure TFormCameraSettings.LoadRecorder(ARecorder: TCameraRecorder);
begin
  FLoading := True;
  try
    EditPassword.Text := '';
    if ARecorder = nil then
    begin
      EditRecorderName.Enabled := True;
      EditRecorderName.Text := '';
      EditRecorderCaption.Text := '';
      EditHost.Text := '';
      EditPort.Text := '80';
      EditUserName.Text := '';
      ComboProfile.ItemIndex := 0;
      EditChannelCount.Text := '1';
      EditRTSPUrl.Text := '';
      EditPathTemplate.Text := '';
      LabelNetworkState.Text := 'Новый сетевой источник';
      Exit;
    end;

    EditRecorderName.Enabled := False;
    EditRecorderName.Text := ARecorder.Name;
    EditRecorderCaption.Text := ARecorder.Caption;
    EditHost.Text := ARecorder.Host;
    EditPort.Text := ARecorder.HTTPPort.ToString;
    EditUserName.Text := ARecorder.UserName;
    ComboProfile.ItemIndex := Ord(ARecorder.Profile);
    EditChannelCount.Text := ARecorder.ChannelCount.ToString;
    if ARecorder.ChannelCount > 1 then
      EditRTSPUrl.Text := NormalizeRecorderRTSPTemplate(
        ARecorder.RTSPURLTemplate)
    else
      EditRTSPUrl.Text := ARecorder.RTSPURLTemplate;
    { Do not leave every newly selected FlowService channel on camera 1.
      Existing assignments keep their recorder channel; a new assignment
      starts from the FlowService channel number, limited by recorder size. }
    if (FChannel <> nil) and (FChannel.Camera <> nil) and
       (FChannel.Camera.Recorder = ARecorder) then
      EditRecorderChannel.Text :=
        FChannel.Camera.RecorderChannel.ToString
    else if FChannel <> nil then
      EditRecorderChannel.Text := EnsureRange(FChannel.ID, 1,
        ARecorder.ChannelCount).ToString
    else
      EditRecorderChannel.Text := '1';
    EditPathTemplate.Text := ARecorder.SnapshotURLTemplate;
    if ARecorder.Available then
      LabelNetworkState.Text := 'Регистратор доступен'
    else if ARecorder.LastError <> '' then
      LabelNetworkState.Text := ARecorder.LastError
    else
      LabelNetworkState.Text := 'HTTP-источники ещё не проверены';
  finally
    FLoading := False;
  end;
end;

procedure TFormCameraSettings.ComboRecorderChange(Sender: TObject);
begin
  if not FLoading then
    LoadRecorder(SelectedRecorder);
end;

procedure TFormCameraSettings.ComboProfileChange(Sender: TObject);
begin
  if FLoading then
    Exit;
  if SelectedProfile = rpUniviewXVR301Q3 then
  begin
    EditPort.Text := '80';
    EditChannelCount.Text := '4';
    EditStreamIndex.Text := '2';
    EditRTSPUrl.Text :=
      'rtsp://{host}:554/unicast/c{channel}/s{stream}/live';
    EditPathTemplate.Text :=
      'http://{host}:{port}/onvif-http/snapshot?channel={channel}';
  end;
end;

function TFormCameraSettings.ReadInteger(AEdit: TEdit;
  const ACaption: string; const AMin, AMax: Integer): Integer;
begin
  if not TryStrToInt(Trim(AEdit.Text), Result) or
     (Result < AMin) or (Result > AMax) then
    raise EConvertError.CreateFmt('%s: допустимо значение от %d до %d',
      [ACaption, AMin, AMax]);
end;

procedure TFormCameraSettings.ParseHTTPURL(const AURL: string);
var
  S, Authority, HostPort: string;
  P, PortValue: Integer;
begin
  S := Trim(AURL);
  if StartsText('http://', S) then
    Delete(S, 1, Length('http://'))
  else if StartsText('https://', S) then
    Delete(S, 1, Length('https://'))
  else
    raise EArgumentException.Create(
      'HTTP-ссылка должна начинаться с http:// или https://');

  P := Pos('/', S);
  if P > 0 then
    Authority := Copy(S, 1, P - 1)
  else
    Authority := S;
  HostPort := Authority;

  PortValue := 80;
  P := LastDelimiter(':', HostPort);
  if P > 0 then
  begin
    EditHost.Text := Copy(HostPort, 1, P - 1);
    if not TryStrToInt(Copy(HostPort, P + 1, MaxInt), PortValue) then
      raise EConvertError.Create('Некорректный HTTP-порт');
  end
  else
    EditHost.Text := HostPort;

  if Trim(EditHost.Text) = '' then
    raise EArgumentException.Create('В HTTP-ссылке отсутствует адрес');
  EditPort.Text := PortValue.ToString;
  if Trim(EditRecorderName.Text) = '' then
    EditRecorderName.Text := 'Recorder_' +
      StringReplace(EditHost.Text, '.', '_', [rfReplaceAll]);
  if Trim(EditRecorderCaption.Text) = '' then
    EditRecorderCaption.Text := EditRecorderName.Text;
end;

function TFormCameraSettings.ExpandHTTPTemplate(
  const ATemplate: string): string;
begin
  Result := StringReplace(Trim(ATemplate), '{host}',
    Trim(EditHost.Text), [rfReplaceAll]);
  Result := StringReplace(Result, '{port}',
    Trim(EditPort.Text), [rfReplaceAll]);
  Result := StringReplace(Result, '{channel}',
    Trim(EditRecorderChannel.Text), [rfReplaceAll]);
  Result := StringReplace(Result, '{stream}',
    Trim(EditStreamIndex.Text), [rfReplaceAll]);
end;

procedure TFormCameraSettings.ButtonParseURLClick(Sender: TObject);
var
  RTSPURL, SnapshotURL, Candidate, ErrorText, Password,
    SnapshotTemplateFound, DeviceServiceURL, ONVIFError,
    RTSPError, DetectionStage: string;
  StreamIndex, ChannelNumber, ChannelCount: Integer;
begin
  ButtonParseURL.Enabled := False;
  DetectionStage := 'ValidateInput';
  try
    try
      if Trim(EditHost.Text) = '' then
        raise EArgumentException.Create('Не задан IP-адрес или DNS-имя');

      Password := EditPassword.Text;
      if (Password = '') and (SelectedRecorder <> nil) then
      begin
        Password := SelectedRecorder.SessionPassword;
        if Password = '' then
          ReadCameraCredential(SelectedRecorder.CredentialName, Password);
      end;

      if not TryStrToInt(Trim(EditRecorderChannel.Text), ChannelNumber) then
        ChannelNumber := 1;
      if not TryStrToInt(Trim(EditChannelCount.Text), ChannelCount) then
        ChannelCount := 1;
      if not TryStrToInt(Trim(EditStreamIndex.Text), StreamIndex) then
        StreamIndex := 1;

      CameraSettingsProtocolLog(pcAction, 'CameraSettings.DetectBegin',
        'Нажата кнопка определения адреса видеопотока',
        Format('Host=%s; HTTPPort=%s; Channel=%d; Stream=%d; ' +
          'ChannelCount=%d; RawRTSP=%s; RawSnapshot=%s; User=%s; ' +
          'Password=%s',
          [Trim(EditHost.Text), Trim(EditPort.Text), ChannelNumber,
           StreamIndex, ChannelCount, Trim(EditRTSPUrl.Text),
           Trim(EditPathTemplate.Text),
           IfThen(Trim(EditUserName.Text) <> '', 'задан', 'не задан'),
           IfThen(Password <> '', 'задан', 'не задан')]));

      SnapshotURL := '';
      SnapshotTemplateFound := '';
      RTSPURL := '';
      RTSPError := '';
      ONVIFError := '';
      ErrorText := '';

      { A non-empty RTSP field must never fall through to HTTP detection.
        Expand and validate it, then leave signal verification to FFmpeg. }
      if Trim(EditRTSPUrl.Text) <> '' then
      begin
        DetectionStage := 'ConfiguredRTSP';
        Candidate := ExpandHTTPTemplate(EditRTSPUrl.Text);
        CameraSettingsProtocolLog(pcProc,
          'CameraSettings.ConfiguredRTSPResolved',
          'Подготовлен настроенный RTSP URI',
          Format('RawRTSP=%s; ExpandedRTSP=%s',
            [Trim(EditRTSPUrl.Text), Candidate]));
        if not StartsText('rtsp://', Candidate) then
          raise EArgumentException.CreateFmt(
            'Некорректный RTSP URL или шаблон: %s', [Candidate]);

        { Candidate is used only for validation. Keep the original
          placeholder template in the edit; otherwise detecting channel 1
          turns the recorder-wide template into a fixed c1 URL and every
          subsequently added channel opens the first camera. }
        LabelNetworkState.Text := 'RTSP настроен: ' + Candidate +
          '; видеосигнал будет проверен при открытии видео';
        CameraSettingsProtocolLog(pcInfo,
          'CameraSettings.ConfiguredRTSPAccepted',
          'Настроенный RTSP URI принят без HTTP-проверки',
          Format('RTSP=%s; Channel=%d; Stream=%d',
            [Candidate, ChannelNumber, StreamIndex]));
        Exit;
      end;

      DetectionStage := 'ONVIF.GetStreamUri';
      DeviceServiceURL := Format('http://%s:%s/onvif/device_service',
        [Trim(EditHost.Text), Trim(EditPort.Text)]);
      CameraSettingsProtocolLog(pcAction, 'CameraSettings.ONVIFStreamBegin',
        'Начинается определение RTSP URI через ONVIF',
        Format('DeviceService=%s; Channel=%d; Stream=%d; ChannelCount=%d',
          [DeviceServiceURL, ChannelNumber, StreamIndex, ChannelCount]));
      if TCameraHTTPBackend.DiscoverONVIFStream(DeviceServiceURL,
        Trim(EditUserName.Text), Password, ChannelNumber, StreamIndex,
        ChannelCount, RTSPURL, RTSPError) and (RTSPURL <> '') then
      begin
        EditRTSPUrl.Text := RTSPURL;
        LabelNetworkState.Text := 'RTSP обнаружен; видеосигнал будет ' +
          'проверен при открытии видео';
        CameraSettingsProtocolLog(pcInfo,
          'CameraSettings.ONVIFStreamSuccess',
          'ONVIF вернул RTSP URI',
          Format('RTSP=%s; Channel=%d; Stream=%d',
            [RTSPURL, ChannelNumber, StreamIndex]));
        Exit;
      end;

      DetectionStage := 'ONVIF.GetSnapshotUri';
      CameraSettingsProtocolLog(pcAction, 'CameraSettings.ONVIFSnapshotBegin',
        'Начинается определение Snapshot URI через ONVIF',
        Format('DeviceService=%s; Channel=%d; Stream=%d; ChannelCount=%d',
          [DeviceServiceURL, ChannelNumber, StreamIndex, ChannelCount]));
      if TCameraHTTPBackend.DiscoverONVIFSnapshot(DeviceServiceURL,
        Trim(EditUserName.Text), Password, ChannelNumber, StreamIndex,
        ChannelCount, SnapshotURL, ONVIFError) then
      begin
        SnapshotTemplateFound := Trim(EditPathTemplate.Text);
      end
      else
      begin
        DetectionStage := 'Snapshot.TemplateProbe';
        Candidate := ExpandHTTPTemplate(EditPathTemplate.Text);
        if (Candidate <> '') and TCameraHTTPBackend.ProbeSnapshot(Candidate,
          Trim(EditUserName.Text), Password, ErrorText) then
        begin
          SnapshotURL := Candidate;
          SnapshotTemplateFound := Trim(EditPathTemplate.Text);
        end
        else
        begin
          DetectionStage := 'Snapshot.ChannelCGIProbe';
          Candidate := Format(
            'http://%s:%s/cgi-bin/snapshot.cgi?channel=%s',
            [Trim(EditHost.Text), Trim(EditPort.Text),
             Trim(EditRecorderChannel.Text)]);
          if TCameraHTTPBackend.ProbeSnapshot(Candidate,
            Trim(EditUserName.Text), Password, ErrorText) then
          begin
            SnapshotURL := Candidate;
            SnapshotTemplateFound :=
              'http://{host}:{port}/cgi-bin/snapshot.cgi?channel={channel}';
          end
          else
          begin
            DetectionStage := 'Snapshot.DefaultCGIProbe';
            Candidate := Format('http://%s:%s/cgi-bin/snapshot.cgi',
              [Trim(EditHost.Text), Trim(EditPort.Text)]);
            if TCameraHTTPBackend.ProbeSnapshot(Candidate,
              Trim(EditUserName.Text), Password, ErrorText) then
            begin
              SnapshotURL := Candidate;
              SnapshotTemplateFound :=
                'http://{host}:{port}/cgi-bin/snapshot.cgi';
            end;
          end;
        end;
      end;

      if SnapshotURL <> '' then
        EditPathTemplate.Text := SnapshotTemplateFound;
      if (RTSPURL = '') and (SnapshotURL = '') then
      begin
        if RTSPError <> '' then
          ErrorText := RTSPError
        else if ONVIFError <> '' then
          ErrorText := ONVIFError;
        LabelNetworkState.Text :=
          'Регистратор настроен; видеосигнал не обнаружен: ' + ErrorText;
        CameraSettingsProtocolLog(pcWarning,
          'CameraSettings.DetectUnavailable',
          'Адрес видеопотока не обнаружен',
          Format('Stage=%s; DeviceService=%s; RTSPError=%s; ' +
            'ONVIFError=%s; LastError=%s',
            [DetectionStage, DeviceServiceURL, RTSPError,
             ONVIFError, ErrorText]));
        Exit;
      end;

      LabelNetworkState.Text := Format(
        'Обнаружено: RTSP=%s; Snapshot=%s',
        [IfThen(RTSPURL <> '', RTSPURL, 'нет'),
         IfThen(SnapshotURL <> '', SnapshotURL, 'нет')]);
      CameraSettingsProtocolLog(pcInfo, 'CameraSettings.DetectSuccess',
        'Определение адреса видеопотока завершено',
        Format('RTSP=%s; Snapshot=%s',
          [IfThen(RTSPURL <> '', RTSPURL, '<empty>'),
           IfThen(SnapshotURL <> '', SnapshotURL, '<empty>')]));
    except
      on E: Exception do
      begin
        CameraSettingsProtocolLog(pcError,
          'CameraSettings.DetectException',
          'Ошибка определения адреса видеопотока',
          Format('Stage=%s; Host=%s; HTTPPort=%s; ErrorClass=%s; Error=%s',
            [DetectionStage, Trim(EditHost.Text), Trim(EditPort.Text),
             E.ClassName, E.Message]));
        ShowMessage(E.Message);
      end;
    end;
  finally
    ButtonParseURL.Enabled := True;
  end;
end;

procedure TFormCameraSettings.ButtonSaveRecorderClick(Sender: TObject);
var
  Recorder: TCameraRecorder;
  Camera: TCamera;
  AssignedCamera: TCamera;
  Profile: TRecorderProfile;
  CredentialName: string;
  RecorderName, RecorderCaption, Host, RTSPTemplate,
    SnapshotTemplate: string;
  Port, ChannelCount, StreamIndex, ChannelNumber: Integer;
begin
  try
    RequireManager;
    { Validate all user input before adding or changing an object in the
      manager. A failed validation must not leave a half-created recorder. }
    Recorder := SelectedRecorder;
    RecorderName := Trim(EditRecorderName.Text);
    if (Recorder = nil) and (RecorderName = '') then
      raise EArgumentException.Create(
        'Не задано техническое имя регистратора');

    RecorderCaption := Trim(EditRecorderCaption.Text);
    if RecorderCaption = '' then
      RecorderCaption := RecorderName;
    Host := Trim(EditHost.Text);
    if Host = '' then
      raise EArgumentException.Create('Не задан IP-адрес или DNS-имя');
    Port := ReadInteger(EditPort, 'HTTP-порт', 1, 65535);
    ChannelCount := ReadInteger(EditChannelCount,
      'Количество каналов', 1, 256);
    StreamIndex := 2;
    if Recorder <> nil then
      StreamIndex := Recorder.DefaultStreamIndex;
    if StreamIndex < 1 then
      StreamIndex := 2;
    RTSPTemplate := Trim(EditRTSPUrl.Text);
    if ChannelCount > 1 then
      RTSPTemplate := NormalizeRecorderRTSPTemplate(RTSPTemplate);
    SnapshotTemplate := Trim(EditPathTemplate.Text);
    if (RTSPTemplate = '') and (SnapshotTemplate = '') then
      raise EArgumentException.Create(
        'Не задан ни RTSP URL, ни Snapshot URL');
    Profile := SelectedProfile;

    if Recorder = nil then
      Recorder := CameraManager.AddRecorder(RecorderName, Host, Profile)
    else
      Recorder.Profile := Profile;

    Recorder.Caption := RecorderCaption;
    Recorder.DeviceID := Recorder.Name;
    Recorder.Host := Host;
    Recorder.HTTPPort := Port;
    Recorder.UserName := Trim(EditUserName.Text);
    Recorder.ChannelCount := ChannelCount;
    Recorder.DefaultStreamIndex := StreamIndex;
    Recorder.RTSPURLTemplate := RTSPTemplate;
    Recorder.SnapshotURLTemplate := SnapshotTemplate;
    Recorder.SnapshotInterval := 500;

    CredentialName := Recorder.CredentialName;
    if CredentialName = '' then
      CredentialName := 'FlowService.Camera.' + Recorder.Name;
    Recorder.CredentialName := CredentialName;
    if EditPassword.Text <> '' then
    begin
      { HTTP backend works on Windows and Linux. Keep the entered password in
        the recorder for the current process on every platform. Windows also
        persists it in Credential Manager; a Linux Secret Service adapter can
        later persist it without putting the password in FPP. }
      Recorder.SessionPassword := EditPassword.Text;
{$IFDEF MSWINDOWS}
      if not StoreCameraCredential(CredentialName, Recorder.UserName,
        EditPassword.Text) then
        raise EInvalidOpException.Create(
          'Не удалось сохранить пароль в диспетчере учётных данных Windows');
{$ENDIF}
    end;

    { A recorder is a multichannel source. Create or update its complete
      camera catalog in one operation; there is no separate manual add step. }
    AssignedCamera := nil;
    for ChannelNumber := 1 to Recorder.ChannelCount do
    begin
      Camera := CameraManager.AddRecorderChannel(Recorder, ChannelNumber,
        Recorder.DefaultStreamIndex);
      if FChannel <> nil then
      begin
        if (FChannel.Camera <> nil) and
           (FChannel.Camera.Recorder = Recorder) and
           (FChannel.Camera.RecorderChannel = ChannelNumber) then
          AssignedCamera := Camera
        else if (FChannel.Camera = nil) and
          (ChannelNumber = EnsureRange(FChannel.ID, 1,
            Recorder.ChannelCount)) then
          AssignedCamera := Camera;
      end;
    end;

    if AssignedCamera <> nil then
      AssignCamera(AssignedCamera);
    SaveManagers;
    FChanged := True;
    RefreshRecorders(Recorder);
    if AssignedCamera <> nil then
      RefreshCameraCatalog(AssignedCamera)
    else
      RefreshCameraCatalog;
    LabelNetworkState.Text := Format(
      'Регистратор сохранён. Добавлены или обновлены все каналы: %d',
      [Recorder.ChannelCount]);
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TFormCameraSettings.ButtonAddRecorderChannelClick(Sender: TObject);
var
  Recorder: TCameraRecorder;
  Camera: TCamera;
  MJPEGURL, SnapshotURL, ErrorText: string;
  ChannelNumber, StreamIndex: Integer;
begin
  try
    RequireManager;
    Recorder := SelectedRecorder;
    if Recorder = nil then
      raise EInvalidOpException.Create(
        'Сначала сохраните или выберите регистратор');
    ChannelNumber := ReadInteger(EditRecorderChannel,
      'Номер видеоканала', 1, Recorder.ChannelCount);
    StreamIndex := ReadInteger(EditStreamIndex, 'Номер потока', 0, 16);
    Camera := CameraManager.AddRecorderChannel(Recorder, ChannelNumber,
      StreamIndex);
    if CameraManager.DetectHTTPURLs(Camera, MJPEGURL, SnapshotURL,
      ErrorText) then
    begin
      if MJPEGURL <> '' then
        Camera.MJPEGURL := MJPEGURL;
      if SnapshotURL <> '' then
        Camera.SnapshotURL := SnapshotURL;
    end;
    AssignCamera(Camera);
    SaveManagers;
    FChanged := True;
    RefreshCameraCatalog(Camera);
    if Camera.SignalAvailable then
      LabelNetworkState.Text := Format(
        'Канал %d добавлен и назначен; видеосигнал получен',
        [ChannelNumber])
    else if Camera.Available then
      LabelNetworkState.Text := Format(
        'Канал %d добавлен и назначен; ожидается видеосигнал: %s',
        [ChannelNumber, ErrorText])
    else
      LabelNetworkState.Text := Format(
        'Канал %d добавлен и назначен, но регистратор недоступен: %s',
        [ChannelNumber, ErrorText]);
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

function TFormCameraSettings.CameraCatalogSignature: string;
var
  Camera: TCamera;
begin
  Result := '';
  if CameraManager = nil then
    Exit;
  for Camera in CameraManager.Cameras do
    if Camera <> nil then
      Result := Result + Format('%s|%s|%d|%d|%d;',
        [Camera.Name, Camera.Caption, Ord(Camera.Available),
         Ord(Camera.SignalAvailable), Ord(Camera.State)]);
end;

procedure TFormCameraSettings.RefreshCameraCatalog(ASelected: TCamera);
var
  Camera: TCamera;
  Index: Integer;
  StateText: string;
begin
  RequireManager;
  ListCameraCatalog.Items.Clear;
  Index := -1;
  for Camera in CameraManager.Cameras do
    if Camera <> nil then
    begin
      if Camera.SignalAvailable then
        StateText := 'активна, видеосигнал есть'
      else if Camera.State in [csConnecting, csStarting] then
        StateText := 'подключение'
      else if Camera.State = csReconnecting then
        StateText := 'переподключение, сигнала нет'
      else if Camera.State in [csUnavailable, csError] then
        StateText := 'ошибка, сигнала нет'
      else if Trim(Camera.LastCameraError) <> '' then
        StateText := 'нет сигнала'
      else if Camera.Available and
        (Camera.SourceType = cstLocalDevice) then
        StateText := 'доступна, сигнал не проверен'
      else if Camera.Available then
        StateText := 'доступна, сигнала нет'
      else if Camera.SourceType <> cstLocalDevice then
        StateText := 'настроена, сигнал не проверен'
      else
        StateText := 'недоступна';
      ListCameraCatalog.Items.AddObject(
        Format('%s [%s]', [Camera.Caption, StateText]), Camera);
      if Camera = ASelected then
        Index := ListCameraCatalog.Items.Count - 1;
    end;
  if (Index < 0) and (FWorkTable <> nil) and
     (FWorkTable.Camera <> nil) then
    for Index := 0 to ListCameraCatalog.Items.Count - 1 do
      if ListCameraCatalog.Items.Objects[Index] = FWorkTable.Camera then
        Break;
  if (Index < 0) and (FChannel <> nil) and (FChannel.Camera <> nil) then
    for Index := 0 to ListCameraCatalog.Items.Count - 1 do
      if ListCameraCatalog.Items.Objects[Index] = FChannel.Camera then
        Break;
  if (Index >= 0) and (Index < ListCameraCatalog.Items.Count) then
    ListCameraCatalog.ItemIndex := Index
  else if ListCameraCatalog.Items.Count > 0 then
    ListCameraCatalog.ItemIndex := 0
  else
    ListCameraCatalog.ItemIndex := -1;
  FLastCatalogSignature := CameraCatalogSignature;
end;

procedure TFormCameraSettings.RefreshAssignedCamera;
begin
  if FWorkTable <> nil then
  begin
    if FWorkTable.Cameras.Count = 0 then
      LabelAssignedCamera.Text := 'Камеры рабочему столу не назначены'
    else
      LabelAssignedCamera.Text := Format(
        'Камер рабочего стола: %d', [FWorkTable.Cameras.Count]);
  end
  else if FChannel = nil then
    LabelAssignedCamera.Text := 'Канал FlowService не выбран'
  else if FChannel.Camera = nil then
    LabelAssignedCamera.Text := 'Камера каналу не назначена'
  else
    LabelAssignedCamera.Text := 'Назначена каналу: ' +
      FChannel.Camera.Caption;
end;

procedure TFormCameraSettings.AssignCamera(ACamera: TCamera);
begin
  if FWorkTable <> nil then
    FWorkTable.AddCamera(ACamera)
  else if FChannel <> nil then
    FChannel.Camera := ACamera
  else
    raise EInvalidOpException.Create(
      'Не выбран рабочий стол или канал FlowService');
  RefreshAssignedCamera;
end;

procedure TFormCameraSettings.SaveManagers;
begin
  RequireManager;
  CameraManager.SaveToStorage;
  if WorkTableManager <> nil then
    WorkTableManager.Save;
end;

procedure TFormCameraSettings.StartStatusCheck;
begin
  if (CameraManager = nil) or (FStatusCheckThread <> nil) then
    Exit;

  TInterlocked.Exchange(FStatusCheckCancel, 0);
  TInterlocked.Exchange(FStatusCheckRunning, 1);
  FStatusCheckDotCount := 0;
  LabelStatusCheck.Text := 'Проверка';
  LabelStatusCheck.Visible := True;
  FStatusTimer.Interval := 250;

  FStatusCheckThread := TThread.CreateAnonymousThread(
    procedure
    begin
      RunStatusCheck;
    end);
  FStatusCheckThread.FreeOnTerminate := False;
  FStatusCheckThread.Start;
end;

procedure TFormCameraSettings.StartStatusPreview(ACamera: TCamera);
begin
  if (ACamera <> nil) and
     (ACamera.SourceType = cstLocalDevice) then
  begin
    { FMX requires local capture-device calls on the UI thread. Only the
      short start operation is marshalled there; waiting for a frame and
      all timeouts remain in the background status thread. }
    TThread.Synchronize(nil,
      procedure
      begin
        if TInterlocked.CompareExchange(
             FStatusCheckCancel, 0, 0) <> 0 then
          Exit;
        if not ACamera.Available then
        begin
          { The device is absent from the current Windows device list.
            Do not raise a first-chance exception in the debugger. }
          FStatusCheckEvent.SetEvent;
          Exit;
        end;
        CameraManager.StartPreview(ACamera,
          procedure(const AFrame: TCameraFrame)
          begin
            StatusCheckFrame(AFrame);
          end);
      end);
  end
  else
    CameraManager.StartPreview(ACamera,
      procedure(const AFrame: TCameraFrame)
      begin
        StatusCheckFrame(AFrame);
      end);
end;

procedure TFormCameraSettings.StopStatusPreview(ACamera: TCamera);
begin
  if (ACamera <> nil) and
     (ACamera.SourceType = cstLocalDevice) then
    TThread.Synchronize(nil,
      procedure
      begin
        CameraManager.StopPreview(ACamera);
      end)
  else
    CameraManager.StopPreview(ACamera);
end;

procedure TFormCameraSettings.RunStatusCheck;
const
  CCameraCheckTimeoutMs = 6000;
var
  I: Integer;
  Camera: TCamera;
  StartedAt: UInt64;
  WaitResult: TWaitResult;
begin
  try
    if CameraManager = nil then
      Exit;

    for I := 0 to CameraManager.Cameras.Count - 1 do
    begin
      if TInterlocked.CompareExchange(FStatusCheckCancel, 0, 0) <> 0 then
        Break;

      Camera := CameraManager.Cameras[I];
      if Camera = nil then
        Continue;

      FStatusCheckEvent.ResetEvent;
      StartedAt := GetTickCount64;
      try
        StartStatusPreview(Camera);

        repeat
          WaitResult := FStatusCheckEvent.WaitFor(100);
        until (WaitResult = wrSignaled) or
          (TInterlocked.CompareExchange(FStatusCheckCancel, 0, 0) <> 0) or
          (GetTickCount64 - StartedAt >= CCameraCheckTimeoutMs);
      except
        { Camera state and LastCameraError are filled by CameraManager. }
      end;

      try
        StopStatusPreview(Camera);
      except
        { A failed status probe must not terminate checking other cameras. }
      end;
    end;
  finally
    TInterlocked.Exchange(FStatusCheckRunning, 0);
  end;
end;

procedure TFormCameraSettings.StatusCheckFrame(
  const AFrame: TCameraFrame);
begin
  if (AFrame <> nil) and
     (TInterlocked.CompareExchange(FStatusCheckCancel, 0, 0) = 0) then
    FStatusCheckEvent.SetEvent;
end;

procedure TFormCameraSettings.StopStatusCheck;
begin
  TInterlocked.Exchange(FStatusCheckCancel, 1);
  if FStatusCheckEvent <> nil then
    FStatusCheckEvent.SetEvent;

  if FStatusCheckThread <> nil then
  begin
    FStatusCheckThread.WaitFor;
    FreeAndNil(FStatusCheckThread);
  end;

  TInterlocked.Exchange(FStatusCheckRunning, 0);
  FStatusTimer.Interval := 1000;
  LabelStatusCheck.Visible := False;
end;

procedure TFormCameraSettings.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  StopStatusCheck;
end;

destructor TFormCameraSettings.Destroy;
begin
  StopStatusCheck;
  FreeAndNil(FStatusCheckEvent);
  inherited;
end;

procedure TFormCameraSettings.StatusTimerTimer(Sender: TObject);
var
  SelectedCamera: TCamera;
begin
  if FLoading then
    Exit;

  if TInterlocked.CompareExchange(FStatusCheckRunning, 0, 0) <> 0 then
  begin
    Inc(FStatusCheckDotCount);
    if FStatusCheckDotCount > 3 then
      FStatusCheckDotCount := 0;
    LabelStatusCheck.Text := 'Проверка' +
      StringOfChar('.', FStatusCheckDotCount);
  end
  else if FStatusCheckThread <> nil then
  begin
    FStatusCheckThread.WaitFor;
    FreeAndNil(FStatusCheckThread);
    FStatusTimer.Interval := 1000;
    LabelStatusCheck.Visible := False;
  end;

  if TabControlMain.ActiveTab <> TabCatalog then
    Exit;
  if CameraCatalogSignature = FLastCatalogSignature then
    Exit;
  SelectedCamera := SelectedCatalogCamera;
  RefreshCameraCatalog(SelectedCamera);
end;
end.
