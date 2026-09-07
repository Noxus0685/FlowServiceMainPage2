unit fuDeviceEdit;

interface

uses
  FmxHelper,
  FMX.ComboEdit,
  FMX.Controls,
  FMX.Controls.Presentation,
  FMX.DateTimeCtrls,
  FMX.Dialogs,
  FMX.Edit,
  FMX.EditBox,
  FMX.Effects,
  FMX.Forms,
  FMX.Graphics,
  FMX.Grid,
  FMX.Grid.Style,
  FMX.Layouts,
  FMX.ListBox,
  FMX.Memo,
  FMX.Memo.Types,
  FMX.Menus,
  FMX.ScrollBox,
  FMX.SpinBox,
  FMX.StdCtrls,
  FMX.TabControl,
  FMX.Types,
  fuTypeSelect,
  System.Classes,
  System.Generics.Defaults,
  System.Math,
  System.Net.HttpClient,
  System.Net.HttpClientComponent,
  System.Net.URLClient,
  System.Rtti,
  System.SysUtils,
  System.Types,
  System.UITypes,
  System.Variants,
  uBaseProcedures,
  uClasses,
  uDataManager,
  uDeviceClass,
  uRepositories,
  uProtocols;

type
  TFormDeviceEditor = class(TForm)
    layLeft: TLayout;
    grpCommonInfo: TGroupBox;
    Layout5: TLayout;
    labName: TLabel;
    EditName: TEdit;
    Layout6: TLayout;
    Label11: TLabel;
    ceCategory: TComboEdit;
    Layout3: TLayout;
    Label1: TLabel;
    edtManufacturer: TEdit;
    Layout4: TLayout;
    Label2: TLabel;
    edtDocumentation: TEdit;
    sbDocumentation: TSpeedButton;
    Layout8: TLayout;
    Label3: TLabel;
    edtReestrNumber: TEdit;
    sbFindReestrNumber: TSpeedButton;
    Layout33: TLayout;
    Label29: TLabel;
    EditModification: TEdit;
    LayoutDate: TLayout;
    Label30: TLabel;
    Layout46: TLayout;
    EditValidityDate: TEdit;
    Label34: TLabel;
    EditRegDate: TEdit;
    LayoutIVI: TLayout;
    Label31: TLabel;
    EditIVI: TEdit;
    Layout36: TLayout;
    Label32: TLabel;
    EditAccuracyClass: TEdit;
    Layout31: TLayout;
    Label23: TLabel;
    EditReportingForm: TEdit;
    sbReportingForm: TSpeedButton;
    Layout43: TLayout;
    Label39: TLabel;
    cbProcedure: TComboEdit;
    Layout45: TLayout;
    Label41: TLabel;
    EditError: TEdit;
    EditTemp: TEdit;
    grpTypeOfCheck: TGroupBox;
    LayoutOutPutType: TLayout;
    LabelOutputType: TLabel;
    ComboBoxOutputType: TComboBox;
    LayoutMeasuredDimension: TLayout;
    LabelMeasuredDimension: TLabel;
    cbMeasuredDimension: TComboBox;
    tcOutPutType: TTabControl;
    tiVoltage: TTabItem;
    grpVoltage: TGroupBox;
    Layout24: TLayout;
    Label21: TLabel;
    cbVoltageRange: TComboBox;
    Layout25: TLayout;
    Label22: TLabel;
    Layout7: TLayout;
    Label5: TLabel;
    EditVoltageQmin: TEdit;
    Layout10: TLayout;
    Label6: TLabel;
    EditVoltageQmax: TEdit;
    tiCurrent: TTabItem;
    grpCurrent: TGroupBox;
    Layout18: TLayout;
    Label16: TLabel;
    cbCurrentRange: TComboBox;
    Layout19: TLayout;
    labCurrentMin: TLabel;
    EditCurrentQmin: TEdit;
    Layout22: TLayout;
    Label17: TLabel;
    Layout23: TLayout;
    Label20: TLabel;
    EditCurrentQmax: TEdit;
    tiImpulse: TTabItem;
    grpFreq: TGroupBox;
    Layout1: TLayout;
    Label9: TLabel;
    cbOutPutType2: TComboBox;
    Layout2: TLayout;
    Label14: TLabel;
    EditCoef: TEdit;
    Layout9: TLayout;
    Label15: TLabel;
    cbCoefViewType: TComboBox;
    tiInterface: TTabItem;
    GroupBox4: TGroupBox;
    Layout28: TLayout;
    Label25: TLabel;
    cbLibrares: TComboBox;
    SpeedButton1: TSpeedButton;
    Layout29: TLayout;
    edtAddr: TEdit;
    Label42: TLabel;
    Layout30: TLayout;
    Label27: TLabel;
    cbBaudRate: TComboBox;
    Layout47: TLayout;
    Label26: TLabel;
    cbParity: TComboBox;
    tiVisual: TTabItem;
    GroupBox5: TGroupBox;
    Layout11: TLayout;
    Label8: TLabel;
    cbInputType: TComboBox;
    Layout13: TLayout;
    Label10: TLabel;
    Edit10: TEdit;
    Layout26: TLayout;
    Label12: TLabel;
    ComboBox3: TComboBox;
    Layout27: TLayout;
    Label13: TLabel;
    Edit11: TEdit;
    tiFrequency: TTabItem;
    GroupBox3: TGroupBox;
    Layout39: TLayout;
    Label35: TLabel;
    cbOutPutType: TComboBox;
    Layout40: TLayout;
    Label36: TLabel;
    EditFreq: TEdit;
    Layout41: TLayout;
    Label37: TLabel;
    ComboBox6: TComboBox;
    Layout42: TLayout;
    Label38: TLabel;
    EditFreqFlowRate: TEdit;
    shdwfct1: TShadowEffect;
    layRight: TLayout;
    grpWorkShedule: TGroupBox;
    Layout15: TLayout;
    GridPoints: TGrid;
    StringColumnPointName: TStringColumn;
    StringColumnPointFlowRate: TStringColumn;
    StringColumnPointQ: TStringColumn;
    StringColumnPointVolume: TStringColumn;
    StringColumnPointImp: TStringColumn;
    StringColumnPointTime: TStringColumn;
    StringColumnPointError: TStringColumn;
    StringColumnPointFlowError: TStringColumn;
    StringColumnPointStab: TStringColumn;
    IntegerColumnPointRepeatsForm: TIntegerColumn;
    IntegerColumnPointRepeats: TIntegerColumn;
    StringColumnPointPres: TStringColumn;
    StringColumnPontTemp: TStringColumn;
    StringColumnPointTempError: TStringColumn;
    Layout17: TLayout;
    Label24: TLabel;
    cbSpillageStop: TComboBox;
    Label28: TLabel;
    cbSpillageType: TComboBox;
    Layout38: TLayout;
    ButtonPointDelete: TButton;
    ButtonPointAdd: TButton;
    ButtonPointsClear: TButton;
    Label40: TLabel;
    sbRepeats: TSpinBox;
    shdwfct2: TShadowEffect;
    GroupBox6: TGroupBox;
    Layout37: TLayout;
    Label44: TLabel;
    edtOwner: TEdit;
    Layout44: TLayout;
    Label45: TLabel;
    mmoComment: TMemo;
    lytButtons: TLayout;
    btnOK: TCornerButton;
    btnCancel: TCornerButton;
    shdwfct3: TShadowEffect;
    MemoLog: TMemo;
    DeepSeek: TSpeedButton;
    NetHTTPClient1: TNetHTTPClient;
    ppmnuCalculateVolume: TPopupMenu;
    miCalculateVolume: TMenuItem;
    Splitter1: TSplitter;
    GroupBox7: TGroupBox;
    Layout48: TLayout;
    Label46: TLabel;
    Layout49: TLayout;
    Label47: TLabel;
    EditQmax: TEdit;
    Layout50: TLayout;
    Label48: TLabel;
    EditTypeName: TEdit;
    SpeedButtonFindType: TSpeedButton;
    ComboEditDN: TComboEdit;
    Layout32: TLayout;
    Label43: TLabel;
    edtSerialNumber: TEdit;
    Layout16: TLayout;
    Label33: TLabel;
    dedtDateOfManufacture: TDateEdit;
    EditQmin: TEdit;
    Label49: TLabel;
    StringColumnHash: TStringColumn;
    ShadowEffect1: TShadowEffect;
    LayoutUnits: TLayout;
    LabelUnits: TLabel;
    ComboBoxUnits: TComboBox;
    PopupColumnFlowSource: TPopupColumn;
    Layout12: TLayout;
    Layout14: TLayout;
    Layout20: TLayout;
    EditQtr: TEdit;
    Label4: TLabel;
    Layout21: TLayout;
    EditQnom: TEdit;
    Label7: TLabel;
    Layout34: TLayout;
    Label18: TLabel;
    procedure GridPointsGetValue(Sender: TObject; const ACol, ARow: Integer;
      var Value: TValue);
    procedure GridPointsSetValue(Sender: TObject; const ACol, ARow: Integer;
      const Value: TValue);
    procedure SpeedButtonFindTypeClick(Sender: TObject);
    procedure ceCategoryChange(Sender: TObject);
    procedure EditNameExit(Sender: TObject);
    procedure EditNameTyping(Sender: TObject);
    procedure EditTypeNameExit(Sender: TObject);
    procedure edtManufacturerExit(Sender: TObject);
    procedure EditModificationExit(Sender: TObject);
    procedure edtReestrNumberExit(Sender: TObject);
    procedure edtReestrNumberTyping(Sender: TObject);
    procedure edtDocumentationExit(Sender: TObject);
    procedure EditAccuracyClassExit(Sender: TObject);
    procedure EditTempExit(Sender: TObject);
    procedure cbMeasuredDimensionChange(Sender: TObject);
    procedure ComboBoxUnitsChange(Sender: TObject);
    procedure EditQmaxExit(Sender: TObject);
    procedure EditQnomExit(Sender: TObject);
    procedure EditQminExit(Sender: TObject);
    procedure EditQtrExit(Sender: TObject);
    procedure ComboBoxOutputTypeChange(Sender: TObject);
    procedure cbVoltageRangeChange(Sender: TObject);
    procedure EditVoltageQmaxExit(Sender: TObject);
    procedure EditVoltageQminExit(Sender: TObject);
    procedure cbCurrentRangeChange(Sender: TObject);
    procedure cbOutPutType2Change(Sender: TObject);
    procedure cbInputTypeChange(Sender: TObject);
    procedure cbCoefViewTypeChange(Sender: TObject);
    procedure EditCoefExit(Sender: TObject);
    procedure cbOutPutTypeChange(Sender: TObject);
    procedure EditFreqExit(Sender: TObject);
    procedure EditFreqFlowRateExit(Sender: TObject);
    procedure EditFreqFlowRateKeyDown(Sender: TObject; var Key: Word; var KeyChar: Char;
      Shift: TShiftState);
    procedure edtOwnerExit(Sender: TObject);
    procedure edtSerialNumberExit(Sender: TObject);
    procedure edtSerialNumberTyping(Sender: TObject);
    procedure dedtDateOfManufactureChange(Sender: TObject);
    procedure ButtonPointAddClick(Sender: TObject);
    procedure btnOKClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure ButtonPointDeleteClick(Sender: TObject);
    procedure ButtonPointsClearClick(Sender: TObject);
    procedure ComboEditDNChange(Sender: TObject);
    procedure mmoCommentExit(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; var KeyChar: Char;
      Shift: TShiftState);
    procedure GridPointsHeaderClick(Column: TColumn);
    procedure cbSpillageTypeChange(Sender: TObject);
    procedure cbSpillageStopChange(Sender: TObject);
    procedure sbRepeatsChange(Sender: TObject);
    procedure GridPointsKeyDown(Sender: TObject; var Key: Word; var KeyChar: Char;
      Shift: TShiftState);
    procedure GridPointsMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Single);
    procedure GridPointsHeaderMenuItemClick(Sender: TObject);
    procedure GridPointsMenuDeleteClick(Sender: TObject);
    procedure GridPointsMenuCopyClick(Sender: TObject);
    procedure GridPointsMenuPasteClick(Sender: TObject);
    procedure GridPointsMenuCutClick(Sender: TObject);
    procedure SyncGridPointsHeaderPopupMenu;


  private
    { Private declarations }
     FDevice: TDevice;
     FOriginalDevice: TDevice;
     FLoadedDeviceSnapshot: TDevice;
     FInitialTypeUUID: string;
     FTypeChangedDuringEdit: Boolean;


     FDeviceType: TDeviceType; // ссылка на найденный тип
     FLoading: Boolean;
     FBlockCategoryEdit: Boolean;

     FTabControlMain: TTabControl;
     FTabItemDevice: TTabItem;
     FTabItemCoefs: TTabItem;
     FTabItemDigitalInterface: TTabItem;
     FInterfaceLibraryCopy: TComboBox;
     FInterfaceBaudRateCopy: TComboBox;
     FInterfaceParityCopy: TComboBox;
     FInterfaceAddressCopy: TEdit;
     FSyncingDigitalInterface: Boolean;
     FComboCoefTable: TComboBox;
     FCorrectionTableCreatedLogged: Boolean;
     FCorrectionTableLoadedLogged: Boolean;
     FCorrectionTableSavedLogged: Boolean;
     FGridCoefs: TGrid;
     FButtonCoefAdd: TButton;
     FButtonCoefDelete: TButton;
     FButtonCoefClear: TButton;
     FCoefsTabInitialized: Boolean;
     FSkipPointDeleteConfirm: Boolean;
     FPopupMenuGridPointsHeader: TPopupMenu;
     FMenuItemGridPointsDisplay: TMenuItem;
     FClipboardPoint: TDevicePoint;
     FPointSortColumn: Integer;
     FPointSortAscending: Boolean;

     function ResolveDeviceType(out ARepo: TTypeRepository): TDeviceType;
     procedure ApplyMassMode;
     procedure ApplyVolumeMode;
     procedure ApplyMeasuredDimension;
     procedure ApplyOutputType;

     procedure FillSpillageStopVolume;
     procedure FillSpillageStopMass;
     procedure PopulateSpillageStopCombo(const ADim: TMeasuredDimension);
     function  GetStopVolumeCaption(const ADim: TMeasuredDimension): string;
     function  SpillageStopValueToItemIndex(const AValue: Integer): Integer;
     function  SpillageStopItemIndexToValue(const AIndex: Integer): Integer;
     procedure FillConversionCoefVolume;
     procedure FillConversionCoefMass;
     function IsFlowMeterOrScales: Boolean;
     function MeasuredDimensionByItemIndex(const AIndex: Integer): TMeasuredDimension;
     function ItemIndexByMeasuredDimension(const ADim: TMeasuredDimension): Integer;
     procedure UpdateMeasuredDimensionCombo;

     function GetDisplayedCoef: Double;
     procedure RecalcDevicePointsCoef;
     procedure RefreshDeviceTypeReference;

     procedure UpdateUIFromDevice;
     procedure UpdateUICoef;
     procedure UpdateUIFreq;
     procedure UpdateUnitsCombo;
     procedure InitCategoryComboEdit;
     procedure UpdatePointsGrid;
     procedure SetModified;
     procedure FlushPendingChanges;
     procedure RefreshDigitalLibraries;
     function FindDigitalLibraryIndex(const AModuleName: string): Integer;
     function SelectedDigitalLibraryName(ACombo: TComboBox): string;
     procedure SyncDigitalInterfaceCopy;
     procedure DigitalInterfaceOriginalChange(Sender: TObject);
     procedure DigitalInterfaceCopyChange(Sender: TObject);
     procedure DigitalInterfaceAddressExit(Sender: TObject);
     procedure UpdateDigitalInterfaceFromUI;
     function DeviceChanged: Boolean;
     procedure CopyDeviceMeasurements(ASource, ADest: TDevice);

     procedure CloseEditor(ASave: Boolean);
     function   GetSelectedPoint: TDevicePoint;
     function GetPointByVisibleRow(ARow: Integer): TDevicePoint;
     procedure UpdateQmaxQmin;
     procedure SortPoints;
     procedure CreateGridPointsHeaderMenu;
     { Registers DeviceEdit point columns for persistent manual width control. }

     procedure InitCoefsTab;
     procedure UpdateCoefTablesCombo;
     function GetCalibrCoefTableCaption(ATable: TCalibrCoefTable): string;
     function GetSelectedCalibrCoefTable: TCalibrCoefTable;
     procedure LogCorrectionTable(const AEventName: string;
       ATable: TCalibrCoefTable; const AExtra: string = '');
     procedure ComboCoefTableChange(Sender: TObject);
     procedure UpdateCoefsGrid;
     function GetCoefByVisibleRow(ARow: Integer): TCalibrCoefItem;
     procedure GridCoefsGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
     procedure GridCoefsSetValue(Sender: TObject; const ACol, ARow: Integer; const Value: TValue);
     procedure ButtonCoefAddClick(Sender: TObject);
     procedure ButtonCoefDeleteClick(Sender: TObject);
     procedure ButtonCoefClearClick(Sender: TObject);
     procedure GridCoefsKeyDown(Sender: TObject; var Key: Word; var KeyChar: Char;
       Shift: TShiftState);

     procedure  UpdateComboEditDN;

  protected
  public
    { Public declarations }
     procedure LoadDevice(ADevice: TDevice);
     procedure WriteDeviceEditActionLog(const AAction: string; ADevice: TDevice; const ADetails: string = '');
  end;

var
  FormDeviceEditor: TFormDeviceEditor;

implementation
 uses
  uAppServices,
  uPluginManager;

{$R *.fmx}

procedure PopulateSpillageTypeCombo(ACombo: TComboBox);
var
  SpillageType: ESpillageType;
begin
  if ACombo = nil then
    Exit;

  ACombo.Items.BeginUpdate;
  try
    ACombo.Items.Clear;
    for SpillageType in CSpillageTypeList do
      ACombo.Items.Add(GetSpillageTypeStr(SpillageType));
  finally
    ACombo.Items.EndUpdate;
  end;
end;

function SpillageTypeValueToItemIndex(const AValue: Integer): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := Low(CSpillageTypeList) to High(CSpillageTypeList) do
    if Ord(CSpillageTypeList[I]) = AValue then
      Exit(I);
end;

function SpillageTypeItemIndexToValue(const AIndex: Integer): Integer;
begin
  if (AIndex >= Low(CSpillageTypeList)) and (AIndex <= High(CSpillageTypeList)) then
    Result := Ord(CSpillageTypeList[AIndex])
  else
    Result := Ord(spUnknown);
end;


const
  CPointFlowSourceTypeList: array[0..2] of EPointFlowSourceType = (
    fstNone,
    fstPump,
    fstExternal
  );

procedure PopulateFlowSourceColumn(AColumn: TPopupColumn);
var
  FlowSourceType: EPointFlowSourceType;
begin
  if AColumn = nil then
    Exit;

  AColumn.Items.BeginUpdate;
  try
    AColumn.Items.Clear;
    for FlowSourceType in CPointFlowSourceTypeList do
      AColumn.Items.Add(TDevicePoint.GetPointFlowSourceTypeText(FlowSourceType));
  finally
    AColumn.Items.EndUpdate;
  end;
end;


function TFormDeviceEditor.ResolveDeviceType(out ARepo: TTypeRepository): TDeviceType;
var
  RepoName: string;
  Repo: TTypeRepository;
