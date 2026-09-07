unit frmChannelProperties;

interface

//{$CODEPAGE UTF8}

uses
  FMX.ComboEdit,
  FMX.Controls,
  FMX.Edit,
  FMX.Forms,
  FMX.Layouts,
  FMX.ListBox,
  FMX.Objects,
  FMX.StdCtrls,
  FMX.TreeView,
  FMX.Graphics,
  FMX.Types,
  System.Classes,
  System.SysUtils,
  System.Types,
  System.UITypes,
  uBaseProcedures,
  uCamera,
  uClasses,
  uProtocols,
  uWorkTable;

type
  TChannelMoveRequestEvent = procedure(Sender: TObject; AChannel: TChannel;
    const AMoveUp: Boolean) of object;

  TFrameChannelProperties = class(TFrame)
  private
    LayoutRoot: TLayout;
    HeaderGrid: TGridPanelLayout;
    TreeInspector: TTreeView;
    HeaderProperty: TLabel;
    HeaderValue: TLabel;
    HeaderDivider: TLine;
    EditChannelText: TEdit;
    EditChannelName: TEdit;
    EditChannelGroup: TEdit;
    EditQMaxWork: TEdit;
    EditQMinWork: TEdit;
    EditVMaxWork: TEdit;
    EditVMinWork: TEdit;
    ComboChannelType: TComboBox;
    ComboOutputSet: TComboBox;
    ComboSyncMode: TComboBox;
    ComboNoiseFilter: TComboBox;
    ComboFrequencyAveraging: TComboBox;
    ComboCurrentAveraging: TComboBox;
    ComboVoltageAveraging: TComboBox;
    ComboCurrentOutputType: TComboBox;
    ComboVoltageOutputType: TComboBox;
    IndicatorOutputSet: TCircle;
    IndicatorSyncMode: TCircle;
    IndicatorNoiseFilter: TCircle;
    LabelChannelHash: TLabel;
    LabelQMaxWork: TLabel;
    LabelQMinWork: TLabel;
    LabelFrequency: TLabel;
    LabelPulseDuration: TLabel;
    LabelFrequencyStdDeviation: TLabel;
    LabelFrequencyDeviation: TLabel;
    LabelCurrent: TLabel;
    LabelCurrentStdDeviation: TLabel;
    LabelCurrentDeviation: TLabel;
    LabelVoltage: TLabel;
    LabelVoltageStdDeviation: TLabel;
    LabelVoltageDeviation: TLabel;
    FChannel: TChannel;
    FLoading: Boolean;
    FOnMoveChannel: TChannelMoveRequestEvent;
    SpeedButtonChannelMoveUp: TSpeedButton;
    SpeedButtonChannelMoveDown: TSpeedButton;
    ComboDetectedCamera: TComboBox;
    ButtonCameraRefresh: TButton;
    ButtonCameraAdd: TButton;
    ComboChannelCamera: TComboBox;
    ButtonCameraRemove: TButton;
    ButtonCameraSettings: TButton;
    LabelCameraState: TLabel;

    function AddCategory(const ACaption: string): TTreeViewItem;
    function AddPropertyRow(AParent: TTreeViewItem; const ACaption: string;
      AControl: TControl): TLabel;
    function CreateEditCombo(const AItems: array of string): TComboEdit;
    function CreateChannelMoveControls: TControl;
    function CreateDetectedCameraControls: TControl;
    function CreateChannelCameraControls: TControl;
    procedure ChannelMoveUpClick(Sender: TObject);
    procedure ChannelMoveDownClick(Sender: TObject);
    procedure BuildUI;
    function CreateComboBox(const AItems: array of string): TComboBox;
    function CreateComboWithIndicator(ACombo: TComboBox; out AIndicator: TCircle): TControl;
    procedure ApplyIndicatorColor(AIndicator: TCircle; const AColor: TAlphaColor);
    procedure RefreshRegisterColors;
    procedure HandleChannelTextExit(Sender: TObject);
    procedure HandleChannelNameExit(Sender: TObject);
    procedure HandleChannelGroupExit(Sender: TObject);
    procedure HandleQMaxWorkExit(Sender: TObject);
    procedure HandleQMinWorkExit(Sender: TObject);
    procedure HandleVMaxWorkExit(Sender: TObject);
    procedure HandleVMinWorkExit(Sender: TObject);
    procedure HandleOutputSetChange(Sender: TObject);
    procedure HandleSyncModeChange(Sender: TObject);
    procedure HandleNoiseFilterChange(Sender: TObject);
    procedure HandleFrequencyAveragingChange(Sender: TObject);
    procedure HandleCurrentAveragingChange(Sender: TObject);
    procedure HandleVoltageAveragingChange(Sender: TObject);
    procedure HandleCurrentOutputTypeChange(Sender: TObject);
    procedure HandleVoltageOutputTypeChange(Sender: TObject);
    procedure RefreshCameraControls;
    function SelectedDetectedCamera: TCameraDeviceInfo;
    function SelectedChannelCamera: TCamera;
    procedure CameraRefreshClick(Sender: TObject);
    procedure CameraAddClick(Sender: TObject);
    procedure CameraRemoveClick(Sender: TObject);
    procedure CameraSettingsClick(Sender: TObject);
    procedure HandleChannelCameraChange(Sender: TObject);
    procedure NotifyWorkTableRefreshIfChanged(const AChanged: Boolean);
    function GetChannelWorkTable: TWorkTable;
    function GetFlowUnitName: string;
    function FlowFromBase(const AValueLSec: Double): Double;
    function FlowToBase(const AValue: Double): Double;
    function GetFlowFormatError: Double;
    function FormatFlowWorkValue(const AValue: Double): string;
  public
    constructor Create(AOwner: TComponent); override;
    procedure DetachChannel(AChannel: TChannel);
    procedure LoadFromChannel(AChannel: TChannel);
    procedure UpdateDynamicValues;
    procedure UpdateFlowUnitPresentation;
    procedure UpdateMoveButtons;
    property Channel: TChannel read FChannel;
    property OnMoveChannel: TChannelMoveRequestEvent read FOnMoveChannel
      write FOnMoveChannel;
  end;

implementation

uses
  frmCameraSettings;

{$R *.fmx}

constructor TFrameChannelProperties.Create(AOwner: TComponent);
begin
  inherited;
  BuildUI;
end;

function TFrameChannelProperties.CreateChannelMoveControls: TControl;
var
  MoveLayout: TLayout;
