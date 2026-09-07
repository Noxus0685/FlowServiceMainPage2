unit frmPhotoReading;

interface

uses
  FMX.Controls, FMX.Dialogs, FMX.Edit, FMX.Forms, FMX.Graphics, FMX.Layouts,
  FMX.Controls.Presentation, FMX.ListBox, FMX.Media, FMX.Objects,
  FMX.StdCtrls, FMX.Types, System.Classes, System.IOUtils, System.Math,
  System.StrUtils, System.SysUtils, System.Types, System.UITypes, uCamera,
  uWorkTable;

type
  TFormPhotoReading = class(TForm)
    FooterArea: TLayout;
    BottomArea: TLayout;
    ButtonPanel: TLayout;
    ReadingPanel: TLayout;
    TransformPanel: TLayout;
    ScaleRow: TLayout;
    RotationRow: TLayout;
    PhotoFrame: TRectangle;
    PhotoScrollBox: TScrollBox;
    ImageHost: TLayout;
    PhotoImage: TImage;
    NotFoundLabel: TLabel;
    ScaleTrackBar: TTrackBar;
    RotationTrackBar: TTrackBar;
    ScaleLabel: TLabel;
    RotationLabel: TLabel;
    ReadingLabel: TLabel;
    EditReading: TEdit;
    CommentLabel: TLabel;
    EditComment: TEdit;
    PhotoSourceLayout: TLayout;
    LabelPhotoVideo: TLabel;
    SwitchPhotoVideo: TSwitch;
    LoadPhotoButton: TCornerButton;
    TakePhotoButton: TCornerButton;
    ApplyButton: TCornerButton;
    CloseButton: TCornerButton;
    SettingsHeaderLayout: TLayout;
    SettingsToggleButton: TSpeedButton;
    CameraResolutionLayout: TLayout;
    CameraResolutionLabel: TLabel;
    CameraResolutionComboBox: TComboBox;
    FocusRow: TLayout;
    FocusLabel: TLabel;
    FocusTrackBar: TTrackBar;
    FocusApplyTimer: TTimer;
    SharpnessRow: TLayout;
    SharpnessLabel: TLabel;
    SharpnessTrackBar: TTrackBar;
    SharpnessApplyTimer: TTimer;
    CameraSelectLayout: TLayout;
    CameraSelectLabel: TLabel;
    WorkTableCameraComboBox: TComboBox;
    procedure FormCreate(Sender: TObject);
    procedure CloseClick(Sender: TObject);
    procedure FormKeyDownHandler(Sender: TObject; var Key: Word;
      var KeyChar: Char; Shift: TShiftState);
    procedure SaveClick(Sender: TObject);
    procedure LoadPhotoClick(Sender: TObject);
    procedure TakePhotoClick(Sender: TObject);
    procedure PhotoVideoSwitch(Sender: TObject);
    procedure FormCloseHandler(Sender: TObject; var Action: TCloseAction);
    procedure FormResizeHandler(Sender: TObject);
    procedure CalcPhotoContentBounds(Sender: TObject;
      var ContentBounds: TRectF);
    procedure PhotoMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Single);
    procedure PhotoMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Single);
    procedure PhotoMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Single);
    procedure PhotoMouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; var Handled: Boolean);
    procedure ScaleTrackBarChange(Sender: TObject);
    procedure RotationTrackBarChange(Sender: TObject);
    procedure CameraResolutionChange(Sender: TObject);
    procedure SettingsToggleClick(Sender: TObject);
    procedure FocusTrackBarChange(Sender: TObject);
    procedure FocusApplyTimerTimer(Sender: TObject);
    procedure SharpnessTrackBarChange(Sender: TObject);
    procedure SharpnessApplyTimerTimer(Sender: TObject);
    procedure WorkTableCameraChange(Sender: TObject);
    procedure StartPreviewTimerTimer(Sender: TObject);
  private
    FSelectedPhotoFile: string;
    FInitialImageFile: string;
    FPhotoContentWidth: Single;
    FPhotoContentHeight: Single;
    FPhotoDragging: Boolean;
    FPhotoMousePosition: TPointF;
    FPhotoDragStart: TPointF;
    FPhotoDragStartViewport: TPointF;
    FZoomAnchorActive: Boolean;
    FZoomAnchorViewPoint: TPointF;
    FZoomAnchorOffset: TPointF;
    FZoomScaleRatio: Single;
    FUsingCamera: Boolean;
    FAssignedCamera: TCamera;
    FSettingsVisible: Boolean;
    FUpdatingCameraResolution: Boolean;
    FUpdatingFocus: Boolean;
    FFocusMin: Integer;
    FFocusStep: Integer;
    FUpdatingSharpness: Boolean;
    FSharpnessMin: Integer;
    FSharpnessStep: Integer;
    FCameraCaptureSettings: TArray<TVideoCaptureSetting>;
    FCaptureStopTimer: TTimer;
    FStartPreviewTimer: TTimer;
    FClosing: Boolean;
    FWorkTable: TWorkTable;
    FWorkTableViewerMode: Boolean;
    FSwitchingWorkTableCamera: Boolean;
    procedure FillWorkTableCameras;
    function SelectedWorkTableCamera: TCamera;
    function CameraCanStart: Boolean;
    procedure FillCameraResolutionList;
    procedure InitializeFocusControl;
    procedure ApplyFocusValue;
    procedure InitializeSharpnessControl;
    procedure ApplySharpnessValue;
    procedure UpdateSettingsPanelLayout;
    procedure StartCamera;
    procedure StopCamera;
    procedure CameraPreviewFrameReady(const AFrame: TCameraFrame);
    procedure CameraPhotoFrameReady(const AFrame: TCameraFrame);
    procedure CaptureStopTimerTimer(Sender: TObject);
    procedure LoadImage(const AImageFile: string);
    function ResolveEtalonPhotoPath(const AStoredPath: string): string;
    function StorePendingEtalonPhoto(const ASourcePath,
      APreviousStoredPath: string): string;
    procedure UpdateImageLayout;
    function TryReadValue(out AValue: Double): Boolean;
  public
    class function Execute(const AImageFile, ACurrentText,
      AReadingCaption, AReadingUnit: string; ACamera: TCamera;
      var AComment: string;
      out AValue: Double; out ASelectedPhotoFile: string): Boolean;
    class procedure ExecuteForWorkTable(const AWorkTable: TWorkTable);
  end;