begin
  Result := nil;
  ARepo := nil;

  if (AppServices.DataManager = nil) or (FDevice = nil) then
    Exit;

  RepoName := Trim(FDevice.DeviceTypeRepo);
  if RepoName = '' then
    RepoName := Trim(FDevice.RepoTypeName);

  if RepoName <> '' then
  begin
    Repo := AppServices.DataManager.FindTypeRepositoryByName(RepoName);
    if Repo <> nil then
    begin
      if FDevice.DeviceTypeUUID <> '' then
        Result := Repo.FindTypeByUUID(FDevice.DeviceTypeUUID);

      if (Result = nil) and (FDevice.DeviceTypeName <> '') then
        Result := Repo.FindTypeByName(FDevice.DeviceTypeName);

      if Result <> nil then
      begin
        ARepo := Repo;
        Exit;
      end;
    end;
  end;

  Result := AppServices.DataManager.FindType(
    FDevice.DeviceTypeUUID,
    FDevice.DeviceTypeName,
    ARepo
  );
end;

function FlowSourceTypeValueToItemIndex(const AValue: Integer): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := Low(CPointFlowSourceTypeList) to High(CPointFlowSourceTypeList) do
    if Ord(CPointFlowSourceTypeList[I]) = AValue then
      Exit(I);
end;

function FlowSourceTypeItemIndexToValue(const AIndex: Integer): Integer;
begin
  if (AIndex >= Low(CPointFlowSourceTypeList)) and (AIndex <= High(CPointFlowSourceTypeList)) then
    Result := Ord(CPointFlowSourceTypeList[AIndex])
  else
    Result := Ord(fstNone);
end;

procedure DecodeSpillageType(const AMode: ESpillageType; out ASpillageType, AEtalonType: Integer);
begin
  case AMode of
    spCompareNoStop:
      begin
        ASpillageType := Integer(stWithoutStop);
        AEtalonType := Integer(etCompare);
      end;
    spWeightNoStop:
      begin
        ASpillageType := Integer(stWithoutStop);
        AEtalonType := Integer(etWeight);
      end;
    spCompareStop:
      begin
        ASpillageType := Integer(stWithStop);
        AEtalonType := Integer(etCompare);
      end;
    spWeightStop:
      begin
        ASpillageType := Integer(stWithStop);
        AEtalonType := Integer(etWeight);
      end;
  else
    begin
      ASpillageType := Integer(stWithoutStop);
      AEtalonType := Integer(etAuto);
    end;
  end;
end;

function EncodeSpillageType(const ASpillageType, AEtalonType: Integer): ESpillageType;
begin
  if AEtalonType = Integer(etAuto) then
    Exit(spAuto);

  if ASpillageType = Integer(stWithStop) then
  begin
    if AEtalonType = Integer(etWeight) then
      Exit(spWeightStop)
    else
      Exit(spCompareStop);
  end;

  if AEtalonType = Integer(etWeight) then
    Result := spWeightNoStop
  else if AEtalonType = Integer(etCompare) then
    Result := spCompareNoStop
  else
    Result := spAuto;
end;

procedure TFormDeviceEditor.ApplyMeasuredDimension;
var
  Dim: TMeasuredDimension;
  ALoading:Boolean;
begin
  if FDevice = nil then
    Exit;
  ALoading:=FLoading;
  FLoading := True;
  try
    {----------------------------------}
    { Синхронизация ComboBox }
    {----------------------------------}
    UpdateMeasuredDimensionCombo;
    cbMeasuredDimension.ItemIndex := ItemIndexByMeasuredDimension(
      TMeasuredDimension(FDevice.MeasuredDimension)
    );
    if cbMeasuredDimension.ItemIndex < 0 then
    begin
      if cbMeasuredDimension.Items.Count > 0 then
      begin
        cbMeasuredDimension.ItemIndex := 0;
        FDevice.MeasuredDimension := Ord(MeasuredDimensionByItemIndex(0));
      end
      else
        Exit;
    end;

    Dim := TMeasuredDimension(FDevice.MeasuredDimension);
    FDevice.SetDimensions;
    UpdateUnitsCombo;
    cbMeasuredDimension.Hint := cbMeasuredDimension.Text;

    // ==================================================
    // СБРОС ЗАГОЛОВКОВ
    // ==================================================
    StringColumnPointQ.Header      := '';
    StringColumnPointVolume.Header := '';

    // ==================================================
    // КРИТЕРИЙ ОСТАНОВКИ (cbSpillageStop)
    // ==================================================
    PopulateSpillageStopCombo(Dim);
    cbSpillageStop.ItemIndex := SpillageStopValueToItemIndex(FDevice.SpillageStop);

    // ==================================================
    // ОСНОВНАЯ ЛОГИКА ПО ИЗМЕРЯЕМОЙ ВЕЛИЧИНЕ
    // ==================================================
    case Dim of

      // --------------------------------------------------
      // ОБЪЁМНЫЙ РАСХОД / ОБЪЁМ
      // --------------------------------------------------
      mdVolumeFlow,
      mdVolume:
        ApplyVolumeMode;

      // --------------------------------------------------
      // МАССОВЫЙ РАСХОД / МАССА
      // --------------------------------------------------
      mdMassFlow,
      mdMass:
        ApplyMassMode;

      // --------------------------------------------------
      // СКОРОСТЬ
      // --------------------------------------------------
      mdSpeed:
        begin
          StringColumnPointQ.Header := 'V, м/с';
        end;

      // --------------------------------------------------
      // ТЕПЛОТА
      // --------------------------------------------------
      mdHeat:
        begin
          StringColumnPointQ.Header      := 'Q, Гкал/ч';
          StringColumnPointVolume.Header := 'E, Гкал';
        end;
    end;

    // ==================================================
    // ОБНОВЛЕНИЕ ТАБЛИЦ
    // ==================================================
    UpdateQmaxQmin;
    UpdateUIFreq;
    RecalcDevicePointsCoef;
    UpdatePointsGrid;

  finally
    FLoading := ALoading;
  end;
end;

function TFormDeviceEditor.IsFlowMeterOrScales: Boolean;
var
  C: TDeviceCategory;
begin
  Result := False;

  if (FDevice = nil) or (AppServices.DataManager = nil) then
    Exit;

  C := AppServices.DataManager.FindCategoryByID(FDevice.Category);
  if C = nil then
    Exit;

  Result := C.StdCategory in [
    mftMassFlowmeterType,
    mftVolumeFlowmeterType,
    mftWeightsType
  ];
end;

function TFormDeviceEditor.MeasuredDimensionByItemIndex(
  const AIndex: Integer): TMeasuredDimension;
var
  S: string;
begin
  Result := mdUnknown;

  if (AIndex < 0) or (AIndex >= cbMeasuredDimension.Items.Count) then
    Exit;

  S := cbMeasuredDimension.Items[AIndex];

  if SameText(S, 'Объемный расход') then
    Result := mdVolumeFlow
  else if SameText(S, 'Массовый расход') then
    Result := mdMassFlow
  else if SameText(S, 'Объем') then
    Result := mdVolume
  else if SameText(S, 'Масса') then
    Result := mdMass
  else if SameText(S, 'Скорость') then
    Result := mdSpeed
  else if SameText(S, 'Теплота') then
    Result := mdHeat;
end;

function TFormDeviceEditor.ItemIndexByMeasuredDimension(
  const ADim: TMeasuredDimension): Integer;
var
  I: Integer;
begin
  Result := -1;

  for I := 0 to cbMeasuredDimension.Items.Count - 1 do
    if MeasuredDimensionByItemIndex(I) = ADim then
      Exit(I);
end;

procedure TFormDeviceEditor.UpdateMeasuredDimensionCombo;
var
  OldDim, NewDim: TMeasuredDimension;
  C: TDeviceCategory;
  StdCategory: EStdCategory;
  CategoryDim: TMeasuredDimension;
begin
  if FDevice = nil then
    Exit;

  OldDim := TMeasuredDimension(FDevice.MeasuredDimension);
  StdCategory := mftUnknownType;
  CategoryDim := mdUnknown;
  if AppServices.DataManager <> nil then
  begin
    C := AppServices.DataManager.FindCategoryByID(FDevice.Category);
    if C <> nil then
    begin
      StdCategory := C.StdCategory;
      CategoryDim := C.MeasuredDimension;
    end;
  end;

  cbMeasuredDimension.Items.BeginUpdate;
  try
    cbMeasuredDimension.Items.Clear;
    case StdCategory of
      mftWeightsType:
        cbMeasuredDimension.Items.Add('Масса');
      mftTankType:
        cbMeasuredDimension.Items.Add('Объем');
      mftUnknownType, mftUserType:
        begin
          cbMeasuredDimension.Items.Add('Объемный расход');
          cbMeasuredDimension.Items.Add('Массовый расход');
          cbMeasuredDimension.Items.Add('Объем');
          cbMeasuredDimension.Items.Add('Масса');
          cbMeasuredDimension.Items.Add('Скорость');
          cbMeasuredDimension.Items.Add('Теплота');
        end;
    else
      case CategoryDim of
        mdSpeed:
          cbMeasuredDimension.Items.Add('Скорость');
        mdHeat:
          begin
            cbMeasuredDimension.Items.Add('Объемный расход');
            cbMeasuredDimension.Items.Add('Теплота');
          end;
      else
        begin
          cbMeasuredDimension.Items.Add('Объемный расход');
          cbMeasuredDimension.Items.Add('Массовый расход');
        end;
      end;
    end;
  finally
    cbMeasuredDimension.Items.EndUpdate;
  end;

  cbMeasuredDimension.ItemIndex := ItemIndexByMeasuredDimension(OldDim);
  if (cbMeasuredDimension.ItemIndex < 0) and (cbMeasuredDimension.Items.Count > 0) then
  begin
    cbMeasuredDimension.ItemIndex := 0;
    NewDim := MeasuredDimensionByItemIndex(0);
    if TMeasuredDimension(FDevice.MeasuredDimension) <> NewDim then
    begin
      FDevice.MeasuredDimension := Ord(NewDim);
      FDevice.Units := 0;
      FDevice.SetDimensions;
      FDevice.State := osModified;
    end;
  end;
end;

procedure TFormDeviceEditor.UpdateUnitsCombo;
var
  I,Num: Integer;
begin
  num:=  ComboBoxUnits.ItemIndex;
  ComboBoxUnits.Items.Clear;

  if (FDevice = nil) or (FDevice.Dimensions = nil) then
  begin
    ComboBoxUnits.ItemIndex := -1;
    Exit;
  end;

  for I := 0 to FDevice.Dimensions.Count - 1 do
    ComboBoxUnits.Items.Add(FDevice.Dimensions[I].Name);

  if (FDevice.Units >= 0) and (FDevice.Units < ComboBoxUnits.Items.Count) then
    ComboBoxUnits.ItemIndex := FDevice.Units
  else if (num>0) and  (num < ComboBoxUnits.Items.Count)  then
     ComboBoxUnits.ItemIndex :=num
  else if (num>0) and  (num > ComboBoxUnits.Items.Count)  then
     ComboBoxUnits.ItemIndex :=ComboBoxUnits.Items.Count - 1
  else if ComboBoxUnits.Items.Count > 0 then
    ComboBoxUnits.ItemIndex := 0
  else
    ComboBoxUnits.ItemIndex := -1;

  ComboBoxUnits.Hint := ComboBoxUnits.Text;
end;

procedure TFormDeviceEditor.ApplyVolumeMode;
begin
  FDevice.SetDimensions;
  // ===== Поверочные точки =====
  StringColumnPointQ.Header      := 'Q, ' + FDevice.GetDimensionName;
  StringColumnPointVolume.Header := 'V, л';
  Label47.Text := 'Qmax (Макс расход), ' + FDevice.GetDimensionName;
  Label49.Text := 'Qmin (Мин расход), ' + FDevice.GetDimensionName;
  Label7.Text := 'Qnom (Норм расход), ' + FDevice.GetDimensionName;
  Label4.Text := 'Qtr (Переход расход), ' + FDevice.GetDimensionName;
  Label38.Text := 'Расход, QF, ' + FDevice.GetDimensionName;

  // ===== Критерий остановки =====
  FillSpillageStopVolume;

  // ===== Представление коэффициента =====
  FillConversionCoefVolume;
end;


procedure TFormDeviceEditor.WriteDeviceEditActionLog(const AAction: string; ADevice: TDevice; const ADetails: string);
var
  Details: string;
begin
  if (ADevice = nil) or (ProtocolManager = nil) then Exit;
  Details := Format('Action=%s; Form=%s; Object=%s; UUID=%s; Name=%s; Serial=%s; TypeUUID=%s; TypeName=%s; Time=%s',
    [AAction, 'fuDeviceEdit', 'Device', string(ADevice.UUID), ADevice.Name, ADevice.SerialNumber,
     string(ADevice.DeviceTypeUUID), ADevice.DeviceTypeName, FormatDateTime('dd.mm.yyyy hh:nn:ss', Now)]);
  if Trim(ADetails) <> '' then Details := Details + '; ' + ADetails;
  ProtocolManager.AddMessage(pcInfo, psForm, 'DeviceAction', 'Действие с прибором', Details);
end;

procedure TFormDeviceEditor.CopyDeviceMeasurements(ASource, ADest: TDevice);
var
  Session: TSessionSpillage;
  NewSession: TSessionSpillage;
  Spillage: TPointSpillage;
  NewSpillage: TPointSpillage;
begin
  if (ASource = nil) or (ADest = nil) then
    Exit;

  ADest.Sessions.Clear;
  if ASource.Sessions <> nil then
    for Session in ASource.Sessions do
    begin
      if Session = nil then
        Continue;
      NewSession := TSessionSpillage.Create(Session.DeviceUUID);
      NewSession.Assign(Session);
      ADest.Sessions.Add(NewSession);
    end;

  ADest.Spillages.Clear;
  if ASource.Spillages <> nil then
    for Spillage in ASource.Spillages do
    begin
      if Spillage = nil then
        Continue;
      NewSpillage := TPointSpillage.Create(Spillage.SessionID);
      NewSpillage.Assign(Spillage);
      ADest.Spillages.Add(NewSpillage);
    end;
end;

procedure TFormDeviceEditor.btnCancelClick(Sender: TObject);
var
  Res: TModalResult;
begin
  btnCancel.ModalResult := mrNone;
  FlushPendingChanges;

  if DeviceChanged then
  begin
    Res := MessageDlg(
      'Есть несохранённые изменения. Сохранить перед выходом?',
      TMsgDlgType.mtConfirmation,
      [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo, TMsgDlgBtn.mbCancel],
      0
    );

    case Res of
      mrYes:
        ModalResult := mrOk;

      mrNo:
        begin
          WriteDeviceEditActionLog('Редактирование прибора отменено', FDevice);
          ModalResult := mrCancel;
        end;

      mrCancel:
        ModalResult := mrNone;
    end;
  end
  else
    ModalResult := mrCancel;
end;

procedure TFormDeviceEditor.btnOKClick(Sender: TObject);
begin
  { Гарантируем фиксацию значений даже если OnExit у поля не сработал до нажатия OK }
  EditQmaxExit(EditQmax);
  EditQnomExit(EditQnom);
  EditQminExit(EditQmin);
  EditQtrExit(EditQtr);
  EditTempExit(EditTemp);
  ModalResult := mrOk;
end;

procedure TFormDeviceEditor.ButtonPointAddClick(Sender: TObject);
var
  NewP: TDevicePoint;
  AccClass: Double;
begin
  if (FDevice = nil) or (FDevice.Points = nil) then
    Exit;

  {-----------------------------------------------------}
  { Создаём НОВУЮ точку прибора }
  {-----------------------------------------------------}
  NewP := FDevice.AddPoint;

  {-----------------------------------------------------}
  { Имя и расход }
  {-----------------------------------------------------}
  if NewP.FlowRate < 1 then
    NewP.Name := Format('%g · Qmax', [NewP.FlowRate])
  else
    NewP.Name := 'Qmax';

  {-----------------------------------------------------}
  { Базовые параметры }
  {-----------------------------------------------------}
  NewP.LimitImp  := 10000;
  NewP.LimitTime := 52;
  NewP.SpillageStop := FDevice.SpillageStop;
  DecodeSpillageType(ESpillageType(SpillageTypeItemIndexToValue(cbSpillageType.ItemIndex)), NewP.SpillageType, NewP.EtalonType);
  NewP.Pause     := 10;
  NewP.Pressure  := 0;
  NewP.Temp      := 0;

  {-----------------------------------------------------}
  { Класс точности → погрешности }
  {-----------------------------------------------------}
  AccClass := ParseAccuracyClass(EditAccuracyClass.Text);

  { Погрешность прибора }
  NewP.Error := AccClass;

  { Погрешность задания расхода }
  if AccClass > 1 then
    NewP.FlowAccuracy := '±10%'
  else if AccClass >= 0.5 then
    NewP.FlowAccuracy := '±5%'
  else
    NewP.FlowAccuracy := '±2%';

  {-----------------------------------------------------}
  { Повторы }
  {-----------------------------------------------------}
  NewP.RepeatsProtocol := Max(FDevice.RepeatsProtocol, 1);
  NewP.Repeats := Max(FDevice.RepeatsProtocol, 1);


  {-----------------------------------------------------}
  { Обновляем таблицу }
  {-----------------------------------------------------}
  UpdatePointsGrid;

  {-----------------------------------------------------}
  { Выделяем новую точку }
  {-----------------------------------------------------}
  if GridPoints.RowCount > 0 then
    GridPoints.Selected := GridPoints.RowCount - 1;

  SetModified;
end;

function TFormDeviceEditor.GetSelectedPoint: TDevicePoint;
var
  VisibleIndex: Integer;
  i, VisibleCounter: Integer;
  SelectedRow: Integer;
begin
    Result := nil;
  SelectedRow := GridPoints.Selected;
  if (FDevice = nil) then
    Exit;

  if GridPoints.Row < 0 then
    Exit;

    if SelectedRow < 0 then
    Exit;


  VisibleIndex := SelectedRow;
  VisibleCounter := -1;

  for i := 0 to FDevice.Points.Count - 1 do
  begin
    if FDevice.Points[i].State <> osDeleted then
    begin
      Inc(VisibleCounter);

      if VisibleCounter = VisibleIndex then
      begin
        Result := FDevice.Points[i];
        Exit;
      end;
    end;
  end;
end;


procedure TFormDeviceEditor.ButtonPointDeleteClick(Sender: TObject);
var
  Point: TDevicePoint;
  PointIdx: Integer;
  SelRow: Integer;
begin
  if FDevice = nil then
    Exit;

  SelRow := GridPoints.Selected;
  if SelRow < 0 then
    SelRow := GridPoints.Row;
  if SelRow < 0 then
    Exit;

  { Явно подсвечиваем строку для удаления }
  GridPoints.Row := SelRow;
  GridPoints.Selected := SelRow;

  Point := GetSelectedPoint;  // ← твой метод получения выбранной точки

  if Point = nil then
    Exit;

  if not FSkipPointDeleteConfirm then
  begin
    if MessageDlg(
         'Удалить выбранную точку?',
         TMsgDlgType.mtWarning,
         [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo],
         0
       ) <> mrYes then
      Exit;

    FSkipPointDeleteConfirm := True;
  end;

  {----------------------------------}
  { Если точка новая — удаляем физически }
  {----------------------------------}
  if Point.State = osNew then
  begin
    PointIdx := FDevice.Points.IndexOf(Point);
    if PointIdx >= 0 then
      FDevice.Points.Delete(PointIdx);
  end
  else
  begin
    {----------------------------------}
    { Если точка существующая — помечаем }
    {----------------------------------}
    Point.State := osDeleted;
  end;
  SetModified;

  GridPoints.Row := -1;

  UpdatePointsGrid;  // обновить UI