begin
  MoveLayout := TLayout.Create(Self);
  MoveLayout.Stored := False;

  SpeedButtonChannelMoveUp := TSpeedButton.Create(Self);
  SpeedButtonChannelMoveUp.Parent := MoveLayout;
  SpeedButtonChannelMoveUp.Align := TAlignLayout.Left;
  SpeedButtonChannelMoveUp.Width := 57;
  SpeedButtonChannelMoveUp.StyleLookup := 'arrowuptoolbutton';
  SpeedButtonChannelMoveUp.Hint := 'Переместить канал вверх';
  SpeedButtonChannelMoveUp.ShowHint := True;
  SpeedButtonChannelMoveUp.ParentShowHint := False;
  SpeedButtonChannelMoveUp.TabStop := False;
  SpeedButtonChannelMoveUp.OnClick := ChannelMoveUpClick;

  SpeedButtonChannelMoveDown := TSpeedButton.Create(Self);
  SpeedButtonChannelMoveDown.Parent := MoveLayout;
  SpeedButtonChannelMoveDown.Align := TAlignLayout.Left;
  SpeedButtonChannelMoveDown.Width := 57;
  SpeedButtonChannelMoveDown.StyleLookup := 'arrowdowntoolbutton';
  SpeedButtonChannelMoveDown.Hint := 'Переместить канал вниз';
  SpeedButtonChannelMoveDown.ShowHint := True;
  SpeedButtonChannelMoveDown.ParentShowHint := False;
  SpeedButtonChannelMoveDown.TabStop := False;
  SpeedButtonChannelMoveDown.OnClick := ChannelMoveDownClick;

  Result := MoveLayout;
end;

function TFrameChannelProperties.CreateDetectedCameraControls: TControl;
var
  L: TLayout;
begin
  L := TLayout.Create(Self);
  L.Stored := False;

  ComboDetectedCamera := TComboBox.Create(Self);
  ComboDetectedCamera.Parent := L;
  ComboDetectedCamera.Align := TAlignLayout.Client;

  ButtonCameraRefresh := TButton.Create(Self);
  ButtonCameraRefresh.Parent := L;
  ButtonCameraRefresh.Align := TAlignLayout.Right;
  ButtonCameraRefresh.Width := 54;
  ButtonCameraRefresh.Text := 'Обн.';
  ButtonCameraRefresh.Hint := 'Обновить список физически подключенных камер';
  ButtonCameraRefresh.ShowHint := True;
  ButtonCameraRefresh.OnClick := CameraRefreshClick;

  ButtonCameraAdd := TButton.Create(Self);
  ButtonCameraAdd.Parent := L;
  ButtonCameraAdd.Align := TAlignLayout.Right;
  ButtonCameraAdd.Width := 92;
  ButtonCameraAdd.Text := 'Добавить';
  ButtonCameraAdd.Hint := 'Добавить обнаруженную камеру и назначить каналу';
  ButtonCameraAdd.ShowHint := True;
  ButtonCameraAdd.OnClick := CameraAddClick;

  Result := L;
end;

function TFrameChannelProperties.CreateChannelCameraControls: TControl;
var
  L: TLayout;
begin
  L := TLayout.Create(Self);
  L.Stored := False;

  ComboChannelCamera := TComboBox.Create(Self);
  ComboChannelCamera.Parent := L;
  ComboChannelCamera.Align := TAlignLayout.Client;
  ComboChannelCamera.OnChange := HandleChannelCameraChange;

  ButtonCameraRemove := TButton.Create(Self);
  ButtonCameraRemove.Parent := L;
  ButtonCameraRemove.Align := TAlignLayout.Right;
  ButtonCameraRemove.Width := 92;
  ButtonCameraRemove.Text := 'Удалить';
  ButtonCameraRemove.Hint := 'Открепить камеру от канала';
  ButtonCameraRemove.ShowHint := True;
  ButtonCameraRemove.OnClick := CameraRemoveClick;

  Result := L;
end;

procedure TFrameChannelProperties.ChannelMoveUpClick(Sender: TObject);
begin
  if Assigned(FOnMoveChannel) and Assigned(FChannel) and
     SpeedButtonChannelMoveUp.Enabled then
    FOnMoveChannel(Self, FChannel, True);
  UpdateMoveButtons;
end;

procedure TFrameChannelProperties.ChannelMoveDownClick(Sender: TObject);
begin
  if Assigned(FOnMoveChannel) and Assigned(FChannel) and
     SpeedButtonChannelMoveDown.Enabled then
    FOnMoveChannel(Self, FChannel, False);
  UpdateMoveButtons;
end;

// Updates the two order buttons for the channel currently shown in the inspector.
procedure TFrameChannelProperties.UpdateMoveButtons;
var
  WorkTable: TWorkTable;
  ChannelIndex: Integer;
  ChannelCount: Integer;
  CanMove: Boolean;
begin
  if not Assigned(SpeedButtonChannelMoveUp) or
     not Assigned(SpeedButtonChannelMoveDown) then
    Exit;

  WorkTable := GetChannelWorkTable;
  ChannelIndex := -1;
  ChannelCount := 0;
  CanMove := Assigned(FChannel) and Assigned(WorkTable) and
    WorkTable.CanMoveChannels;

  if CanMove then
  begin
    ChannelIndex := WorkTable.EtalonChannels.IndexOf(FChannel);
    if ChannelIndex >= 0 then
      ChannelCount := WorkTable.EtalonChannels.Count
    else
    begin
      ChannelIndex := WorkTable.DeviceChannels.IndexOf(FChannel);
      if ChannelIndex >= 0 then
        ChannelCount := WorkTable.DeviceChannels.Count;
    end;
  end;

  SpeedButtonChannelMoveUp.Enabled := CanMove and (ChannelIndex > 0) and
    (ChannelIndex < ChannelCount);
  SpeedButtonChannelMoveDown.Enabled := CanMove and (ChannelIndex >= 0) and
    (ChannelIndex < ChannelCount - 1);
end;

function TFrameChannelProperties.AddCategory(const ACaption: string): TTreeViewItem;
begin
  Result := TTreeViewItem.Create(Self);
  Result.Parent := TreeInspector;
  Result.Text := ACaption;
  Result.StyledSettings := [];
  Result.TextSettings.Font.Style := [TFontStyle.fsBold];
  Result.TextSettings.FontColor := $FF2C2C2C;
  Result.IsExpanded := True;
  Result.Height := 30;
end;

function TFrameChannelProperties.AddPropertyRow(AParent: TTreeViewItem;
  const ACaption: string; AControl: TControl): TLabel;
