unit frmWorkTableProperties;

interface

uses
  FMX.Controls,
  FMX.Controls.Presentation,
  FMX.Edit,
  FMX.Forms,
  FMX.Layouts,
  FMX.ListBox,
  FMX.Objects,
  FMX.StdCtrls,
  FMX.TreeView,
  FMX.Types,
  System.Classes,
  System.Math,
  System.SysUtils,
  System.Types,
  System.UITypes,
  uCamera,
  uMeterValue,
  uParameter,
  uSyncSetup,
  uWorkTable;

type
  TFrameWorkTableProperties = class(TFrame)
  private
    FWorkTable: TWorkTable;
    FLoading: Boolean;
    FOnDeleteWorkTable: TNotifyEvent;

    LayoutRoot: TLayout;
    EditWorkTableText: TEdit;
    EditWorkTableName: TEdit;
    LabelWorkTableUUID: TLabel;
    LabelWorkTableState: TLabel;
    ComboVerticalSync: TComboBox;
    ComboVerticalStart: TComboBox;
    ComboVerticalStop: TComboBox;
    ComboVerticalChannel: TComboBox;
    ComboOutputSync1: TComboBox;
    ComboOutputStart1: TComboBox;
    ComboOutputStop1: TComboBox;
    ComboOutputMode1: TComboBox;
    ComboOutputSync2: TComboBox;
    ComboOutputStart2: TComboBox;
    ComboOutputStop2: TComboBox;
    ComboOutputMode2: TComboBox;
    ComboInternalSyncChannel: TComboBox;
    ComboMeasurementStart: TComboBox;
    ComboMeasurementStop: TComboBox;
    TreeProperties: TTreeView;
    EditPressureMin: TEdit;
    EditPressureMax: TEdit;
    EditTempertureMin: TEdit;
    EditTempertureMax: TEdit;
    EditFlowRateMin: TEdit;
    EditFlowRateMax: TEdit;
    EditQuantityMin: TEdit;
    EditQuantityMax: TEdit;
    EditPressure: TEdit;
    EditTemperture: TEdit;
    EditFlowRate: TEdit;
    EditQuantity: TEdit;
    ButtonSelectPressure: TButton;
    ButtonSelectTemperture: TButton;
    ButtonSelectFlowRate: TButton;
    ButtonSelectQuantity: TButton;
    ComboPumpCatalog: TComboBox;
    EditPumpName: TEdit;
    EditPumpCaption: TEdit;
    EditPumpMin: TEdit;
    EditPumpMax: TEdit;
    ButtonPumpAdd: TButton;
    ButtonPumpDelete: TButton;
    ButtonPumpCatalogDelete: TButton;
    ComboScaleCatalog: TComboBox;
    EditScaleName: TEdit;
    EditScaleCaption: TEdit;
    EditScaleMin: TEdit;
    EditScaleMax: TEdit;
    ButtonScaleAdd: TButton;
    ButtonScaleDelete: TButton;
    ButtonScaleCatalogDelete: TButton;
    ComboDetectedCamera: TComboBox;
    ComboWorkTableCameras: TComboBox;
    ButtonCameraRefresh: TButton;
    ButtonCameraAdd: TButton;
    ButtonCameraSettings: TButton;
    ButtonCameraRemove: TButton;
    LabelCameraState: TLabel;
    ButtonDeleteWorkTable: TButton;

    procedure BuildUI;
    procedure AddEditRow(AParent: TTreeViewItem; const ACaption: string; out AEdit: TEdit);
    procedure AddLabelRow(AParent: TTreeViewItem; const ACaption: string; out ALabel: TLabel);
    procedure AddWorkTableNameRow(AParent: TTreeViewItem;
      const ACaption: string; out AEdit: TEdit);
    procedure AddComboRow(AParent: TTreeViewItem; const ACaption: string; out ACombo: TComboBox);
    procedure AddComboButtonRow(AParent: TTreeViewItem; const ACaption: string;
      out ACombo: TComboBox; out AButton: TButton; AOnClick: TNotifyEvent);
    procedure AddDetectedCameraRow(AParent: TTreeViewItem);
    procedure AddButtonRow(AParent: TTreeViewItem; const ACaption: string;
      out AButton: TButton; AOnClick: TNotifyEvent);
    procedure AddPumpActionsRow(AParent: TTreeViewItem);
    procedure AddScaleActionsRow(AParent: TTreeViewItem);
    procedure AddInstrumentRow(AParent: TTreeViewItem; const ACaption: string; out AEdit: TEdit;
      out AAddButton, ADeleteButton: TButton; AOnAddClick, AOnDeleteClick: TNotifyEvent);
    procedure AddMeterValueRow(AParent: TTreeViewItem; const ACaption: string; out AEdit: TEdit;
      out AButton: TButton; AOnClick: TNotifyEvent);
    function AddCategory(const ACaption: string): TTreeViewItem;
    function CreateLimitEdit(AParent: TTreeViewItem; const ACaption: string; const ATag: Integer): TEdit;
    function MeterValueToText(AMeterValue: TMeterValue): string;
    function WorkTableStateToCaption(AState: EStateWorkTable): string;
    function ParameterByKind(const AKind: Integer): TParameter;
    function MeterValueByKind(const AKind: Integer): TMeterValue;
    procedure RefreshValues;
    procedure RefreshCameraControls;
    procedure FillChannelCombo;
    procedure RefreshInstrumentEdits;
    function SelectedCatalogPump: TPump;
    function IsPumpAssignedToWorkTable(APump: TPump): Boolean;
    function SelectedCatalogScale: TWeight;
    function IsScaleAssignedToWorkTable(AScale: TWeight): Boolean;
    procedure HandlePumpCatalogChange(Sender: TObject);
    procedure HandlePumpNameChange(Sender: TObject);
    procedure HandlePumpFieldExit(Sender: TObject);
    procedure HandleScaleCatalogChange(Sender: TObject);
    procedure HandleScaleNameChange(Sender: TObject);
    procedure HandleScaleFieldExit(Sender: TObject);
    procedure HandleWorkTableTextExit(Sender: TObject);
    procedure HandleWorkTableNameExit(Sender: TObject);
    function SelectedDetectedCameraObject: TObject;
    procedure ButtonCameraRefreshClick(Sender: TObject);
    procedure ButtonCameraAddClick(Sender: TObject);
    procedure ButtonCameraSettingsClick(Sender: TObject);
    procedure ButtonCameraRemoveClick(Sender: TObject);
    procedure HandleSyncComboChange(Sender: TObject);
    procedure HandleLimitExit(Sender: TObject);
    procedure NotifyRefreshIfChanged(const AChanged: Boolean);
    procedure ApplyEditState;
    procedure SelectMeterValue(AKind: Integer);
    procedure ButtonSelectPressureClick(Sender: TObject);
    procedure ButtonSelectTempertureClick(Sender: TObject);
    procedure ButtonSelectFlowRateClick(Sender: TObject);
    procedure ButtonSelectQuantityClick(Sender: TObject);
    procedure ButtonPumpAddClick(Sender: TObject);
    procedure ButtonPumpDeleteClick(Sender: TObject);
    procedure ButtonPumpCatalogDeleteClick(Sender: TObject);
    procedure ButtonScaleAddClick(Sender: TObject);
    procedure ButtonScaleDeleteClick(Sender: TObject);
    procedure ButtonScaleCatalogDeleteClick(Sender: TObject);
    procedure ButtonDeleteWorkTableClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    function CanEditWorkTable: Boolean;
    procedure LoadFromWorkTable(AWorkTable: TWorkTable);
    procedure LoadSyncSetupToUI(ASetup: TSyncSetup);
    procedure SaveUISyncSetup(ASetup: TSyncSetup);
    procedure UpdateSyncControlsState;
    procedure UpdateDeleteButtonEnabled(const AEnabled: Boolean);
    property OnDeleteWorkTable: TNotifyEvent read FOnDeleteWorkTable
      write FOnDeleteWorkTable;
  end;

implementation

uses
  frmCameraSettings,
  frmMeterValueSelect;

{$R *.fmx}

constructor TFrameWorkTableProperties.Create(AOwner: TComponent);
begin
  inherited;
  BuildUI;
end;

procedure TFrameWorkTableProperties.BuildUI;
var
  GeneralCategory: TTreeViewItem;
  PressureCategory: TTreeViewItem;
  TempertureCategory: TTreeViewItem;
  FlowRateCategory: TTreeViewItem;
  QuantityCategory: TTreeViewItem;
  VerticalSyncCategory: TTreeViewItem;
  OutputSyncCategory1: TTreeViewItem;
  OutputSyncCategory2: TTreeViewItem;
  InternalSyncCategory: TTreeViewItem;
  MeasurementStartCategory: TTreeViewItem;
  MeasurementStopCategory: TTreeViewItem;
  PumpsCategory: TTreeViewItem;
  ScalesCategory: TTreeViewItem;
  CameraCategory: TTreeViewItem;
  HeaderGrid: TGridPanelLayout;
  HeaderProperty: TLabel;
  HeaderValue: TLabel;
  HeaderDivider: TLine;