implementation

uses
  uProjectSettings;

{$R *.fmx}

const
  CInvalidNumberMessage = 'Некорректное числовое значение';
  CSettingsRowHeight = 36;
  CFocusApplyDelayMs = 300;
  CSharpnessApplyDelayMs = 300;

procedure TFormPhotoReading.FormCreate(Sender: TObject);

  procedure SetupDialogButton(AButton: TCornerButton);
  begin
    AButton.StyledSettings := [TStyledSetting.Family, TStyledSetting.Size,
      TStyledSetting.Style];
    AButton.TextSettings.FontColor := TAlphaColors.Darkgreen;
    AButton.XRadius := 3;
    AButton.YRadius := 3;
  end;

begin
  SetupDialogButton(LoadPhotoButton);
  SetupDialogButton(TakePhotoButton);
  SetupDialogButton(ApplyButton);
  SetupDialogButton(CloseButton);
  LoadPhotoButton.Visible := True;
  TakePhotoButton.Visible := False;
  CameraResolutionLayout.Visible := False;
  FocusRow.Visible := False;
  FocusTrackBar.Enabled := False;
  FocusApplyTimer.Enabled := False;
  FocusApplyTimer.Interval := CFocusApplyDelayMs;
  SharpnessRow.Visible := False;
  SharpnessTrackBar.Enabled := False;
  SharpnessApplyTimer.Enabled := False;
  SharpnessApplyTimer.Interval := CSharpnessApplyDelayMs;
  FSettingsVisible := False;
  FClosing := False;
  FWorkTable := nil;
  FWorkTableViewerMode := False;
  FSwitchingWorkTableCamera := False;
  CameraSelectLayout.Visible := False;
  FCaptureStopTimer := TTimer.Create(Self);
  FCaptureStopTimer.Enabled := False;
  FCaptureStopTimer.Interval := 1;
  FCaptureStopTimer.OnTimer := CaptureStopTimerTimer;
  FStartPreviewTimer := TTimer.Create(Self);
  FStartPreviewTimer.Enabled := False;
  FStartPreviewTimer.Interval := 1;
  FStartPreviewTimer.OnTimer := StartPreviewTimerTimer;
  TransformPanel.Visible := False;
  ScaleTrackBarChange(ScaleTrackBar);
  RotationTrackBarChange(RotationTrackBar);
  UpdateSettingsPanelLayout;
end;

function TFormPhotoReading.CameraCanStart: Boolean;
begin
  Result := FAssignedCamera <> nil;
  if not Result then
    Exit;
  if FAssignedCamera.SourceType = cstLocalDevice then
    Result := FAssignedCamera.Available
  else
    Result := (FAssignedCamera.Recorder <> nil) and
      (Trim(FAssignedCamera.Recorder.Host) <> '');
end;

// Opens the reading editor and returns the value, photo, and comment.
class function TFormPhotoReading.Execute(const AImageFile, ACurrentText,
  AReadingCaption, AReadingUnit: string; ACamera: TCamera;
  var AComment: string;
  out AValue: Double; out ASelectedPhotoFile: string): Boolean;
var
  Form: TFormPhotoReading;
  ReadingCaption: string;
  UnitSuffix: string;
begin
  ASelectedPhotoFile := '';
  Form := TFormPhotoReading.Create(nil);
  try
    Form.FAssignedCamera := ACamera;
    Form.SwitchPhotoVideo.IsChecked := False;
    Form.SwitchPhotoVideo.Enabled := Form.CameraCanStart;
    if not Form.SwitchPhotoVideo.Enabled then
      Form.SwitchPhotoVideo.Hint :=
        'Для канала не назначена подключенная камера';
    ReadingCaption := Trim(AReadingCaption);
    UnitSuffix := ', ' + Trim(AReadingUnit);
    { Заголовок столбца уже может содержать размерность; повторно ее
      добавляем только для старых вызовов без единицы в заголовке. }
    if (Trim(AReadingUnit) <> '') and
       not EndsText(UnitSuffix, ReadingCaption) then
      ReadingCaption := ReadingCaption + UnitSuffix;
    Form.ReadingLabel.Text := ReadingCaption;
    Form.EditReading.Text := ACurrentText;
    Form.EditComment.Text := AComment;
    Form.FInitialImageFile := AImageFile;
    Form.LoadImage(AImageFile);
    Result := Form.ShowModal = mrOk;
    if Result then
    begin
      Result := Form.TryReadValue(AValue);
      if Result then
      begin
        ASelectedPhotoFile := Form.FSelectedPhotoFile;
        AComment := Form.EditComment.Text;
      end;
    end;
  finally
    Form.Free;
  end;
end;

class procedure TFormPhotoReading.ExecuteForWorkTable(
  const AWorkTable: TWorkTable);
var
  Form: TFormPhotoReading;