var
  Item: TTreeViewItem;
  RowGrid: TGridPanelLayout;
begin
  Item := TTreeViewItem.Create(Self);
  Item.Parent := AParent;
  Item.Text := '';
  Item.Stored := False;
  Item.Height := 32;

  RowGrid := TGridPanelLayout.Create(Self);
  RowGrid.Parent := Item;
  RowGrid.Align := TAlignLayout.Client;
  RowGrid.RowCollection.Clear;
  RowGrid.ColumnCollection.Clear;
  RowGrid.ColumnCollection.Add.Value := 45;
  RowGrid.ColumnCollection.Add.Value := 55;
  RowGrid.RowCollection.Add.Value := 100;
  RowGrid.Stored := False;

  Result := TLabel.Create(Self);
  Result.Parent := RowGrid;
  Result.Align := TAlignLayout.Client;
  Result.Text := ACaption;
  Result.StyledSettings := [];
  Result.TextSettings.FontColor := $FF1F1F1F;
  Result.TextSettings.HorzAlign := TTextAlign.Leading;
  Result.TextSettings.VertAlign := TTextAlign.Center;
  Result.Margins.Rect := TRectF.Create(26, 0, 8, 0);
  Result.HitTest := False;
  RowGrid.ControlCollection.AddControl(Result, 0, 0);

  AControl.Parent := RowGrid;
  AControl.Align := TAlignLayout.Client;
  AControl.Margins.Rect := TRectF.Create(6, 3, 10, 3);
  AControl.HitTest := True;
  if AControl is TStyledControl then
    TStyledControl(AControl).TabStop := True;
  RowGrid.ControlCollection.AddControl(AControl, 1, 0);

end;

function TFrameChannelProperties.CreateEditCombo(
  const AItems: array of string): TComboEdit;
var
  I: Integer;
begin
  Result := TComboEdit.Create(Self);
  for I := Low(AItems) to High(AItems) do
    Result.Items.Add(AItems[I]);
end;

function TFrameChannelProperties.CreateComboBox(
  const AItems: array of string): TComboBox;
var
  I: Integer;
begin
  Result := TComboBox.Create(Self);
  for I := Low(AItems) to High(AItems) do
    Result.Items.Add(AItems[I]);
end;


function TFrameChannelProperties.CreateComboWithIndicator(ACombo: TComboBox; out AIndicator: TCircle): TControl;
var
  LWrap: TLayout;
begin
  LWrap := TLayout.Create(Self);
  LWrap.Stored := False;

  ACombo.Parent := LWrap;
  ACombo.Align := TAlignLayout.Client;
  ACombo.Margins.Right := 20;

  AIndicator := TCircle.Create(Self);
  AIndicator.Parent := LWrap;
  AIndicator.Align := TAlignLayout.Right;
  AIndicator.Width := 12;
  AIndicator.Height := 12;
  AIndicator.Margins.Rect := TRectF.Create(4, 8, 2, 8);
  AIndicator.Stored := False;
  AIndicator.HitTest := False;
  AIndicator.Stroke.Kind := TBrushKind.None;
  AIndicator.Fill.Color := TAlphaColors.Gray;

  Result := LWrap;
end;

procedure TFrameChannelProperties.ApplyIndicatorColor(AIndicator: TCircle; const AColor: TAlphaColor);
begin
  if AIndicator = nil then
    Exit;
  AIndicator.Fill.Color := AColor;
end;

procedure TFrameChannelProperties.RefreshRegisterColors;
begin
  if FChannel = nil then
  begin
    ApplyIndicatorColor(IndicatorOutputSet, TAlphaColors.Gray);
    ApplyIndicatorColor(IndicatorSyncMode, TAlphaColors.Gray);
    ApplyIndicatorColor(IndicatorNoiseFilter, TAlphaColors.Gray);
    Exit;
  end;

  ApplyIndicatorColor(IndicatorOutputSet, FChannel.GetOutputSetStateColor);
  ApplyIndicatorColor(IndicatorSyncMode, FChannel.GetSyncModeStateColor);
  ApplyIndicatorColor(IndicatorNoiseFilter, FChannel.GetNoiseFilterStateColor);
end;

procedure TFrameChannelProperties.HandleChannelTextExit(Sender: TObject);
var
  NewValue: string;
  Changed: Boolean;
begin
  if FLoading or (FChannel = nil) then
    Exit;
  NewValue := Trim(EditChannelText.Text);
  Changed := FChannel.Text <> NewValue;
  FChannel.Text := NewValue;
  EditChannelText.Text := NewValue;
  NotifyWorkTableRefreshIfChanged(Changed);
end;

procedure TFrameChannelProperties.HandleChannelNameExit(Sender: TObject);
var
  NewValue: string;
  Changed: Boolean;
begin
  if FLoading or (FChannel = nil) then
    Exit;
  NewValue := Trim(EditChannelName.Text);
  Changed := FChannel.Name <> NewValue;
  FChannel.Name := NewValue;
  EditChannelName.Text := NewValue;
  NotifyWorkTableRefreshIfChanged(Changed);
end;


procedure TFrameChannelProperties.HandleChannelGroupExit(Sender: TObject);
var
  NewValue: Integer;
  Changed: Boolean;
begin
  if FLoading or (FChannel = nil) then
    Exit;

  NewValue := StrToIntDef(Trim(EditChannelGroup.Text), FChannel.Group);
  Changed := FChannel.Group <> NewValue;
  FChannel.Group := NewValue;
  EditChannelGroup.Text := IntToStr(NewValue);
  NotifyWorkTableRefreshIfChanged(Changed);
end;


procedure TFrameChannelProperties.HandleQMaxWorkExit(Sender: TObject);
var
  NewValue: Double;
  Changed: Boolean;
begin
  if FLoading or (FChannel = nil) then
    Exit;
  NewValue := FlowToBase(NormalizeFloatInput(EditQMaxWork.Text));
  Changed := FChannel.QMaxWork <> NewValue;
  FChannel.QMaxWork := NewValue;
  EditQMaxWork.Text := FormatFlowWorkValue(FlowFromBase(NewValue));
  NotifyWorkTableRefreshIfChanged(Changed);
end;

procedure TFrameChannelProperties.HandleQMinWorkExit(Sender: TObject);
var
  NewValue: Double;
  Changed: Boolean;