begin
  LayoutRoot := TLayout.Create(Self);
  LayoutRoot.Parent := Self;
  LayoutRoot.Align := TAlignLayout.Client;
  LayoutRoot.Padding.Rect := TRectF.Create(8, 8, 8, 8);
  LayoutRoot.Stored := False;

  TreeProperties := TTreeView.Create(Self);
  TreeProperties.Parent := LayoutRoot;
  TreeProperties.Align := TAlignLayout.Client;
  TreeProperties.ShowCheckboxes := False;
  TreeProperties.ItemHeight := 32;
  TreeProperties.Stored := False;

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

  GeneralCategory := AddCategory('Рабочий стол');
  AddEditRow(GeneralCategory, 'Название рабочего стола', EditWorkTableText);
  EditWorkTableText.OnExit := HandleWorkTableTextExit;

  AddWorkTableNameRow(GeneralCategory, 'Имя рабочего стола',
    EditWorkTableName);
  EditWorkTableName.OnExit := HandleWorkTableNameExit;

  AddLabelRow(GeneralCategory, 'UUID рабочего стола', LabelWorkTableUUID);
  AddLabelRow(GeneralCategory, 'Текущее состояние', LabelWorkTableState);

  CameraCategory := AddCategory('Камеры рабочего стола');
  AddDetectedCameraRow(CameraCategory);
  AddComboButtonRow(CameraCategory, 'Камеры рабочего стола',
    ComboWorkTableCameras, ButtonCameraRemove, ButtonCameraRemoveClick);
  ButtonCameraRemove.Text := 'Удалить';
  ButtonCameraRemove.Width := 92;
  AddButtonRow(CameraCategory, 'Каталог и RTSP',
    ButtonCameraSettings, ButtonCameraSettingsClick);
  ButtonCameraSettings.Text := 'Настроить камеры...';
  AddLabelRow(CameraCategory, 'Состояние', LabelCameraState);

  PumpsCategory := AddCategory('Насосы');
  AddPumpActionsRow(PumpsCategory);
  AddComboButtonRow(PumpsCategory, 'Насосы', ComboPumpCatalog, ButtonPumpCatalogDelete,
    ButtonPumpCatalogDeleteClick);
  ComboPumpCatalog.OnChange := HandlePumpCatalogChange;
  AddEditRow(PumpsCategory, 'Имя', EditPumpName);
  AddEditRow(PumpsCategory, 'Название', EditPumpCaption);
  AddEditRow(PumpsCategory, 'Минимум, Гц', EditPumpMin);
  AddEditRow(PumpsCategory, 'Максимум, Гц', EditPumpMax);
  EditPumpName.OnChange := HandlePumpNameChange;
  EditPumpName.OnExit := HandlePumpFieldExit;
  EditPumpCaption.OnExit := HandlePumpFieldExit;
  EditPumpMin.OnExit := HandlePumpFieldExit;
  EditPumpMax.OnExit := HandlePumpFieldExit;

  ScalesCategory := AddCategory('Весы');
  AddScaleActionsRow(ScalesCategory);
  AddComboButtonRow(ScalesCategory, 'Весы', ComboScaleCatalog, ButtonScaleCatalogDelete,
    ButtonScaleCatalogDeleteClick);
  ComboScaleCatalog.OnChange := HandleScaleCatalogChange;
  AddEditRow(ScalesCategory, 'Имя', EditScaleName);
  AddEditRow(ScalesCategory, 'Название', EditScaleCaption);
  AddEditRow(ScalesCategory, 'Минимум, кг', EditScaleMin);
  AddEditRow(ScalesCategory, 'Максимум, кг', EditScaleMax);
  EditScaleName.OnChange := HandleScaleNameChange;
  EditScaleName.OnExit := HandleScaleFieldExit;
  EditScaleCaption.OnExit := HandleScaleFieldExit;
  EditScaleMin.OnExit := HandleScaleFieldExit;
  EditScaleMax.OnExit := HandleScaleFieldExit;

  VerticalSyncCategory := AddCategory('Вход синхронизация');
  AddComboRow(VerticalSyncCategory, 'Вход синхронизация', ComboVerticalSync);
  ComboVerticalSync.Items.Add('Отключено');
  ComboVerticalSync.Items.Add('Внешняя синхронизация');
  ComboVerticalSync.Items.Add('По каналу');
  ComboVerticalSync.Items.Add('Внутренняя синхронизация');
  ComboVerticalSync.ItemIndex := 0;
  ComboVerticalSync.OnChange := HandleSyncComboChange;
  AddComboRow(VerticalSyncCategory, 'Старт', ComboVerticalStart);
  ComboVerticalStart.Items.Add('Фронт');
  ComboVerticalStart.Items.Add('Спад');
  ComboVerticalStart.ItemIndex := 0;
  ComboVerticalStart.OnChange := HandleSyncComboChange;
  AddComboRow(VerticalSyncCategory, 'Стоп', ComboVerticalStop);
  ComboVerticalStop.Items.Add('Фронт');
  ComboVerticalStop.Items.Add('Спад');
  ComboVerticalStop.ItemIndex := 0;
  ComboVerticalStop.OnChange := HandleSyncComboChange;
  AddComboRow(VerticalSyncCategory, 'Канал', ComboVerticalChannel);
  ComboVerticalChannel.OnChange := HandleSyncComboChange;

  OutputSyncCategory1 := AddCategory('Выход синхронизация 1');
  AddComboRow(OutputSyncCategory1, 'Выход синхронизация', ComboOutputSync1);
  ComboOutputSync1.Items.Add('Выкл');
  ComboOutputSync1.Items.Add('Вкл');
  ComboOutputSync1.ItemIndex := 0;
  ComboOutputSync1.OnChange := HandleSyncComboChange;
  AddComboRow(OutputSyncCategory1, 'Старт', ComboOutputStart1);
  ComboOutputStart1.Items.Add('Фронт');
  ComboOutputStart1.Items.Add('Спад');
  ComboOutputStart1.ItemIndex := 0;
  ComboOutputStart1.OnChange := HandleSyncComboChange;
  AddComboRow(OutputSyncCategory1, 'Стоп', ComboOutputStop1);
  ComboOutputStop1.Items.Add('Фронт');
  ComboOutputStop1.Items.Add('Спад');
  ComboOutputStop1.ItemIndex := 0;
  ComboOutputStop1.OnChange := HandleSyncComboChange;
  AddComboRow(OutputSyncCategory1, 'Режим выхода', ComboOutputMode1);
  ComboOutputMode1.Items.Add('Подтяжка к питанию');
  ComboOutputMode1.Items.Add('Двухтактный');
  ComboOutputMode1.Items.Add('Верхний ключ, нижний выкл');
  ComboOutputMode1.Items.Add('Подтяжка к земле');
  ComboOutputMode1.ItemIndex := 1;
  ComboOutputMode1.OnChange := HandleSyncComboChange;

  OutputSyncCategory2 := AddCategory('Выход синхронизация 2');
  AddComboRow(OutputSyncCategory2, 'Выход синхронизация', ComboOutputSync2);
  ComboOutputSync2.Items.Add('Выкл');
  ComboOutputSync2.Items.Add('Вкл');
  ComboOutputSync2.ItemIndex := 0;
  ComboOutputSync2.OnChange := HandleSyncComboChange;
  AddComboRow(OutputSyncCategory2, 'Старт', ComboOutputStart2);
  ComboOutputStart2.Items.Add('Фронт');
  ComboOutputStart2.Items.Add('Спад');
  ComboOutputStart2.ItemIndex := 0;
  ComboOutputStart2.OnChange := HandleSyncComboChange;
  AddComboRow(OutputSyncCategory2, 'Стоп', ComboOutputStop2);
  ComboOutputStop2.Items.Add('Фронт');
  ComboOutputStop2.Items.Add('Спад');
  ComboOutputStop2.ItemIndex := 0;
  ComboOutputStop2.OnChange := HandleSyncComboChange;
  AddComboRow(OutputSyncCategory2, 'Режим выхода', ComboOutputMode2);
  ComboOutputMode2.Items.Assign(ComboOutputMode1.Items);
  ComboOutputMode2.ItemIndex := 1;
  ComboOutputMode2.OnChange := HandleSyncComboChange;

  InternalSyncCategory := AddCategory('Выход внутренней синхронизации');
  AddComboRow(InternalSyncCategory, 'Канал', ComboInternalSyncChannel);
  ComboInternalSyncChannel.Items.Add('Выкл');
  ComboInternalSyncChannel.Items.Add('Вкл');
  ComboInternalSyncChannel.ItemIndex := 0;
  ComboInternalSyncChannel.OnChange := HandleSyncComboChange;

  MeasurementStartCategory := AddCategory('Запуск измерения');
  AddComboRow(MeasurementStartCategory, 'Условия', ComboMeasurementStart);
  ComboMeasurementStart.Items.Add('По кнопке измерения');
  ComboMeasurementStart.Items.Add('По сигналу синхронизации');
  ComboMeasurementStart.ItemIndex := 0;
  ComboMeasurementStart.OnChange := HandleSyncComboChange;

  MeasurementStopCategory := AddCategory('Остановка измерения');
  AddComboRow(MeasurementStopCategory, 'Условия', ComboMeasurementStop);
  ComboMeasurementStop.Items.Add('По кнопке измерения');
  ComboMeasurementStop.Items.Add('По сигналу синхронизации после ограничения');
  ComboMeasurementStop.ItemIndex := 0;
  ComboMeasurementStop.OnChange := HandleSyncComboChange;

  PressureCategory := AddCategory('Давление');
  AddMeterValueRow(PressureCategory, 'Давление', EditPressure, ButtonSelectPressure,
    ButtonSelectPressureClick);
  EditPressureMin := CreateLimitEdit(PressureCategory, 'Мин значение', 0);
  EditPressureMax := CreateLimitEdit(PressureCategory, 'Макс значение', 1);

  TempertureCategory := AddCategory('Температура');
  AddMeterValueRow(TempertureCategory, 'Температура', EditTemperture, ButtonSelectTemperture,
    ButtonSelectTempertureClick);
  EditTempertureMin := CreateLimitEdit(TempertureCategory, 'Мин значение', 2);
  EditTempertureMax := CreateLimitEdit(TempertureCategory, 'Макс значение', 3);

  FlowRateCategory := AddCategory('Расход');
  AddMeterValueRow(FlowRateCategory, 'Расход', EditFlowRate, ButtonSelectFlowRate,
    ButtonSelectFlowRateClick);
  EditFlowRateMin := CreateLimitEdit(FlowRateCategory, 'Мин значение', 4);
  EditFlowRateMax := CreateLimitEdit(FlowRateCategory, 'Макс значение', 5);

  QuantityCategory := AddCategory('Жидкость');
  AddMeterValueRow(QuantityCategory, 'Количество жидкости', EditQuantity, ButtonSelectQuantity,
    ButtonSelectQuantityClick);
  EditQuantityMin := CreateLimitEdit(QuantityCategory, 'Мин значение', 6);
  EditQuantityMax := CreateLimitEdit(QuantityCategory, 'Макс значение', 7);
end;

{ Keeps the work-table actions above the catalog in a responsive two-column row. }
procedure TFrameWorkTableProperties.AddPumpActionsRow(AParent: TTreeViewItem);
var
  Item: TTreeViewItem;
  Actions: TGridPanelLayout;
begin
  Item := TTreeViewItem.Create(Self);
  Item.Parent := AParent;
  Item.Text := '';
  Item.Height := 40;
  Item.Stored := False;

  Actions := TGridPanelLayout.Create(Self);
  Actions.Parent := Item;
  Actions.Align := TAlignLayout.Client;
  Actions.Margins.Rect := TRectF.Create(10, 3, 10, 3);
  Actions.RowCollection.Clear;
  Actions.ColumnCollection.Clear;
  Actions.ColumnCollection.Add.Value := 50;
  Actions.ColumnCollection.Add.Value := 50;
  Actions.RowCollection.Add.Value := 100;
  Actions.Stored := False;

  ButtonPumpAdd := TButton.Create(Self);
  ButtonPumpAdd.Parent := Actions;
  ButtonPumpAdd.Align := TAlignLayout.Client;
  ButtonPumpAdd.Margins.Right := 4;
  ButtonPumpAdd.Text := 'Добавить';
  ButtonPumpAdd.OnClick := ButtonPumpAddClick;
  Actions.ControlCollection.AddControl(ButtonPumpAdd, 0, 0);

  ButtonPumpDelete := TButton.Create(Self);
  ButtonPumpDelete.Parent := Actions;
  ButtonPumpDelete.Align := TAlignLayout.Client;
  ButtonPumpDelete.Margins.Left := 4;
  ButtonPumpDelete.Text := 'Удалить';
  ButtonPumpDelete.OnClick := ButtonPumpDeleteClick;
  Actions.ControlCollection.AddControl(ButtonPumpDelete, 1, 0);
end;


procedure TFrameWorkTableProperties.AddScaleActionsRow(AParent: TTreeViewItem);
var
  Item: TTreeViewItem;
  Actions: TGridPanelLayout;
begin
  Item := TTreeViewItem.Create(Self);
  Item.Parent := AParent;
  Item.Text := '';
  Item.Height := 40;
  Item.Stored := False;

  Actions := TGridPanelLayout.Create(Self);
  Actions.Parent := Item;
  Actions.Align := TAlignLayout.Client;
  Actions.Margins.Rect := TRectF.Create(10, 3, 10, 3);
  Actions.RowCollection.Clear;
  Actions.ColumnCollection.Clear;
  Actions.ColumnCollection.Add.Value := 50;
  Actions.ColumnCollection.Add.Value := 50;
  Actions.RowCollection.Add.Value := 100;
  Actions.Stored := False;

  ButtonScaleAdd := TButton.Create(Self);
  ButtonScaleAdd.Parent := Actions;
  ButtonScaleAdd.Align := TAlignLayout.Client;
  ButtonScaleAdd.Margins.Right := 4;
  ButtonScaleAdd.Text := 'Добавить';
  ButtonScaleAdd.OnClick := ButtonScaleAddClick;
  Actions.ControlCollection.AddControl(ButtonScaleAdd, 0, 0);

  ButtonScaleDelete := TButton.Create(Self);
  ButtonScaleDelete.Parent := Actions;
  ButtonScaleDelete.Align := TAlignLayout.Client;
  ButtonScaleDelete.Margins.Left := 4;
  ButtonScaleDelete.Text := 'Удалить';
  ButtonScaleDelete.OnClick := ButtonScaleDeleteClick;
  Actions.ControlCollection.AddControl(ButtonScaleDelete, 1, 0);
end;
procedure TFrameWorkTableProperties.AddEditRow(AParent: TTreeViewItem; const ACaption: string; out AEdit: TEdit);
var
  Item: TTreeViewItem;
  RowGrid: TGridPanelLayout;
  CaptionLabel: TLabel;