begin
  if AWorkTable = nil then
    raise EArgumentNilException.Create('AWorkTable');

  Form := TFormPhotoReading.Create(nil);
  try
    Form.FWorkTable := AWorkTable;
    Form.Caption := 'Фотофиксация — камеры рабочего стола';
    Form.CameraSelectLayout.Visible := True;
    Form.FillWorkTableCameras;
    Form.FWorkTableViewerMode := True;

    Form.ReadingPanel.Visible := False;
    Form.ApplyButton.Visible := False;
    Form.LoadPhotoButton.Visible := False;
    Form.TakePhotoButton.Visible := False;
    Form.TakePhotoButton.Text := 'Снимок эталона';
    Form.FInitialImageFile :=
      Form.ResolveEtalonPhotoPath(AWorkTable.EtalonPhotoPath);
    Form.FSelectedPhotoFile := Form.FInitialImageFile;
    Form.LoadImage(Form.FInitialImageFile);

    Form.FAssignedCamera := Form.SelectedWorkTableCamera;
    Form.SwitchPhotoVideo.Enabled := Form.CameraCanStart;
    Form.FSwitchingWorkTableCamera := True;
    try
      Form.SwitchPhotoVideo.IsChecked := Form.SwitchPhotoVideo.Enabled;
    finally
      Form.FSwitchingWorkTableCamera := False;
    end;
    { Start only after ShowModal has displayed the form. Starting RTSP before
      the modal message loop can make the button appear to do nothing. }
    Form.FStartPreviewTimer.Enabled := Form.SwitchPhotoVideo.Enabled;
    Form.ShowModal;
  finally
    Form.Free;
  end;
end;

procedure TFormPhotoReading.FillWorkTableCameras;
var
  Camera: TCamera;
begin
  WorkTableCameraComboBox.Items.BeginUpdate;
  try
    WorkTableCameraComboBox.Items.Clear;
    if FWorkTable <> nil then
      for Camera in FWorkTable.Cameras do
        if Camera <> nil then
          WorkTableCameraComboBox.Items.AddObject(Camera.Caption, Camera);
  finally
    WorkTableCameraComboBox.Items.EndUpdate;
  end;
  if WorkTableCameraComboBox.Items.Count > 0 then
    WorkTableCameraComboBox.ItemIndex := 0
  else
    WorkTableCameraComboBox.ItemIndex := -1;
end;

function TFormPhotoReading.SelectedWorkTableCamera: TCamera;
begin
  Result := nil;
  if (WorkTableCameraComboBox.ItemIndex >= 0) and
     (WorkTableCameraComboBox.Items.Objects[
       WorkTableCameraComboBox.ItemIndex] is TCamera) then
    Result := TCamera(WorkTableCameraComboBox.Items.Objects[
      WorkTableCameraComboBox.ItemIndex]);
end;

procedure TFormPhotoReading.StartPreviewTimerTimer(Sender: TObject);
begin
  FStartPreviewTimer.Enabled := False;
  if FClosing or not FWorkTableViewerMode then
    Exit;
  PhotoVideoSwitch(SwitchPhotoVideo);
end;

function TFormPhotoReading.ResolveEtalonPhotoPath(
  const AStoredPath: string): string;
var
  ProjectFile: string;
begin
  Result := Trim(AStoredPath);
  if Result = '' then
    Exit;
  if TPath.IsPathRooted(Result) then
    Exit(TPath.GetFullPath(Result));
  ProjectFile := GetProjectSettingsFileName;
  if Trim(ProjectFile) = '' then
    Exit('');
  Result := TPath.GetFullPath(TPath.Combine(
    TPath.GetDirectoryName(ProjectFile), Result));
end;

function TFormPhotoReading.StorePendingEtalonPhoto(const ASourcePath,
  APreviousStoredPath: string): string;
var
  ProjectFile: string;
  ProjectDir: string;
  RelativeDir: string;
  PendingDir: string;
  SourceFile: string;
  TargetFile: string;
  PreviousFile: string;
  Extension: string;
  FileName: string;
  PhotoGuid: TGUID;
begin
  SourceFile := TPath.GetFullPath(Trim(ASourcePath));
  if not FileExists(SourceFile) then
    raise Exception.Create('Файл снимка не найден: ' + SourceFile);
  ProjectFile := GetProjectSettingsFileName;
  if Trim(ProjectFile) = '' then
    raise Exception.Create('Не определён файл текущего проекта');
  ProjectDir := TPath.GetDirectoryName(ProjectFile);
  RelativeDir := TPath.Combine(
    TPath.GetFileNameWithoutExtension(ProjectFile) + '_files',
    TPath.Combine('Photos', 'Pending'));
  PendingDir := TPath.GetFullPath(TPath.Combine(ProjectDir, RelativeDir));
  ForceDirectories(PendingDir);

  Extension := LowerCase(TPath.GetExtension(SourceFile));
  if Extension = '' then
    Extension := '.png';
  CreateGUID(PhotoGuid);
  FileName := StringReplace(StringReplace(GUIDToString(PhotoGuid),
    '{', '', [rfReplaceAll]), '}', '', [rfReplaceAll]) + Extension;
  TargetFile := TPath.Combine(PendingDir, FileName);
  TFile.Copy(SourceFile, TargetFile, False);
  Result := TPath.Combine(RelativeDir, FileName);

  PreviousFile := ResolveEtalonPhotoPath(APreviousStoredPath);
  if (PreviousFile <> '') and FileExists(PreviousFile) and
     StartsText(IncludeTrailingPathDelimiter(PendingDir), PreviousFile) then
    try
      TFile.Delete(PreviousFile);
    except
    end;

  if StartsText(IncludeTrailingPathDelimiter(TPath.GetTempPath),
       SourceFile) and StartsText('FlowServicePhoto_',
       TPath.GetFileName(SourceFile)) then
    try
      TFile.Delete(SourceFile);
    except
    end;
end;