end;

procedure TFormDeviceEditor.GridPointsKeyDown(Sender: TObject; var Key: Word;
  var KeyChar: Char; Shift: TShiftState);
begin
  if Key = vkDelete then
  begin
    ButtonPointDeleteClick(ButtonPointDelete);
    Key := 0;
    KeyChar := #0;
  end;
end;

procedure TFormDeviceEditor.ButtonPointsClearClick(Sender: TObject);
var
  I: Integer;
  P: TDevicePoint;
begin
  if (FDevice = nil) or (FDevice.Points = nil) or (FDevice.Points.Count = 0) then
    Exit;

  for I := FDevice.Points.Count - 1 downto 0 do
  begin
    P := FDevice.Points[I];
    if P.State = osNew then
      FDevice.Points.Delete(I)
    else
      P.State := osDeleted;
  end;

  GridPoints.Row := -1;
  UpdatePointsGrid;
  SetModified;
end;

procedure TFormDeviceEditor.ApplyMassMode;
begin
  FDevice.SetDimensions;
  // ===== Поверочные точки =====
  StringColumnPointQ.Header      := 'Q, ' + FDevice.GetDimensionName;
  StringColumnPointVolume.Header := 'M, кг';
  Label47.Text := 'Макс расход, ' + FDevice.GetDimensionName;
  Label49.Text := 'Мин расход, ' + FDevice.GetDimensionName;
  Label38.Text := 'Расход, QF, ' + FDevice.GetDimensionName;

  // ===== Критерий остановки =====
  FillSpillageStopMass;

  // ===== Представление коэффициента =====
  FillConversionCoefMass;
end;

procedure TFormDeviceEditor.FillSpillageStopVolume;
begin
  PopulateSpillageStopCombo(mdVolume);
  cbSpillageStop.ItemIndex := SpillageStopValueToItemIndex(FDevice.SpillageStop);
end;

procedure TFormDeviceEditor.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
      FreeAndNil(FDevice);      // уничтожаем клон
      FreeAndNil(FLoadedDeviceSnapshot);
      FreeAndNil(FClipboardPoint);
      FOriginalDevice := nil;
end;

procedure TFormDeviceEditor.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
var
  OldUUID: string;
  MeasurementsSnapshot: TDevice;
  Repo: TDeviceRepository;
  CandidateRepo: TDeviceRepository;
  RegisteredDevice: TDevice;
  ExpectedFreq: Double;
begin
  CanClose := True;
  FlushPendingChanges;

  try
    if ModalResult = mrOk then
    begin
      { Freq and QF are authoritative.  Normalize the stored coefficient
        before persistence, including any discrepancy larger than integer
        frequency rounding. }
      if (FDevice <> nil) and (FDevice.Freq > 0) and
         (FDevice.FreqFlowRate > 0) then
      begin
        ExpectedFreq := FDevice.FlowRateToFrequency(
          FDevice.FreqFlowRate, FDevice.Coef);
        if Abs(ExpectedFreq - FDevice.Freq) > 0.5 then
          FDevice.Coef := FDevice.FrequencyAndFlowRateToCoefficient(
            FDevice.Freq, FDevice.FreqFlowRate);
        RecalcDevicePointsCoef;
        UpdatePointsGrid;
      end;

      {----------------------------------}
      { Нажали OK }
      {----------------------------------}

      if FOriginalDevice <> nil then
      begin
        { редактирование существующего }
        OldUUID := FOriginalDevice.UUID;
        MeasurementsSnapshot := nil;
        Repo := nil;

        { The active repository can change while the editor is open
          (for example after selecting a device type). Save the device
          to the repository that actually owns the original object. }
        for CandidateRepo in AppServices.DataManager.DeviceRepositories do
        begin
          if (CandidateRepo = nil) or (CandidateRepo.Devices = nil) then
            Continue;

          for RegisteredDevice in CandidateRepo.Devices do
            if RegisteredDevice = FOriginalDevice then
            begin
              Repo := CandidateRepo;
              Break;
            end;

          if Repo <> nil then
            Break;
        end;

        { Compatibility fallback for a device that was not registered
          in an in-memory repository list. }
        if Repo = nil then
          AppServices.DataManager.FindDevice(OldUUID, Repo);

        if Repo = nil then
          raise Exception.CreateFmt(
            'Не найдена база прибора UUID=%s', [OldUUID]);

        try
          if ((FOriginalDevice.Sessions = nil) or (FOriginalDevice.Sessions.Count = 0)) and
             ((FOriginalDevice.Spillages = nil) or (FOriginalDevice.Spillages.Count = 0)) then
          begin
            Repo.LoadSpillageSessionsByDevice(OldUUID);
            Repo.LoadSpillagesByDevice(OldUUID);
          end;

          MeasurementsSnapshot := FOriginalDevice.Clone;
          FDevice.State:=osModified;
          FOriginalDevice.Assign(FDevice, True);
          FOriginalDevice.UUID := OldUUID;
          CopyDeviceMeasurements(MeasurementsSnapshot, FOriginalDevice);
          //FOriginalDevice.State := osModified;
          if not Repo.UpdateDevice(FOriginalDevice) then
            raise Exception.Create('Ошибка сохранения прибора');
        finally
          MeasurementsSnapshot.Free;
        end;
        if not FTypeChangedDuringEdit then
          WriteDeviceEditActionLog('Сохранён прибор', FOriginalDevice);
      end
      else
      begin
        { новый прибор }
        AppServices.DataManager.ActiveDeviceRepo.SaveDevice(FDevice);
        if not FTypeChangedDuringEdit then
          WriteDeviceEditActionLog('Сохранён прибор', FDevice);
      end;

      if (FDevice <> nil) and (FDevice.CalibrCoefTables <> nil) and
         (FDevice.CalibrCoefTables.Count > 0) and
         not FCorrectionTableSavedLogged then
      begin
        LogCorrectionTable('DeviceCorrectionTableSaved',
          FDevice.CalibrCoefTables[0]);
        FCorrectionTableSavedLogged := True;
      end;

      if not SameText(FInitialTypeUUID, string(FDevice.DeviceTypeUUID)) then
      begin
        FTypeChangedDuringEdit := True;
        WriteDeviceEditActionLog('Изменен тип прибора', FDevice,
          'OldTypeUUID=' + FInitialTypeUUID + '; NewTypeUUID=' + string(FDevice.DeviceTypeUUID));
      end;
    end
    else if ModalResult = mrCancel then
    begin
      {----------------------------------}
      { Нажали Отмена }
      {----------------------------------}
      { Ничего не сохраняем. Редактор работает с клоном FDevice, поэтому
        оригинальный прибор не трогаем: Assign из снимка пересоздаёт точки
        и разрывает уже загруженные связи сессий/измерений. }
    end;

  except
    on E: Exception do
    begin
      CanClose := False;
      ShowMessage('Ошибка сохранения: ' + E.Message);
    end;
  end;
end;

procedure TFormDeviceEditor.FillSpillageStopMass;
begin
  PopulateSpillageStopCombo(mdMass);
  cbSpillageStop.ItemIndex := SpillageStopValueToItemIndex(FDevice.SpillageStop);
end;

function TFormDeviceEditor.GetStopVolumeCaption(const ADim: TMeasuredDimension): string;
begin
  case ADim of
    mdVolumeFlow,
    mdVolume:
      Result := 'Объем, л';
    mdMassFlow,
    mdMass:
      Result := 'Масса, кг';
    mdSpeed:
      Result := 'Скорость';
    mdHeat:
      Result := 'Теплота';
  else
    Result := 'Объем/масса';
  end;
end;

procedure TFormDeviceEditor.PopulateSpillageStopCombo(const ADim: TMeasuredDimension);
var
  VolumeCaption: string;
begin
  VolumeCaption := GetStopVolumeCaption(ADim);
  cbSpillageStop.Items.BeginUpdate;
  try
    cbSpillageStop.Items.Clear;
    cbSpillageStop.Items.Add('Время');
    cbSpillageStop.Items.Add('Импульсы');
    cbSpillageStop.Items.Add(VolumeCaption);
    cbSpillageStop.Items.Add('Время + импульсы');
    cbSpillageStop.Items.Add('Время + ' + LowerCase(VolumeCaption));
    cbSpillageStop.Items.Add('Импульсы + ' + LowerCase(VolumeCaption));
    cbSpillageStop.Items.Add('Время + импульсы + ' + LowerCase(VolumeCaption));
  finally
    cbSpillageStop.Items.EndUpdate;
  end;
end;

function TFormDeviceEditor.SpillageStopValueToItemIndex(const AValue: Integer): Integer;
begin
  case AValue of
    STOP_BY_TIME: Result := 0;
    STOP_BY_IMP: Result := 1;
    STOP_BY_VOLUME: Result := 2;
    STOP_BY_TIME or STOP_BY_IMP: Result := 3;
    STOP_BY_TIME or STOP_BY_VOLUME: Result := 4;
    STOP_BY_IMP or STOP_BY_VOLUME: Result := 5;
    STOP_BY_TIME or STOP_BY_IMP or STOP_BY_VOLUME: Result := 6;
  else
    Result := 0;
  end;
end;

function TFormDeviceEditor.SpillageStopItemIndexToValue(const AIndex: Integer): Integer;
begin
  case AIndex of
    0: Result := STOP_BY_TIME;
    1: Result := STOP_BY_IMP;
    2: Result := STOP_BY_VOLUME;
    3: Result := STOP_BY_TIME or STOP_BY_IMP;
    4: Result := STOP_BY_TIME or STOP_BY_VOLUME;
    5: Result := STOP_BY_IMP or STOP_BY_VOLUME;
    6: Result := STOP_BY_TIME or STOP_BY_IMP or STOP_BY_VOLUME;
  else
    Result := STOP_BY_TIME;
  end;
end;

procedure TFormDeviceEditor.FillConversionCoefVolume;
begin
  cbCoefViewType.Items.BeginUpdate;
  try
    cbCoefViewType.Items.Clear;
    cbCoefViewType.Items.Add('Имп/л');
    cbCoefViewType.Items.Add('л/имп');
  finally
    cbCoefViewType.Items.EndUpdate;
  end;

  if (FDevice <> nil) and
     (FDevice.DimensionCoef >= 0) and
     (FDevice.DimensionCoef < cbCoefViewType.Items.Count) then
    cbCoefViewType.ItemIndex := FDevice.DimensionCoef
  else
    cbCoefViewType.ItemIndex := 0;
end;

procedure TFormDeviceEditor.FillConversionCoefMass;
begin
  cbCoefViewType.Items.BeginUpdate;
  try
    cbCoefViewType.Items.Clear;
    cbCoefViewType.Items.Add('Имп/кг');
    cbCoefViewType.Items.Add('кг/имп');
  finally
    cbCoefViewType.Items.EndUpdate;
  end;

  if (FDevice <> nil) and
     (FDevice.DimensionCoef >= 0) and
     (FDevice.DimensionCoef < cbCoefViewType.Items.Count) then
    cbCoefViewType.ItemIndex := FDevice.DimensionCoef
  else
    cbCoefViewType.ItemIndex := 0;
end;

procedure TFormDeviceEditor.ApplyOutputType;
var
 Idx : integer;
begin
  if FDevice = nil then
    Exit;

  // --- выбор вкладки по имени ---
  case FDevice.OutputType of
    0: // Частота
    begin
    UpdateUIFreq;
    tcOutPutType.ActiveTab := tiFrequency;
    end;
    1: // Импульсы
    begin
    UpdateUICoef;
    tcOutPutType.ActiveTab := tiImpulse;
    end;
    2: // Напряжение
    tcOutPutType.ActiveTab := tiVoltage;
    3:  // Ток
    tcOutPutType.ActiveTab := tiCurrent;
    4:  // Интерфейс
      begin
     // =====================================================
    // == Интерфейс / библиотека
    // =====================================================
    Idx := FindDigitalLibraryIndex(FDevice.ProtocolName);
    if Idx >= 0 then
      cbLibrares.ItemIndex := Idx
    else
      cbLibrares.ItemIndex := -1;
    // =====================================================
    // == Скорость передачи
    // =====================================================
    case FDevice.BaudRate of
      2400:   cbBaudRate.ItemIndex := 0;
      4800:   cbBaudRate.ItemIndex := 1;
      9600:   cbBaudRate.ItemIndex := 2;
      19200:  cbBaudRate.ItemIndex := 3;
      115200: cbBaudRate.ItemIndex := 4;
    else
      cbBaudRate.ItemIndex := -1;
    end;

    // =====================================================
    // == Четность
    // =====================================================
    if (FDevice.Parity >= 0) and (FDevice.Parity < cbParity.Items.Count) then
      cbParity.ItemIndex := FDevice.Parity
    else
      cbParity.ItemIndex := 0;

    // =====================================================
    // == Адрес прибора
    // =====================================================
    if FDevice.DeviceAddress >= 0 then
      edtAddr.Text := IntToStr(FDevice.DeviceAddress)
    else
      edtAddr.Text := '';

    tcOutPutType.ActiveTab := tiInterface;
    end;
    5: // Визуальный
    begin
    // =====================================================
    // == Визуальный ввод
    // =====================================================
    if (FDevice.InputType >= 0) and (FDevice.InputType < cbInputType.Items.Count) then
      cbInputType.ItemIndex := FDevice.InputType
    else
      cbInputType.ItemIndex := 0;

    tcOutPutType.ActiveTab := tiVisual;
    end;
  end;

  // --- столбцы коэффициентов / импульсов (ТОЛЬКО точки прибора) ---
  case FDevice.OutputType of
    0, // Частота
    1: // Импульсы
      begin
        StringColumnPointImp.Visible := True;
      end;
  else
    begin
      StringColumnPointImp.Visible := False;
    end;
  end;
end;

function TFormDeviceEditor.GetDisplayedCoef: Double;
begin
  Result := 0;

  if FDevice = nil then
    Exit;

  // базовый коэффициент всегда хранится как имп/л (имп/кг)
  if FDevice.Coef <= 0 then
    Exit;

  case FDevice.DimensionCoef of
    0: // имп/л (имп/кг)
      Result := FDevice.Coef;

    1: // л/имп (кг/имп)
      Result := 1 / FDevice.Coef;
  else
    Result := FDevice.Coef;
  end;
end;

procedure TFormDeviceEditor.InitCoefsTab;

  { Creates one coefficient column with a stable persistent identity. }
  function NewCol(const AName, AHeader: string;
    const AWidth: Single): TStringColumn;
  begin
    Result := TStringColumn.Create(FGridCoefs);
    Result.Name := AName;
    Result.Header := AHeader;
    Result.Width := AWidth;
    Result.Parent := FGridCoefs;
  end;
var
  LTop: TLayout;
  LButtons: TLayout;
  LInterfaceGroup: TGroupBox;
  LInterfaceRow: TLayout;
  LInterfaceLabel: TLabel;
  LInterfaceSearch: TSpeedButton;

  function NewInterfaceRow(const ACaption: string): TLayout;
  begin
    Result := TLayout.Create(Self);
    Result.Parent := LInterfaceGroup;
    Result.Align := TAlignLayout.Top;
    Result.Height := 30;
    Result.Padding.Left := 5;
    Result.Padding.Right := 5;

    LInterfaceLabel := TLabel.Create(Self);
    LInterfaceLabel.Parent := Result;
    LInterfaceLabel.Align := TAlignLayout.Left;
    LInterfaceLabel.Width := 172;
    LInterfaceLabel.Text := ACaption;
  end;