begin
  Item := TTreeViewItem.Create(Self);
  Item.Parent := AParent;
  Item.Text := '';
  Item.Height := 36;
  Item.Stored := False;

  RowGrid := TGridPanelLayout.Create(Self);
  RowGrid.Parent := Item;
  RowGrid.Align := TAlignLayout.Client;
  RowGrid.RowCollection.Clear;
  RowGrid.ColumnCollection.Clear;
  RowGrid.ColumnCollection.Add.Value := 45;
  RowGrid.ColumnCollection.Add.Value := 55;
  RowGrid.RowCollection.Add.Value := 100;
  RowGrid.Stored := False;

  CaptionLabel := TLabel.Create(Self);
  CaptionLabel.Parent := RowGrid;
  CaptionLabel.Align := TAlignLayout.Client;
  CaptionLabel.Text := ACaption;
  CaptionLabel.TextSettings.VertAlign := TTextAlign.Center;
  CaptionLabel.HitTest := False;
  CaptionLabel.Margins.Rect := TRectF.Create(26, 0, 8, 0);
  RowGrid.ControlCollection.AddControl(CaptionLabel, 0, 0);

  AEdit := TEdit.Create(Self);
  AEdit.Parent := RowGrid;
  AEdit.Align := TAlignLayout.Client;
  AEdit.Margins.Rect := TRectF.Create(6, 3, 10, 3);
  AEdit.KillFocusByReturn := True;
  RowGrid.ControlCollection.AddControl(AEdit, 1, 0);
end;

procedure TFrameWorkTableProperties.AddLabelRow(AParent: TTreeViewItem; const ACaption: string; out ALabel: TLabel);
var
  Item: TTreeViewItem;
  RowGrid: TGridPanelLayout;
  CaptionLabel: TLabel;
begin
  Item := TTreeViewItem.Create(Self);
  Item.Parent := AParent;
  Item.Text := '';
  Item.Height := 32;
  Item.Stored := False;

  RowGrid := TGridPanelLayout.Create(Self);
  RowGrid.Parent := Item;
  RowGrid.Align := TAlignLayout.Client;
  RowGrid.RowCollection.Clear;
  RowGrid.ColumnCollection.Clear;
  RowGrid.ColumnCollection.Add.Value := 45;
  RowGrid.ColumnCollection.Add.Value := 55;
  RowGrid.RowCollection.Add.Value := 100;
  RowGrid.Stored := False;

  CaptionLabel := TLabel.Create(Self);
  CaptionLabel.Parent := RowGrid;
  CaptionLabel.Align := TAlignLayout.Client;
  CaptionLabel.Text := ACaption;
  CaptionLabel.TextSettings.VertAlign := TTextAlign.Center;
  CaptionLabel.HitTest := False;
  CaptionLabel.Margins.Rect := TRectF.Create(26, 0, 8, 0);
  RowGrid.ControlCollection.AddControl(CaptionLabel, 0, 0);

  ALabel := TLabel.Create(Self);
  ALabel.Parent := RowGrid;
  ALabel.Align := TAlignLayout.Client;
  ALabel.Margins.Rect := TRectF.Create(6, 0, 10, 0);
  ALabel.TextSettings.VertAlign := TTextAlign.Center;
  RowGrid.ControlCollection.AddControl(ALabel, 1, 0);
end;

procedure TFrameWorkTableProperties.AddWorkTableNameRow(
  AParent: TTreeViewItem; const ACaption: string; out AEdit: TEdit);
var
  Item: TTreeViewItem;
  RowGrid: TGridPanelLayout;
  CaptionLabel: TLabel;
  ValueLayout: TLayout;
begin
  Item := TTreeViewItem.Create(Self);
  Item.Parent := AParent;
  Item.Text := '';
  Item.Height := 36;
  Item.Stored := False;

  RowGrid := TGridPanelLayout.Create(Self);
  RowGrid.Parent := Item;
  RowGrid.Align := TAlignLayout.Client;
  RowGrid.RowCollection.Clear;
  RowGrid.ColumnCollection.Clear;
  RowGrid.ColumnCollection.Add.Value := 45;
  RowGrid.ColumnCollection.Add.Value := 55;
  RowGrid.RowCollection.Add.Value := 100;
  RowGrid.Stored := False;

  CaptionLabel := TLabel.Create(Self);
  CaptionLabel.Parent := RowGrid;
  CaptionLabel.Align := TAlignLayout.Client;
  CaptionLabel.Text := ACaption;
  CaptionLabel.TextSettings.VertAlign := TTextAlign.Center;
  CaptionLabel.HitTest := False;
  CaptionLabel.Margins.Rect := TRectF.Create(26, 0, 8, 0);
  RowGrid.ControlCollection.AddControl(CaptionLabel, 0, 0);

  ValueLayout := TLayout.Create(Self);
  ValueLayout.Parent := RowGrid;
  ValueLayout.Align := TAlignLayout.Client;
  ValueLayout.Margins.Rect := TRectF.Create(6, 3, 10, 3);
  ValueLayout.Stored := False;
  RowGrid.ControlCollection.AddControl(ValueLayout, 1, 0);

  ButtonDeleteWorkTable := TButton.Create(Self);
  ButtonDeleteWorkTable.Parent := ValueLayout;
  ButtonDeleteWorkTable.Align := TAlignLayout.Right;
  ButtonDeleteWorkTable.Width := 36;
  ButtonDeleteWorkTable.Margins.Left := 8;
  ButtonDeleteWorkTable.Text := '-';
  ButtonDeleteWorkTable.Hint := 'Удалить рабочий стол';
  ButtonDeleteWorkTable.ShowHint := True;
  ButtonDeleteWorkTable.OnClick := ButtonDeleteWorkTableClick;
  ButtonDeleteWorkTable.Enabled := False;

  AEdit := TEdit.Create(Self);
  AEdit.Parent := ValueLayout;
  AEdit.Align := TAlignLayout.Client;
  AEdit.KillFocusByReturn := True;
end;

{ Передаёт запрос удаления владельцу frame, не изменяя менеджер напрямую. }
procedure TFrameWorkTableProperties.ButtonDeleteWorkTableClick(Sender: TObject);
begin
  if Assigned(FOnDeleteWorkTable) then
    FOnDeleteWorkTable(Sender);
end;

procedure TFrameWorkTableProperties.UpdateDeleteButtonEnabled(
  const AEnabled: Boolean);
begin
  if ButtonDeleteWorkTable <> nil then
    ButtonDeleteWorkTable.Enabled := AEnabled and (FWorkTable <> nil);
end;

procedure TFrameWorkTableProperties.AddComboRow(AParent: TTreeViewItem; const ACaption: string; out ACombo: TComboBox);
var
  Item: TTreeViewItem;
  RowGrid: TGridPanelLayout;
  CaptionLabel: TLabel;
begin
  Item := TTreeViewItem.Create(Self);
  Item.Parent := AParent;
  Item.Text := '';
  Item.Height := 36;
  Item.Stored := False;

  RowGrid := TGridPanelLayout.Create(Self);
  RowGrid.Parent := Item;
  RowGrid.Align := TAlignLayout.Client;
  RowGrid.RowCollection.Clear;
  RowGrid.ColumnCollection.Clear;
  RowGrid.ColumnCollection.Add.Value := 45;
  RowGrid.ColumnCollection.Add.Value := 55;
  RowGrid.RowCollection.Add.Value := 100;
  RowGrid.Stored := False;

  CaptionLabel := TLabel.Create(Self);
  CaptionLabel.Parent := RowGrid;
  CaptionLabel.Align := TAlignLayout.Client;
  CaptionLabel.Text := ACaption;
  CaptionLabel.TextSettings.VertAlign := TTextAlign.Center;
  CaptionLabel.HitTest := False;
  CaptionLabel.Margins.Rect := TRectF.Create(26, 0, 8, 0);
  RowGrid.ControlCollection.AddControl(CaptionLabel, 0, 0);

  ACombo := TComboBox.Create(Self);
  ACombo.Parent := RowGrid;
  ACombo.Align := TAlignLayout.Client;
  ACombo.Margins.Rect := TRectF.Create(6, 3, 10, 3);
  RowGrid.ControlCollection.AddControl(ACombo, 1, 0);
end;

{ Creates a combo row with one adjacent action button. }
procedure TFrameWorkTableProperties.AddComboButtonRow(AParent: TTreeViewItem;
  const ACaption: string; out ACombo: TComboBox; out AButton: TButton;
  AOnClick: TNotifyEvent);
var
  Item: TTreeViewItem;
  RowGrid: TGridPanelLayout;
  CaptionLabel: TLabel;
  ValueLayout: TLayout;
begin
  Item := TTreeViewItem.Create(Self);
  Item.Parent := AParent;
  Item.Text := '';
  Item.Height := 36;
  Item.Stored := False;

  RowGrid := TGridPanelLayout.Create(Self);
  RowGrid.Parent := Item;
  RowGrid.Align := TAlignLayout.Client;
  RowGrid.RowCollection.Clear;
  RowGrid.ColumnCollection.Clear;
  RowGrid.ColumnCollection.Add.Value := 45;
  RowGrid.ColumnCollection.Add.Value := 55;
  RowGrid.RowCollection.Add.Value := 100;
  RowGrid.Stored := False;

  CaptionLabel := TLabel.Create(Self);
  CaptionLabel.Parent := RowGrid;
  CaptionLabel.Align := TAlignLayout.Client;
  CaptionLabel.Text := ACaption;
  CaptionLabel.TextSettings.VertAlign := TTextAlign.Center;
  CaptionLabel.HitTest := False;
  CaptionLabel.Margins.Rect := TRectF.Create(26, 0, 8, 0);
  RowGrid.ControlCollection.AddControl(CaptionLabel, 0, 0);

  ValueLayout := TLayout.Create(Self);
  ValueLayout.Parent := RowGrid;
  ValueLayout.Align := TAlignLayout.Client;
  ValueLayout.Margins.Rect := TRectF.Create(6, 3, 10, 3);
  ValueLayout.Stored := False;
  RowGrid.ControlCollection.AddControl(ValueLayout, 1, 0);

  AButton := TButton.Create(Self);
  AButton.Parent := ValueLayout;
  AButton.Align := TAlignLayout.Right;
  AButton.Width := 36;
  AButton.Margins.Left := 8;
  AButton.Text := '-';
  AButton.OnClick := AOnClick;

  ACombo := TComboBox.Create(Self);
  ACombo.Parent := ValueLayout;
  ACombo.Align := TAlignLayout.Client;
end;


procedure TFrameWorkTableProperties.AddDetectedCameraRow(
  AParent: TTreeViewItem);
var
  Item: TTreeViewItem;
  RowGrid: TGridPanelLayout;
  CaptionLabel: TLabel;
  ValueLayout: TLayout;