begin
  if FLoading or (FChannel = nil) then
    Exit;
  NewValue := FlowToBase(NormalizeFloatInput(EditQMinWork.Text));
  Changed := FChannel.QMinWork <> NewValue;
  FChannel.QMinWork := NewValue;
  EditQMinWork.Text := FormatFlowWorkValue(FlowFromBase(NewValue));
  NotifyWorkTableRefreshIfChanged(Changed);
end;

procedure TFrameChannelProperties.HandleVMaxWorkExit(Sender: TObject);
var
  NewValue: Double;
  Changed: Boolean;
begin
  if FLoading or (FChannel = nil) then
    Exit;
  NewValue := NormalizeFloatInput(EditVMaxWork.Text);
  Changed := FChannel.VMaxWork <> NewValue;
  FChannel.VMaxWork := NewValue;
  EditVMaxWork.Text := FloatToStr(NewValue);
  NotifyWorkTableRefreshIfChanged(Changed);
end;

procedure TFrameChannelProperties.HandleVMinWorkExit(Sender: TObject);
var
  NewValue: Double;
  Changed: Boolean;
begin
  if FLoading or (FChannel = nil) then
    Exit;
  NewValue := NormalizeFloatInput(EditVMinWork.Text);
  Changed := FChannel.VMinWork <> NewValue;
  FChannel.VMinWork := NewValue;
  EditVMinWork.Text := FloatToStr(NewValue);
  NotifyWorkTableRefreshIfChanged(Changed);
end;

procedure TFrameChannelProperties.HandleOutputSetChange(Sender: TObject);
var
  NewValue: EOutPutSet;
  Changed: Boolean;
begin
  if FLoading or (FChannel = nil) or (ComboOutputSet = nil) then
    Exit;
  if ComboOutputSet.ItemIndex >= 0 then
  begin
    NewValue := EOutPutSet(ComboOutputSet.ItemIndex);
    Changed := FChannel.OutputSet <> NewValue;
    FChannel.OutputSet := NewValue;
    NotifyWorkTableRefreshIfChanged(Changed);
  end;
  RefreshRegisterColors;
end;

procedure TFrameChannelProperties.HandleSyncModeChange(Sender: TObject);
var
  NewValue: ESyncChannelMode;
  Changed: Boolean;
begin
  if FLoading or (FChannel = nil) or (ComboSyncMode = nil) then
    Exit;
  if ComboSyncMode.ItemIndex >= 0 then
  begin
    NewValue := ESyncChannelMode(ComboSyncMode.ItemIndex);
    Changed := FChannel.SyncMode <> NewValue;
    FChannel.SyncMode := NewValue;
    NotifyWorkTableRefreshIfChanged(Changed);
  end;
  RefreshRegisterColors;
end;

procedure TFrameChannelProperties.HandleNoiseFilterChange(Sender: TObject);
var
  NewValue: Integer;
  Changed: Boolean;
begin
  if FLoading or (FChannel = nil) or (ComboNoiseFilter = nil) then
    Exit;
  if ComboNoiseFilter.ItemIndex >= 0 then
  begin
    NewValue := StrToNoiseFilter(ComboNoiseFilter.Items[ComboNoiseFilter.ItemIndex]);
    Changed := FChannel.NoiseFilter <> NewValue;
    FChannel.NoiseFilter := NewValue;
    NotifyWorkTableRefreshIfChanged(Changed);
  end;
  RefreshRegisterColors;
end;

procedure TFrameChannelProperties.HandleFrequencyAveragingChange(Sender: TObject);
begin
  if FLoading or (FChannel = nil) or (ComboFrequencyAveraging.ItemIndex < 0) then Exit;
  FChannel.FrequencyAveraging := TChannelAveragingPeriod(ComboFrequencyAveraging.ItemIndex);
  UpdateDynamicValues;
  NotifyWorkTableRefreshIfChanged(True);
end;

procedure TFrameChannelProperties.HandleCurrentAveragingChange(Sender: TObject);
begin
  if FLoading or (FChannel = nil) or (ComboCurrentAveraging.ItemIndex < 0) then Exit;
  FChannel.CurrentAveraging := TChannelAveragingPeriod(ComboCurrentAveraging.ItemIndex);
  UpdateDynamicValues;
  NotifyWorkTableRefreshIfChanged(True);
end;

procedure TFrameChannelProperties.HandleVoltageAveragingChange(Sender: TObject);
begin
  if FLoading or (FChannel = nil) or (ComboVoltageAveraging.ItemIndex < 0) then Exit;
  FChannel.VoltageAveraging := TChannelAveragingPeriod(ComboVoltageAveraging.ItemIndex);
  UpdateDynamicValues;
  NotifyWorkTableRefreshIfChanged(True);
end;

procedure TFrameChannelProperties.HandleCurrentOutputTypeChange(Sender: TObject);
begin
  if FLoading or (FChannel = nil) or (ComboCurrentOutputType.ItemIndex < 0) then Exit;
  FChannel.CurrentOutputRange := ComboCurrentOutputType.ItemIndex;
  NotifyWorkTableRefreshIfChanged(True);
end;

procedure TFrameChannelProperties.HandleVoltageOutputTypeChange(Sender: TObject);
begin
  if FLoading or (FChannel = nil) or (ComboVoltageOutputType.ItemIndex < 0) then Exit;
  FChannel.VoltageOutputRange := ComboVoltageOutputType.ItemIndex;
  NotifyWorkTableRefreshIfChanged(True);
end;

function TFrameChannelProperties.SelectedDetectedCamera: TCameraDeviceInfo;
begin
  Result := nil;
  if (ComboDetectedCamera.ItemIndex >= 0) and
     (ComboDetectedCamera.ItemIndex < ComboDetectedCamera.Items.Count) and
     (ComboDetectedCamera.Items.Objects[ComboDetectedCamera.ItemIndex]
       is TCameraDeviceInfo) then
    Result := TCameraDeviceInfo(
      ComboDetectedCamera.Items.Objects[ComboDetectedCamera.ItemIndex]);
end;

function TFrameChannelProperties.SelectedChannelCamera: TCamera;
begin
  Result := nil;
  if (ComboChannelCamera.ItemIndex >= 0) and
     (ComboChannelCamera.ItemIndex < ComboChannelCamera.Items.Count) and
     (ComboChannelCamera.Items.Objects[ComboChannelCamera.ItemIndex]
       is TCamera) then
    Result := TCamera(
      ComboChannelCamera.Items.Objects[ComboChannelCamera.ItemIndex]);
end;

procedure TFrameChannelProperties.RefreshCameraControls;
var
  Camera: TCamera;
  Device: TCameraDeviceInfo;
  SelectedIndex: Integer;
  WasLoading: Boolean;