procedure TFormPhotoReading.WorkTableCameraChange(Sender: TObject);
begin
  if not FWorkTableViewerMode or FSwitchingWorkTableCamera then
    Exit;

  StopCamera;
  FAssignedCamera := SelectedWorkTableCamera;
  PhotoImage.Bitmap.Clear(TAlphaColors.Null);
  SwitchPhotoVideo.Enabled := CameraCanStart;
  FSwitchingWorkTableCamera := True;
  try
    SwitchPhotoVideo.IsChecked := SwitchPhotoVideo.Enabled;
  finally
    FSwitchingWorkTableCamera := False;
  end;
  FUsingCamera := SwitchPhotoVideo.IsChecked;

  if FUsingCamera then
  begin
    FillCameraResolutionList;
    InitializeFocusControl;
    InitializeSharpnessControl;
    StartCamera;
  end
  else
  begin
    NotFoundLabel.Text := 'Камера не выбрана или недоступна';
    NotFoundLabel.Visible := True;
  end;
end;

// Switches the preview source without discarding a captured photo.
procedure TFormPhotoReading.PhotoVideoSwitch(Sender: TObject);
begin
  if FSwitchingWorkTableCamera then
    Exit;
  if SwitchPhotoVideo.IsChecked and not CameraCanStart then
  begin
    SwitchPhotoVideo.IsChecked := False;
    FUsingCamera := False;
    StopCamera;
    LoadPhotoButton.Visible := True;
    TakePhotoButton.Visible := False;
    CameraResolutionLayout.Visible := False;
    FocusRow.Visible := False;
    SharpnessRow.Visible := False;
    UpdateSettingsPanelLayout;
    Exit;
  end;

  FUsingCamera := SwitchPhotoVideo.IsChecked;
  LoadPhotoButton.Visible := not FUsingCamera;
  TakePhotoButton.Visible := FUsingCamera;
  CameraResolutionLayout.Visible := FUsingCamera;
  FocusRow.Visible := FUsingCamera;
  SharpnessRow.Visible := FUsingCamera;
  FocusApplyTimer.Enabled := False;
  SharpnessApplyTimer.Enabled := False;
  if FUsingCamera then
  begin
    FillCameraResolutionList;
    InitializeFocusControl;
    InitializeSharpnessControl;
    StartCamera;
  end
  else
  begin
    StopCamera;
    FocusTrackBar.Enabled := False;
    SharpnessTrackBar.Enabled := False;
    if (FSelectedPhotoFile <> '') and FileExists(FSelectedPhotoFile) then
      LoadImage(FSelectedPhotoFile)
    else
      LoadImage(FInitialImageFile);
  end;
  UpdateSettingsPanelLayout;
end;

procedure TFormPhotoReading.FillCameraResolutionList;
var
  I: Integer;
  BestIndex: Integer;
  SavedIndex: Integer;
  BestPixelCount: Int64;
  PixelCount: Int64;
  BestFrameRate: Double;
begin
  FUpdatingCameraResolution := True;
  CameraResolutionComboBox.Items.BeginUpdate;
  try
    CameraResolutionComboBox.Items.Clear;
    SetLength(FCameraCaptureSettings, 0);
    if (FAssignedCamera <> nil) and
       (FAssignedCamera.SourceType = cstLocalDevice) and
       FAssignedCamera.Available then
      FCameraCaptureSettings := FAssignedCamera.GetAvailableCaptureSettings;
    BestIndex := -1;
    SavedIndex := -1;
    BestPixelCount := -1;
    BestFrameRate := -1;
    for I := 0 to High(FCameraCaptureSettings) do
    begin
      CameraResolutionComboBox.Items.Add(Format('%d x %d, %.0f fps',
        [FCameraCaptureSettings[I].Width,
         FCameraCaptureSettings[I].Height,
         FCameraCaptureSettings[I].FrameRate]));
      if (FCameraCaptureSettings[I].Width = FAssignedCamera.CaptureWidth) and
         (FCameraCaptureSettings[I].Height = FAssignedCamera.CaptureHeight) and
         (Abs(FCameraCaptureSettings[I].FrameRate -
           FAssignedCamera.FrameRate) < 0.5) then
        SavedIndex := I;
      PixelCount := Int64(FCameraCaptureSettings[I].Width) *
        FCameraCaptureSettings[I].Height;
      if (PixelCount > BestPixelCount) or
         ((PixelCount = BestPixelCount) and
          (FCameraCaptureSettings[I].FrameRate > BestFrameRate)) then
      begin
        BestIndex := I;
        BestPixelCount := PixelCount;
        BestFrameRate := FCameraCaptureSettings[I].FrameRate;
      end;
    end;
    if SavedIndex >= 0 then
      CameraResolutionComboBox.ItemIndex := SavedIndex
    else if BestIndex >= 0 then
      CameraResolutionComboBox.ItemIndex := BestIndex
    else
    begin
      CameraResolutionComboBox.Items.Add('Режим по умолчанию');
      CameraResolutionComboBox.ItemIndex := 0;
    end;
    CameraResolutionComboBox.Enabled :=
      Length(FCameraCaptureSettings) > 0;
  finally
    CameraResolutionComboBox.Items.EndUpdate;
    FUpdatingCameraResolution := False;
  end;
end;

// Removes the closed settings panel completely from the FMX layout.
procedure TFormPhotoReading.UpdateSettingsPanelLayout;
var
  VisibleRowCount: Integer;
begin
  if not FSettingsVisible then
  begin
    TransformPanel.Visible := False;
    FooterArea.Height := BottomArea.Height + SettingsHeaderLayout.Height;
  end
  else
  begin
    VisibleRowCount := 2;
    if FUsingCamera then
      Inc(VisibleRowCount, 3);
    FooterArea.Height := BottomArea.Height + SettingsHeaderLayout.Height +
      VisibleRowCount * CSettingsRowHeight;
    TransformPanel.Visible := True;
  end;
  if FSettingsVisible then
    SettingsToggleButton.Text := #$E70D
  else
    SettingsToggleButton.Text := #$E70E ;
  UpdateImageLayout;