begin
  Item := TTreeViewItem.Create(Self);
  Item.Parent := AParent;
  Item.Text := '';
  Item.Height := 36;
  Item.Stored := False;

  RowGrid := TGridPanelLayout.Create(Self);
  RowGrid.Parent := Item;
  RowGrid.Align := TAlignLayout.Client;
  RowGrid.RowCollection.Clear;
  RowGrid.ColumnCollection.Clear;
  RowGrid.ColumnCollection.Add.Value := 45;
  RowGrid.ColumnCollection.Add.Value := 55;
  RowGrid.RowCollection.Add.Value := 100;
  RowGrid.Stored := False;

  CaptionLabel := TLabel.Create(Self);
  CaptionLabel.Parent := RowGrid;
  CaptionLabel.Align := TAlignLayout.Client;
  CaptionLabel.Text := 'Обнаруженные камеры';
  CaptionLabel.TextSettings.VertAlign := TTextAlign.Center;
  CaptionLabel.HitTest := False;
  CaptionLabel.Margins.Rect := TRectF.Create(26, 0, 8, 0);
  RowGrid.ControlCollection.AddControl(CaptionLabel, 0, 0);

  ValueLayout := TLayout.Create(Self);
  ValueLayout.Parent := RowGrid;
  ValueLayout.Align := TAlignLayout.Client;
  ValueLayout.Margins.Rect := TRectF.Create(6, 3, 10, 3);
  ValueLayout.Stored := False;
  RowGrid.ControlCollection.AddControl(ValueLayout, 1, 0);

  ButtonCameraRefresh := TButton.Create(Self);
  ButtonCameraRefresh.Parent := ValueLayout;
  ButtonCameraRefresh.Align := TAlignLayout.Right;
  ButtonCameraRefresh.Width := 54;
  ButtonCameraRefresh.Margins.Left := 8;
  ButtonCameraRefresh.Text := 'Обн.';
  ButtonCameraRefresh.Hint :=
    'Обновить список физически подключенных камер';
  ButtonCameraRefresh.ShowHint := True;
  ButtonCameraRefresh.OnClick := ButtonCameraRefreshClick;

  ButtonCameraAdd := TButton.Create(Self);
  ButtonCameraAdd.Parent := ValueLayout;
  ButtonCameraAdd.Align := TAlignLayout.Right;
  ButtonCameraAdd.Width := 92;
  ButtonCameraAdd.Margins.Left := 4;
  ButtonCameraAdd.Text := 'Добавить';
  ButtonCameraAdd.Hint :=
    'Добавить обнаруженную камеру на рабочий стол';
  ButtonCameraAdd.ShowHint := True;
  ButtonCameraAdd.OnClick := ButtonCameraAddClick;

  ComboDetectedCamera := TComboBox.Create(Self);
  ComboDetectedCamera.Parent := ValueLayout;
  ComboDetectedCamera.Align := TAlignLayout.Client;
end;

procedure TFrameWorkTableProperties.AddButtonRow(
  AParent: TTreeViewItem; const ACaption: string; out AButton: TButton;
  AOnClick: TNotifyEvent);
var
  Item: TTreeViewItem;
  RowGrid: TGridPanelLayout;
  CaptionLabel: TLabel;
begin
  Item := TTreeViewItem.Create(Self);
  Item.Parent := AParent;
  Item.Text := '';
  Item.Height := 36;
  Item.Stored := False;

  RowGrid := TGridPanelLayout.Create(Self);
  RowGrid.Parent := Item;
  RowGrid.Align := TAlignLayout.Client;
  RowGrid.RowCollection.Clear;
  RowGrid.ColumnCollection.Clear;
  RowGrid.ColumnCollection.Add.Value := 45;
  RowGrid.ColumnCollection.Add.Value := 55;
  RowGrid.RowCollection.Add.Value := 100;
  RowGrid.Stored := False;

  CaptionLabel := TLabel.Create(Self);
  CaptionLabel.Parent := RowGrid;
  CaptionLabel.Align := TAlignLayout.Client;
  CaptionLabel.Text := ACaption;
  CaptionLabel.TextSettings.VertAlign := TTextAlign.Center;
  CaptionLabel.HitTest := False;
  CaptionLabel.Margins.Rect := TRectF.Create(26, 0, 8, 0);
  RowGrid.ControlCollection.AddControl(CaptionLabel, 0, 0);

  AButton := TButton.Create(Self);
  AButton.Parent := RowGrid;
  AButton.Align := TAlignLayout.Client;
  AButton.Margins.Rect := TRectF.Create(6, 3, 10, 3);
  AButton.OnClick := AOnClick;
  RowGrid.ControlCollection.AddControl(AButton, 1, 0);
end;


procedure TFrameWorkTableProperties.AddInstrumentRow(AParent: TTreeViewItem; const ACaption: string;
  out AEdit: TEdit; out AAddButton, ADeleteButton: TButton; AOnAddClick, AOnDeleteClick: TNotifyEvent);
var
  Item: TTreeViewItem;
  RowGrid: TGridPanelLayout;
  CaptionLabel: TLabel;
  ValueLayout: TLayout;
begin
  Item := TTreeViewItem.Create(Self);
  Item.Parent := AParent;
  Item.Text := '';
  Item.Height := 36;
  Item.Stored := False;

  RowGrid := TGridPanelLayout.Create(Self);
  RowGrid.Parent := Item;
  RowGrid.Align := TAlignLayout.Client;
  RowGrid.RowCollection.Clear;
  RowGrid.ColumnCollection.Clear;
  RowGrid.ColumnCollection.Add.Value := 45;
  RowGrid.ColumnCollection.Add.Value := 55;
  RowGrid.RowCollection.Add.Value := 100;
  RowGrid.Stored := False;

  CaptionLabel := TLabel.Create(Self);
  CaptionLabel.Parent := RowGrid;
  CaptionLabel.Align := TAlignLayout.Client;
  CaptionLabel.Text := ACaption;
  CaptionLabel.TextSettings.VertAlign := TTextAlign.Center;
  CaptionLabel.HitTest := False;
  CaptionLabel.Margins.Rect := TRectF.Create(26, 0, 8, 0);
  RowGrid.ControlCollection.AddControl(CaptionLabel, 0, 0);

  ValueLayout := TLayout.Create(Self);
  ValueLayout.Parent := RowGrid;
  ValueLayout.Align := TAlignLayout.Client;
  ValueLayout.Margins.Rect := TRectF.Create(6, 3, 10, 3);
  ValueLayout.Stored := False;
  RowGrid.ControlCollection.AddControl(ValueLayout, 1, 0);

  AAddButton := TButton.Create(Self);
  AAddButton.Parent := ValueLayout;
  AAddButton.Align := TAlignLayout.Right;
  AAddButton.Width := 36;
  AAddButton.Margins.Left := 8;
  AAddButton.Text := '+';
  AAddButton.OnClick := AOnAddClick;

  ADeleteButton := nil;
  if Assigned(AOnDeleteClick) then
  begin
    ADeleteButton := TButton.Create(Self);
    ADeleteButton.Parent := ValueLayout;
    ADeleteButton.Align := TAlignLayout.Right;
    ADeleteButton.Width := 36;
    ADeleteButton.Margins.Left := 8;
    ADeleteButton.Text := '-';
    ADeleteButton.OnClick := AOnDeleteClick;
  end;

  AEdit := TEdit.Create(Self);
  AEdit.Parent := ValueLayout;
  AEdit.Align := TAlignLayout.Client;
  AEdit.KillFocusByReturn := True;
end;

procedure TFrameWorkTableProperties.AddMeterValueRow(AParent: TTreeViewItem; const ACaption: string; out AEdit: TEdit;
  out AButton: TButton; AOnClick: TNotifyEvent);
var
  Item: TTreeViewItem;
  RowGrid: TGridPanelLayout;
  CaptionLabel: TLabel;
  ValueLayout: TLayout;
begin
  Item := TTreeViewItem.Create(Self);
  Item.Parent := AParent;
  Item.Text := '';
  Item.Height := 36;
  Item.Stored := False;

  RowGrid := TGridPanelLayout.Create(Self);
  RowGrid.Parent := Item;
  RowGrid.Align := TAlignLayout.Client;
  RowGrid.RowCollection.Clear;
  RowGrid.ColumnCollection.Clear;
  RowGrid.ColumnCollection.Add.Value := 45;
  RowGrid.ColumnCollection.Add.Value := 55;
  RowGrid.RowCollection.Add.Value := 100;
  RowGrid.Stored := False;

  CaptionLabel := TLabel.Create(Self);
  CaptionLabel.Parent := RowGrid;
  CaptionLabel.Align := TAlignLayout.Client;
  CaptionLabel.Text := ACaption;
  CaptionLabel.TextSettings.VertAlign := TTextAlign.Center;
  CaptionLabel.HitTest := False;
  CaptionLabel.Margins.Rect := TRectF.Create(26, 0, 8, 0);
  RowGrid.ControlCollection.AddControl(CaptionLabel, 0, 0);

  ValueLayout := TLayout.Create(Self);
  ValueLayout.Parent := RowGrid;
  ValueLayout.Align := TAlignLayout.Client;
  ValueLayout.Margins.Rect := TRectF.Create(6, 3, 10, 3);
  ValueLayout.Stored := False;
  RowGrid.ControlCollection.AddControl(ValueLayout, 1, 0);

  AButton := TButton.Create(Self);
  AButton.Parent := ValueLayout;
  AButton.Align := TAlignLayout.Right;
  AButton.Width := 36;
  AButton.Margins.Left := 8;
  AButton.Text := '...';
  AButton.OnClick := AOnClick;

  AEdit := TEdit.Create(Self);
  AEdit.Parent := ValueLayout;
  AEdit.Align := TAlignLayout.Client;
  AEdit.ReadOnly := True;
end;

function TFrameWorkTableProperties.AddCategory(const ACaption: string): TTreeViewItem;
begin
  Result := TTreeViewItem.Create(Self);
  Result.Parent := TreeProperties;
  Result.Text := ACaption;
  Result.StyledSettings := [];
  Result.TextSettings.Font.Style := [TFontStyle.fsBold];
  Result.TextSettings.FontColor := $FF2C2C2C;
  Result.IsExpanded := True;
  Result.Height := 30;
  Result.Stored := False;
end;

function TFrameWorkTableProperties.CreateLimitEdit(AParent: TTreeViewItem; const ACaption: string;
  const ATag: Integer): TEdit;
var
  Item: TTreeViewItem;
  RowGrid: TGridPanelLayout;
  CaptionLabel: TLabel;
begin
  Item := TTreeViewItem.Create(Self);
  Item.Parent := AParent;
  Item.Text := '';
  Item.Height := 36;
  Item.Stored := False;

  RowGrid := TGridPanelLayout.Create(Self);
  RowGrid.Parent := Item;
  RowGrid.Align := TAlignLayout.Client;
  RowGrid.RowCollection.Clear;
  RowGrid.ColumnCollection.Clear;
  RowGrid.ColumnCollection.Add.Value := 45;
  RowGrid.ColumnCollection.Add.Value := 55;
  RowGrid.RowCollection.Add.Value := 100;
  RowGrid.Stored := False;

  CaptionLabel := TLabel.Create(Self);
  CaptionLabel.Parent := RowGrid;
  CaptionLabel.Align := TAlignLayout.Client;
  CaptionLabel.Text := ACaption;
  CaptionLabel.TextSettings.VertAlign := TTextAlign.Center;
  CaptionLabel.HitTest := False;
  CaptionLabel.Margins.Rect := TRectF.Create(26, 0, 8, 0);
  RowGrid.ControlCollection.AddControl(CaptionLabel, 0, 0);

  Result := TEdit.Create(Self);
  Result.Parent := RowGrid;
  Result.Align := TAlignLayout.Client;
  Result.Margins.Rect := TRectF.Create(6, 3, 10, 3);
  Result.KillFocusByReturn := True;
  Result.Tag := ATag;
  Result.OnExit := HandleLimitExit;
  RowGrid.ControlCollection.AddControl(Result, 1, 0);
end;

function TFrameWorkTableProperties.MeterValueToText(AMeterValue: TMeterValue): string;
begin
  if AMeterValue = nil then
    Exit('');

  Result := AMeterValue.Hash;
end;

function TFrameWorkTableProperties.WorkTableStateToCaption(AState: EStateWorkTable): string;
begin
  case AState of
    swtSTANDBY: Result := 'Ожидание';
    swtCONNECTED: Result := 'Подключен';
    swtSTARTMONITOR: Result := 'Запуск мониторинга';
    swtSTARTMONITORWAIT: Result := 'Ожидание запуска мониторинга';
    swtMONITOR: Result := 'Мониторинг';
    swtSTOPMONITOR: Result := 'Остановка мониторинга';
    swtCONFIGED: Result := 'Настроен';
    swtSTARTTEST: Result := 'Запуск измерения';
    swtSTARTWAIT: Result := 'Ожидание запуска';
    swtEXECUTE: Result := 'Выполнение';
    swtSTOPTEST: Result := 'Остановка измерения';
    swtSTOPWAIT: Result := 'Ожидание остановки';
    swtCOMPLETE: Result := 'Завершен';
    swtFINALREAD: Result := 'Финальное чтение';
    swtFAILURE: Result := 'Ошибка';
    swtSaveConfirmation: Result := 'Ожидание подтверждения сохранения';
  else
    Result := 'Не задано';
  end;