begin
  if FCoefsTabInitialized then
    Exit;

  FTabControlMain := TTabControl.Create(layRight);
  FTabControlMain.Parent := layRight;
  FTabControlMain.Align := TAlignLayout.Client;

  FTabItemDevice := TTabItem.Create(FTabControlMain);
  FTabItemDevice.Parent := FTabControlMain;
  FTabItemDevice.Text := 'Устройство';
  FTabItemDevice.Name := 'TabItemDevice';

  FTabItemCoefs := TTabItem.Create(FTabControlMain);
  FTabItemCoefs.Parent := FTabControlMain;
  FTabItemCoefs.Text := 'Коэффициенты';
  FTabItemCoefs.Name := 'TabItemCoefs';

  FTabItemDigitalInterface := TTabItem.Create(FTabControlMain);
  FTabItemDigitalInterface.Parent := FTabControlMain;
  FTabItemDigitalInterface.Text := 'Цифровой интерфейс';
  FTabItemDigitalInterface.Name := 'TabItemDigitalInterface';
  FTabItemDigitalInterface.OnClick := DigitalInterfaceCopyChange;

  { This is a separate visual copy. GroupBox4 remains in tiInterface. }
  LInterfaceGroup := TGroupBox.Create(Self);
  LInterfaceGroup.Parent := FTabItemDigitalInterface;
  LInterfaceGroup.Align := TAlignLayout.None;
  LInterfaceGroup.Position.X := 5;
  LInterfaceGroup.Position.Y := 5;
  LInterfaceGroup.Width := 333;
  LInterfaceGroup.Height := 171;
  LInterfaceGroup.Padding.Left := 5;
  LInterfaceGroup.Padding.Top := 18;
  LInterfaceGroup.Padding.Right := 5;
  LInterfaceGroup.Padding.Bottom := 5;
  LInterfaceGroup.StyleLookup := 'groupstyle';
  LInterfaceGroup.Text := 'Цифровой интерфейс';

  LInterfaceRow := NewInterfaceRow('Библиотека');
  FInterfaceLibraryCopy := TComboBox.Create(Self);
  FInterfaceLibraryCopy.Parent := LInterfaceRow;
  FInterfaceLibraryCopy.Align := TAlignLayout.Client;
  FInterfaceLibraryCopy.Margins.Top := 1;
  FInterfaceLibraryCopy.Margins.Bottom := 1;
  FInterfaceLibraryCopy.OnChange := DigitalInterfaceCopyChange;
  LInterfaceSearch := TSpeedButton.Create(Self);
  LInterfaceSearch.Parent := LInterfaceRow;
  LInterfaceSearch.Align := TAlignLayout.Right;
  LInterfaceSearch.Width := 30;
  LInterfaceSearch.StyleLookup := 'searchtoolbutton';

  LInterfaceRow := NewInterfaceRow('Скорость');
  FInterfaceBaudRateCopy := TComboBox.Create(Self);
  FInterfaceBaudRateCopy.Parent := LInterfaceRow;
  FInterfaceBaudRateCopy.Align := TAlignLayout.Client;
  FInterfaceBaudRateCopy.Margins.Top := 5;
  FInterfaceBaudRateCopy.Margins.Bottom := 5;
  FInterfaceBaudRateCopy.OnChange := DigitalInterfaceCopyChange;

  LInterfaceRow := NewInterfaceRow('Четность');
  FInterfaceParityCopy := TComboBox.Create(Self);
  FInterfaceParityCopy.Parent := LInterfaceRow;
  FInterfaceParityCopy.Align := TAlignLayout.Client;
  FInterfaceParityCopy.Margins.Top := 5;
  FInterfaceParityCopy.Margins.Bottom := 5;
  FInterfaceParityCopy.OnChange := DigitalInterfaceCopyChange;

  LInterfaceRow := NewInterfaceRow('Адрес');
  FInterfaceAddressCopy := TEdit.Create(Self);
  FInterfaceAddressCopy.Parent := LInterfaceRow;
  FInterfaceAddressCopy.Align := TAlignLayout.Client;
  FInterfaceAddressCopy.Margins.Top := 5;
  FInterfaceAddressCopy.Margins.Bottom := 5;
  FInterfaceAddressCopy.TextPrompt := 'Адрес прибора';
  FInterfaceAddressCopy.OnExit := DigitalInterfaceAddressExit;

  cbLibrares.OnChange := DigitalInterfaceOriginalChange;
  cbBaudRate.OnChange := DigitalInterfaceOriginalChange;
  cbParity.OnChange := DigitalInterfaceOriginalChange;
  edtAddr.OnExit := DigitalInterfaceAddressExit;

  grpWorkShedule.Parent := FTabItemDevice;
  grpWorkShedule.Align := TAlignLayout.Top;

  GroupBox6.Parent := FTabItemDevice;
  GroupBox6.Align := TAlignLayout.Top;

  LTop := TLayout.Create(FTabItemCoefs);
  LTop.Parent := FTabItemCoefs;
  LTop.Align := TAlignLayout.Top;
  LTop.Height := 42;
  LTop.Padding.Left := 8;
  LTop.Padding.Right := 8;
  LTop.Padding.Top := 6;
  LTop.Padding.Bottom := 6;

  // ComboBox selects one table from CalibrCoefTables; using CalibrCoefTable alone
  // would always show only the first table in the collection.
  LButtons := TLayout.Create(LTop);
  LButtons.Parent := LTop;
  LButtons.Align := TAlignLayout.Right;
  LButtons.Width := 380;

  FButtonCoefAdd := TButton.Create(LButtons);
  FButtonCoefAdd.Parent := LButtons;
  FButtonCoefAdd.Align := TAlignLayout.Left;
  FButtonCoefAdd.Width := 120;
  FButtonCoefAdd.Text := 'Добавить';
  FButtonCoefAdd.OnClick := ButtonCoefAddClick;

  FButtonCoefDelete := TButton.Create(LButtons);
  FButtonCoefDelete.Parent := LButtons;
  FButtonCoefDelete.Align := TAlignLayout.Left;
  FButtonCoefDelete.Width := 120;
  FButtonCoefDelete.Text := 'Удалить';
  FButtonCoefDelete.OnClick := ButtonCoefDeleteClick;

  FButtonCoefClear := TButton.Create(LButtons);
  FButtonCoefClear.Parent := LButtons;
  FButtonCoefClear.Align := TAlignLayout.Left;
  FButtonCoefClear.Width := 140;
  FButtonCoefClear.Text := 'Очистить';
  FButtonCoefClear.OnClick := ButtonCoefClearClick;

  FComboCoefTable := TComboBox.Create(LTop);
  FComboCoefTable.Parent := LTop;
  FComboCoefTable.Align := TAlignLayout.Client;
  FComboCoefTable.OnChange := ComboCoefTableChange;

  FGridCoefs := TGrid.Create(FTabItemCoefs);
  FGridCoefs.Name := 'GridCoefs';
  FGridCoefs.Parent := FTabItemCoefs;
  FGridCoefs.Align := TAlignLayout.Client;
  FGridCoefs.Options := FGridCoefs.Options + [TGridOption.Editing];
  FGridCoefs.OnGetValue := GridCoefsGetValue;
  FGridCoefs.OnSetValue := GridCoefsSetValue;
  FGridCoefs.OnKeyDown := GridCoefsKeyDown;

  NewCol('StringColumnCoefName', 'Наименование', 170);
  NewCol('StringColumnCoefValue', 'Value', 90);
  NewCol('StringColumnCoefArg', 'Arg', 90);
  NewCol('StringColumnCoefQFrom', 'QFrom', 90);
  NewCol('StringColumnCoefQTo', 'QTo', 90);
  NewCol('StringColumnCoefK', 'K', 90);
  NewCol('StringColumnCoefB', 'b', 90);
  FTabControlMain.ActiveTab := FTabItemDevice;
  FCoefsTabInitialized := True;
end;

function TFormDeviceEditor.GetCalibrCoefTableCaption(
  ATable: TCalibrCoefTable): string;
var
  TypeCaption: string;
  TableType: TCalibrCoefTableType;
begin
  if ATable = nil then
    Exit('');

  if not TryCalibrCoefTableType(ATable.&Type, TableType) then
    TypeCaption := 'Неизвестный тип: ' + IntToStr(ATable.&Type)
  else case TableType of
    cctReference: TypeCaption := 'Справочная таблица';
    cctMeterValueCoef: TypeCaption := 'Коэффициент прибора';
    cctMeterValueFlowRate: TypeCaption := 'Расход';
    cctMeterValueQuantity: TypeCaption := 'Количество';
    cctMeterValueDensity: TypeCaption := 'Плотность';
    cctDeviceCoefCorrection: TypeCaption := 'Коррекция коэффициента прибора';
    cctDeviceFlowRateCorrection: TypeCaption := 'Коррекция расхода прибора';
    cctDeviceQuantityCorrection: TypeCaption := 'Коррекция количества прибора';
    cctDeviceDensityCorrection: TypeCaption := 'Коррекция плотности прибора';
  end;

  Result := TypeCaption;
  if Trim(ATable.Name) <> '' then
    Result := Result + ' — ' + ATable.Name;
  if ATable.Active then
    Result := Result + ' [активная]';
  Result := Result + ', точек: ' + IntToStr(ATable.Items.Count);
end;

procedure TFormDeviceEditor.LogCorrectionTable(const AEventName: string;
  ATable: TCalibrCoefTable; const AExtra: string);
var
  Details: string;
begin
  if (ProtocolManager = nil) or (FDevice = nil) or (ATable = nil) then
    Exit;
  Details := Format('DeviceUUID=%s; TableUUID=%s; TableType=%d; PointCount=%d',
    [FDevice.UUID, ATable.UUID, ATable.&Type, ATable.Items.Count]);
  if AExtra <> '' then
    Details := Details + '; ' + AExtra;
  ProtocolManager.AddMessage(pcInfo, psForm, AEventName,
    'Таблица коррекции прибора', Details);
end;

function TFormDeviceEditor.GetSelectedCalibrCoefTable: TCalibrCoefTable;
var
  Index: Integer;
begin
  Result := nil;
  if (FDevice = nil) or (FComboCoefTable = nil) or
     (FDevice.CalibrCoefTables = nil) then
    Exit;

  Index := FComboCoefTable.ItemIndex;
  if (Index < 0) or (Index >= FDevice.CalibrCoefTables.Count) then
    Exit;

  Result := FDevice.CalibrCoefTables[Index];
end;

procedure TFormDeviceEditor.UpdateCoefTablesCombo;
var
  I, SelectedIndex: Integer;
  SelectedTable, Table: TCalibrCoefTable;
begin
  if FComboCoefTable = nil then
    Exit;

  SelectedTable := GetSelectedCalibrCoefTable;
  SelectedIndex := -1;
  FComboCoefTable.BeginUpdate;
  try
    FComboCoefTable.Items.Clear;
    if (FDevice <> nil) and (FDevice.CalibrCoefTables <> nil) then
      for I := 0 to FDevice.CalibrCoefTables.Count - 1 do
      begin
        Table := FDevice.CalibrCoefTables[I];
        FComboCoefTable.Items.Add(GetCalibrCoefTableCaption(Table));
        if Table = SelectedTable then
          SelectedIndex := I;
      end;

    if (SelectedIndex < 0) and (FDevice <> nil) and
       (FDevice.CalibrCoefTables <> nil) then
      for I := 0 to FDevice.CalibrCoefTables.Count - 1 do
      begin
        Table := FDevice.CalibrCoefTables[I];
        if Table.Active and (Table.Items.Count > 0) then
        begin
          SelectedIndex := I;
          Break;
        end;
      end;

    if (SelectedIndex < 0) and (FComboCoefTable.Items.Count > 0) then
      SelectedIndex := 0;
    FComboCoefTable.ItemIndex := SelectedIndex;
  finally
    FComboCoefTable.EndUpdate;
  end;
end;

procedure TFormDeviceEditor.ComboCoefTableChange(Sender: TObject);
begin
  // Switching the viewed table does not change device data.
  UpdateCoefsGrid;
end;

procedure TFormDeviceEditor.GridCoefsKeyDown(Sender: TObject; var Key: Word;
  var KeyChar: Char; Shift: TShiftState);
begin
  if Key = vkDelete then
  begin
    ButtonCoefDeleteClick(FButtonCoefDelete);
    Key := 0;
    KeyChar := #0;
  end;
end;

procedure TFormDeviceEditor.UpdateCoefsGrid;
var
  Table: TCalibrCoefTable;
begin
  if FGridCoefs = nil then
    Exit;

  Table := GetSelectedCalibrCoefTable;

  if Table <> nil then
    RefreshGridRowCount(FGridCoefs, Table.Items.Count, 'device-coefs')
  else
    RefreshGridRowCount(FGridCoefs, 0, 'device-coefs');
    RefreshGridValues(FGridCoefs, 'device-coefs');
end;

function TFormDeviceEditor.GetCoefByVisibleRow(ARow: Integer): TCalibrCoefItem;
var
  Table: TCalibrCoefTable;
begin
  Result := nil;

  if (FDevice = nil) or (ARow < 0) then
    Exit;

  // Every grid operation is restricted to the table selected in the ComboBox.
  Table := GetSelectedCalibrCoefTable;
  if (Table = nil) or (ARow >= Table.Items.Count) then
    Exit;

  Result := Table.Items[ARow];
end;

procedure TFormDeviceEditor.GridCoefsGetValue(Sender: TObject; const ACol,
  ARow: Integer; var Value: TValue);
var
  Item: TCalibrCoefItem;
begin
  Item := GetCoefByVisibleRow(ARow);
  if Item = nil then
    Exit;

  case ACol of
    0: Value := Item.Name;
    1: Value := FloatToStr(Item.Value);
    2: Value := FloatToStr(Item.Arg);
    3: Value := FloatToStr(Item.QFrom);
    4: Value := FloatToStr(Item.QTo);
    5: Value := FloatToStr(Item.K);
    6: Value := FloatToStr(Item.b);
  end;
end;

procedure TFormDeviceEditor.GridCoefsSetValue(Sender: TObject; const ACol,
  ARow: Integer; const Value: TValue);
var
  Item: TCalibrCoefItem;
  S: string;
begin
  Item := GetCoefByVisibleRow(ARow);
  if Item = nil then
    Exit;

  S := Value.ToString;

  case ACol of
    0: Item.Name := S;
    1: Item.Value := StrToFloatDef(S, Item.Value);
    2: Item.Arg := StrToFloatDef(S, Item.Arg);
    3: Item.QFrom := StrToFloatDef(S, Item.QFrom);
    4: Item.QTo := StrToFloatDef(S, Item.QTo);
    5: Item.K := StrToFloatDef(S, Item.K);
    6: Item.b := StrToFloatDef(S, Item.b);
  end;

  SetModified;
end;

procedure TFormDeviceEditor.ButtonCoefAddClick(Sender: TObject);
var
  Item: TCalibrCoefItem;
  Table: TCalibrCoefTable;
begin
  Table := GetSelectedCalibrCoefTable;
  if Table = nil then
  begin
    if (FDevice = nil) or (FDevice.CalibrCoefTables = nil) then
      Exit;
    Table := TCalibrCoefTable.Create;
    Table.SetTableType(cctMeterValueCoef);
    Table.UUID := TGUID.NewGuid.ToString;
    Table.DeviceID := FDevice.ID;
    Table.DeviceUUID := FDevice.UUID;
    Table.Active := True;
    Table.AppliedAt := Now;
    FDevice.CalibrCoefTables.Add(Table);
    UpdateCoefTablesCombo;
    if not FCorrectionTableCreatedLogged then
    begin
      LogCorrectionTable('DeviceCorrectionTableCreated', Table);
      FCorrectionTableCreatedLogged := True;
    end;
  end;

  Item := TCalibrCoefItem.Create;
  Item.TableID := Table.ID;
  Item.OrderNo := Table.Items.Count + 1;
  Item.Name := 'Коэф. ' + IntToStr(Item.OrderNo);
  Item.Value := 1;
  Item.Arg := 0;
  Item.K := 1;
  Item.b := 0;

  Table.Items.Add(Item);

  UpdateCoefTablesCombo;
  UpdateCoefsGrid;
  if FGridCoefs.RowCount > 0 then
    FGridCoefs.Selected := FGridCoefs.RowCount - 1;

  SetModified;
end;

procedure TFormDeviceEditor.ButtonCoefDeleteClick(Sender: TObject);
var
  Row: Integer;
  Table: TCalibrCoefTable;
begin
  if (FDevice = nil) or (FGridCoefs = nil) then
    Exit;

  Table := GetSelectedCalibrCoefTable;
  if Table = nil then
    Exit;

  Row := FGridCoefs.Row;
  if (Row < 0) or (Row >= Table.Items.Count) then
    Exit;

  Table.Items.Delete(Row);
  UpdateCoefTablesCombo;
  UpdateCoefsGrid;
  SetModified;
end;

procedure TFormDeviceEditor.ButtonCoefClearClick(Sender: TObject);
var
  Table: TCalibrCoefTable;
begin
  if FDevice = nil then
    Exit;

  Table := GetSelectedCalibrCoefTable;
  if Table = nil then
    Exit;
  Table.Items.Clear;

  UpdateCoefTablesCombo;
  UpdateCoefsGrid;
  SetModified;
end;


procedure TFormDeviceEditor.CreateGridPointsHeaderMenu;
var
  I: Integer;
  MenuItem: TMenuItem;
begin
  if FPopupMenuGridPointsHeader = nil then
  begin
    FPopupMenuGridPointsHeader := TPopupMenu.Create(Self);
    FPopupMenuGridPointsHeader.Stored := False;
  end;

  while FPopupMenuGridPointsHeader.ItemsCount > 0 do
    FPopupMenuGridPointsHeader.Items[0].Free;

  MenuItem := TMenuItem.Create(FPopupMenuGridPointsHeader);
  MenuItem.Text := 'Копировать';
  MenuItem.OnClick := GridPointsMenuCopyClick;
  MenuItem.Parent := FPopupMenuGridPointsHeader;

  MenuItem := TMenuItem.Create(FPopupMenuGridPointsHeader);
  MenuItem.Text := 'Вставить';
  MenuItem.OnClick := GridPointsMenuPasteClick;
  MenuItem.Parent := FPopupMenuGridPointsHeader;

  MenuItem := TMenuItem.Create(FPopupMenuGridPointsHeader);
  MenuItem.Text := 'Вырезать';
  MenuItem.OnClick := GridPointsMenuCutClick;
  MenuItem.Parent := FPopupMenuGridPointsHeader;

  MenuItem := TMenuItem.Create(FPopupMenuGridPointsHeader);
  MenuItem.Text := 'Удалить';
  MenuItem.OnClick := GridPointsMenuDeleteClick;
  MenuItem.Parent := FPopupMenuGridPointsHeader;

  FMenuItemGridPointsDisplay := TMenuItem.Create(FPopupMenuGridPointsHeader);
  FMenuItemGridPointsDisplay.Text := 'Отображение';
  FMenuItemGridPointsDisplay.Parent := FPopupMenuGridPointsHeader;
  GridPoints.OnMouseDown := GridPointsMouseDown;

  for I := 0 to GridPoints.ColumnCount - 1 do
  begin
    MenuItem := TMenuItem.Create(FPopupMenuGridPointsHeader);
    if GridPoints.Columns[I].Header <> '' then
      MenuItem.Text := GridPoints.Columns[I].Header
    else
      MenuItem.Text := GridPoints.Columns[I].Name;
    MenuItem.Tag := I;
    MenuItem.AutoCheck := False;
    MenuItem.OnClick := GridPointsHeaderMenuItemClick;
    MenuItem.Parent := FMenuItemGridPointsDisplay;

    GridPoints.Columns[I].OnMouseDown := GridPointsMouseDown;
  end;
end;

procedure TFormDeviceEditor.SyncGridPointsHeaderPopupMenu;
var
  I: Integer;
  MenuItem: TMenuItem;
  ColIndex: Integer;
begin
  if (FPopupMenuGridPointsHeader = nil) or (FMenuItemGridPointsDisplay = nil) then
    Exit;

  for I := 0 to FMenuItemGridPointsDisplay.ItemsCount - 1 do
  begin
    if not (FMenuItemGridPointsDisplay.Items[I] is TMenuItem) then
      Continue;

    MenuItem := TMenuItem(FMenuItemGridPointsDisplay.Items[I]);
    ColIndex := MenuItem.Tag;

    if (ColIndex >= 0) and (ColIndex < GridPoints.ColumnCount) then
    begin
      MenuItem.Enabled := True;
      MenuItem.IsChecked := GridPoints.Columns[ColIndex].Visible;
    end
    else
    begin
      MenuItem.Enabled := False;
      MenuItem.IsChecked := False;
    end;
  end;
end;


procedure TFormDeviceEditor.GridPointsMenuDeleteClick(Sender: TObject);
begin
  ButtonPointDeleteClick(ButtonPointDelete);
end;

procedure TFormDeviceEditor.GridPointsMenuCopyClick(Sender: TObject);
var
  Point: TDevicePoint;
begin
  Point := GetSelectedPoint;
  if Point = nil then
    Exit;

  FreeAndNil(FClipboardPoint);
  FClipboardPoint := TDevicePoint.Create(Point.DeviceID);
  FClipboardPoint.Assign(Point, True);
end;


procedure TFormDeviceEditor.GridPointsMenuCutClick(Sender: TObject);
var
  PrevSkipConfirm: Boolean;
begin
  GridPointsMenuCopyClick(Sender);
  if FClipboardPoint = nil then
    Exit;

  PrevSkipConfirm := FSkipPointDeleteConfirm;
  FSkipPointDeleteConfirm := True;
  try
    GridPointsMenuDeleteClick(Sender);
  finally
    FSkipPointDeleteConfirm := PrevSkipConfirm;
  end;
end;

procedure TFormDeviceEditor.GridPointsMenuPasteClick(Sender: TObject);
var
  NewPoint: TDevicePoint;
begin
  if (FDevice = nil) or (FClipboardPoint = nil) then
    Exit;

  NewPoint := FDevice.AddPoint;
  if NewPoint = nil then
    Exit;

  NewPoint.Assign(FClipboardPoint, False);
  NewPoint.DeviceID := FDevice.ID;
  NewPoint.DeviceUUID := FDevice.UUID;
  NewPoint.State := osNew;

  UpdatePointsGrid;
  if GridPoints.RowCount > 0 then
    GridPoints.Selected := GridPoints.RowCount - 1;
  SetModified;
end;

procedure TFormDeviceEditor.GridPointsHeaderMenuItemClick(Sender: TObject);
var
  MenuItem: TMenuItem;
  ColIndex: Integer;
begin
  if not (Sender is TMenuItem) then
    Exit;

  MenuItem := TMenuItem(Sender);
  ColIndex := MenuItem.Tag;
  if (ColIndex < 0) or (ColIndex >= GridPoints.ColumnCount) then
    Exit;

  GridPoints.Columns[ColIndex].Visible := not GridPoints.Columns[ColIndex].Visible;
  SyncGridPointsHeaderPopupMenu;