end;

// Toggles the settings rows and changes the direction of the chevron.
procedure TFormPhotoReading.SettingsToggleClick(Sender: TObject);
begin
  FSettingsVisible := not FSettingsVisible;
  UpdateSettingsPanelLayout;
end;

procedure TFormPhotoReading.InitializeFocusControl;
var
  FocusMin: Integer;
  FocusMax: Integer;
  FocusStep: Integer;
  FocusValue: Integer;
begin
  FUpdatingFocus := True;
  try
    FocusApplyTimer.Enabled := False;
    FocusTrackBar.Enabled := False;
    FocusLabel.Text := 'Фокус: не поддерживается';
    if (FAssignedCamera = nil) or
       not FAssignedCamera.TryGetFocusRange(
         FocusMin, FocusMax, FocusStep, FocusValue) then
      Exit;
    FFocusMin := FocusMin;
    FFocusStep := Max(1, FocusStep);
    FocusTrackBar.Min := FocusMin;
    FocusTrackBar.Max := FocusMax;
    FocusTrackBar.Value := EnsureRange(FocusValue, FocusMin, FocusMax);
    FocusTrackBar.Enabled := True;
    FocusLabel.Text := Format('Фокус: %d', [Round(FocusTrackBar.Value)]);
  finally
    FUpdatingFocus := False;
  end;
end;

procedure TFormPhotoReading.FocusTrackBarChange(Sender: TObject);
begin
  if FUpdatingFocus then
    Exit;
  FocusLabel.Text := Format('Фокус: %d', [Round(FocusTrackBar.Value)]);
  if not FUsingCamera or not FocusTrackBar.Enabled then
    Exit;
  FocusApplyTimer.Enabled := False;
  FocusApplyTimer.Enabled := True;
end;

procedure TFormPhotoReading.FocusApplyTimerTimer(Sender: TObject);
begin
  FocusApplyTimer.Enabled := False;
  ApplyFocusValue;
end;

procedure TFormPhotoReading.ApplyFocusValue;
var
  FocusValue: Integer;
begin
  if not FUsingCamera or not FocusTrackBar.Enabled or
     (FAssignedCamera = nil) then
    Exit;
  FocusValue := FFocusMin +
    Round((Round(FocusTrackBar.Value) - FFocusMin) / FFocusStep) *
      FFocusStep;
  try
    FAssignedCamera.SetManualFocus(FocusValue);
    CameraManager.SaveToStorage;
  except
    on E: Exception do
    begin
      FocusTrackBar.Enabled := False;
      FocusLabel.Text := 'Фокус: ' + E.Message;
    end;
  end;
end;

procedure TFormPhotoReading.InitializeSharpnessControl;
var
  SharpnessMin: Integer;
  SharpnessMax: Integer;
  SharpnessStep: Integer;
  SharpnessValue: Integer;
begin
  FUpdatingSharpness := True;
  try
    SharpnessApplyTimer.Enabled := False;
    SharpnessTrackBar.Enabled := False;
    SharpnessLabel.Text := 'Резкость: не поддерживается';
    if (FAssignedCamera = nil) or
       not FAssignedCamera.TryGetSharpnessRange(
         SharpnessMin, SharpnessMax, SharpnessStep, SharpnessValue) then
      Exit;
    FSharpnessMin := SharpnessMin;
    FSharpnessStep := Max(1, SharpnessStep);
    SharpnessTrackBar.Min := SharpnessMin;
    SharpnessTrackBar.Max := SharpnessMax;
    SharpnessTrackBar.Value := EnsureRange(SharpnessValue,
      SharpnessMin, SharpnessMax);
    SharpnessTrackBar.Enabled := True;
    SharpnessLabel.Text := Format('Резкость: %d',
      [Round(SharpnessTrackBar.Value)]);
  finally
    FUpdatingSharpness := False;
  end;
end;

procedure TFormPhotoReading.SharpnessTrackBarChange(Sender: TObject);
begin
  if FUpdatingSharpness then
    Exit;
  SharpnessLabel.Text := Format('Резкость: %d',
    [Round(SharpnessTrackBar.Value)]);
  if not FUsingCamera or not SharpnessTrackBar.Enabled then
    Exit;
  SharpnessApplyTimer.Enabled := False;
  SharpnessApplyTimer.Enabled := True;
end;

procedure TFormPhotoReading.SharpnessApplyTimerTimer(Sender: TObject);
begin
  SharpnessApplyTimer.Enabled := False;
  ApplySharpnessValue;
end;

procedure TFormPhotoReading.ApplySharpnessValue;
var
  SharpnessValue: Integer;
begin
  if not FUsingCamera or not SharpnessTrackBar.Enabled or
     (FAssignedCamera = nil) then
    Exit;
  SharpnessValue := FSharpnessMin +
    Round((Round(SharpnessTrackBar.Value) - FSharpnessMin) /
      FSharpnessStep) * FSharpnessStep;
  try
    FAssignedCamera.SetManualSharpness(SharpnessValue);
    CameraManager.SaveToStorage;
  except
    on E: Exception do
    begin
      SharpnessTrackBar.Enabled := False;
      SharpnessLabel.Text := 'Резкость: ' + E.Message;
    end;
  end;
end;

procedure TFormPhotoReading.CameraResolutionChange(Sender: TObject);
var
  CaptureIndex: Integer;