end;


function TFrameWorkTableProperties.ParameterByKind(const AKind: Integer): TParameter;
begin
  Result := nil;
  if FWorkTable = nil then
    Exit;

  case AKind of
    0: Result := FWorkTable.FluidPress;
    1: Result := FWorkTable.FluidTemp;
    2: Result := FWorkTable.FlowRate;
  end;
end;

function TFrameWorkTableProperties.MeterValueByKind(const AKind: Integer): TMeterValue;
begin
  Result := nil;
  if FWorkTable = nil then
    Exit;

  case AKind of
    0: Result := FWorkTable.ValuePressure;
    1: Result := FWorkTable.ValueTemperture;
    2: Result := FWorkTable.ValueFlowRate;
    3: Result := FWorkTable.ValueQuantity;
  end;
end;

function TFrameWorkTableProperties.CanEditWorkTable: Boolean;
begin
  Result := FWorkTable <> nil;
end;

procedure TFrameWorkTableProperties.LoadFromWorkTable(AWorkTable: TWorkTable);
begin
  ButtonPumpAdd.Tag := 0;
  FWorkTable := AWorkTable;
  RefreshValues;
  if FWorkTable <> nil then
    LoadSyncSetupToUI(FWorkTable.SyncSetup)
  else
    LoadSyncSetupToUI(nil);
  ApplyEditState;
end;

function TFrameWorkTableProperties.SelectedDetectedCameraObject: TObject;
begin
  Result := nil;
  if (ComboDetectedCamera.ItemIndex >= 0) and
     (ComboDetectedCamera.ItemIndex < ComboDetectedCamera.Items.Count) then
    Result := ComboDetectedCamera.Items.Objects[
      ComboDetectedCamera.ItemIndex];
end;

procedure TFrameWorkTableProperties.RefreshCameraControls;
var
  Camera: TCamera;
  Device: TCameraDeviceInfo;
  PreviousDetected: TObject;
  PreviousAssigned: TCamera;
  PreviousLoading: Boolean;
  I: Integer;
begin
  PreviousDetected := SelectedDetectedCameraObject;
  PreviousAssigned := nil;
  if (ComboWorkTableCameras.ItemIndex >= 0) and
     (ComboWorkTableCameras.Items.Objects[
       ComboWorkTableCameras.ItemIndex] is TCamera) then
    PreviousAssigned := TCamera(
      ComboWorkTableCameras.Items.Objects[
        ComboWorkTableCameras.ItemIndex]);

  PreviousLoading := FLoading;
  FLoading := True;
  try
    ComboDetectedCamera.Items.BeginUpdate;
    ComboWorkTableCameras.Items.BeginUpdate;
    try
      ComboDetectedCamera.Items.Clear;
      ComboWorkTableCameras.Items.Clear;
      if CameraManager <> nil then
      begin
        for Device in CameraManager.DetectedDevices do
          if Device <> nil then
            ComboDetectedCamera.Items.AddObject(Device.FriendlyName, Device);
        { Recorder channels are already camera catalog objects. Expose them
          beside physical devices so they can be attached to the worktable. }
        for Camera in CameraManager.Cameras do
          if (Camera <> nil) and (Camera.Recorder <> nil) then
            ComboDetectedCamera.Items.AddObject(Camera.Caption, Camera);
      end;
      if FWorkTable <> nil then
        for Camera in FWorkTable.Cameras do
          if Camera <> nil then
            ComboWorkTableCameras.Items.AddObject(Camera.Caption, Camera);
    finally
      ComboWorkTableCameras.Items.EndUpdate;
      ComboDetectedCamera.Items.EndUpdate;
    end;

    ComboDetectedCamera.ItemIndex := -1;
    for I := 0 to ComboDetectedCamera.Items.Count - 1 do
      if ComboDetectedCamera.Items.Objects[I] = PreviousDetected then
      begin
        ComboDetectedCamera.ItemIndex := I;
        Break;
      end;
    if (ComboDetectedCamera.ItemIndex < 0) and
       (ComboDetectedCamera.Items.Count > 0) then
      ComboDetectedCamera.ItemIndex := 0;

    ComboWorkTableCameras.ItemIndex := -1;
    for I := 0 to ComboWorkTableCameras.Items.Count - 1 do
      if ComboWorkTableCameras.Items.Objects[I] = PreviousAssigned then
      begin
        ComboWorkTableCameras.ItemIndex := I;
        Break;
      end;
    if (ComboWorkTableCameras.ItemIndex < 0) and
       (ComboWorkTableCameras.Items.Count > 0) then
      ComboWorkTableCameras.ItemIndex := 0;

    if FWorkTable = nil then
      LabelCameraState.Text := 'Рабочий стол не выбран'
    else if FWorkTable.Cameras.Count = 0 then
      LabelCameraState.Text := 'Камеры не добавлены'
    else
      LabelCameraState.Text := Format('Камер рабочего стола: %d',
        [FWorkTable.Cameras.Count]);
  finally
    FLoading := PreviousLoading;
  end;
  ApplyEditState;
end;

procedure TFrameWorkTableProperties.ButtonCameraRefreshClick(
  Sender: TObject);
begin
  if CameraManager = nil then
    Exit;
  CameraManager.RefreshDevices;
  RefreshCameraControls;
end;

procedure TFrameWorkTableProperties.ButtonCameraAddClick(Sender: TObject);
var
  SelectedObject: TObject;
  Device: TCameraDeviceInfo;
  Camera: TCamera;
begin
  if FLoading or (FWorkTable = nil) or (CameraManager = nil) then
    Exit;
  SelectedObject := SelectedDetectedCameraObject;
  if SelectedObject is TCamera then
    Camera := TCamera(SelectedObject)
  else if SelectedObject is TCameraDeviceInfo then
  begin
    Device := TCameraDeviceInfo(SelectedObject);
    Camera := CameraManager.AddRecognizedCamera(Device.DevicePath);
  end
  else
    Exit;

  if FWorkTable.AddCamera(Camera) then
  begin
    CameraManager.SaveToStorage;
    if WorkTableManager <> nil then
      WorkTableManager.Save;
  end;
  RefreshCameraControls;
end;

procedure TFrameWorkTableProperties.ButtonCameraSettingsClick(
  Sender: TObject);
begin
  if FLoading or (FWorkTable = nil) or (CameraManager = nil) then
    Exit;
  if TFormCameraSettings.Execute(Self, FWorkTable) then
    RefreshCameraControls;
end;

procedure TFrameWorkTableProperties.ButtonCameraRemoveClick(
  Sender: TObject);
var
  Camera: TCamera;
begin
  if FLoading or (FWorkTable = nil) or
     (ComboWorkTableCameras.ItemIndex < 0) then
    Exit;
  Camera := TCamera(
    ComboWorkTableCameras.Items.Objects[
      ComboWorkTableCameras.ItemIndex]);
  if FWorkTable.RemoveCamera(Camera) then
  begin
    RefreshCameraControls;
    if WorkTableManager <> nil then
      WorkTableManager.Save;
  end;
end;

procedure TFrameWorkTableProperties.FillChannelCombo;
var
  I: Integer;
  Channel: TChannel;
  ChannelName: string;
begin
  ComboVerticalChannel.Items.Clear;
  if FWorkTable = nil then
  begin
    ComboVerticalChannel.ItemIndex := -1;
    Exit;
  end;

  for I := 0 to FWorkTable.DeviceChannels.Count - 1 do
  begin
    Channel := FWorkTable.DeviceChannels[I];
    if Channel = nil then
      Continue;
    ChannelName := Trim(Channel.Name);
    if ChannelName = '' then
      ChannelName := Trim(Channel.Text);
    if ChannelName = '' then
      ChannelName := TWorkTable.BuildDeviceChannelServiceName(I + 1);
    ComboVerticalChannel.Items.Add(ChannelName);
  end;

  if ComboVerticalChannel.Items.Count > 0 then
    ComboVerticalChannel.ItemIndex := 0
  else
    ComboVerticalChannel.ItemIndex := -1;
end;

procedure TFrameWorkTableProperties.RefreshValues;
begin
  FLoading := True;
  try
    if FWorkTable = nil then
    begin
      EditWorkTableText.Text := '';
      EditWorkTableName.Text := '';
      LabelWorkTableUUID.Text := '';
      LabelWorkTableState.Text := '';
      RefreshCameraControls;
      FillChannelCombo;
      EditPressure.Text := '';
      EditTemperture.Text := '';
      EditFlowRate.Text := '';
      EditQuantity.Text := '';
      EditPressureMin.Text := '';
      EditPressureMax.Text := '';
      EditTempertureMin.Text := '';
      EditTempertureMax.Text := '';
      EditFlowRateMin.Text := '';
      EditFlowRateMax.Text := '';
      EditQuantityMin.Text := '';
      EditQuantityMax.Text := '';
      RefreshInstrumentEdits;
      Exit;
    end;

    EditWorkTableText.Text := FWorkTable.Text;
    EditWorkTableName.Text := FWorkTable.Name;
    LabelWorkTableUUID.Text := FWorkTable.UUID;
    LabelWorkTableState.Text := WorkTableStateToCaption(FWorkTable.State);
    RefreshCameraControls;
    FillChannelCombo;
    RefreshInstrumentEdits;
    EditPressure.Text := MeterValueToText(FWorkTable.ValuePressure);
    EditTemperture.Text := MeterValueToText(FWorkTable.ValueTemperture);
    EditFlowRate.Text := MeterValueToText(FWorkTable.ValueFlowRate);
    EditQuantity.Text := MeterValueToText(FWorkTable.ValueQuantity);

    if FWorkTable.FluidPress <> nil then
    begin
      EditPressureMin.Text := FWorkTable.ValuePressure.GetStrNum(FWorkTable.FluidPress.Min);
      EditPressureMax.Text := FWorkTable.ValuePressure.GetStrNum(FWorkTable.FluidPress.Max);
    end;
    if FWorkTable.FluidTemp <> nil then
    begin
      EditTempertureMin.Text := FWorkTable.ValueTemperture.GetStrNum(FWorkTable.FluidTemp.Min);
      EditTempertureMax.Text := FWorkTable.ValueTemperture.GetStrNum(FWorkTable.FluidTemp.Max);
    end;
    if FWorkTable.FlowRate <> nil then
    begin
      EditFlowRateMin.Text := FWorkTable.ValueFlowRate.GetStrNum(FWorkTable.FlowRate.Min);
      EditFlowRateMax.Text := FWorkTable.ValueFlowRate.GetStrNum(FWorkTable.FlowRate.Max);
    end;
    if FWorkTable.TableFlow <> nil then
    begin
      EditQuantityMin.Text := FWorkTable.ValueQuantity.GetStrNum(FWorkTable.TableFlow.QuantityMin);
      EditQuantityMax.Text := FWorkTable.ValueQuantity.GetStrNum(FWorkTable.TableFlow.QuantityMax);
    end;
  finally
    FLoading := False;
  end;
end;


procedure TFrameWorkTableProperties.LoadSyncSetupToUI(ASetup: TSyncSetup);

  procedure SetComboIndex(ACombo: TComboBox; AIndex: Integer);
  begin
    if ACombo = nil then
      Exit;
    if (AIndex >= -1) and (AIndex < ACombo.Items.Count) then
      ACombo.ItemIndex := AIndex;
  end;

  function EdgeToIndex(AEdge: ESyncEdge): Integer;
  begin
    case AEdge of
      seFalling: Result := 1;
    else
      Result := 0;
    end;
  end;

  function SourceToIndex(ASource: ESyncInSource): Integer;
  begin
    case ASource of
      sisExternalCh0: Result := 1;
      sisImpChannel: Result := 2;
      sisInternal: Result := 3;
    else
      Result := 0;
    end;
  end;