begin
  WasLoading := FLoading;
  FLoading := True;
  try
    ComboDetectedCamera.Items.Clear;
    ComboDetectedCamera.ItemIndex := -1;
    ComboChannelCamera.Items.Clear;
    ComboChannelCamera.ItemIndex := -1;
    LabelCameraState.Text := 'Камера не назначена';

    if CameraManager = nil then
    begin
      LabelCameraState.Text := 'Менеджер камер не инициализирован';
      Exit;
    end;

    for Device in CameraManager.DetectedDevices do
      if Device <> nil then
        ComboDetectedCamera.Items.AddObject(Device.FriendlyName, Device);

    SelectedIndex := -1;
    for Camera in CameraManager.Cameras do
      if Camera <> nil then
      begin
        ComboChannelCamera.Items.AddObject(Camera.Caption, Camera);
        if (FChannel <> nil) and (FChannel.Camera = Camera) then
          SelectedIndex := ComboChannelCamera.Items.Count - 1;
      end;
    ComboChannelCamera.ItemIndex := SelectedIndex;

    if FChannel = nil then
      LabelCameraState.Text := 'Выберите канал'
    else if FChannel.Camera <> nil then
      if FChannel.Camera.Available then
        LabelCameraState.Text := 'Камера подключена'
      else
        LabelCameraState.Text := 'Камера физически не обнаружена';
  finally
    FLoading := WasLoading;
    { Physical device discovery belongs to the global camera catalog and
      must remain available even before a channel is selected. Assignment
      still requires a concrete channel. }
    ComboDetectedCamera.Enabled := CameraManager <> nil;
    ButtonCameraRefresh.Enabled := CameraManager <> nil;
    ButtonCameraAdd.Enabled := (FChannel <> nil) and
      (CameraManager <> nil) and (ComboDetectedCamera.Items.Count > 0);
    ComboChannelCamera.Enabled := (FChannel <> nil) and
      (CameraManager <> nil);
    ButtonCameraRemove.Enabled := (FChannel <> nil) and
      (FChannel.Camera <> nil);
    if ButtonCameraSettings <> nil then
      ButtonCameraSettings.Enabled := (FChannel <> nil) and
        (CameraManager <> nil);
  end;
end;

procedure TFrameChannelProperties.CameraRefreshClick(Sender: TObject);
begin
  if CameraManager = nil then
    Exit;
  CameraManager.RefreshDevices;
  RefreshCameraControls;
end;

procedure TFrameChannelProperties.CameraAddClick(Sender: TObject);
var
  Device: TCameraDeviceInfo;
  Camera: TCamera;
begin
  if (FChannel = nil) or (CameraManager = nil) then
    Exit;
  Device := SelectedDetectedCamera;
  if Device = nil then
    Exit;

  Camera := CameraManager.AddRecognizedCamera(Device.DevicePath);
  FChannel.Camera := Camera;
  CameraManager.SaveToStorage;
  if WorkTableManager <> nil then
    WorkTableManager.Save;
  NotifyWorkTableRefreshIfChanged(True);
  RefreshCameraControls;
end;

procedure TFrameChannelProperties.CameraRemoveClick(Sender: TObject);
begin
  if (FChannel = nil) or (FChannel.Camera = nil) then
    Exit;
  FChannel.Camera := nil;
  if WorkTableManager <> nil then
    WorkTableManager.Save;
  NotifyWorkTableRefreshIfChanged(True);
  RefreshCameraControls;
end;

procedure TFrameChannelProperties.CameraSettingsClick(Sender: TObject);
begin
  if (FChannel = nil) or (CameraManager = nil) then
    Exit;
  if TFormCameraSettings.Execute(Self, FChannel) then
  begin
    NotifyWorkTableRefreshIfChanged(True);
    RefreshCameraControls;
  end;
end;

procedure TFrameChannelProperties.HandleChannelCameraChange(Sender: TObject);
var
  Camera: TCamera;
  Changed: Boolean;
begin
  if FLoading or (FChannel = nil) then
    Exit;
  Camera := SelectedChannelCamera;
  Changed := FChannel.Camera <> Camera;
  FChannel.Camera := Camera;
  if Changed and (WorkTableManager <> nil) then
    WorkTableManager.Save;
  NotifyWorkTableRefreshIfChanged(Changed);
  RefreshCameraControls;
end;

function TFrameChannelProperties.GetChannelWorkTable: TWorkTable;
begin
  Result := nil;
  if (FChannel = nil) or (WorkTableManager = nil) then
    Exit;
  Result := WorkTableManager.FindWorkTableByID(FChannel.WorkTabeID);
end;

function TFrameChannelProperties.GetFlowUnitName: string;
var
  WorkTable: TWorkTable;
begin
  Result := 'л/с';
  WorkTable := GetChannelWorkTable;
  if WorkTable = nil then
    Exit;

  Result := Trim(WorkTable.FlowUnitName);
  if (Result = '') and (WorkTable.ValueFlowRate <> nil) then
    Result := WorkTable.ValueFlowRate.GetDimName;
  if Result = '' then
    Result := 'л/с';
end;

function TFrameChannelProperties.FlowFromBase(const AValueLSec: Double): Double;
var
  WorkTable: TWorkTable;
begin
  WorkTable := GetChannelWorkTable;
  if (WorkTable <> nil) and (WorkTable.ValueFlowRate <> nil) then
    Result := WorkTable.ValueFlowRate.GetDoubleNum(AValueLSec, GetFlowUnitName)
  else
    Result := AValueLSec;
end;

function TFrameChannelProperties.FlowToBase(const AValue: Double): Double;
var
  WorkTable: TWorkTable;
  DimIndex: Integer;
begin
  Result := AValue;
  WorkTable := GetChannelWorkTable;
  if (WorkTable = nil) or (WorkTable.ValueFlowRate = nil) then
    Exit;

  DimIndex := WorkTable.ValueFlowRate.GetDim(GetFlowUnitName);
  if DimIndex >= 0 then
    Result := WorkTable.ValueFlowRate.GetDoubleBaseNum(AValue, DimIndex);
end;

function TFrameChannelProperties.GetFlowFormatError: Double;
begin
  Result := 0;
  if (FChannel <> nil) and (FChannel.FlowMeter <> nil) then
  begin
    if FChannel.FlowMeter.ValueFlow <> nil then
      Result := FChannel.FlowMeter.ValueFlow.Error;
    if (Result <= 0) and (FChannel.FlowMeter.Device <> nil) then
      Result := FChannel.FlowMeter.Device.Error;
  end;