begin
  if FUpdatingCameraResolution or not FUsingCamera or
     (FAssignedCamera = nil) then
    Exit;
  CaptureIndex := CameraResolutionComboBox.ItemIndex;
  if (CaptureIndex < 0) or
     (CaptureIndex > High(FCameraCaptureSettings)) then
    Exit;
  FAssignedCamera.CaptureWidth := FCameraCaptureSettings[CaptureIndex].Width;
  FAssignedCamera.CaptureHeight := FCameraCaptureSettings[CaptureIndex].Height;
  FAssignedCamera.FrameRate :=
    Round(FCameraCaptureSettings[CaptureIndex].FrameRate);
  CameraManager.SaveToStorage;
  StopCamera;
  StartCamera;
end;

procedure TFormPhotoReading.StartCamera;
var
  CaptureIndex: Integer;
begin
  if not CameraCanStart then
    Exit;
  { A configured recorder channel can be opened before a physical camera is
    connected. Show only a status message while polling for a real frame. }
  if FAssignedCamera.SourceType <> cstLocalDevice then
  begin
    PhotoImage.Bitmap.Clear(TAlphaColors.Null);
    PhotoImage.Visible := False;
    ImageHost.Visible := False;
    PhotoScrollBox.Visible := False;
    NotFoundLabel.Text := 'Нет видеосигнала';
    NotFoundLabel.TextSettings.FontColor := TAlphaColors.Gray;
    NotFoundLabel.Visible := True;
  end
  else
  begin
    PhotoImage.Bitmap.Clear(TAlphaColors.Null);
    NotFoundLabel.Visible := False;
  end;
  if FAssignedCamera.SourceType = cstLocalDevice then
  begin
    PhotoImage.Visible := True;
    ImageHost.Visible := True;
    PhotoScrollBox.Visible := True;
  end;
  UpdateImageLayout;
  TakePhotoButton.Enabled := False;
  try
    CaptureIndex := CameraResolutionComboBox.ItemIndex;
    if (CaptureIndex >= 0) and
       (CaptureIndex <= High(FCameraCaptureSettings)) then
    begin
      FAssignedCamera.CaptureWidth :=
        FCameraCaptureSettings[CaptureIndex].Width;
      FAssignedCamera.CaptureHeight :=
        FCameraCaptureSettings[CaptureIndex].Height;
      FAssignedCamera.FrameRate :=
        Round(FCameraCaptureSettings[CaptureIndex].FrameRate);
    end;
    FAssignedCamera.DoStartPreview(
      procedure(const AFrame: TCameraFrame)
      begin
        CameraPreviewFrameReady(AFrame);
      end);
  except
    on E: Exception do
    begin
      PhotoScrollBox.Visible := False;
      NotFoundLabel.Text := 'Не удалось включить камеру:' +
        sLineBreak + E.Message;
      NotFoundLabel.Visible := True;
    end;
  end;
end;

procedure TFormPhotoReading.StopCamera;
begin
  FocusApplyTimer.Enabled := False;
  SharpnessApplyTimer.Enabled := False;
  if FCaptureStopTimer <> nil then
    FCaptureStopTimer.Enabled := False;
  if FAssignedCamera <> nil then
    try
      FAssignedCamera.DoStopPreview;
    except
      { Form closing and source switching must remain safe. }
    end;
end;

procedure TFormPhotoReading.CameraPreviewFrameReady(
  const AFrame: TCameraFrame);
begin
  if FClosing then
    Exit;
  TThread.Synchronize(TThread.CurrentThread,
    procedure
    var
      OldWidth: Integer;
      OldHeight: Integer;
    begin
      if FClosing or not FUsingCamera then
        Exit;
      OldWidth := PhotoImage.Bitmap.Width;
      OldHeight := PhotoImage.Bitmap.Height;
      PhotoImage.Bitmap.Assign(AFrame.Bitmap);
      if PhotoImage.Bitmap.IsEmpty then
        Exit;
      NotFoundLabel.Visible := False;
      PhotoImage.Visible := True;
      ImageHost.Visible := True;
      PhotoScrollBox.Visible := True;
      TakePhotoButton.Enabled := True;
      if (OldWidth <> PhotoImage.Bitmap.Width) or
         (OldHeight <> PhotoImage.Bitmap.Height) then
        UpdateImageLayout;
    end);
end;

procedure TFormPhotoReading.CameraPhotoFrameReady(
  const AFrame: TCameraFrame);
begin
  if FClosing then
    Exit;
  TThread.Synchronize(TThread.CurrentThread,
    procedure
    var
      PhotoGuid: TGUID;
      FileName: string;
      StoredPath: string;
      PreviousPath: string;
    begin
      if FClosing or not FUsingCamera then
        Exit;
      PhotoImage.Bitmap.Assign(AFrame.Bitmap);
      if PhotoImage.Bitmap.IsEmpty then
        Exit;
      CreateGUID(PhotoGuid);
      FileName := StringReplace(StringReplace(GUIDToString(PhotoGuid),
        '{', '', [rfReplaceAll]), '}', '', [rfReplaceAll]);
      FileName := TPath.Combine(TPath.GetTempPath,
        'FlowServicePhoto_' + FileName + '.png');
      try
        PhotoImage.Bitmap.SaveToFile(FileName);
        FSelectedPhotoFile := FileName;
        if FWorkTableViewerMode and (FWorkTable <> nil) then
        begin
          PreviousPath := FWorkTable.EtalonPhotoPath;
          StoredPath := StorePendingEtalonPhoto(FileName, PreviousPath);
          FWorkTable.EtalonPhotoPath := StoredPath;
          FSelectedPhotoFile := ResolveEtalonPhotoPath(StoredPath);
          if WorkTableManager <> nil then
            WorkTableManager.Save;
        end;
        TakePhotoButton.Enabled := False;
        FCaptureStopTimer.Enabled := True;
      except
        on E: Exception do
        begin
          ShowMessage('Не удалось сохранить снимок:' +
            sLineBreak + E.Message);
          TakePhotoButton.Enabled := True;
        end;
      end;
    end);