begin
  FLoading := True;
  try
    if ASetup = nil then
    begin
      SetComboIndex(ComboVerticalSync, 0);
      SetComboIndex(ComboVerticalStart, 0);
      SetComboIndex(ComboVerticalStop, 1);
      SetComboIndex(ComboVerticalChannel, -1);
      SetComboIndex(ComboOutputSync1, 0);
      SetComboIndex(ComboOutputStart1, 0);
      SetComboIndex(ComboOutputStop1, 1);
      SetComboIndex(ComboOutputMode1, Ord(somUpDownInverse));
      SetComboIndex(ComboOutputSync2, 0);
      SetComboIndex(ComboOutputStart2, 0);
      SetComboIndex(ComboOutputStop2, 1);
      SetComboIndex(ComboOutputMode2, Ord(somUpDownInverse));
      SetComboIndex(ComboInternalSyncChannel, 0);
      SetComboIndex(ComboMeasurementStart, 0);
      SetComboIndex(ComboMeasurementStop, 2);
      Exit;
    end;

    SetComboIndex(ComboVerticalSync, SourceToIndex(ASetup.Input.Source));
    SetComboIndex(ComboVerticalStart, EdgeToIndex(ASetup.Input.StartEdge));
    SetComboIndex(ComboVerticalStop, EdgeToIndex(ASetup.Input.StopEdge));
    SetComboIndex(ComboVerticalChannel, ASetup.Input.StartChannel - 1);
    case ASetup.Input.StartMode of
      ssmStartOnSignal: SetComboIndex(ComboMeasurementStart, 1);
      ssmStartCommandThenSignal: SetComboIndex(ComboMeasurementStart, 2);
    else
      SetComboIndex(ComboMeasurementStart, 0);
    end;

    case ASetup.Input.StopMode of
      ssmStopOnSignal: SetComboIndex(ComboMeasurementStop, 1);
      ssmStopOnLimit: SetComboIndex(ComboMeasurementStop, 2);
      ssmStopLimitThenSignal: SetComboIndex(ComboMeasurementStop, 3);
    else
      SetComboIndex(ComboMeasurementStop, 0);
    end;

    SetComboIndex(ComboOutputSync1, Ord(ASetup.Output1.Enabled));
    SetComboIndex(ComboOutputStart1, EdgeToIndex(ASetup.Output1.StartEdge));
    SetComboIndex(ComboOutputStop1, EdgeToIndex(ASetup.Output1.StopEdge));
    SetComboIndex(ComboOutputMode1, Ord(ASetup.Output1.OutMode));

    SetComboIndex(ComboOutputSync2, Ord(ASetup.Output2.Enabled));
    SetComboIndex(ComboOutputStart2, EdgeToIndex(ASetup.Output2.StartEdge));
    SetComboIndex(ComboOutputStop2, EdgeToIndex(ASetup.Output2.StopEdge));
    SetComboIndex(ComboOutputMode2, Ord(ASetup.Output2.OutMode));

    SetComboIndex(ComboInternalSyncChannel, Ord(ASetup.InternalSyncEnabled));
  finally
    FLoading := False;
  end;
  UpdateSyncControlsState;
end;

procedure TFrameWorkTableProperties.SaveUISyncSetup(ASetup: TSyncSetup);

  function ComboIndex(ACombo: TComboBox; ADefault: Integer): Integer;
  begin
    Result := ADefault;
    if (ACombo <> nil) and (ACombo.ItemIndex >= 0) then
      Result := ACombo.ItemIndex;
  end;

  function IndexToEdge(AIndex: Integer): ESyncEdge;
  begin
    if AIndex = 1 then
      Result := seFalling
    else
      Result := seRising;
  end;

  function IndexToSource(AIndex: Integer): ESyncInSource;
  begin
    case AIndex of
      1: Result := sisExternalCh0;
      2: Result := sisImpChannel;
      3: Result := sisInternal;
    else
      Result := sisNone;
    end;
  end;

  procedure ApplyOutput(AOutput: TSyncOutputSetup; AEnabledCombo, AStartCombo,
    AStopCombo, AModeCombo: TComboBox);
  begin
    { The UI writes only user-controlled primary properties. OutType is derived
      inside TSyncOutputSetup and is intentionally not calculated here. }
    AOutput.Enabled := ComboIndex(AEnabledCombo, 0) = 1;
    AOutput.StartEdge := IndexToEdge(ComboIndex(AStartCombo, 0));
    AOutput.StopEdge := IndexToEdge(ComboIndex(AStopCombo, 1));
    AOutput.OutMode := ESyncOutMode(ComboIndex(AModeCombo,
      Ord(somUpDownInverse)));
  end;

var
  ChannelIndex: Integer;
begin
  if ASetup = nil then
    Exit;

  ASetup.Input.Source := IndexToSource(ComboIndex(ComboVerticalSync, 0));
  ASetup.Input.StartEdge := IndexToEdge(ComboIndex(ComboVerticalStart, 0));
  ASetup.Input.StopEdge := IndexToEdge(ComboIndex(ComboVerticalStop, 1));
  ChannelIndex := ComboIndex(ComboVerticalChannel, 0) + 1;
  if ChannelIndex < 1 then
    ChannelIndex := 1;
  ASetup.Input.StartChannel := ChannelIndex;
  ASetup.Input.StopChannel := ChannelIndex;
  case ComboIndex(ComboMeasurementStart, 0) of
    1: ASetup.Input.StartMode := ssmStartOnSignal;
    2: ASetup.Input.StartMode := ssmStartCommandThenSignal;
  else
    ASetup.Input.StartMode := ssmStartOnCommand;
  end;

  case ComboIndex(ComboMeasurementStop, 2) of
    1: ASetup.Input.StopMode := ssmStopOnSignal;
    2: ASetup.Input.StopMode := ssmStopOnLimit;
    3: ASetup.Input.StopMode := ssmStopLimitThenSignal;
  else
    ASetup.Input.StopMode := ssmStopOnCommand;
  end;

  ApplyOutput(ASetup.Output1, ComboOutputSync1, ComboOutputStart1,
    ComboOutputStop1, ComboOutputMode1);
  ApplyOutput(ASetup.Output2, ComboOutputSync2, ComboOutputStart2,
    ComboOutputStop2, ComboOutputMode2);
  ASetup.InternalSyncEnabled := ComboIndex(ComboInternalSyncChannel, 0) = 1;
end;

procedure TFrameWorkTableProperties.UpdateSyncControlsState;
var
  CanEdit: Boolean;
  Source: ESyncInSource;

  function ComboIndex(ACombo: TComboBox; ADefault: Integer): Integer;
  begin
    Result := ADefault;
    if (ACombo <> nil) and (ACombo.ItemIndex >= 0) then
      Result := ACombo.ItemIndex;
  end;

begin
  CanEdit := CanEditWorkTable;
  Source := sisNone;
  case ComboIndex(ComboVerticalSync, 0) of
    1: Source := sisExternalCh0;
    2: Source := sisImpChannel;
    3: Source := sisInternal;
  end;

  ComboVerticalSync.Enabled := CanEdit;
  ComboVerticalStart.Enabled := CanEdit and (Source in [sisExternalCh0, sisInternal]);
  ComboVerticalStop.Enabled := CanEdit and (Source in [sisExternalCh0, sisInternal]);
  ComboVerticalChannel.Enabled := CanEdit and (Source = sisImpChannel);

  ComboOutputSync1.Enabled := CanEdit;
  ComboOutputStart1.Enabled := CanEdit and (ComboOutputSync1.ItemIndex = 1);
  ComboOutputStop1.Enabled := CanEdit and (ComboOutputSync1.ItemIndex = 1);
  ComboOutputMode1.Enabled := CanEdit and (ComboOutputSync1.ItemIndex = 1);
  ComboOutputSync2.Enabled := CanEdit;
  ComboOutputStart2.Enabled := CanEdit and (ComboOutputSync2.ItemIndex = 1);
  ComboOutputStop2.Enabled := CanEdit and (ComboOutputSync2.ItemIndex = 1);
  ComboOutputMode2.Enabled := CanEdit and (ComboOutputSync2.ItemIndex = 1);
  ComboInternalSyncChannel.Enabled := CanEdit;
  ComboMeasurementStart.Enabled := CanEdit;
  ComboMeasurementStop.Enabled := CanEdit;
end;

procedure TFrameWorkTableProperties.ApplyEditState;
var
  CanEdit: Boolean;
  ActivePump, CatalogPump: TPump;
  ActiveScale, CatalogScale: TWeight;
begin
  CanEdit := CanEditWorkTable;
  ActivePump := nil;
  if FWorkTable <> nil then
    ActivePump := FWorkTable.ActivePump;
  CatalogPump := SelectedCatalogPump;
  ActiveScale := nil;
  if FWorkTable <> nil then
    ActiveScale := FWorkTable.ActiveScale;
  CatalogScale := SelectedCatalogScale;

  EditWorkTableText.Enabled := CanEdit;
  EditWorkTableName.Enabled := CanEdit;
  ComboDetectedCamera.Enabled := CanEdit and (CameraManager <> nil);
  ComboWorkTableCameras.Enabled := CanEdit;
  ButtonCameraRefresh.Enabled := CanEdit and (CameraManager <> nil);
  ButtonCameraAdd.Enabled := CanEdit and (CameraManager <> nil) and
    (ComboDetectedCamera.ItemIndex >= 0);
  ButtonCameraSettings.Enabled := CanEdit and (CameraManager <> nil);
  ButtonCameraRemove.Enabled := CanEdit and
    (ComboWorkTableCameras.ItemIndex >= 0);
  ButtonSelectPressure.Enabled := CanEdit;
  ButtonSelectTemperture.Enabled := CanEdit;
  ButtonSelectFlowRate.Enabled := CanEdit;
  ButtonSelectQuantity.Enabled := CanEdit;
  EditPressureMin.Enabled := CanEdit;
  EditPressureMax.Enabled := CanEdit;
  EditTempertureMin.Enabled := CanEdit;
  EditTempertureMax.Enabled := CanEdit;
  EditFlowRateMin.Enabled := CanEdit;
  EditFlowRateMax.Enabled := CanEdit;
  EditQuantityMin.Enabled := CanEdit;
  EditQuantityMax.Enabled := CanEdit;
  ComboPumpCatalog.Enabled := CanEdit;
  EditPumpName.Enabled := CanEdit and
    ((ButtonPumpAdd.Tag = 1) or (ActivePump <> nil));
  EditPumpCaption.Enabled := CanEdit and
    ((ButtonPumpAdd.Tag = 1) or (ActivePump <> nil));
  EditPumpMin.Enabled := CanEdit and
    ((ButtonPumpAdd.Tag = 1) or (ActivePump <> nil));
  EditPumpMax.Enabled := CanEdit and
    ((ButtonPumpAdd.Tag = 1) or (ActivePump <> nil));
  ButtonPumpAdd.Enabled := CanEdit;
  ButtonPumpDelete.Enabled := CanEdit and (ActivePump <> nil);
  ButtonPumpCatalogDelete.Enabled := CanEdit and (CatalogPump <> nil);
  ComboScaleCatalog.Enabled := CanEdit;
  EditScaleName.Enabled := CanEdit and
    ((ButtonScaleAdd.Tag = 1) or (ActiveScale <> nil));
  EditScaleCaption.Enabled := CanEdit and
    ((ButtonScaleAdd.Tag = 1) or (ActiveScale <> nil));
  EditScaleMin.Enabled := CanEdit and
    ((ButtonScaleAdd.Tag = 1) or (ActiveScale <> nil));
  EditScaleMax.Enabled := CanEdit and
    ((ButtonScaleAdd.Tag = 1) or (ActiveScale <> nil));
  ButtonScaleAdd.Enabled := CanEdit;
  ButtonScaleDelete.Enabled := CanEdit and (ActiveScale <> nil);
  ButtonScaleCatalogDelete.Enabled := CanEdit and (CatalogScale <> nil);
  UpdateSyncControlsState;