end;

function TFrameChannelProperties.FormatFlowWorkValue(const AValue: Double): string;
begin
  if AValue > 0 then
    Result := FormatByBaseError(AValue, GetFlowFormatError)
  else
    Result := FloatToStr(AValue);
end;

procedure TFrameChannelProperties.UpdateFlowUnitPresentation;
var
  FlowUnitName: string;
begin
  FlowUnitName := GetFlowUnitName;
  if LabelQMaxWork <> nil then
    LabelQMaxWork.Text := 'Q макс раб, ' + FlowUnitName;
  if LabelQMinWork <> nil then
    LabelQMinWork.Text := 'Q мин раб, ' + FlowUnitName;

  if FChannel = nil then
    Exit;

  EditQMaxWork.Text := FormatFlowWorkValue(FlowFromBase(FChannel.QMaxWork));
  EditQMinWork.Text := FormatFlowWorkValue(FlowFromBase(FChannel.QMinWork));
end;

procedure TFrameChannelProperties.NotifyWorkTableRefreshIfChanged(const AChanged: Boolean);
var
  WorkTable: TWorkTable;
begin
  if not AChanged then
    Exit;
  if (FChannel = nil) or (WorkTableManager = nil) then
    Exit;

  WorkTable := WorkTableManager.FindWorkTableByID(FChannel.WorkTabeID);
  if WorkTable <> nil then
    WorkTable.FireEvent(ewtRefresh);
end;


procedure TFrameChannelProperties.DetachChannel(AChannel: TChannel);
begin
  if FChannel <> AChannel then
    Exit;

  LoadFromChannel(nil);
end;

procedure TFrameChannelProperties.LoadFromChannel(AChannel: TChannel);
var
  SignalName: string;
begin
  FLoading := True;
  try
    FChannel := AChannel;
    RefreshCameraControls;
    if AChannel = nil then
    begin
      EditChannelText.Text := '';
      EditChannelName.Text := '';
      EditChannelGroup.Text := '';
      ComboChannelType.ItemIndex := -1;
      ComboOutputSet.ItemIndex := -1;
      ComboSyncMode.ItemIndex := -1;
      ComboNoiseFilter.ItemIndex := -1;
      ComboFrequencyAveraging.ItemIndex := -1;
      ComboCurrentAveraging.ItemIndex := -1;
      ComboVoltageAveraging.ItemIndex := -1;
      ComboCurrentOutputType.ItemIndex := -1;
      ComboVoltageOutputType.ItemIndex := -1;
      LabelChannelHash.Text := '';
      EditQMaxWork.Text := '';
      EditQMinWork.Text := '';
      UpdateFlowUnitPresentation;
      EditVMaxWork.Text := '';
      EditVMinWork.Text := '';
      UpdateDynamicValues;
      Exit;
    end;

    EditChannelText.Text := AChannel.Text;
    EditChannelName.Text := AChannel.Name;
    EditChannelGroup.Text := IntToStr(AChannel.Group);

    SignalName := GetOutputTypeName(TOutputType(AChannel.Signal));
    ComboChannelType.ItemIndex := ComboChannelType.Items.IndexOf(SignalName);
    if ComboChannelType.ItemIndex < 0 then
      ComboChannelType.ItemIndex := 0;

    ComboOutputSet.ItemIndex := Ord(AChannel.OutputSet);
    ComboSyncMode.ItemIndex := Ord(AChannel.SyncMode);
    ComboNoiseFilter.ItemIndex := ComboNoiseFilter.Items.IndexOf(NoiseFilterToStr(AChannel.NoiseFilter));
    ComboFrequencyAveraging.ItemIndex := Ord(AChannel.FrequencyAveraging);
    ComboCurrentAveraging.ItemIndex := Ord(AChannel.CurrentAveraging);
    ComboVoltageAveraging.ItemIndex := Ord(AChannel.VoltageAveraging);
    ComboCurrentOutputType.ItemIndex := AChannel.CurrentOutputRange;
    ComboVoltageOutputType.ItemIndex := AChannel.VoltageOutputRange;

    LabelChannelHash.Text := AChannel.UUID;
    UpdateFlowUnitPresentation;
    EditVMaxWork.Text := FloatToStr(AChannel.VMaxWork);
    EditVMinWork.Text := FloatToStr(AChannel.VMinWork);
    UpdateDynamicValues;
  finally
    FLoading := False;
    RefreshRegisterColors;
    UpdateMoveButtons;
  end;
end;

procedure TFrameChannelProperties.UpdateDynamicValues;
const
  NO_VALUE = '—';
var
  Statistics: TChannelSignalStatistics;

  procedure ClearDynamicValues;
  begin
    LabelFrequency.Text := NO_VALUE;
    LabelPulseDuration.Text := NO_VALUE;
    LabelFrequencyStdDeviation.Text := NO_VALUE;
    LabelFrequencyDeviation.Text := NO_VALUE;
    LabelCurrent.Text := NO_VALUE;
    LabelCurrentStdDeviation.Text := NO_VALUE;
    LabelCurrentDeviation.Text := NO_VALUE;
    LabelVoltage.Text := NO_VALUE;
    LabelVoltageStdDeviation.Text := NO_VALUE;
    LabelVoltageDeviation.Text := NO_VALUE;
  end;

  function FormatDynamicValue(const AValue: Double): string;
  begin
    Result := FormatFloat('0.###', AValue);
  end;