end;

procedure TFormPhotoReading.CaptureStopTimerTimer(Sender: TObject);
begin
  FCaptureStopTimer.Enabled := False;
  StopCamera;
end;

procedure TFormPhotoReading.TakePhotoClick(Sender: TObject);
begin
  if not CameraCanStart then
    Exit;
  TakePhotoButton.Enabled := False;
  try
    FAssignedCamera.DoCapture(
      procedure(const AFrame: TCameraFrame)
      begin
        CameraPhotoFrameReady(AFrame);
      end);
  except
    on E: Exception do
    begin
      TakePhotoButton.Enabled := True;
      ShowMessage('Не удалось получить снимок:' +
        sLineBreak + E.Message);
    end;
  end;
end;

procedure TFormPhotoReading.FormCloseHandler(Sender: TObject;
  var Action: TCloseAction);
begin
  FClosing := True;
  if FStartPreviewTimer <> nil then
    FStartPreviewTimer.Enabled := False;
  StopCamera;
end;

procedure TFormPhotoReading.LoadPhotoClick(Sender: TObject);
var
  Dialog: TOpenDialog;
begin
  Dialog := TOpenDialog.Create(nil);
  try
    Dialog.Title := 'Выберите фотографию';
    Dialog.Filter :=
      'Изображения (*.jpg;*.jpeg;*.png;*.bmp)|*.jpg;*.jpeg;*.png;*.bmp|' +
      'Все файлы (*.*)|*.*';
    if FileExists(FSelectedPhotoFile) then
    begin
      Dialog.InitialDir := TPath.GetDirectoryName(FSelectedPhotoFile);
      Dialog.FileName := FSelectedPhotoFile;
    end;
    if not Dialog.Execute then
      Exit;
    LoadImage(Dialog.FileName);
    if not PhotoImage.Bitmap.IsEmpty then
      FSelectedPhotoFile := Dialog.FileName;
  finally
    Dialog.Free;
  end;
end;

procedure TFormPhotoReading.LoadImage(const AImageFile: string);
begin
  PhotoImage.Bitmap.Clear(TAlphaColors.Null);
  NotFoundLabel.Text := '';
  if Trim(AImageFile) = '' then
    NotFoundLabel.Text := 'Путь к фотографии не задан'
  else if not FileExists(AImageFile) then
    NotFoundLabel.Text := 'Файл фотографии не найден:' +
      sLineBreak + AImageFile
  else
    try
      PhotoImage.Bitmap.LoadFromFile(AImageFile);
    except
      on E: Exception do
        NotFoundLabel.Text := 'Не удалось открыть фотографию:' +
          sLineBreak + E.Message;
    end;
  PhotoImage.Visible := not PhotoImage.Bitmap.IsEmpty;
  ImageHost.Visible := not PhotoImage.Bitmap.IsEmpty;
  PhotoScrollBox.Visible := not PhotoImage.Bitmap.IsEmpty;
  NotFoundLabel.Visible := PhotoImage.Bitmap.IsEmpty;
  UpdateImageLayout;
end;

procedure TFormPhotoReading.FormResizeHandler(Sender: TObject);
begin
  UpdateImageLayout;
end;

procedure TFormPhotoReading.CalcPhotoContentBounds(Sender: TObject;
  var ContentBounds: TRectF);
begin
  ContentBounds := RectF(0, 0, FPhotoContentWidth, FPhotoContentHeight);
end;

procedure TFormPhotoReading.PhotoMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  FPhotoMousePosition := PointF(X, Y);
  if Button <> TMouseButton.mbLeft then
    Exit;
  FPhotoDragging := True;
  FPhotoDragStart := PointF(X, Y);
  FPhotoDragStartViewport := PhotoScrollBox.ViewportPosition;
end;

procedure TFormPhotoReading.PhotoMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Single);
var
  NewPosition: TPointF;
  MaxX: Single;
  MaxY: Single;
begin
  FPhotoMousePosition := PointF(X, Y);
  if not FPhotoDragging then
    Exit;
  if not (ssLeft in Shift) then
  begin
    FPhotoDragging := False;
    Exit;
  end;
  MaxX := Max(0, FPhotoContentWidth - Max(1, PhotoScrollBox.Width - 4));
  MaxY := Max(0, FPhotoContentHeight - Max(1, PhotoScrollBox.Height - 4));
  NewPosition := PointF(
    FPhotoDragStartViewport.X - (X - FPhotoDragStart.X),
    FPhotoDragStartViewport.Y - (Y - FPhotoDragStart.Y));
  NewPosition.X := EnsureRange(NewPosition.X, 0, MaxX);
  NewPosition.Y := EnsureRange(NewPosition.Y, 0, MaxY);
  PhotoScrollBox.ViewportPosition := NewPosition;
end;

procedure TFormPhotoReading.PhotoMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  FPhotoMousePosition := PointF(X, Y);
  if Button = TMouseButton.mbLeft then
    FPhotoDragging := False;
end;

procedure TFormPhotoReading.PhotoMouseWheel(Sender: TObject;
  Shift: TShiftState; WheelDelta: Integer; var Handled: Boolean);
const
  CWheelScaleStep = 5;
var
  NewScale: Single;