end;

procedure TFrameWorkTableProperties.HandleSyncComboChange(Sender: TObject);
begin
  if (not FLoading) and (FWorkTable <> nil) then
  begin
    SaveUISyncSetup(FWorkTable.SyncSetup);
    FWorkTable.FireEvent(ewtRefresh);
  end;
  UpdateSyncControlsState;
end;

procedure TFrameWorkTableProperties.HandleLimitExit(Sender: TObject);
var
  Edit: TEdit;
  Kind: Integer;
  IsMax: Boolean;
  TextValue: string;
  NewValue: Double;
  BaseValue: Double;
  FormatSettings: TFormatSettings;
  Parameter: TParameter;
  MeterValue: TMeterValue;
  Changed: Boolean;
begin
  if FLoading or (FWorkTable = nil) or not (Sender is TEdit) then
    Exit;

  Edit := TEdit(Sender);
  Kind := Edit.Tag div 2;
  IsMax := (Edit.Tag mod 2) = 1;
  TextValue := StringReplace(Trim(Edit.Text), ',', '.', [rfReplaceAll]);
  FormatSettings := TFormatSettings.Invariant;
  if not TryStrToFloat(TextValue, NewValue, FormatSettings) then
  begin
    RefreshValues;
    Exit;
  end;

  MeterValue := MeterValueByKind(Kind);
  if MeterValue = nil then
    Exit;

  Changed := False;
  if Kind = 3 then
  begin
    if FWorkTable.TableFlow = nil then
      Exit;

    BaseValue := MeterValue.GetDoubleBaseNum(NewValue, MeterValue.CurrentDimIndex);
    if IsMax then
    begin
      if BaseValue < FWorkTable.TableFlow.QuantityMin then
      begin
        RefreshValues;
        Exit;
      end;
      Changed := FWorkTable.TableFlow.QuantityMax <> BaseValue;
      FWorkTable.TableFlow.QuantityMax := BaseValue;
    end
    else
    begin
      if BaseValue > FWorkTable.TableFlow.QuantityMax then
      begin
        RefreshValues;
        Exit;
      end;
      Changed := FWorkTable.TableFlow.QuantityMin <> BaseValue;
      FWorkTable.TableFlow.QuantityMin := BaseValue;
    end;
  end
  else
  begin
    Parameter := ParameterByKind(Kind);
    if Parameter = nil then
      Exit;

    BaseValue := MeterValue.GetDoubleBaseNum(NewValue, MeterValue.CurrentDimIndex);
    if IsMax then
    begin
      if BaseValue < Parameter.Min then
      begin
        RefreshValues;
        Exit;
      end;
      Changed := Parameter.Max <> BaseValue;
      Parameter.Max := BaseValue;
    end
    else
    begin
      if BaseValue > Parameter.Max then
      begin
        RefreshValues;
        Exit;
      end;
      Changed := Parameter.Min <> BaseValue;
      Parameter.Min := BaseValue;
    end;
  end;

  RefreshValues;
  NotifyRefreshIfChanged(Changed);
end;


procedure TFrameWorkTableProperties.RefreshInstrumentEdits;
var
  Pump: TPump;
  Scale: TWeight;
  PreviousLoading: Boolean;
begin
  PreviousLoading := FLoading;
  FLoading := True;
  try
    ComboPumpCatalog.Items.Clear;
    ComboPumpCatalog.ItemIndex := -1;

    if TPump.Pumps <> nil then
      for Pump in TPump.Pumps do
      begin
        if Pump = nil then
          Continue;
        ComboPumpCatalog.Items.AddObject(Pump.Caption, Pump);
      end;

    if ButtonPumpAdd.Tag = 1 then
      Pump := nil
    else if FWorkTable <> nil then
      Pump := FWorkTable.ActivePump
    else
      Pump := nil;

    if Pump <> nil then
    begin
      EditPumpName.Text := Pump.Name;
      EditPumpCaption.Text := Pump.Caption;
      EditPumpMin.Text := FormatFloat('0.##', Pump.Min);
      EditPumpMax.Text := FormatFloat('0.##', Pump.Max);
    end
    else
    begin
      EditPumpName.Text := '';
      EditPumpCaption.Text := '';
      EditPumpMin.Text := '';
      EditPumpMax.Text := '';
    end;

    ComboScaleCatalog.Items.Clear;
    ComboScaleCatalog.ItemIndex := -1;

    if TWeight.Weights <> nil then
      for Scale in TWeight.Weights do
      begin
        if Scale = nil then
          Continue;
        ComboScaleCatalog.Items.AddObject(Scale.Caption, Scale);
      end;

    if ButtonScaleAdd.Tag = 1 then
      Scale := nil
    else if FWorkTable <> nil then
      Scale := FWorkTable.ActiveScale
    else
      Scale := nil;

    if Scale <> nil then
    begin
      EditScaleName.Text := Scale.Name;
      EditScaleCaption.Text := Scale.Caption;
      EditScaleMin.Text := FormatFloat('0.##', Scale.Min);
      EditScaleMax.Text := FormatFloat('0.##', Scale.Max);
    end
    else
    begin
      EditScaleName.Text := '';
      EditScaleCaption.Text := '';
      EditScaleMin.Text := '';
      EditScaleMax.Text := '';
    end;
  finally
    FLoading := PreviousLoading;
  end;
end;




function TFrameWorkTableProperties.SelectedCatalogPump: TPump;
begin
  Result := nil;
  if (ComboPumpCatalog = nil) or
     (ComboPumpCatalog.ItemIndex < 0) or
     (ComboPumpCatalog.ItemIndex >= ComboPumpCatalog.Items.Count) then
    Exit;

  if ComboPumpCatalog.Items.Objects[ComboPumpCatalog.ItemIndex] is TPump then
    Result := TPump(ComboPumpCatalog.Items.Objects[ComboPumpCatalog.ItemIndex]);
end;


function TFrameWorkTableProperties.SelectedCatalogScale: TWeight;
begin
  Result := nil;
  if (ComboScaleCatalog = nil) or
     (ComboScaleCatalog.ItemIndex < 0) or
     (ComboScaleCatalog.ItemIndex >= ComboScaleCatalog.Items.Count) then
    Exit;

  if ComboScaleCatalog.Items.Objects[ComboScaleCatalog.ItemIndex] is TWeight then
    Result := TWeight(ComboScaleCatalog.Items.Objects[ComboScaleCatalog.ItemIndex]);
end;
{ Returns True only when the catalog pump is already assigned to the current table. }
function TFrameWorkTableProperties.IsPumpAssignedToWorkTable(APump: TPump): Boolean;
begin
  Result := (FWorkTable <> nil) and (FWorkTable.Pumps <> nil) and
    (APump <> nil) and (FWorkTable.Pumps.IndexOf(APump) >= 0);
end;


function TFrameWorkTableProperties.IsScaleAssignedToWorkTable(
  AScale: TWeight): Boolean;
begin
  Result := (FWorkTable <> nil) and (FWorkTable.Scales <> nil) and
    (AScale <> nil) and (FWorkTable.Scales.IndexOf(AScale) >= 0);
end;

procedure TFrameWorkTableProperties.HandlePumpCatalogChange(Sender: TObject);
var
  Pump: TPump;
  Changed: Boolean;
  PreviousLoading: Boolean;
begin
  if FLoading then
    Exit;

  Pump := SelectedCatalogPump;
  if Pump = nil then
    Exit;

  // Выбор каталога добавляет существующий TPump и делает его активным в столе.
  Changed := FWorkTable.AddPump(Pump);
  if Changed then
  begin
    FWorkTable.ActivePump := Pump;
    RefreshInstrumentEdits;
  end;
  ApplyEditState;
end;


procedure TFrameWorkTableProperties.HandleScaleCatalogChange(Sender: TObject);
var
  Scale: TWeight;
  Changed: Boolean;
begin
  if FLoading or (FWorkTable = nil) then
    Exit;

  Scale := SelectedCatalogScale;
  if Scale = nil then
    Exit;

  Changed := FWorkTable.AddScale(Scale);
  if FWorkTable.ActiveScale <> Scale then
  begin
    FWorkTable.ActiveScale := Scale;
    Changed := True;
  end;
  if Changed then
    RefreshInstrumentEdits;
  ApplyEditState;
  NotifyRefreshIfChanged(Changed);
end;
procedure TFrameWorkTableProperties.HandlePumpNameChange(Sender: TObject);
begin
  if not FLoading then
    ApplyEditState;
end;


procedure TFrameWorkTableProperties.HandleScaleNameChange(Sender: TObject);
begin
  if not FLoading then
    ApplyEditState;
end;
procedure TFrameWorkTableProperties.HandlePumpFieldExit(Sender: TObject);
var
  Pump, Candidate: TPump;
  NewName, NewCaption: string;
  NewMin, NewMax: Double;
  Changed: Boolean;
begin
  if FLoading or (FWorkTable = nil) then
    Exit;

  NewName := Trim(EditPumpName.Text);
  if ButtonPumpAdd.Tag = 1 then
  begin
    if Sender <> EditPumpName then
      Exit;
    if NewName = '' then
    begin
      ButtonPumpAdd.Tag := 0;
      RefreshInstrumentEdits;
      ApplyEditState;
      Exit;
    end;

    Pump := nil;
    if TPump.Pumps <> nil then
      for Candidate in TPump.Pumps do
        if (Candidate <> nil) and SameText(Trim(Candidate.Name), NewName) then
        begin
          Pump := Candidate;
          Break;
        end;

    if Pump = nil then
    begin
      Pump := TPump.Create(NewName);
      NewCaption := Trim(EditPumpCaption.Text);
      if NewCaption <> '' then
        Pump.Caption := NewCaption;
      if not TryStrToFloat(Trim(EditPumpMin.Text), NewMin) then
        NewMin := Pump.Min;
      if not TryStrToFloat(Trim(EditPumpMax.Text), NewMax) then
        NewMax := Pump.Max;
      if NewMax >= NewMin then
      begin
        Pump.Min := NewMin;
        Pump.Max := NewMax;
      end;
    end;

    Changed := FWorkTable.AddPump(Pump);
    if FWorkTable.ActivePump <> Pump then
    begin
      FWorkTable.ActivePump := Pump;
      Changed := True;
    end;
    ButtonPumpAdd.Tag := 0;
    RefreshInstrumentEdits;
    ApplyEditState;
    NotifyRefreshIfChanged(Changed);
    Exit;
  end;

  Pump := FWorkTable.ActivePump;
  if Pump = nil then
  begin
    ApplyEditState;
    Exit;
  end;

  if NewName = '' then
  begin
    EditPumpName.Text := Pump.Name;
    ApplyEditState;
    Exit;
  end;

  if not SameText(NewName, Trim(Pump.Name)) and (TPump.Pumps <> nil) then
    for Candidate in TPump.Pumps do
      if (Candidate <> nil) and (Candidate <> Pump) and
         SameText(Trim(Candidate.Name), NewName) then
      begin
        EditPumpName.Text := Pump.Name;
        ApplyEditState;
        Exit;
      end;

  NewCaption := Trim(EditPumpCaption.Text);
  if NewCaption = '' then
    NewCaption := NewName;

  if not TryStrToFloat(Trim(EditPumpMin.Text), NewMin) then
    NewMin := Pump.Min;
  if not TryStrToFloat(Trim(EditPumpMax.Text), NewMax) then
    NewMax := Pump.Max;
  if NewMax < NewMin then
  begin
    EditPumpMin.Text := FormatFloat('0.##', Pump.Min);
    EditPumpMax.Text := FormatFloat('0.##', Pump.Max);
    Exit;
  end;

  Changed := not SameText(Pump.Name, NewName) or
    (Pump.Caption <> NewCaption) or not SameValue(Pump.Min, NewMin) or
    not SameValue(Pump.Max, NewMax);
  if Changed then
  begin
    Pump.Name := NewName;
    Pump.Caption := NewCaption;
    Pump.Min := NewMin;
    Pump.Max := NewMax;
  end;

  if TPump.Pumps <> nil then
    for Candidate in TPump.Pumps do
      if Candidate = Pump then
      begin
        if ComboPumpCatalog.Items.IndexOfObject(Pump) >= 0 then
          ComboPumpCatalog.Items[ComboPumpCatalog.Items.IndexOfObject(Pump)] :=
            Pump.Caption;
        Break;
      end;
  ApplyEditState;
  NotifyRefreshIfChanged(Changed);