begin
  ClearDynamicValues;
  if FChannel = nil then
    Exit;

  { Instantaneous values remain visible when statistical history is disabled. }
  if (ProtocolManager = nil) or not ProtocolManager.StatisticsEnabled then
  begin
    LabelFrequency.Text := FormatDynamicValue(FChannel.ImpSec);
    LabelCurrent.Text := FormatDynamicValue(FChannel.CurSec);
    LabelVoltage.Text := FormatDynamicValue(FChannel.ValueSec);
    Exit;
  end;

  Statistics := FChannel.GetSignalStatistics(cskFrequency);
  if Statistics.HasValue then
  begin
    LabelFrequency.Text := FormatDynamicValue(Statistics.Value);
    { With averaging disabled only the current raw value is presented.
      Statistical fields remain unavailable in the channel settings UI. }
    if (FChannel.FrequencyAveraging <> capOff) and
       Statistics.HasStatistics then
    begin
      if Statistics.HasPercentDeviation then
        LabelFrequencyStdDeviation.Text := FormatDynamicValue(
          Statistics.StdDeviationPercent);
      LabelFrequencyDeviation.Text := FormatDynamicValue(Statistics.Deviation);
    end;
  end;

  Statistics := FChannel.GetSignalStatistics(cskCurrent);
  if Statistics.HasValue then
  begin
    LabelCurrent.Text := FormatDynamicValue(Statistics.Value);
    if (FChannel.CurrentAveraging <> capOff) and
       Statistics.HasStatistics then
    begin
      if Statistics.HasPercentDeviation then
        LabelCurrentStdDeviation.Text := FormatDynamicValue(
          Statistics.StdDeviationPercent);
      LabelCurrentDeviation.Text := FormatDynamicValue(Statistics.Deviation);
    end;
  end;

  Statistics := FChannel.GetSignalStatistics(cskVoltage);
  if Statistics.HasValue then
  begin
    LabelVoltage.Text := FormatDynamicValue(Statistics.Value);
    if (FChannel.VoltageAveraging <> capOff) and
       Statistics.HasStatistics then
    begin
      if Statistics.HasPercentDeviation then
        LabelVoltageStdDeviation.Text := FormatDynamicValue(
          Statistics.StdDeviationPercent);
      LabelVoltageDeviation.Text := FormatDynamicValue(Statistics.Deviation);
    end;
  end;

  { No independent pulse-duration value currently exists on TChannel.  Keep the
    placeholder until that value has actually been received instead of deriving
    a misleading value from the frequency. }
end;

procedure TFrameChannelProperties.BuildUI;
var
  CategoryGeneral: TTreeViewItem;
  CategoryFreqPulse: TTreeViewItem;
  CategoryAnalogCurrent: TTreeViewItem;
  CategoryAnalogVoltage: TTreeViewItem;
  CategoryRanges: TTreeViewItem;
  CategoryCamera: TTreeViewItem;
  ChannelMoveControls: TControl;