begin
  if not (ssCtrl in Shift) or (WheelDelta = 0) then
    Exit;
  if WheelDelta > 0 then
    NewScale := Min(ScaleTrackBar.Max, ScaleTrackBar.Value + CWheelScaleStep)
  else
    NewScale := Max(ScaleTrackBar.Min, ScaleTrackBar.Value - CWheelScaleStep);
  Handled := True;
  if NewScale = ScaleTrackBar.Value then
    Exit;
  FZoomAnchorViewPoint := FPhotoMousePosition;
  FZoomAnchorOffset := PointF(
    PhotoScrollBox.ViewportPosition.X + FPhotoMousePosition.X -
      FPhotoContentWidth / 2,
    PhotoScrollBox.ViewportPosition.Y + FPhotoMousePosition.Y -
      FPhotoContentHeight / 2);
  FZoomScaleRatio := NewScale / ScaleTrackBar.Value;
  FZoomAnchorActive := True;
  ScaleTrackBar.Value := NewScale;
end;

procedure TFormPhotoReading.UpdateImageLayout;
var
  ViewWidth, ViewHeight, BitmapWidth, BitmapHeight: Single;
  FitScale, ImageScale, ImageWidth, ImageHeight: Single;
  HostWidth, HostHeight, Angle, CosAngle, SinAngle: Single;
  NewPosition: TPointF;
  MaxX, MaxY: Single;
begin
  if (PhotoScrollBox = nil) or (ImageHost = nil) or (PhotoImage = nil) or
     PhotoImage.Bitmap.IsEmpty then
    Exit;
  ViewWidth := Max(1, PhotoScrollBox.Width - 4);
  ViewHeight := Max(1, PhotoScrollBox.Height - 4);
  BitmapWidth := Max(1, PhotoImage.Bitmap.Width);
  BitmapHeight := Max(1, PhotoImage.Bitmap.Height);
  FitScale := Min(ViewWidth / BitmapWidth, ViewHeight / BitmapHeight);
  ImageScale := FitScale * ScaleTrackBar.Value / 100;
  ImageWidth := BitmapWidth * ImageScale;
  ImageHeight := BitmapHeight * ImageScale;
  Angle := DegToRad(RotationTrackBar.Value);
  CosAngle := Abs(Cos(Angle));
  SinAngle := Abs(Sin(Angle));
  HostWidth := ImageWidth * CosAngle + ImageHeight * SinAngle;
  HostHeight := ImageWidth * SinAngle + ImageHeight * CosAngle;
  FPhotoContentWidth := Max(ViewWidth, HostWidth);
  FPhotoContentHeight := Max(ViewHeight, HostHeight);
  ImageHost.SetBounds(0, 0, FPhotoContentWidth, FPhotoContentHeight);
  PhotoImage.SetBounds((FPhotoContentWidth - ImageWidth) / 2,
    (FPhotoContentHeight - ImageHeight) / 2, ImageWidth, ImageHeight);
  PhotoImage.RotationAngle := RotationTrackBar.Value;
  PhotoScrollBox.InvalidateContentSize;
  PhotoScrollBox.RealignContent;
  if FZoomAnchorActive then
  begin
    NewPosition := PointF(
      FPhotoContentWidth / 2 + FZoomAnchorOffset.X * FZoomScaleRatio -
        FZoomAnchorViewPoint.X,
      FPhotoContentHeight / 2 + FZoomAnchorOffset.Y * FZoomScaleRatio -
        FZoomAnchorViewPoint.Y);
    MaxX := Max(0, FPhotoContentWidth - ViewWidth);
    MaxY := Max(0, FPhotoContentHeight - ViewHeight);
    NewPosition.X := EnsureRange(NewPosition.X, 0, MaxX);
    NewPosition.Y := EnsureRange(NewPosition.Y, 0, MaxY);
    PhotoScrollBox.ViewportPosition := NewPosition;
    FZoomAnchorActive := False;
    if FPhotoDragging then
    begin
      FPhotoDragStart := FPhotoMousePosition;
      FPhotoDragStartViewport := NewPosition;
    end;
  end
  else
    PhotoScrollBox.ViewportPosition := PointF(
      Max(0, (FPhotoContentWidth - ViewWidth) / 2),
      Max(0, (FPhotoContentHeight - ViewHeight) / 2));
end;

procedure TFormPhotoReading.ScaleTrackBarChange(Sender: TObject);
begin
  ScaleLabel.Text := Format('Масштаб: %.0f %%', [ScaleTrackBar.Value]);
  UpdateImageLayout;
end;

procedure TFormPhotoReading.RotationTrackBarChange(Sender: TObject);
begin
  RotationLabel.Text := Format('Поворот: %.0f°', [RotationTrackBar.Value]);
  UpdateImageLayout;
end;

function TFormPhotoReading.TryReadValue(out AValue: Double): Boolean;
var
  Text: string;
begin
  Text := Trim(EditReading.Text);
  Text := StringReplace(Text, '.', FormatSettings.DecimalSeparator,
    [rfReplaceAll]);
  Text := StringReplace(Text, ',', FormatSettings.DecimalSeparator,
    [rfReplaceAll]);
  Result := (Text <> '') and TryStrToFloat(Text, AValue);
end;

procedure TFormPhotoReading.SaveClick(Sender: TObject);
var
  Value: Double;
begin
  if FUsingCamera and (FSelectedPhotoFile = '') then
  begin
    ShowMessage('Сначала сделайте снимок');
    Exit;
  end;
  if not TryReadValue(Value) then
  begin
    ShowMessage(CInvalidNumberMessage);
    EditReading.SetFocus;
    Exit;
  end;
  ModalResult := mrOk;
end;

procedure TFormPhotoReading.CloseClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TFormPhotoReading.FormKeyDownHandler(Sender: TObject; var Key: Word;
  var KeyChar: Char; Shift: TShiftState);
begin
  if Key = vkEscape then
  begin
    Key := 0;
    ModalResult := mrCancel;
  end;
end;

end.