end;


procedure TFrameWorkTableProperties.NotifyRefreshIfChanged(const AChanged: Boolean);
begin
  if AChanged and (FWorkTable <> nil) then
  begin
    FWorkTable.FireEvent(ewtRefresh);
    if WorkTableManager <> nil then
      WorkTableManager.Save;
  end;
end;

procedure TFrameWorkTableProperties.HandleScaleFieldExit(Sender: TObject);
var
  Scale, Candidate: TWeight;
  NewName, NewCaption: string;
  NewMin, NewMax: Double;
  Changed: Boolean;
begin
  if FLoading or (FWorkTable = nil) then
    Exit;

  NewName := Trim(EditScaleName.Text);
  if ButtonScaleAdd.Tag = 1 then
  begin
    if Sender <> EditScaleName then
      Exit;
    if NewName = '' then
    begin
      ButtonScaleAdd.Tag := 0;
      RefreshInstrumentEdits;
      ApplyEditState;
      Exit;
    end;

    Scale := nil;
    if TWeight.Weights <> nil then
      for Candidate in TWeight.Weights do
        if (Candidate <> nil) and SameText(Trim(Candidate.Name), NewName) then
        begin
          Scale := Candidate;
          Break;
        end;

    if Scale = nil then
    begin
      Scale := TWeight.Create(NewName);
      NewCaption := Trim(EditScaleCaption.Text);
      if NewCaption <> '' then
        Scale.Caption := NewCaption;
      if not TryStrToFloat(Trim(EditScaleMin.Text), NewMin) then
        NewMin := Scale.Min;
      if not TryStrToFloat(Trim(EditScaleMax.Text), NewMax) then
        NewMax := Scale.Max;
      if NewMax >= NewMin then
      begin
        Scale.Min := NewMin;
        Scale.Max := NewMax;
      end;
    end;

    Changed := FWorkTable.AddScale(Scale);
    if FWorkTable.ActiveScale <> Scale then
    begin
      FWorkTable.ActiveScale := Scale;
      Changed := True;
    end;
    ButtonScaleAdd.Tag := 0;
    RefreshInstrumentEdits;
    ApplyEditState;
    NotifyRefreshIfChanged(Changed);
    Exit;
  end;

  Scale := FWorkTable.ActiveScale;
  if Scale = nil then
  begin
    ApplyEditState;
    Exit;
  end;

  if NewName = '' then
  begin
    EditScaleName.Text := Scale.Name;
    ApplyEditState;
    Exit;
  end;

  if not SameText(NewName, Trim(Scale.Name)) and (TWeight.Weights <> nil) then
    for Candidate in TWeight.Weights do
      if (Candidate <> nil) and (Candidate <> Scale) and
         SameText(Trim(Candidate.Name), NewName) then
      begin
        EditScaleName.Text := Scale.Name;
        ApplyEditState;
        Exit;
      end;

  NewCaption := Trim(EditScaleCaption.Text);
  if NewCaption = '' then
    NewCaption := NewName;

  if not TryStrToFloat(Trim(EditScaleMin.Text), NewMin) then
    NewMin := Scale.Min;
  if not TryStrToFloat(Trim(EditScaleMax.Text), NewMax) then
    NewMax := Scale.Max;
  if NewMax < NewMin then
  begin
    EditScaleMin.Text := FormatFloat('0.##', Scale.Min);
    EditScaleMax.Text := FormatFloat('0.##', Scale.Max);
    Exit;
  end;

  Changed := not SameText(Scale.Name, NewName) or
    (Scale.Caption <> NewCaption) or not SameValue(Scale.Min, NewMin) or
    not SameValue(Scale.Max, NewMax);
  if Changed then
  begin
    Scale.Name := NewName;
    Scale.Caption := NewCaption;
    Scale.Min := NewMin;
    Scale.Max := NewMax;
  end;

  if TWeight.Weights <> nil then
    for Candidate in TWeight.Weights do
      if Candidate = Scale then
      begin
        if ComboScaleCatalog.Items.IndexOfObject(Scale) >= 0 then
          ComboScaleCatalog.Items[ComboScaleCatalog.Items.IndexOfObject(Scale)] :=
            Scale.Caption;
        Break;
      end;
  ApplyEditState;
  NotifyRefreshIfChanged(Changed);
end;
procedure TFrameWorkTableProperties.HandleWorkTableTextExit(Sender: TObject);
var
  NewValue: string;
begin
  if FLoading or (FWorkTable = nil) then
    Exit;

  NewValue := EditWorkTableText.Text;
  if FWorkTable.Text = NewValue then
    Exit;

  FWorkTable.Text := NewValue;
  NotifyRefreshIfChanged(True);
end;

procedure TFrameWorkTableProperties.HandleWorkTableNameExit(Sender: TObject);
var
  NewValue: string;
begin
  if FLoading or (FWorkTable = nil) then
    Exit;

  NewValue := EditWorkTableName.Text;
  if FWorkTable.Name = NewValue then
    Exit;

  FWorkTable.Name := NewValue;
  NotifyRefreshIfChanged(True);
end;


procedure TFrameWorkTableProperties.ButtonPumpAddClick(Sender: TObject);
begin
  if FWorkTable = nil then
    Exit;
  // Кнопка создаёт один новый TPump для глобального каталога и текущего стола.
  ButtonPumpAdd.Tag := 1;
  FLoading := True;
  try
    ComboPumpCatalog.ItemIndex := -1;
    EditPumpName.Text := '';
    EditPumpCaption.Text := '';
    EditPumpMin.Text := '';
    EditPumpMax.Text := '';
  finally
    FLoading := False;
  end;
  ApplyEditState;
end;

{ Removes a pump from TPump.Pumps after detaching it from every work table. }
procedure TFrameWorkTableProperties.ButtonPumpCatalogDeleteClick(Sender: TObject);
var
  Pump: TPump;
  WorkTable: TWorkTable;
begin
  Pump := SelectedCatalogPump;
  if (Pump = nil) or (TPump.Pumps = nil) then
    Exit;

  // TPump.Pumps owns pump objects, so all table references must be removed first.
  if (WorkTableManager <> nil) and (WorkTableManager.WorkTables <> nil) then
  begin
    for WorkTable in WorkTableManager.WorkTables do
      if (WorkTable <> nil) and (WorkTable.Pumps <> nil) and
         (WorkTable.Pumps.IndexOf(Pump) >= 0) then
        WorkTable.RemovePump(Pump);
  end
  else if IsPumpAssignedToWorkTable(Pump) then
    FWorkTable.RemovePump(Pump);

  TPump.Pumps.Remove(Pump);
  RefreshInstrumentEdits;
  ApplyEditState;
  NotifyRefreshIfChanged(True);
end;

procedure TFrameWorkTableProperties.ButtonPumpDeleteClick(Sender: TObject);
var
  Pump: TPump;
begin
  if (FWorkTable = nil) or (FWorkTable.Pumps = nil) then
    Exit;

  Pump := FWorkTable.ActivePump;
  if (Pump = nil) or (FWorkTable.Pumps.IndexOf(Pump) < 0) then
    Exit;

  FWorkTable.RemovePump(Pump);
  NotifyRefreshIfChanged(True);
  ApplyEditState;
end;

procedure TFrameWorkTableProperties.ButtonScaleAddClick(Sender: TObject);
begin
  if FWorkTable = nil then
    Exit;

  ButtonScaleAdd.Tag := 1;
  FLoading := True;
  try
    ComboScaleCatalog.ItemIndex := -1;
    EditScaleName.Text := '';
    EditScaleCaption.Text := '';
    EditScaleMin.Text := '';
    EditScaleMax.Text := '';
  finally
    FLoading := False;
  end;
  ApplyEditState;
end;

procedure TFrameWorkTableProperties.ButtonScaleDeleteClick(Sender: TObject);
var
  Scale: TWeight;
begin
  if (FWorkTable = nil) or (FWorkTable.Scales = nil) then
    Exit;

  Scale := FWorkTable.ActiveScale;
  if (Scale = nil) or (FWorkTable.Scales.IndexOf(Scale) < 0) then
    Exit;

  FWorkTable.RemoveScale(Scale);
  RefreshInstrumentEdits;
  ApplyEditState;
  NotifyRefreshIfChanged(True);
end;

procedure TFrameWorkTableProperties.ButtonScaleCatalogDeleteClick(Sender: TObject);
var
  Scale: TWeight;
  WorkTable: TWorkTable;
begin
  Scale := SelectedCatalogScale;
  if (Scale = nil) or (TWeight.Weights = nil) then
    Exit;

  if (WorkTableManager <> nil) and (WorkTableManager.WorkTables <> nil) then
  begin
    for WorkTable in WorkTableManager.WorkTables do
      if (WorkTable <> nil) and (WorkTable.Scales <> nil) and
         (WorkTable.Scales.IndexOf(Scale) >= 0) then
        WorkTable.RemoveScale(Scale);
  end
  else if IsScaleAssignedToWorkTable(Scale) then
    FWorkTable.RemoveScale(Scale);

  TWeight.Weights.Remove(Scale);
  RefreshInstrumentEdits;
  ApplyEditState;
  NotifyRefreshIfChanged(True);
end;




procedure TFrameWorkTableProperties.SelectMeterValue(AKind: Integer);
var
  Form: TFormMeterValueSelect;
  SelectedMeterValue: TMeterValue;
begin
  if FWorkTable = nil then
    Exit;

  Form := TFormMeterValueSelect.Create(Self);
  try
    case AKind of
      0: Form.SetFilterText('давление');
      1: Form.SetFilterText('температура');
      2: Form.SetFilterText('расход');
      3: Form.SetFilterText('объем');
    end;

    case AKind of
      0: Form.SelectMeterValue(FWorkTable.ValuePressure);
      1: Form.SelectMeterValue(FWorkTable.ValueTemperture);
      2: Form.SelectMeterValue(FWorkTable.ValueFlowRate);
      3: Form.SelectMeterValue(FWorkTable.ValueQuantity);
    end;

    if Form.ShowModal <> mrOk then
      Exit;

    SelectedMeterValue := Form.SelectedMeterValue;
    if SelectedMeterValue = nil then
      Exit;

    case AKind of
      0: FWorkTable.ValuePressure := SelectedMeterValue;
      1: FWorkTable.ValueTemperture := SelectedMeterValue;
      2: FWorkTable.ValueFlowRate := SelectedMeterValue;
      3: FWorkTable.ValueQuantity := SelectedMeterValue;
    else
      Exit;
    end;

    RefreshValues;
    FWorkTable.FireEvent(ewtRefresh);
    if WorkTableManager <> nil then
      WorkTableManager.Save;
  finally
    Form.Free;
  end;
end;

procedure TFrameWorkTableProperties.ButtonSelectPressureClick(Sender: TObject);
begin
  SelectMeterValue(0);
end;

procedure TFrameWorkTableProperties.ButtonSelectTempertureClick(Sender: TObject);
begin
  SelectMeterValue(1);
end;

procedure TFrameWorkTableProperties.ButtonSelectFlowRateClick(Sender: TObject);
begin
  SelectMeterValue(2);
end;

procedure TFrameWorkTableProperties.ButtonSelectQuantityClick(Sender: TObject);
begin
  SelectMeterValue(3);
end;

end.