begin
  LayoutRoot := TLayout.Create(Self);
  LayoutRoot.Parent := Self;
  LayoutRoot.Align := TAlignLayout.Client;
  LayoutRoot.Padding.Rect := TRectF.Create(8, 8, 8, 8);
  LayoutRoot.Stored := False;


  TreeInspector := TTreeView.Create(Self);
  TreeInspector.Parent := LayoutRoot;
  TreeInspector.Align := TAlignLayout.Client;
  TreeInspector.ShowCheckboxes := False;
  TreeInspector.ItemHeight := 32;
  TreeInspector.HitTest := True;
  TreeInspector.Stored := False;

  HeaderGrid := TGridPanelLayout.Create(Self);
  HeaderGrid.Parent := LayoutRoot;
  HeaderGrid.Align := TAlignLayout.Top;
  HeaderGrid.Height := 30;
  HeaderGrid.RowCollection.Clear;
  HeaderGrid.ColumnCollection.Clear;
  HeaderGrid.ColumnCollection.Add.Value := 45;
  HeaderGrid.ColumnCollection.Add.Value := 55;
  HeaderGrid.RowCollection.Add.Value := 100;
  HeaderGrid.Stored := False;

  HeaderProperty := TLabel.Create(Self);
  HeaderProperty.Parent := HeaderGrid;
  HeaderProperty.Align := TAlignLayout.Client;
  HeaderProperty.Text := 'Свойство';
  HeaderProperty.StyledSettings := [];
  HeaderProperty.TextSettings.Font.Style := [TFontStyle.fsBold];
  HeaderProperty.TextSettings.FontColor := $FF3D3D3D;
  HeaderProperty.Margins.Rect := TRectF.Create(10, 0, 8, 0);
  HeaderGrid.ControlCollection.AddControl(HeaderProperty, 0, 0);

  HeaderValue := TLabel.Create(Self);
  HeaderValue.Parent := HeaderGrid;
  HeaderValue.Align := TAlignLayout.Client;

  CategoryGeneral := AddCategory('Общий');
  EditChannelText := TEdit.Create(Self);
  AddPropertyRow(CategoryGeneral, 'Название канала', EditChannelText);
  EditChannelText.KillFocusByReturn:=True;
  EditChannelText.OnExit := HandleChannelTextExit;

  EditChannelName := TEdit.Create(Self);
  AddPropertyRow(CategoryGeneral, 'Имя канала', EditChannelName);
  EditChannelName.KillFocusByReturn:=True;
  EditChannelName.OnExit := HandleChannelNameExit;

  EditChannelGroup := TEdit.Create(Self);
  AddPropertyRow(CategoryGeneral, 'Группа каналов', EditChannelGroup);
  EditChannelGroup.KillFocusByReturn:=True;
  EditChannelGroup.OnExit := HandleChannelGroupExit;

  ChannelMoveControls := CreateChannelMoveControls;
  AddPropertyRow(CategoryGeneral, 'Порядок каналов', ChannelMoveControls);

  ComboChannelType := CreateComboBox(['Не задан', 'Частотный', 'Импульсный', 'Токовый', 'Напряжение']);
  AddPropertyRow(CategoryGeneral, 'Тип канала', ComboChannelType);

  CategoryCamera := AddCategory('Камера');
  AddPropertyRow(CategoryCamera, 'Обнаруженные камеры',
    CreateDetectedCameraControls);
  AddPropertyRow(CategoryCamera, 'Камера канала',
    CreateChannelCameraControls);
  ButtonCameraSettings := TButton.Create(Self);
  ButtonCameraSettings.Text := 'Настроить камеры...';
  ButtonCameraSettings.OnClick := CameraSettingsClick;
  AddPropertyRow(CategoryCamera, 'Каталог и RTSP', ButtonCameraSettings);
  LabelCameraState := TLabel.Create(Self);
  AddPropertyRow(CategoryCamera, 'Состояние', LabelCameraState);
  RefreshCameraControls;

  CategoryRanges := AddCategory('Рабочие диапазоны');
  EditQMaxWork := TEdit.Create(Self);
  LabelQMaxWork := AddPropertyRow(CategoryRanges, 'Q макс раб, л/с', EditQMaxWork);
  EditQMaxWork.KillFocusByReturn := True;
  EditQMaxWork.OnExit := HandleQMaxWorkExit;

  EditQMinWork := TEdit.Create(Self);
  LabelQMinWork := AddPropertyRow(CategoryRanges, 'Q мин раб, л/с', EditQMinWork);
  EditQMinWork.KillFocusByReturn := True;
  EditQMinWork.OnExit := HandleQMinWorkExit;

  EditVMaxWork := TEdit.Create(Self);
  AddPropertyRow(CategoryRanges, 'V макс раб, м³', EditVMaxWork);
  EditVMaxWork.KillFocusByReturn := True;
  EditVMaxWork.OnExit := HandleVMaxWorkExit;

  EditVMinWork := TEdit.Create(Self);
  AddPropertyRow(CategoryRanges, 'V мин раб, м³', EditVMinWork);
  EditVMinWork.KillFocusByReturn := True;
  EditVMinWork.OnExit := HandleVMinWorkExit;

  LabelChannelHash := TLabel.Create(Self);
  LabelChannelHash.StyledSettings := [];
  LabelChannelHash.TextSettings.HorzAlign := TTextAlign.Leading;
  LabelChannelHash.TextSettings.VertAlign := TTextAlign.Center;
  AddPropertyRow(CategoryGeneral, 'HASH ', LabelChannelHash);

  HeaderValue.Text := 'Значение';
  HeaderValue.StyledSettings := [];
  HeaderValue.TextSettings.Font.Style := [TFontStyle.fsBold];
  HeaderValue.TextSettings.FontColor := $FF3D3D3D;
  HeaderValue.Margins.Rect := TRectF.Create(8, 0, 10, 0);
  HeaderGrid.ControlCollection.AddControl(HeaderValue, 1, 0);

  HeaderDivider := TLine.Create(Self);
  HeaderDivider.Parent := LayoutRoot;
  HeaderDivider.Align := TAlignLayout.Top;
  HeaderDivider.Height := 1;
  HeaderDivider.LineType := TLineType.Bottom;
  HeaderDivider.Stroke.Color := $FFCDCDCD;
  HeaderDivider.Stored := False;

  CategoryFreqPulse := AddCategory('Частотно-импульсный сигнал');
  ComboOutputSet := CreateComboBox(['Авто', 'Пассивный', 'Активный', 'Активный высокоомный', 'Емкостной']);
  AddPropertyRow(CategoryFreqPulse, 'Тип выхода прибора', CreateComboWithIndicator(ComboOutputSet, IndicatorOutputSet));
  ComboOutputSet.OnChange := HandleOutputSetChange;
  ComboSyncMode := CreateComboBox(['Выкл', 'По фронту', 'По фронту + время']);
  AddPropertyRow(CategoryFreqPulse, 'Синхронизация', CreateComboWithIndicator(ComboSyncMode, IndicatorSyncMode));
  ComboSyncMode.OnChange := HandleSyncModeChange;
  ComboNoiseFilter := CreateComboBox(['Выкл', 'Авто', '10 мс', '50 мс', '100 мс']);
  AddPropertyRow(CategoryFreqPulse, 'Фильтр помех', CreateComboWithIndicator(ComboNoiseFilter, IndicatorNoiseFilter));
  ComboNoiseFilter.OnChange := HandleNoiseFilterChange;
  { There is no domain automatic-averaging mode, so only implemented modes are shown. }
  ComboFrequencyAveraging := CreateComboBox(['Выкл', '2 сек', '4 сек']);
  AddPropertyRow(CategoryFreqPulse, 'Усреднение', ComboFrequencyAveraging);
  ComboFrequencyAveraging.OnChange := HandleFrequencyAveragingChange;
  LabelFrequency := TLabel.Create(Self);
  AddPropertyRow(CategoryFreqPulse, 'Текущая частота, Гц', LabelFrequency);
  LabelPulseDuration := TLabel.Create(Self);
  AddPropertyRow(CategoryFreqPulse, 'Текущая длительность импульса', LabelPulseDuration);
  LabelFrequencyStdDeviation := TLabel.Create(Self);
  AddPropertyRow(CategoryFreqPulse, 'Квадратичное отклонение частоты, %', LabelFrequencyStdDeviation);
  LabelFrequencyDeviation := TLabel.Create(Self);
  AddPropertyRow(CategoryFreqPulse, 'Девиация частоты, Гц', LabelFrequencyDeviation);

  CategoryAnalogCurrent := AddCategory('Аналоговый сигнал (ток)');
  ComboCurrentOutputType := CreateComboBox(['0..20мА', '4..20мА', '-20мА..20мА']);
  AddPropertyRow(CategoryAnalogCurrent, 'Тип выхода прибора', ComboCurrentOutputType);
  ComboCurrentOutputType.OnChange := HandleCurrentOutputTypeChange;
  ComboCurrentAveraging := CreateComboBox(['Выкл', '2 сек', '4 сек']);
  AddPropertyRow(CategoryAnalogCurrent, 'Усреднение', ComboCurrentAveraging);
  ComboCurrentAveraging.OnChange := HandleCurrentAveragingChange;
  LabelCurrent := TLabel.Create(Self);
  AddPropertyRow(CategoryAnalogCurrent, 'Текущий ток', LabelCurrent);
  LabelCurrentStdDeviation := TLabel.Create(Self);
  AddPropertyRow(CategoryAnalogCurrent, 'Квадратичное отклонение тока, %', LabelCurrentStdDeviation);
  LabelCurrentDeviation := TLabel.Create(Self);
  AddPropertyRow(CategoryAnalogCurrent, 'Девиация тока, мА', LabelCurrentDeviation);

  CategoryAnalogVoltage := AddCategory('Аналоговый сигнал (напряжение)');
  ComboVoltageOutputType := CreateComboBox(['0..10В', '1..10В', '-10В..10В']);
  AddPropertyRow(CategoryAnalogVoltage, 'Тип выхода прибора', ComboVoltageOutputType);
  ComboVoltageOutputType.OnChange := HandleVoltageOutputTypeChange;
  ComboVoltageAveraging := CreateComboBox(['Выкл', '2 сек', '4 сек']);
  AddPropertyRow(CategoryAnalogVoltage, 'Усреднение', ComboVoltageAveraging);
  ComboVoltageAveraging.OnChange := HandleVoltageAveragingChange;
  LabelVoltage := TLabel.Create(Self);
  AddPropertyRow(CategoryAnalogVoltage, 'Текущее напряжение', LabelVoltage);
  LabelVoltageStdDeviation := TLabel.Create(Self);
  AddPropertyRow(CategoryAnalogVoltage, 'Квадратичное отклонение напряжения, %', LabelVoltageStdDeviation);
  LabelVoltageDeviation := TLabel.Create(Self);
  AddPropertyRow(CategoryAnalogVoltage, 'Девиация напряжения, В', LabelVoltageDeviation);
  UpdateDynamicValues;
end;

end.