end;

procedure TFormDeviceEditor.GridPointsMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Single);
var
  P: TPointF;
begin
  if Button <> TMouseButton.mbRight then
    Exit;

  SyncGridPointsHeaderPopupMenu;
  if Sender is TControl then
    P := TControl(Sender).LocalToScreen(PointF(X, Y))
  else
    P := GridPoints.LocalToScreen(PointF(X, Y));
  FPopupMenuGridPointsHeader.PopupComponent := GridPoints;
  FPopupMenuGridPointsHeader.Popup(P.X, P.Y);
end;

procedure TFormDeviceEditor.LoadDevice(ADevice: TDevice);
var
  FoundType: TDeviceType;
  FoundRepo: TTypeRepository;
begin
  InitCoefsTab;
  RefreshDigitalLibraries;
  OnKeyDown := FormKeyDown;
  GridPoints.OnKeyDown := GridPointsKeyDown;
  CreateGridPointsHeaderMenu;

  FLoading := True;
  try
    FSkipPointDeleteConfirm := False;
    FPointSortColumn := -1;
    FPointSortAscending := True;
    FCorrectionTableCreatedLogged := False;
    FCorrectionTableLoadedLogged := False;
    FCorrectionTableSavedLogged := False;

    FreeAndNil(FDevice);
    FreeAndNil(FLoadedDeviceSnapshot);
    FDeviceType := nil;

    if ADevice <> nil then
    begin
      {----------------------------------}
      { Редактирование существующего прибора }
      {----------------------------------}
      FOriginalDevice := ADevice;
      // Создаем независимые снимки прибора в новой области памяти.
      FLoadedDeviceSnapshot := ADevice.Clone;
      FDevice := ADevice.Clone;
      FInitialTypeUUID := string(ADevice.DeviceTypeUUID);
      FTypeChangedDuringEdit := False;
    end
    else
    begin
      {----------------------------------}
      { Новый прибор }
      {----------------------------------}
      FOriginalDevice := nil;
      FLoadedDeviceSnapshot := nil;
      if (AppServices.DataManager <> nil) and (AppServices.DataManager.ActiveDeviceRepo <> nil) then
        FDevice := AppServices.DataManager.ActiveDeviceRepo.CreateDevice(0)
      else
        FDevice := TDevice.Create;

      FLoadedDeviceSnapshot := FDevice.Clone;
      FInitialTypeUUID := string(FDevice.DeviceTypeUUID);
      FTypeChangedDuringEdit := False;
    end;

    {----------------------------------}
    { Поиск типа по UUID и имени }
    {----------------------------------}
    if (AppServices.DataManager <> nil) and
       ((FDevice.DeviceTypeUUID <> '') or
        (FDevice.DeviceTypeName <> '')) then
    begin
      FoundType := ResolveDeviceType(FoundRepo);

      if FoundType <> nil then
        FDeviceType := FoundType;
    end;

    UpdateUIFromDevice;
    SyncDigitalInterfaceCopy;
    UpdateCoefTablesCombo;
    UpdateCoefsGrid;
    if (FDevice.CalibrCoefTables <> nil) and
       (FDevice.CalibrCoefTables.Count > 0) and
       not FCorrectionTableLoadedLogged then
    begin
      LogCorrectionTable('DeviceCorrectionTableLoaded',
        FDevice.CalibrCoefTables[0]);
      FCorrectionTableLoadedLogged := True;
    end;

  finally
    FLoading := False;
  end;
end;

procedure TFormDeviceEditor.FormKeyDown(Sender: TObject; var Key: Word;
  var KeyChar: Char; Shift: TShiftState);
begin
  if Key = vkEscape then
  begin
    ModalResult := mrOk;
    Key := 0;
    KeyChar := #0;
  end;
end;

procedure TFormDeviceEditor.GridPointsHeaderClick(Column: TColumn);
begin
  if (Column = nil) or (FDevice = nil) then
    Exit;

  if (Column.Index <> StringColumnPointName.Index) and
     (Column.Index <> StringColumnPointFlowRate.Index) and
     (Column.Index <> StringColumnPointTime.Index) then
    Exit;

  if FPointSortColumn = Column.Index then
    FPointSortAscending := not FPointSortAscending
  else
  begin
    FPointSortColumn := Column.Index;
    FPointSortAscending := True;
  end;

  UpdatePointsGrid;
end;

procedure TFormDeviceEditor.mmoCommentExit(Sender: TObject);
begin
  if (FDevice = nil) or FLoading then
    Exit;

  if FDevice.Description = mmoComment.Text then
    Exit;

  FDevice.Description := mmoComment.Text;
  SetModified;
end;

procedure TFormDeviceEditor.RefreshDeviceTypeReference;
var
  FoundType: TDeviceType;
  FoundRepo: TTypeRepository;
begin
  if (AppServices.DataManager = nil) or (FDevice = nil) then
    Exit;

  if (FDevice.DeviceTypeUUID = '') and (FDevice.DeviceTypeName = '') then
  begin
    FDeviceType := nil;
    Exit;
  end;

  FoundType := ResolveDeviceType(FoundRepo);

  FDeviceType := FoundType;
end;


procedure TFormDeviceEditor.SpeedButtonFindTypeClick(Sender: TObject);
var
  Frm: TFormTypeSelect;
  CurrentType, NewType: TDeviceType;
  FoundRepo: TTypeRepository;
  NeedFill: Boolean;
  RepoName: string;
  OldTypeUUID: string;

  function AskFillFromType: Boolean;
  begin
    Result :=
      MessageDlg(
        'Тип прибора изменён.' + sLineBreak +
        'Заполнить данные прибора на основании выбранного типа?',
        TMsgDlgType.mtConfirmation,
        [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo],
        0
      ) = mrYes;
  end;

begin
  if (FDevice = nil) or (AppServices.DataManager = nil) then
    Exit;

  RefreshDeviceTypeReference;
  CurrentType := ResolveDeviceType(FoundRepo);

  if (CurrentType <> nil) and (FoundRepo <> nil) then
    AppServices.DataManager.ActiveTypeRepo := FoundRepo;

  OldTypeUUID := string(FDevice.DeviceTypeUUID);

  Frm := TFormTypeSelect.Create(Self);
  try
    { Конструктор TFormTypeSelect перезагружает ActiveRepo.Types,
      поэтому полученная до Create ссылка CurrentType уже недействительна. }
    CurrentType := ResolveDeviceType(FoundRepo);
    FDeviceType := CurrentType;

    {----------------------------------------------------}
    { 1. Предвыбор текущего типа }
    {----------------------------------------------------}
    if FDevice.DeviceTypeUUID <> '' then
      Frm.SelectTypeByUUID(FDevice.DeviceTypeUUID)
    else if (CurrentType <> nil) and (FoundRepo <> nil) then
      Frm.SelectType(CurrentType);

    {----------------------------------------------------}
    { 2. Открываем форму выбора }
    {----------------------------------------------------}
    if Frm.ShowModal <> mrOk then
      Exit;

    NewType := Frm.SelectedType;
    if NewType = nil then
      Exit;

    FoundRepo := AppServices.DataManager.ActiveTypeRepo;
    NeedFill := AskFillFromType;

    {----------------------------------------------------}
    { 3. Привязываем тип }
    {----------------------------------------------------}
    if FoundRepo <> nil then
      RepoName := FoundRepo.Name
    else
      RepoName := '';

    if NeedFill then
    begin
      FDevice.AttachType(NewType, RepoName);
      FDeviceType := NewType;
      FTypeChangedDuringEdit :=
        not SameText(OldTypeUUID, string(FDevice.DeviceTypeUUID));

      WriteDeviceEditActionLog(
        'Изменён тип прибора',
        FDevice,
        'OldTypeUUID=' + OldTypeUUID +
        '; NewTypeUUID=' + string(FDevice.DeviceTypeUUID)
      );
    end;

    {----------------------------------------------------}
    { 4. Обновляем UI }
    {----------------------------------------------------}
    UpdateUIFromDevice;
    SetModified;
  finally
    Frm.Free;
    RefreshDeviceTypeReference;
  end;
end;

 procedure TFormDeviceEditor.UpdateQmaxQmin;
 begin
    // =====================================================
// == Максимальный расход
// =====================================================
EditQmax.Text := '';
EditQmax.TextPrompt := '';

if FDevice.Qmax > 0 then
  EditQmax.Text :=  FormatByBaseError(FDevice.FromBaseUnits(FDevice.Qmax), FDevice.Error)
else
  EditQmax.TextPrompt := '—';

// =====================================================
// == Минимальный расход
// =====================================================
EditQmin.Text := '';
EditQmin.TextPrompt := '';

if FDevice.Qmin > 0 then
  EditQmin.Text :=  FormatByBaseError(FDevice.FromBaseUnits(FDevice.Qmin), FDevice.Error)
else
  EditQmin.TextPrompt := '—';

  // =====================================================
// == Номинальный расход
// =====================================================
EditQnom.Text := '';
EditQnom.TextPrompt := '';

if FDevice.Qnom > 0 then
  EditQnom.Text :=  FormatByBaseError(FDevice.FromBaseUnits(FDevice.Qnom), FDevice.Error)
else
  EditQnom.TextPrompt := '—';

    // =====================================================
// == Переходный расход
// =====================================================
EditQtr.Text := '';
EditQtr.TextPrompt := '';

if FDevice.Qtr > 0 then
  EditQtr.Text :=  FormatByBaseError(FDevice.FromBaseUnits(FDevice.Qtr), FDevice.Error)
else
  EditQtr.TextPrompt := '—';

end;

procedure TFormDeviceEditor.EditQmaxExit(Sender: TObject);
var
  NewValue: Double;
begin
  if (FDevice = nil) or FLoading then
    Exit;
  NewValue := FDevice.ToBaseUnits(NormalizeFloatInput(EditQmax.Text));
  if SameValue(NewValue, FDevice.Qmax) then
    Exit;
  FDevice.Qmax := NewValue;
  FDevice.FreqFlowRate := FDevice.Qmax;
  if (FDevice.Freq > 0) and (FDevice.FreqFlowRate > 0) then
    FDevice.Coef := FDevice.FrequencyAndFlowRateToCoefficient(
      FDevice.Freq, FDevice.FreqFlowRate);

  SetModified;
  FDevice.RecalcPoints;
  UpdateQmaxQmin;
  UpdateUIFreq;
  RecalcDevicePointsCoef;
  UpdatePointsGrid;
end;

procedure TFormDeviceEditor.EditQminExit(Sender: TObject);
var
  NewValue: Double;
begin
  if (FDevice = nil) or FLoading then
    Exit;
  NewValue := FDevice.ToBaseUnits(NormalizeFloatInput(EditQmin.Text));
  if SameValue(NewValue, FDevice.Qmin) then
    Exit;
  FDevice.Qmin := NewValue;
  SetModified;
  UpdateQmaxQmin;
end;

procedure TFormDeviceEditor.EditQnomExit(Sender: TObject);
var
  NewValue: Double;
begin
  if (FDevice = nil) or FLoading then
    Exit;
  NewValue := FDevice.ToBaseUnits(NormalizeFloatInput(EditQnom.Text));
  if SameValue(NewValue, FDevice.Qnom) then
    Exit;
  FDevice.Qnom := NewValue;
  SetModified;
  UpdateQmaxQmin;
  UpdatePointsGrid;
end;

procedure TFormDeviceEditor.EditQtrExit(Sender: TObject);
var
  NewValue: Double;
begin
  if (FDevice = nil) or FLoading then
    Exit;
  NewValue := FDevice.ToBaseUnits(NormalizeFloatInput(EditQtr.Text));
  if SameValue(NewValue, FDevice.Qtr) then
    Exit;
  FDevice.Qtr := NewValue;
  SetModified;
  UpdateQmaxQmin;
  UpdatePointsGrid;
end;

procedure  TFormDeviceEditor.UpdateComboEditDN;
var  Idx: Integer;
begin
   // =====================================================
// == Диаметр (DN)
// =====================================================
ComboEditDN.Text := '';
ComboEditDN.Hint := '';



if FDeviceType <> nil then
begin
  // Если у нас есть ассоциированный тип, заполняем диаметр
  ComboEditDN.Items.BeginUpdate;
  try
    ComboEditDN.Items.Clear;

    // Заполняем ComboBox диаметрами типа
    if FDeviceType.Diameters <> nil then
      for var D in FDeviceType.Diameters do
        if (D <> nil) and (D.State <> osDeleted) then
          ComboEditDN.Items.Add(D.Name);

  finally
    ComboEditDN.Items.EndUpdate;
  end;

  // Выбираем текущий диаметр, если он задан в FDevice.DN
  if FDevice.DN <> '' then
  begin
    Idx := ComboEditDN.Items.IndexOf(FDevice.DN);
    if Idx >= 0 then
    begin
      ComboEditDN.ItemIndex := Idx;
      ComboEditDN.Text := ComboEditDN.Items[Idx];
    end
    else
    begin
      // Если диаметра нет в списке, то оставляем текст как есть
      ComboEditDN.ItemIndex := -1;
      ComboEditDN.Text := FDevice.DN;
    end;
  end
  else
  begin
    ComboEditDN.ItemIndex := -1;
    ComboEditDN.Text := '';  // если DN пустое, ComboBox тоже пустой
  end;

  ComboEditDN.Hint := ComboEditDN.Text;
end
else
begin
  // Если типа нет, выводим DN из устройства
  ComboEditDN.ItemIndex := -1;
  ComboEditDN.Text := FDevice.DN;  // показываем текущее значение DN
  ComboEditDN.Hint := FDevice.DN;
end;
end;

procedure TFormDeviceEditor.UpdateUICoef;
var
  DisplayCoef: Double;
begin
    // =====================================================
    // == Представление коэффициента
    // =====================================================
    if (FDevice.DimensionCoef >= 0) and
       (FDevice.DimensionCoef < cbCoefViewType.Items.Count) then
      cbCoefViewType.ItemIndex := FDevice.DimensionCoef
    else
      cbCoefViewType.ItemIndex := -1;

    // =====================================================
    // == Коэффициент
    // =====================================================
    DisplayCoef := GetDisplayedCoef;
    if DisplayCoef > 0 then
      EditCoef.Text := FormatByBaseError(DisplayCoef, FDevice.Error)
    else
      EditCoef.Text := '';
end;

procedure TFormDeviceEditor.UpdateUIFreq;
begin
    if (Label38 <> nil) and (FDevice <> nil) then
      Label38.Text := 'Расход, QF, ' + FDevice.GetDimensionName;

    // =====================================================
    // == Частота
    // =====================================================
    if FDevice.Freq > 0 then
      EditFreq.Text := IntToStr(FDevice.Freq)
    else
      EditFreq.Text := '';

    // =====================================================
    // == Отношение расхода к частоте
    // =====================================================
    if FDevice.FreqFlowRate > 0 then
      EditFreqFlowRate.Text := FormatByBaseError(
        FDevice.FromBaseUnits(FDevice.FreqFlowRate), FDevice.Error)
    else
      EditFreqFlowRate.Text := '';

end;

procedure TFormDeviceEditor.UpdateUIFromDevice;
var
  AccErr: Double;
  Idx: Integer;
  Point: TDevicePoint;
  RepeatsValue: Integer;
  ALoading:Boolean;
  DeviceType: TDeviceType;
  TypeRepo: TTypeRepository;
begin
  ALoading:= FLoading;
  FLoading := True;
  try
    RefreshDeviceTypeReference;

    // =====================================================
    // == Основные текстовые поля
    // =====================================================
    EditName.Text          := FDevice.Name;

    EditTypeName.Text  :=     FDevice.DeviceTypeName;

    EditModification.Text := FDevice.Modification;
    edtSerialNumber.Text  := FDevice.SerialNumber;
    edtReestrNumber.Text  := FDevice.ReestrNumber;

    // =====================================================
    // == Изготовитель
    // =====================================================
    edtManufacturer.Text := Trim(FDevice.Manufacturer);
    if edtManufacturer.Text <> '' then
    begin
      edtManufacturer.TextPrompt := '';
      edtManufacturer.Hint := edtManufacturer.Text;
    end
    else
    begin
      edtManufacturer.TextPrompt := 'Изготовитель';
      edtManufacturer.Hint := '';
    end;

    // =====================================================
    // == Владелец
    // =====================================================
    edtOwner.Text := Trim(FDevice.Owner);
    if edtOwner.Text <> '' then
      edtOwner.Hint := edtOwner.Text
    else
      edtOwner.Hint := '';

      mmoComment.Text := FDevice.Description;

    // =====================================================
    // == Даты
    // =====================================================
    if FDevice.RegDate > 0 then
      EditRegDate.Text := DateToStr(FDevice.RegDate)
    else
      EditRegDate.Text := '';

    if FDevice.ValidityDate > 0 then
      EditValidityDate.Text := DateToStr(FDevice.ValidityDate)
    else
      EditValidityDate.Text := '';

    if FDevice.DateOfManufacture > 0 then
      dedtDateOfManufacture.Date := FDevice.DateOfManufacture
    else
      dedtDateOfManufacture.Text := '';

    // =====================================================
    // == Числовые поля
    // =====================================================
    EditIVI.Text            := FDevice.IVI.ToString;
    EditAccuracyClass.Text := FDevice.AccuracyClass;

    // =====================================================
    // == Категория СИ
    // =====================================================
    InitCategoryComboEdit;

    cbProcedure.Text        := FDevice.ProcedureName;
    edtDocumentation.Text  := FDevice.VerificationMethod;
    DeviceType := ResolveDeviceType(TypeRepo);
    if DeviceType <> nil then
      EditReportingForm.Text := DeviceType.ReportingForm
    else
      EditReportingForm.Text := '';
    EditReportingForm.ReadOnly := True;
    EditReportingForm.Hint := 'Шаблон назначается в редакторе типа прибора.';
    sbReportingForm.Visible := False;

    // =====================================================
    // == Тип испытания / критерий остановки
    // =====================================================
    PopulateSpillageTypeCombo(cbSpillageType);
    PopulateFlowSourceColumn(PopupColumnFlowSource);

    cbSpillageType.ItemIndex := SpillageTypeValueToItemIndex(FDevice.SpillageType);
    if FDevice.Points <> nil then
      for Point in FDevice.Points do
        if (Point <> nil) and (Point.State <> osDeleted) then
        begin
          cbSpillageType.ItemIndex := SpillageTypeValueToItemIndex(
            Ord(EncodeSpillageType(Point.SpillageType, Point.EtalonType))
          );
          Break;
        end;

    PopulateSpillageStopCombo(TMeasuredDimension(FDevice.MeasuredDimension));
    cbSpillageStop.ItemIndex := SpillageStopValueToItemIndex(FDevice.SpillageStop);
    if FDevice.Points <> nil then
      for Point in FDevice.Points do
        if (Point <> nil) and (Point.State <> osDeleted) then
        begin
          cbSpillageStop.ItemIndex := SpillageStopValueToItemIndex(Point.SpillageStop);
          FDevice.SpillageStop := Point.SpillageStop;
          Break;
        end;

    // =====================================================
    // == Повторы
    // =====================================================
    RepeatsValue := 0;
    if FDevice.Points <> nil then
      for Point in FDevice.Points do
        if (Point <> nil) and (Point.State <> osDeleted) then
        begin
          RepeatsValue := Max(Point.RepeatsProtocol, 1);
          Break;
        end;

    if RepeatsValue = 0 then
    begin
      if FDevice.RepeatsProtocol > 0 then
        RepeatsValue := FDevice.RepeatsProtocol
      else if FDevice.Repeats > 0 then
        RepeatsValue := FDevice.Repeats
      else
        RepeatsValue := 1;
    end;

    sbRepeats.Value := RepeatsValue;
    FDevice.Repeats := RepeatsValue;
    FDevice.RepeatsProtocol := RepeatsValue;

    // =====================================================
    // == Температура
    // =====================================================
    EditTemp.Text := FDevice.Temp;

    // =====================================================
    // == Базовая погрешность
    // =====================================================
    EditError.Text := '';
    EditError.TextPrompt := '—';

    if FDevice.Error > 0 then
      EditError.Text := FormatPercentPM(FDevice.Error)
    else
    begin
      AccErr := ExtractFirstFloat(FDevice.AccuracyClass);
      if AccErr > 0 then
        EditError.TextPrompt := FormatPercentPM(AccErr);
    end;

    // =====================================================
    // == Измеряемая величина
    // =====================================================
    UpdateMeasuredDimensionCombo;
    cbMeasuredDimension.ItemIndex := ItemIndexByMeasuredDimension(
      TMeasuredDimension(FDevice.MeasuredDimension)
    );
    if cbMeasuredDimension.ItemIndex < 0 then
      cbMeasuredDimension.ItemIndex := 0;

    // =====================================================
    // == Тип сигнала
    // =====================================================
    if (FDevice.OutputType >= 0) and
       (FDevice.OutputType < ComboBoxOutputType.Items.Count) then
      ComboBoxOutputType.ItemIndex := FDevice.OutputType
    else
      ComboBoxOutputType.ItemIndex := 0;
    ComboBoxOutputType.Hint := ComboBoxOutputType.Text;

    // =====================================================
    // == Тип выхода (OutputSet)
    // =====================================================
    if (FDevice.OutputSet >= 0) and
       (FDevice.OutputSet < cbOutPutType.Items.Count) then
    begin
      cbOutPutType.ItemIndex  := FDevice.OutputSet;
      cbOutPutType2.ItemIndex := FDevice.OutputSet;
    end
    else
    begin
      cbOutPutType.ItemIndex  := -1;
      cbOutPutType2.ItemIndex := -1;
    end;

      ApplyOutputType;

      FDevice.SetDimensions;
      ApplyMeasuredDimension;


    // =====================================================
    // == Комментарий
    // =====================================================
    mmoComment.Text := FDevice.Comment;

    UpdateQmaxQmin;


 // =====================================================
// == Диаметр (DN)
// =====================================================
    UpdateComboEditDN;

    // =====================================================
    // == Точки прибора
    // =====================================================
    UpdatePointsGrid;
    UpdateCoefsGrid;

        finally
        FLoading := ALoading;
    end;
  end;

procedure TFormDeviceEditor.cbCoefViewTypeChange(Sender: TObject);
var
  ViewType: Integer;
  DisplayCoef: Double;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  ViewType := cbCoefViewType.ItemIndex;
  if ViewType < 0 then
    Exit;

  { сохраняем тип представления }
  FDevice.DimensionCoef := ViewType;

  { базовый коэффициент всегда хранится как имп/л (имп/кг) }
  if FDevice.Coef <= 0 then
  begin
    EditCoef.Text := '';
    Exit;
  end;

  case ViewType of
    0: // имп/л (имп/кг)
      DisplayCoef := FDevice.Coef;

    1: // л/имп (кг/имп)
      DisplayCoef := 1 / FDevice.Coef;
  else
    DisplayCoef := FDevice.Coef;
  end;

  { отображаем }
  EditCoef.Text := FormatByBaseError(DisplayCoef, FDevice.Error);
  SetModified;
end;


procedure TFormDeviceEditor.cbCurrentRangeChange(Sender: TObject);
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  if cbCurrentRange.ItemIndex < 0 then
    Exit;

  { сохраняем диапазон }
  FDevice.CurrentRange := cbCurrentRange.ItemIndex;

  { при необходимости — пересчёт параметров прибора }
//  RecalcDeviceBySignalSettings; // если метод есть

  SetModified;
end;

procedure TFormDeviceEditor.cbSpillageTypeChange(Sender: TObject);
var
  P: TDevicePoint;
  SpillageTypeValue: Integer;
  EtalonTypeValue: Integer;
begin
  if FLoading or (FDevice = nil) then
    Exit;

  if cbSpillageType.ItemIndex < 0 then
    Exit;

  FDevice.SpillageType := SpillageTypeItemIndexToValue(cbSpillageType.ItemIndex);
  DecodeSpillageType(ESpillageType(FDevice.SpillageType), SpillageTypeValue, EtalonTypeValue);

  if FDevice.Points <> nil then
    for P in FDevice.Points do
      if P <> nil then
      begin
        P.SpillageType := SpillageTypeValue;
        P.EtalonType := EtalonTypeValue;
        P.State := osModified;
      end;

  SetModified;
  UpdatePointsGrid;
end;

procedure TFormDeviceEditor.cbSpillageStopChange(Sender: TObject);
var
  P: TDevicePoint;
begin
  if FLoading or (FDevice = nil) then
    Exit;

  FDevice.SpillageStop := SpillageStopItemIndexToValue(cbSpillageStop.ItemIndex);

  if FDevice.Points <> nil then
    for P in FDevice.Points do
      if P <> nil then
      begin
        P.SpillageStop := FDevice.SpillageStop;
        if P.State <> osNew then
          P.State := osModified;
      end;

  UpdatePointsGrid;
  SetModified;
end;

procedure TFormDeviceEditor.sbRepeatsChange(Sender: TObject);
var
  P: TDevicePoint;
  RepeatsValue: Integer;
begin
  if FLoading or (FDevice = nil) then
    Exit;

  RepeatsValue := Max(Round(sbRepeats.Value), 1);

  if not SameValue(sbRepeats.Value, RepeatsValue, 0.001) then
    sbRepeats.Value := RepeatsValue;

  FDevice.Repeats := RepeatsValue;
  FDevice.RepeatsProtocol := RepeatsValue;

  if FDevice.Points <> nil then
    for P in FDevice.Points do
      if P <> nil then
      begin
        P.RepeatsProtocol := RepeatsValue;
        P.Repeats := RepeatsValue;
        if P.State <> osNew then
          P.State := osModified;
      end;

  UpdatePointsGrid;
  SetModified;
end;



procedure TFormDeviceEditor.cbMeasuredDimensionChange(Sender: TObject);
var
  V: Integer;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  V := cbMeasuredDimension.ItemIndex;
  if V < 0 then
    Exit;

  { сохраняем в модель }
  FDevice.MeasuredDimension := Ord(MeasuredDimensionByItemIndex(V));
  FDevice.Units := 0;
  FDevice.SetDimensions;

  { применяем логику для выбранной величины }
  ApplyMeasuredDimension;

  SetModified;
end;

procedure TFormDeviceEditor.ComboBoxUnitsChange(Sender: TObject);
var
  V: Integer;
begin
  if FLoading or (FDevice = nil) then
    Exit;

  V := ComboBoxUnits.ItemIndex;
  if V < 0 then
    Exit;

  if V = FDevice.Units then
    Exit;

  FDevice.Units := V;
  FDevice.SetDimensions;
  ApplyMeasuredDimension;
  SetModified;
end;

procedure TFormDeviceEditor.cbOutPutType2Change(Sender: TObject);
var
  V: Integer;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  V := cbOutPutType2.ItemIndex;
  if V < 0 then
    Exit;

  { сохраняем в модель }
  FDevice.OutputSet := V;

  SetModified;
end;

procedure TFormDeviceEditor.cbInputTypeChange(Sender: TObject);
begin
  if FLoading or (FDevice = nil) or (cbInputType.ItemIndex < 0) then
    Exit;

  if FDevice.InputType = cbInputType.ItemIndex then
    Exit;

  FDevice.InputType := cbInputType.ItemIndex;
  cbInputType.Hint := cbInputType.Text;
  SetModified;
end;

procedure TFormDeviceEditor.cbOutPutTypeChange(Sender: TObject);
var
  V: Integer;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  V := cbOutPutType.ItemIndex;
  if V < 0 then
    Exit;

  { сохраняем в модель }
  FDevice.OutputSet := V;

  SetModified;
end;



procedure TFormDeviceEditor.cbVoltageRangeChange(Sender: TObject);
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  if cbVoltageRange.ItemIndex < 0 then
    Exit;

  { сохраняем диапазон }
  FDevice.VoltageRange := cbVoltageRange.ItemIndex;

  { пересчитываем параметры прибора при необходимости }
// RecalcDeviceBySignalSettings; // ←

  SetModified;
end;


procedure TFormDeviceEditor.ceCategoryChange(Sender: TObject);
var
  CatID: Integer;
  C: TDeviceCategory;
  Idx: Integer;
begin
  if FLoading or (FDevice = nil) then
    Exit;

  Idx := ceCategory.ItemIndex;

  if (Idx >= 0) and (Idx < ceCategory.Items.Count) then
  begin
    CatID := Integer(ceCategory.Items.Objects[Idx]);

    FDevice.Category := CatID;
    FDevice.CategoryName := '';

    C := AppServices.DataManager.FindCategoryByID(CatID);
    if C <> nil then
    begin
      if FDevice.MeasuredDimension <> Ord(C.MeasuredDimension) then
        FDevice.MeasuredDimension := Ord(C.MeasuredDimension);

      if FDevice.OutputType <> Ord(C.DefaultOutputType) then
      begin
        FDevice.OutputType := Ord(C.DefaultOutputType);
        cbOutputType.ItemIndex := FDevice.OutputType;
      end;
    end;

    // 🔒 после выбора запрещаем редактирование
    FBlockCategoryEdit := True;
  end
  else
  begin
    FDevice.Category := -1;
    FDevice.CategoryName := Trim(ceCategory.Text);
  end;

  ceCategory.Hint := ceCategory.Text;
  ApplyMeasuredDimension;
  SetModified;

end;

procedure TFormDeviceEditor.ComboBoxOutputTypeChange(Sender: TObject);
var
  V: Integer;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  V := ComboBoxOutputType.ItemIndex;
  if V < 0 then
    Exit;

  { сохраняем в модель }
  FDevice.OutputType := V;

  { применяем настройки UI под тип сигнала }
  ApplyOutputType;

  SetModified;
end;

procedure TFormDeviceEditor.ComboEditDNChange(Sender: TObject);
var
  NewDN: string;
  D: TDiameter;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  NewDN := Trim(ComboEditDN.Text);
  if NewDN = '' then
    Exit;

  RefreshDeviceTypeReference;

  {----------------------------------}
  { Если тип НЕ привязан }
  {----------------------------------}
  if FDeviceType = nil then
  begin
    FDevice.DN := NewDN;
    FDevice.SyncNameWithModificationAndDiameter;
    UpdateUIFromDevice;
    SetModified;
    Exit;
  end;

  {----------------------------------}
  { Тип привязан — ищем диаметр }
  {----------------------------------}
  D := FDeviceType.FindDiameterByDN(NewDN);

  if D = nil then
  begin
    { Диаметр в типе не найден }
    FDevice.DN := NewDN;
  end

  else

  begin
  {----------------------------------}
  { Применяем диаметр через модель }
  {----------------------------------}
  FDevice.AttachDN(D, FDeviceType);
  end;
      FDevice.SyncNameWithModificationAndDiameter;
  {----------------------------------}
  { Обновление UI }
  {----------------------------------}
  UpdateUIFromDevice;
  SetModified;
end;

procedure TFormDeviceEditor.dedtDateOfManufactureChange(Sender: TObject);
var
  D: TDateTime;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  // ----------------------------------------
  // Пустое значение
  // ----------------------------------------
  if dedtDateOfManufacture.Text = '' then
  begin
    if FDevice.DateOfManufacture <> 0 then
    begin
      FDevice.DateOfManufacture := 0;
      SetModified;
    end;
    Exit;
  end;

  // ----------------------------------------
  // Корректная дата
  // ----------------------------------------
  D := dedtDateOfManufacture.Date;

  if SameValue(FDevice.DateOfManufacture, D) then
    Exit;

  FDevice.DateOfManufacture := D;

  SetModified;
end;

procedure TFormDeviceEditor.EditAccuracyClassExit(Sender: TObject);
var
  S: string;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  S := Trim(EditAccuracyClass.Text);

  { сохраняем в модель }
  FDevice.AccuracyClass := S;
  EditAccuracyClass.Text := S;

  { prompt, если пусто }
  if S = '' then
    EditAccuracyClass.TextPrompt := 'Класс точности'
  else
    EditAccuracyClass.TextPrompt := '';

  SetModified;
end;

procedure TFormDeviceEditor.EditCoefExit(Sender: TObject);
var
  InputValue: Double;
  NewStoredCoef: Double;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  // 1. Безопасный ввод
  InputValue := NormalizeFloatInput(EditCoef.Text);

  // 2. Защита от мусора и нуля
  if InputValue <= 0 then
  begin
    EditCoef.Text := FormatByBaseError(GetDisplayedCoef, FDevice.Error);
    Exit;
  end;

  // 3. Приводим введённое значение к базовому виду (имп/л или имп/кг)
  case FDevice.DimensionCoef of
    0: NewStoredCoef := InputValue;        // имп/л (имп/кг)
    1: NewStoredCoef := 1 / InputValue;    // л/имп (кг/имп) → имп/л
  else
    NewStoredCoef := InputValue;
  end;

  // 4. Если базовый коэффициент не изменился — выходим
  if SameValue(FDevice.Coef, NewStoredCoef, 1e-12) then
    Exit;

  // 5. Сохраняем базовый коэффициент
  FDevice.Coef := NewStoredCoef;

  FDevice.Freq := Round(FDevice.FlowRateToFrequency(
    FDevice.FreqFlowRate, FDevice.Coef));


  // 6. Пересчёт точек прибора
  RecalcDevicePointsCoef;   // ← аналог RecalcDiametersKp + RecalcPointsBySelectedDiameter

  // 7. Обновление таблицы точек
  UpdatePointsGrid;

  SetModified;
end;

procedure TFormDeviceEditor.RecalcDevicePointsCoef;
var
  I: Integer;
  P: TDevicePoint;
  Q, V, Tm, Coef: Double;
begin
  if (FDevice = nil) or (FDevice.Points = nil) then
    Exit;

  // -----------------------------------------------------
  // Базовый коэффициент прибора (имп/л или имп/кг)
  // -----------------------------------------------------
  Coef := FDevice.Coef;
  if Coef <= 0 then
    Exit;

  // -----------------------------------------------------
  // Пересчёт всех точек прибора
  // -----------------------------------------------------
  for I := 0 to FDevice.Points.Count - 1 do
  begin
    P := FDevice.Points[I];

    // Абсолютный расход точки — как в колонке Q таблицы точек:
    // относительный FlowRate умножается на Qmax прибора.
    Q := P.FlowRate * FDevice.Qmax;
    P.Q := Q;

    // Если задано время
    if (Q > 0) and (P.LimitTime > 0) then
    begin
      Tm := P.LimitTime;

      // Расход находится во внутренних базовых единицах,
      // совместимых с базовым коэффициентом преобразования.
      V := Q * Tm;

      P.LimitVolume := V;
      P.LimitImp    := Round(V * Coef);
    end;
  end;

  // -----------------------------------------------------
  // Обновляем таблицу точек
  // -----------------------------------------------------
  GridPoints.Repaint;
end;


procedure TFormDeviceEditor.EditTempExit(Sender: TObject);
var
  Err: Double;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  Err := NormalizeFloatInput(EditError.Text);

  if Err <= 0 then
  begin
    FDevice.Error := 0;
    EditError.Text := '';
    EditError.TextPrompt := '—';
  end
  else
  begin
    FDevice.Error := Err;
    EditError.Text := FormatPercentPM(Err);
    EditError.TextPrompt := '';
  end;

  { 🔴 КЛЮЧЕВОЕ МЕСТО }
  { обновляем погрешность в точках прибора }
  //UpdateDevicePointsError;     // ← аналог UpdatePointsErrorFromType
  UpdatePointsGrid;            // ← обновление таблицы точек прибора
  UpdateQmaxQmin;

  SetModified;
end;


procedure TFormDeviceEditor.EditFreqExit(Sender: TObject);
var
  NewFreq: Integer;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  // ----------------------------------------
  // Безопасный ввод (частота — целое)
  // ----------------------------------------
  NewFreq := Trunc(NormalizeFloatInput(EditFreq.Text));

  // ----------------------------------------
  // Защита от мусора
  // ----------------------------------------
  if NewFreq <= 0 then
  begin
    EditFreq.Text := IntToStr(FDevice.Freq);
    Exit;
  end;

  // ----------------------------------------
  // Нет изменений
  // ----------------------------------------
 // if FDevice.Freq = NewFreq then
 //   Exit;

  // ----------------------------------------
  // Частота и QF заданы пользователем; сохраняем прямой базовый Kp.
  // ----------------------------------------
  FDevice.Freq := NewFreq;
  FDevice.Coef := FDevice.FrequencyAndFlowRateToCoefficient(
    FDevice.Freq, FDevice.FreqFlowRate);


  // ----------------------------------------
  // Обновляем точки прибора (если частота влияет)
  // ----------------------------------------
  RecalcDevicePointsCoef;
  UpdatePointsGrid;

  SetModified;
end;

procedure TFormDeviceEditor.EditFreqFlowRateKeyDown(Sender: TObject; var Key: Word;
  var KeyChar: Char; Shift: TShiftState);
begin
  if Key <> vkReturn then
    Exit;

  EditFreqFlowRateExit(EditFreqFlowRate);
  Key := 0;
  KeyChar := #0;
  if GridPoints <> nil then
    GridPoints.SetFocus
  else
    EditFreqFlowRate.SetFocus;
end;

procedure TFormDeviceEditor.EditFreqFlowRateExit(Sender: TObject);
var
  DisplayRate, NewRate: Double;
begin

  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  // ----------------------------------------
  // Безопасный ввод
  // ----------------------------------------
  DisplayRate := NormalizeFloatInput(EditFreqFlowRate.Text);
  NewRate := FDevice.ToBaseUnits(DisplayRate);

  if NewRate <= 0 then
  begin
    EditFreqFlowRate.Text := FormatByBaseError(
      FDevice.FromBaseUnits(FDevice.FreqFlowRate), FDevice.Error);
    Exit;
  end;

  // ----------------------------------------
  // Нет изменений
  // ----------------------------------------
  if SameValue(FDevice.FreqFlowRate, NewRate) then
    Exit;

  // ----------------------------------------
  // QF хранится в базовых единицах, как и остальные расходы модели.
  // ----------------------------------------
  FDevice.FreqFlowRate := NewRate;
  FDevice.Coef := FDevice.FrequencyAndFlowRateToCoefficient(
    FDevice.Freq, FDevice.FreqFlowRate);

  // ----------------------------------------
  // Пересчёт параметров прибора
  // (частота → расход в точках)
  // ----------------------------------------
  RecalcDevicePointsCoef;

  // ----------------------------------------
  // Обновление таблицы точек
  // ----------------------------------------
  UpdatePointsGrid;

  FDevice.SyncNameWithModificationAndDiameter;

  SetModified;
end;

procedure TFormDeviceEditor.EditModificationExit(Sender: TObject);
var
  S: string;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  S := Trim(EditModification.Text);

  { сохраняем в модель }
  FDevice.Modification := S;

  EditModification.Text := S;

  { prompt, если пусто }
  if S = '' then
    EditModification.TextPrompt := 'Модификация'
  else
    EditModification.TextPrompt := '';

  FDevice.SyncNameWithModificationAndDiameter;
 UpdateUIFromDevice;

  SetModified;
end;

procedure TFormDeviceEditor.EditNameExit(Sender: TObject);
var
  S: string;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  S := Trim(EditName.Text);

  { сохраняем в модель }
  FDevice.Name := S;
  EditName.Text := S;

  { prompt, если пусто }
  if S = '' then
    EditName.TextPrompt := 'Наименование прибора'
  else
    EditName.TextPrompt := '';

  SetModified;
end;


procedure TFormDeviceEditor.EditNameTyping(Sender: TObject);
var
  E: TEdit;
begin
  if FLoading then
    Exit;

  if not (Sender is TEdit) then
    Exit;

  E := TEdit(Sender);

  { убираем двойные пробелы }
  while Pos('  ', E.Text) > 0 do
    E.Text := StringReplace(E.Text, '  ', ' ', [rfReplaceAll]);
end;


procedure TFormDeviceEditor.EditTypeNameExit(Sender: TObject);
var
  S: string;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  S := Trim(EditTypeName.Text);

  { сохраняем в модель }
  FDevice.DeviceTypeName := S;
  EditTypeName.Text := S;

  { prompt, если пусто }
  if S = '' then
    EditTypeName.TextPrompt := 'Тип прибора'
  else
    EditTypeName.TextPrompt := '';

  SetModified;
end;


procedure TFormDeviceEditor.EditVoltageQmaxExit(Sender: TObject);
var
  NewRate: Double;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  NewRate := NormalizeFloatInput(EditVoltageQmax.Text);

  { допустимы только доли 0..1 }
  if (NewRate <= 0) or (NewRate > 1) then
  begin
    EditVoltageQmax.Text := FloatToStr(FDevice.VoltageQmaxRate);
    Exit;
  end;

  if SameValue(FDevice.VoltageQmaxRate, NewRate) then
    Exit;

  FDevice.VoltageQmaxRate := NewRate;

  SetModified;
end;

procedure TFormDeviceEditor.EditVoltageQminExit(Sender: TObject);
var
  NewRate: Double;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  NewRate := NormalizeFloatInput(EditVoltageQmin.Text);

  { допустимы только доли 0..1 }
  if (NewRate <= 0) or (NewRate >= 1) then
  begin
    EditVoltageQmin.Text := FloatToStr(FDevice.VoltageQminRate);
    Exit;
  end;

  if SameValue(FDevice.VoltageQminRate, NewRate) then
    Exit;

  FDevice.VoltageQminRate := NewRate;

  SetModified;
end;



procedure TFormDeviceEditor.edtDocumentationExit(Sender: TObject);
var
  S: string;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  S := Trim(edtDocumentation.Text);

  { сохраняем в модель }
  FDevice.Documentation := S;
  edtDocumentation.Text := S;

  { prompt, если пусто }
  if S = '' then
    edtDocumentation.TextPrompt := 'Методика поверки'
  else
    edtDocumentation.TextPrompt := '';

  SetModified;
end;


procedure TFormDeviceEditor.edtManufacturerExit(Sender: TObject);
var
  S: string;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  S := Trim(edtManufacturer.Text);

  { сохраняем в модель }
  FDevice.Manufacturer := S;
  edtManufacturer.Text := S;

  { prompt и hint }
  if S <> '' then
  begin
    edtManufacturer.TextPrompt := '';
    edtManufacturer.Hint := S;
  end
  else
  begin
    edtManufacturer.TextPrompt := 'Изготовитель';
    edtManufacturer.Hint := '';
  end;

  SetModified;
end;

procedure TFormDeviceEditor.edtOwnerExit(Sender: TObject);
var
  S: string;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  S := Trim(edtOwner.Text);

  { сохраняем в модель }
  FDevice.Owner := S;
  edtOwner.Text := S;

  { prompt и hint }
  if S <> '' then
  begin
    edtOwner.TextPrompt := '';
    edtOwner.Hint := S;
  end
  else
  begin
    edtOwner.TextPrompt := 'Владелец';
    edtOwner.Hint := '';
  end;

  SetModified;
end;


procedure TFormDeviceEditor.edtReestrNumberExit(Sender: TObject);
var
  S: string;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  S := Trim(edtReestrNumber.Text);

  { сохраняем в модель }
  FDevice.ReestrNumber := S;
  edtReestrNumber.Text := S;

  { prompt, если пусто }
  if S = '' then
    edtReestrNumber.TextPrompt := 'ГРСИ'
  else
    edtReestrNumber.TextPrompt := '';

  SetModified;
end;

procedure TFormDeviceEditor.edtReestrNumberTyping(Sender: TObject);
var
  E: TEdit;
begin
  if FLoading then
    Exit;

  if not (Sender is TEdit) then
    Exit;

  E := TEdit(Sender);

  { убираем двойные пробелы }
  while Pos('  ', E.Text) > 0 do
    E.Text := StringReplace(E.Text, '  ', ' ', [rfReplaceAll]);
end;

procedure TFormDeviceEditor.edtSerialNumberExit(Sender: TObject);
var
  S: string;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  S := Trim(edtSerialNumber.Text);

  { сохраняем в модель }
  FDevice.SerialNumber := S;
  edtSerialNumber.Text := S;

  { prompt и hint }
  if S <> '' then
  begin
    edtSerialNumber.TextPrompt := '';
    edtSerialNumber.Hint := S;
  end
  else
  begin
    edtSerialNumber.TextPrompt := 'Заводской номер';
    edtSerialNumber.Hint := '';
  end;

  SetModified;
end;

function TFormDeviceEditor.GetPointByVisibleRow(ARow: Integer): TDevicePoint;
var
  i, VisibleIndex: Integer;
begin
  Result := nil;

  if (FDevice = nil) or (ARow < 0) then
    Exit;

  VisibleIndex := -1;

  for i := 0 to FDevice.Points.Count - 1 do
  begin
    if FDevice.Points[i].State <> osDeleted then
    begin
      Inc(VisibleIndex);

      if VisibleIndex = ARow then
      begin
        Result := FDevice.Points[i];
        Exit;
      end;
    end;
  end;
end;


procedure TFormDeviceEditor.edtSerialNumberTyping(Sender: TObject);
var
  E: TEdit;
begin
  if FLoading then
    Exit;

  if not (Sender is TEdit) then
    Exit;

  E := TEdit(Sender);

  { убираем двойные пробелы }
  while Pos('  ', E.Text) > 0 do
    E.Text := StringReplace(E.Text, '  ', ' ', [rfReplaceAll]);
end;
procedure TFormDeviceEditor.GridPointsGetValue(
  Sender: TObject;
  const ACol, ARow: Integer;
  var Value: TValue
);
var
  P: TDevicePoint;
  Qmax, Q: Double;
begin
  {-----------------------------------------------------}
  { Защита }
  {-----------------------------------------------------}
  if (FDevice = nil) then
    Exit;

  P := GetPointByVisibleRow(ARow);   // ← ВАЖНО
  if P = nil then
    Exit;

  {=====================================================}
  { НЕ зависят от прибора }
  {=====================================================}

  if ACol = StringColumnPointName.Index then
    Value := P.Name

  else if ACol = StringColumnPointFlowRate.Index then
    Value := FormatFloat('0.####', P.FlowRate)

  else if ACol = StringColumnPointFlowError.Index then
    Value := FormatAccuracy(P.FlowAccuracy)

  else if ACol = StringColumnPointPres.Index then
    Value := FormatPhys(P.Pressure)

  else if ACol = StringColumnPontTemp.Index then
    Value := FormatPhys(P.Temp)

  else if ACol = StringColumnPointTempError.Index then
  begin
    if (P.Temp = 0) or (P.TempAccuracy = '') or (P.TempAccuracy = '—') then
      Value := '—'
    else
      Value := FormatAccuracy(P.TempAccuracy);
  end

  else if ACol = StringColumnPointError.Index then
    Value := FormatDeviceError(P.Error)

  {=====================================================}
  { {Q и V}
  {=====================================================}
   else if ACol = StringColumnPointQ.Index then
    begin
      Qmax := FDevice.Qmax;
      Q := P.Q; //P.FlowRate * Qmax;
      if (Q <= 0) then
        Value := '—'
      else
        Value := FormatByBaseError(FDevice.FromBaseUnits(Q), P.Error);
    end

    {---------------------------}
    { V }
    {---------------------------}
    else if (ACol = StringColumnPointVolume.Index) then
    begin
      Qmax := FDevice.Qmax;
      Q := P.Q;//P.FlowRate * Qmax;
      if P.LimitVolume > 0 then
        Value := FormatByBaseError(P.LimitVolume, P.Error)

      else if (Q > 0) and (P.LimitTime > 0) then
      begin
        Value := FormatByBaseError(Q * P.LimitTime, P.Error);
      end

      else
        Value := '—';
    end
    {---------------------------}
    { IMP }
    {---------------------------}
      else if ACol = StringColumnPointImp.Index then
  begin
    if P.LimitImp = 0 then
      Value := '—'
    else
      Value := IntToStr(P.LimitImp);
  end


  {=====================================================}
  { INTEGER-КОЛОНКИ }
  {=====================================================}

  else if ACol = IntegerColumnPointRepeatsForm.Index then
  begin
    if P.RepeatsProtocol > 0 then
      Value := P.RepeatsProtocol
    else
      Value := 1;
  end

  else if ACol = PopupColumnFlowSource.Index then
    Value := TDevicePoint.GetPointFlowSourceTypeText(P.FlowSorceType)

  else if ACol = StringColumnHash.Index then
  begin
      Value := FDevice.UUID;

  end

  else if ACol = IntegerColumnPointRepeats.Index then
  begin
    if P.Repeats > 0 then
      Value := P.Repeats
    else
      Value := 1;
  end

  else if ACol = StringColumnPointStab.Index then
  begin
    if P.Pause = -1 then
      Value := 'Авто'
    else
      Value := P.Pause.ToString;
  end

  {=====================================================}
  { ВСЕГДА отображаются }
  {=====================================================}


  else if ACol = StringColumnPointTime.Index then
    Value := FormatTime(P.LimitTime)

  {=====================================================}
  { ЗАВИСЯТ ОТ ПРИБОРА: Q и V }
  {=====================================================}


   {
  else if (ACol = StringColumnPointQ.Index) or
          (ACol = StringColumnPointVolume.Index) then
  begin
    if (FDevice.Qmax <= 0) then
    begin
      Value := '—';
      Exit;
    end;

    if ACol = StringColumnPointQ.Index then
    begin
      if Q <= 0 then
        Value := '—'
      else
        Value := FormatByBaseError(FDevice.FromBaseUnits(Q), P.Error);
    end


    else
    begin
      if P.LimitVolume > 0 then
        Value := FormatByBaseError(P.LimitVolume, P.Error)

      else if (Q > 0) and (P.LimitTime > 0) then
        Value := FormatByBaseError(Q * P.LimitTime, P.Error)

      else
        Value := '—';
    end;
  end;    }
end;

procedure TFormDeviceEditor.GridPointsSetValue(
  Sender: TObject;
  const ACol, ARow: Integer;
  const Value: TValue
);
  function TryGetDeviceValueByName(const AName: string; out AValue: Double): Boolean;
  var
    NameNorm: string;
  begin
    Result := False;
    AValue := 0;
    NameNorm := UpperCase(Trim(AName));
    if NameNorm = 'QMIN' then
    begin
      AValue := FDevice.Qmin;
      Exit(True);
    end;
    if NameNorm = 'QTR' then
    begin
      AValue := FDevice.Qtr;
      Exit(True);
    end;
    if (NameNorm = 'Q2TR')  then
    begin
      AValue := FDevice.Q2tr;
      Exit(True);
    end;
    if NameNorm = 'QNOM' then
    begin
      AValue := FDevice.Qnom;
      Exit(True);
    end;
    if NameNorm = 'QMAX' then
    begin
      AValue := FDevice.Qmax;
      Exit(True);
    end;
  end;

  function IsValidStabilization(const AValue: Integer): Boolean;
  begin
    Result := AValue >= 0;
  end;

  function TryApplyPointNameFormula(const AText: string; AP: TDevicePoint): Boolean;
  var
    SepPos, I, StartColPos: Integer;
    CoefText, ColText: string;
    K, ColValue: Double;
    Ch: Char;
  begin
    Result := False;
    if (AP = nil) then
      Exit;

    K := 1;
    SepPos := Pos('*', AText);
    if SepPos = 0 then
      SepPos := Pos('·', AText);
    if SepPos = 0 then
    begin
      for I := 1 to Length(AText) do
        if AText[I] = ' ' then
        begin
          SepPos := I;
          Break;
        end;
    end;

    if SepPos > 0 then
    begin
      CoefText := Trim(Copy(AText, 1, SepPos - 1));
      ColText := Trim(Copy(AText, SepPos + 1, MaxInt));
      if ColText = '' then
        Exit;
      if CoefText <> '' then
        K := NormalizeFloatInput(CoefText);
    end
    else
    begin
      StartColPos := 0;
      for I := 1 to Length(AText) do
      begin
        Ch := AText[I];
        if not (Ch in ['0'..'9', ',', '.', ' ']) then
        begin
          StartColPos := I;
          Break;
        end;
      end;

      if StartColPos > 1 then
      begin
        CoefText := Trim(Copy(AText, 1, StartColPos - 1));
        ColText := Trim(Copy(AText, StartColPos, MaxInt));
        if CoefText <> '' then
          K := NormalizeFloatInput(CoefText);
      end
      else
      begin
        ColText := Trim(AText);
      end;
    end;

    if (ColText = '') or (not TryGetDeviceValueByName(ColText, ColValue)) then
      Exit;

    if FDevice.Qmax > 0 then
    begin
      AP.FlowRate := (K * ColValue) / FDevice.Qmax;
      Result := True;
    end;
  end;
var
  P: TDevicePoint;
  Qmax, Q, V, Tm, Coef: Double;
  Stabilization: Integer;
  S: string;
begin
  if (FDevice = nil) then
    Exit;

  P := GetPointByVisibleRow(ARow);
  if P = nil then
    Exit;

  S := Trim(Value.AsString);

  if ACol = StringColumnPointName.Index then
  begin
    P.Name := S;
    TryApplyPointNameFormula(S, P);
    V := P.FlowRate * FDevice.Qmax * P.LimitTime;
    P.LimitVolume := V;
    Q := P.FlowRate * FDevice.Qmax;
    P.Q := Q;
  end

  else if ACol = StringColumnPointStab.Index then
  begin
    if SameText(S, 'Авто') or
       (not TryStrToInt(S, Stabilization)) or
       (not IsValidStabilization(Stabilization)) then
      Stabilization := -1;

    P.Pause := Stabilization;
  end

  else if ACol = StringColumnPointPres.Index then
    P.Pressure := NormalizeFloatInput(S)

  else if ACol = StringColumnPontTemp.Index then
    P.Temp := NormalizeFloatInput(S)

  else if ACol = StringColumnPointTempError.Index then
    P.TempAccuracy := NormalizeAccuracyInput(S)

  else if ACol = StringColumnPointFlowError.Index then
    P.FlowAccuracy := NormalizeAccuracyInput(S)

  else if ACol = StringColumnPointError.Index then
    P.Error := NormalizeFloatInput(S)

  else if ACol = IntegerColumnPointRepeatsForm.Index then
    P.RepeatsProtocol := Round(NormalizeFloatInput(S))

  else if ACol = IntegerColumnPointRepeats.Index then
    P.Repeats := Round(NormalizeFloatInput(S))

  else if ACol = PopupColumnFlowSource.Index then
  begin
    if Value.IsOrdinal then
      P.FlowSorceType := FlowSourceTypeItemIndexToValue(Value.AsOrdinal)
    else
      P.FlowSorceType := FlowSourceTypeItemIndexToValue(
        PopupColumnFlowSource.Items.IndexOf(S)
      );
  end

  else
  begin
    Qmax := FDevice.Qmax;
    Coef := FDevice.Coef;
    Q := P.Q;

    //P.FlowRate * Qmax;

    if ACol = StringColumnPointFlowRate.Index then
    begin
      P.FlowRate := NormalizeFloatInput(S);
      Q := P.FlowRate * Qmax;
      P.Q := Q;
    end

    else if ACol = StringColumnPointQ.Index then
    begin
      Q := FDevice.ToBaseUnits(NormalizeFloatInput(S));
      P.Q := Q;
      if Qmax > 0 then
        P.FlowRate := P.Q / Qmax;
    end

    else if ACol = StringColumnPointVolume.Index then
    begin
      V := NormalizeFloatInput(S);
      P.LimitVolume := V;

      if (V > 0) and (Q > 0) then
        P.LimitTime := V / Q;

      if (V > 0) and (Coef > 0) then
        P.LimitImp := Round(V * Coef);
    end

    else if ACol = StringColumnPointImp.Index then
    begin
      P.LimitImp := Round(NormalizeFloatInput(S));

      if (P.LimitImp > 0) and (Coef > 0) then
      begin
        V := P.LimitImp / Coef;
        P.LimitVolume := V;

        if P.Q > 0 then
          P.LimitTime := V / P.Q;
      end;
    end

    else if ACol = StringColumnPointTime.Index then
    begin
      Tm := NormalizeFloatInput(S);
      P.LimitTime := Tm;

      if (Tm > 0) and (P.Q > 0) then
      begin
        V := P.Q * Tm;
        P.LimitVolume := V;

        if Coef > 0 then
          P.LimitImp := Round(V * Coef);
      end;
    end;
  end;
  P.State := osModified;
  SetModified;
  UpdatePointsGrid;
end;


procedure TFormDeviceEditor.InitCategoryComboEdit;
var
  C: TDeviceCategory;
  TextValue: string;
begin
  if (AppServices.DataManager.ActiveDeviceRepo = nil) or (FDevice = nil) then
    Exit;

  {----------------------------------}
  { Заполняем список категорий }
  {----------------------------------}
  ceCategory.Items.BeginUpdate;
  try
    ceCategory.Items.Clear;

    for C in AppServices.DataManager.Categories do
    begin
      // ⛔ пропускаем служебную категорию
      if C.ID = -1 then
        Continue;

      // ✅ сохраняем ID в Objects
      ceCategory.Items.AddObject(C.Name, TObject(C.ID));
    end;
  finally
    ceCategory.Items.EndUpdate;
  end;

  {----------------------------------}
  { Определяем отображаемый текст }
  {----------------------------------}
  if FDevice.Category > 0 then
    TextValue :=
      AppServices.DataManager.ActiveTypeRepo.CategoryToText(
        FDevice.Category,
        FDevice.CategoryName
      )
  else if FDevice.Category = -1 then
    TextValue := FDevice.CategoryName
  else
    TextValue := '';

  ceCategory.Text := TextValue;
  ceCategory.Hint := TextValue;
end;

procedure TFormDeviceEditor.UpdatePointsGrid;
var
  i, VisibleCount: Integer;
begin
  if FDevice = nil then
    Exit;

  SortPoints;

  VisibleCount := 0;

  for i := 0 to FDevice.Points.Count - 1 do
    if FDevice.Points[i].State <> osDeleted then
      Inc(VisibleCount);

  RefreshGridRowCount(GridPoints, VisibleCount, 'device-points');
  RefreshGridValues(GridPoints, 'device-points');

  { корректировка текущей строки }
  if GridPoints.Row >= GridPoints.RowCount then
    GridPoints.Row := GridPoints.RowCount - 1;

  if GridPoints.RowCount = 0 then
    GridPoints.Row := -1;

end;

procedure TFormDeviceEditor.SortPoints;
var
  SortAsc: Boolean;
  SortCol: Integer;
begin
  if (FDevice = nil) or (FDevice.Points = nil) or (FDevice.Points.Count < 2) then
    Exit;

  SortCol := FPointSortColumn;
  if (SortCol <> StringColumnPointName.Index) and
     (SortCol <> StringColumnPointFlowRate.Index) and
     (SortCol <> StringColumnPointTime.Index) then
    Exit;

  SortAsc := FPointSortAscending;

  FDevice.Points.Sort(
    TComparer<TDevicePoint>.Construct(
      function(const Left, Right: TDevicePoint): Integer
      begin
        if Left = Right then
          Exit(0);
        if Left = nil then
          Exit(1);
        if Right = nil then
          Exit(-1);

        if (Left.State = osDeleted) and (Right.State <> osDeleted) then
          Exit(1);
        if (Left.State <> osDeleted) and (Right.State = osDeleted) then
          Exit(-1);

        if SortCol = StringColumnPointName.Index then
          Result := CompareText(Left.Name, Right.Name)
        else if SortCol = StringColumnPointFlowRate.Index then
          Result := CompareValue(Left.FlowRate, Right.FlowRate)
        else
          Result := CompareValue(Left.LimitTime, Right.LimitTime);

        if Result = 0 then
          Result := CompareValue(Left.Num, Right.Num);

        if (Result = 0) and (Left.ID <> Right.ID) then
          Result := CompareValue(Left.ID, Right.ID);

        if not SortAsc then
          Result := -Result;
      end
    )
  );
end;

procedure TFormDeviceEditor.SetModified;
begin
  if FLoading then
    Exit;

  if FDevice = nil then
    Exit;

  FDevice.State := osModified;
end;

procedure TFormDeviceEditor.FlushPendingChanges;
begin
  if (FDevice = nil) or FLoading then
    Exit;

  if EditName.IsFocused then
    EditNameExit(EditName)
  else if EditTypeName.IsFocused then
    EditTypeNameExit(EditTypeName)
  else if edtManufacturer.IsFocused then
    edtManufacturerExit(edtManufacturer)
  else if EditModification.IsFocused then
    EditModificationExit(EditModification)
  else if edtReestrNumber.IsFocused then
    edtReestrNumberExit(edtReestrNumber)
  else if edtDocumentation.IsFocused then
    edtDocumentationExit(edtDocumentation)
  else if EditAccuracyClass.IsFocused then
    EditAccuracyClassExit(EditAccuracyClass)
  else if EditTemp.IsFocused or EditError.IsFocused then
    EditTempExit(EditTemp)
  else if EditQmax.IsFocused then
    EditQmaxExit(EditQmax)
  else if EditQnom.IsFocused then
    EditQnomExit(EditQnom)
  else if EditQmin.IsFocused then
    EditQminExit(EditQmin)
  else if EditQtr.IsFocused then
    EditQtrExit(EditQtr)
  else if EditVoltageQmax.IsFocused then
    EditVoltageQmaxExit(EditVoltageQmax)
  else if EditVoltageQmin.IsFocused then
    EditVoltageQminExit(EditVoltageQmin)
  else if EditCoef.IsFocused then
    EditCoefExit(EditCoef)
  else if EditFreq.IsFocused then
    EditFreqExit(EditFreq)
  else if EditFreqFlowRate.IsFocused then
    EditFreqFlowRateExit(EditFreqFlowRate)
  else if edtOwner.IsFocused then
    edtOwnerExit(edtOwner)
  else if edtSerialNumber.IsFocused then
    edtSerialNumberExit(edtSerialNumber)
  else if mmoComment.IsFocused then
    mmoCommentExit(mmoComment);

  { ComboBox changes must also be captured when OK is pressed immediately
    after selecting an item. }
  if cbInputType.ItemIndex >= 0 then
    FDevice.InputType := cbInputType.ItemIndex;

  UpdateDigitalInterfaceFromUI;
end;

function TFormDeviceEditor.FindDigitalLibraryIndex(
  const AModuleName: string): Integer;
var
  I: Integer;
  Manager: TPluginManager;
begin
  Result := -1;
  Manager := CurrentPluginManager;
  if not Assigned(Manager) then
    Exit;

  for I := 0 to Manager.Count - 1 do
    if Assigned(Manager.Plugin[I]) and
       SameText(Manager.Plugin[I].ModuleName, AModuleName) then
      Exit(I);
end;

function TFormDeviceEditor.SelectedDigitalLibraryName(
  ACombo: TComboBox): string;
var
  Manager: TPluginManager;
begin
  Result := '';
  Manager := CurrentPluginManager;
  if Assigned(ACombo) and Assigned(Manager) and
     (ACombo.ItemIndex >= 0) and (ACombo.ItemIndex < Manager.Count) and
     Assigned(Manager.Plugin[ACombo.ItemIndex]) then
    Result := Manager.Plugin[ACombo.ItemIndex].ModuleName;
end;

procedure TFormDeviceEditor.RefreshDigitalLibraries;
var
  I: Integer;
  DisplayName: string;
  Manager: TPluginManager;
  WasLoading: Boolean;
begin
  Manager := CurrentPluginManager;
  if not Assigned(Manager) then
    Exit;

  Manager.RefreshPlugins;
  cbLibrares.ItemWidth := 300;
  if Assigned(FInterfaceLibraryCopy) then
    FInterfaceLibraryCopy.ItemWidth := 300;
  WasLoading := FLoading;
  FLoading := True;
  try
    cbLibrares.Items.BeginUpdate;
    try
      cbLibrares.Clear;
      for I := 0 to Manager.Count - 1 do
        if Assigned(Manager.Plugin[I]) then
        begin
          DisplayName := Trim(Manager.Plugin[I].Vendor);
          if DisplayName = '' then
            DisplayName := Trim(Manager.Plugin[I].Info);
          if DisplayName = '' then
            DisplayName := Manager.Plugin[I].ModuleName;
          cbLibrares.Items.Add(DisplayName);
        end;
    finally
      cbLibrares.Items.EndUpdate;
    end;

    if Assigned(FInterfaceLibraryCopy) then
      FInterfaceLibraryCopy.Items.Assign(cbLibrares.Items);
  finally
    FLoading := WasLoading;
  end;
end;

procedure TFormDeviceEditor.SyncDigitalInterfaceCopy;
var
  ProtocolIndex: Integer;
begin
  if (FDevice = nil) or not Assigned(FInterfaceLibraryCopy) then
    Exit;

  FSyncingDigitalInterface := True;
  try
    RefreshDigitalLibraries;
    FInterfaceLibraryCopy.Items.Assign(cbLibrares.Items);
    ProtocolIndex := FindDigitalLibraryIndex(FDevice.ProtocolName);
    FInterfaceLibraryCopy.ItemIndex := ProtocolIndex;

    FInterfaceBaudRateCopy.Items.Assign(cbBaudRate.Items);
    case FDevice.BaudRate of
      2400: FInterfaceBaudRateCopy.ItemIndex := 0;
      4800: FInterfaceBaudRateCopy.ItemIndex := 1;
      9600: FInterfaceBaudRateCopy.ItemIndex := 2;
      19200: FInterfaceBaudRateCopy.ItemIndex := 3;
      115200: FInterfaceBaudRateCopy.ItemIndex := 4;
    else
      FInterfaceBaudRateCopy.ItemIndex := -1;
    end;

    FInterfaceParityCopy.Items.Assign(cbParity.Items);
    if (FDevice.Parity >= 0) and
       (FDevice.Parity < FInterfaceParityCopy.Items.Count) then
      FInterfaceParityCopy.ItemIndex := FDevice.Parity
    else
      FInterfaceParityCopy.ItemIndex := -1;

    if FDevice.DeviceAddress >= 0 then
      FInterfaceAddressCopy.Text := IntToStr(FDevice.DeviceAddress)
    else
      FInterfaceAddressCopy.Text := '';
  finally
    FSyncingDigitalInterface := False;
  end;
end;

procedure TFormDeviceEditor.DigitalInterfaceOriginalChange(Sender: TObject);
begin
  if FLoading or FSyncingDigitalInterface then
    Exit;

  FSyncingDigitalInterface := True;
  try
    if Sender = cbLibrares then
    begin
      FInterfaceLibraryCopy.Items.Assign(cbLibrares.Items);
      FInterfaceLibraryCopy.ItemIndex := cbLibrares.ItemIndex;
    end
    else if Sender = cbBaudRate then
      FInterfaceBaudRateCopy.ItemIndex := cbBaudRate.ItemIndex
    else if Sender = cbParity then
      FInterfaceParityCopy.ItemIndex := cbParity.ItemIndex;
  finally
    FSyncingDigitalInterface := False;
  end;
end;

procedure TFormDeviceEditor.DigitalInterfaceCopyChange(Sender: TObject);
begin
  if Sender = FTabItemDigitalInterface then
  begin
    SyncDigitalInterfaceCopy;
    Exit;
  end;

  if FLoading or FSyncingDigitalInterface then
    Exit;

  FSyncingDigitalInterface := True;
  try
    if Sender = FInterfaceLibraryCopy then
    begin
      cbLibrares.Items.Assign(FInterfaceLibraryCopy.Items);
      cbLibrares.ItemIndex := FInterfaceLibraryCopy.ItemIndex;
    end
    else if Sender = FInterfaceBaudRateCopy then
      cbBaudRate.ItemIndex := FInterfaceBaudRateCopy.ItemIndex
    else if Sender = FInterfaceParityCopy then
      cbParity.ItemIndex := FInterfaceParityCopy.ItemIndex;
  finally
    FSyncingDigitalInterface := False;
  end;
end;

procedure TFormDeviceEditor.DigitalInterfaceAddressExit(Sender: TObject);
begin
  if FLoading or FSyncingDigitalInterface then
    Exit;

  FSyncingDigitalInterface := True;
  try
    if Sender = edtAddr then
      FInterfaceAddressCopy.Text := edtAddr.Text
    else if Sender = FInterfaceAddressCopy then
      edtAddr.Text := FInterfaceAddressCopy.Text;
  finally
    FSyncingDigitalInterface := False;
  end;
end;

procedure TFormDeviceEditor.UpdateDigitalInterfaceFromUI;
const
  BaudRates: array[0..4] of Integer = (2400, 4800, 9600, 19200, 115200);
var
  NewAddress: Integer;
begin
  if FDevice = nil then
    Exit;

  if Assigned(FInterfaceLibraryCopy) and
     (FInterfaceLibraryCopy.ItemIndex >= 0) then
    FDevice.ProtocolName := SelectedDigitalLibraryName(FInterfaceLibraryCopy)
  else if cbLibrares.ItemIndex >= 0 then
    FDevice.ProtocolName := SelectedDigitalLibraryName(cbLibrares)
  else
    FDevice.ProtocolName := '';

  if Assigned(FInterfaceBaudRateCopy) and
     (FInterfaceBaudRateCopy.ItemIndex >= Low(BaudRates)) and
     (FInterfaceBaudRateCopy.ItemIndex <= High(BaudRates)) then
    FDevice.BaudRate := BaudRates[FInterfaceBaudRateCopy.ItemIndex]
  else if (cbBaudRate.ItemIndex >= Low(BaudRates)) and
          (cbBaudRate.ItemIndex <= High(BaudRates)) then
    FDevice.BaudRate := BaudRates[cbBaudRate.ItemIndex];

  if Assigned(FInterfaceParityCopy) and
     (FInterfaceParityCopy.ItemIndex >= 0) then
    FDevice.Parity := FInterfaceParityCopy.ItemIndex
  else if cbParity.ItemIndex >= 0 then
    FDevice.Parity := cbParity.ItemIndex;

  if Assigned(FInterfaceAddressCopy) then
    edtAddr.Text := FInterfaceAddressCopy.Text;

  if Trim(edtAddr.Text) = '' then
    FDevice.DeviceAddress := -1
  else if TryStrToInt(Trim(edtAddr.Text), NewAddress) then
    FDevice.DeviceAddress := NewAddress;
end;


function TFormDeviceEditor.DeviceChanged: Boolean;
var
  I: Integer;
  L, R: TDevicePoint;
begin
  Result := False;

  if FDevice = nil then
    Exit;

  if FLoadedDeviceSnapshot = nil then
    Exit(True);

  Result :=
    (FDevice.DeviceTypeUUID <> FLoadedDeviceSnapshot.DeviceTypeUUID) or
    (FDevice.DeviceTypeName <> FLoadedDeviceSnapshot.DeviceTypeName) or
    (FDevice.DeviceTypeRepo <> FLoadedDeviceSnapshot.DeviceTypeRepo) or
    (FDevice.RepoTypeName <> FLoadedDeviceSnapshot.RepoTypeName) or
    (FDevice.SerialNumber <> FLoadedDeviceSnapshot.SerialNumber) or
    (FDevice.Name <> FLoadedDeviceSnapshot.Name) or
    (FDevice.Modification <> FLoadedDeviceSnapshot.Modification) or
    (FDevice.Manufacturer <> FLoadedDeviceSnapshot.Manufacturer) or
    (FDevice.Owner <> FLoadedDeviceSnapshot.Owner) or
    (FDevice.ReestrNumber <> FLoadedDeviceSnapshot.ReestrNumber) or
    (FDevice.Category <> FLoadedDeviceSnapshot.Category) or
    (FDevice.CategoryName <> FLoadedDeviceSnapshot.CategoryName) or
    (FDevice.AccuracyClass <> FLoadedDeviceSnapshot.AccuracyClass) or
    (FDevice.RegDate <> FLoadedDeviceSnapshot.RegDate) or
    (FDevice.ValidityDate <> FLoadedDeviceSnapshot.ValidityDate) or
    (FDevice.DateOfManufacture <> FLoadedDeviceSnapshot.DateOfManufacture) or
    (FDevice.IVI <> FLoadedDeviceSnapshot.IVI) or
    (FDevice.Documentation <> FLoadedDeviceSnapshot.Documentation) or
    (FDevice.DN <> FLoadedDeviceSnapshot.DN) or
    (not SameValue(FDevice.Qmax, FLoadedDeviceSnapshot.Qmax)) or
    (not SameValue(FDevice.Qmin, FLoadedDeviceSnapshot.Qmin)) or
    (not SameValue(FDevice.Qnom, FLoadedDeviceSnapshot.Qnom)) or
    (not SameValue(FDevice.Qtr, FLoadedDeviceSnapshot.Qtr)) or
    (FDevice.Temp <> FLoadedDeviceSnapshot.Temp) or
    (not SameValue(FDevice.Error, FLoadedDeviceSnapshot.Error)) or
    (FDevice.VerificationMethod <> FLoadedDeviceSnapshot.VerificationMethod) or
    (FDevice.ProcedureName <> FLoadedDeviceSnapshot.ProcedureName) or
    (FDevice.MeasuredDimension <> FLoadedDeviceSnapshot.MeasuredDimension) or
    (FDevice.Units <> FLoadedDeviceSnapshot.Units) or
    (FDevice.OutputType <> FLoadedDeviceSnapshot.OutputType) or
    (FDevice.DimensionCoef <> FLoadedDeviceSnapshot.DimensionCoef) or
    (FDevice.OutputSet <> FLoadedDeviceSnapshot.OutputSet) or
    (FDevice.Freq <> FLoadedDeviceSnapshot.Freq) or
    (not SameValue(FDevice.Coef, FLoadedDeviceSnapshot.Coef)) or
    (not SameValue(FDevice.FreqFlowRate, FLoadedDeviceSnapshot.FreqFlowRate)) or
    (FDevice.VoltageRange <> FLoadedDeviceSnapshot.VoltageRange) or
    (not SameValue(FDevice.VoltageQminRate, FLoadedDeviceSnapshot.VoltageQminRate)) or
    (not SameValue(FDevice.VoltageQmaxRate, FLoadedDeviceSnapshot.VoltageQmaxRate)) or
    (FDevice.CurrentRange <> FLoadedDeviceSnapshot.CurrentRange) or
    (not SameValue(FDevice.CurrentQminRate, FLoadedDeviceSnapshot.CurrentQminRate)) or
    (not SameValue(FDevice.CurrentQmaxRate, FLoadedDeviceSnapshot.CurrentQmaxRate)) or
    (FDevice.ProtocolName <> FLoadedDeviceSnapshot.ProtocolName) or
    (FDevice.BaudRate <> FLoadedDeviceSnapshot.BaudRate) or
    (FDevice.Parity <> FLoadedDeviceSnapshot.Parity) or
    (FDevice.DeviceAddress <> FLoadedDeviceSnapshot.DeviceAddress) or
    (FDevice.InputType <> FLoadedDeviceSnapshot.InputType) or
    (FDevice.SpillageType <> FLoadedDeviceSnapshot.SpillageType) or
    (FDevice.SpillageStop <> FLoadedDeviceSnapshot.SpillageStop) or
    (FDevice.Repeats <> FLoadedDeviceSnapshot.Repeats) or
    (FDevice.RepeatsProtocol <> FLoadedDeviceSnapshot.RepeatsProtocol) or
    (FDevice.Description <> FLoadedDeviceSnapshot.Description) or
    (FDevice.ReportingForm <> FLoadedDeviceSnapshot.ReportingForm);

  if Result then
    Exit;

  if FDevice.Points.Count <> FLoadedDeviceSnapshot.Points.Count then
    Exit(True);

  for I := 0 to FDevice.Points.Count - 1 do
  begin
    L := FDevice.Points[I];
    R := FLoadedDeviceSnapshot.Points[I];

    if (L.State <> R.State) or (L.Name <> R.Name) or
       (not SameValue(L.FlowRate, R.FlowRate)) or
       (L.FlowAccuracy <> R.FlowAccuracy) or
       (not SameValue(L.Pressure, R.Pressure)) or
       (not SameValue(L.Temp, R.Temp)) or
       (L.TempAccuracy <> R.TempAccuracy) or
       (L.LimitImp <> R.LimitImp) or
       (not SameValue(L.LimitVolume, R.LimitVolume)) or
       (not SameValue(L.LimitTime, R.LimitTime)) or
       (L.SpillageStop <> R.SpillageStop) or
       (L.SpillageType <> R.SpillageType) or
       (L.EtalonType <> R.EtalonType) or
       (L.FlowSorceType <> R.FlowSorceType) or
       (not SameValue(L.Error, R.Error)) or
       (L.Pause <> R.Pause) or
       (L.RepeatsProtocol <> R.RepeatsProtocol) or
       (L.Repeats <> R.Repeats) then
      Exit(True);
  end;
end;

procedure TFormDeviceEditor.CloseEditor(ASave: Boolean);
begin
  { Сохранение выполняется только в FormCloseQuery при ModalResult = mrOk.
    Метод оставлен как совместимый переходник, чтобы не обойти общий сценарий
    закрытия и восстановления при Cancel. }
  if ASave then
    ModalResult := mrOk
  else
    ModalResult := mrCancel;
end;


end.
