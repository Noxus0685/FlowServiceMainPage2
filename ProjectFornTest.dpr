program ProjectFornTest;

uses
  FMX.Forms,
  frmCalibrCoefs in 'frmCalibrCoefs.pas' {FrameCalibrCoefs: TFrame},
  frmFlowMeterProperties in 'frmFlowMeterProperties.pas' {FrameFlowMeterProperties: TFrame},
  frmMainTable in 'frmMainTable.pas' {FrameMainTable: TFrame},
  frmPhotoReading in 'frmPhotoReading.pas' {FormPhotoReading},
  frmMeasurementRun in 'frmMeasurementRun.pas' {FrameMeasurementRun: TFrame},
  frmMRResults in 'frmMRResults.pas' {FrameMRResults: TFrame},
  frmProceed in 'frmProceed.pas' {FrameProceed: TFrame},
  frmProtocol in 'frmProtocol.pas' {FrameProtocol: TFrame},
  fuDeviceEdit in 'fuDeviceEdit.pas' {FormDeviceEditor},
  fuDeviceSelect in 'fuDeviceSelect.pas' {FormDeviceSelect},
  fuMeterValues in 'fuMeterValues.pas' {FormMeterValues},
  fuTable_Main in 'fuTable_Main.pas' {TableMainForm},
  fuTypeEditor in 'fuTypeEditor.pas' {FormTypeEditor},
  fuTypeSelect in 'fuTypeSelect.pas' {FormTypeSelect},
  System.StartUpCopy,
  System.SysUtils,
  System.IOUtils,
  uBaseProcedures in 'uBaseProcedures.pas',
  uClasses in 'uClasses.pas',
  uDataManager in 'uDataManager.pas',
  uDebugLog in 'uDebugLog.pas',
  uDeviceClass in 'uDeviceClass.pas',
  uMKSDebug in 'uMKSDebug.pas',
  uFlowMeter in 'uFlowMeter.pas',
  uGraphsViewConfig in 'uGraphsViewConfig.pas',
  uMeasurementRun in 'uMeasurementRun.pas',
  uAutoMeasurementTestRunner in 'uAutoMeasurementTestRunner.pas',
  uMeterValue in 'uMeterValue.pas',
  uObservable in 'uObservable.pas',
  uParameter in 'uParameter.pas',
  uProtocols in 'uProtocols.pas',
  uProjectSettings in 'uProjectSettings.pas',
  uRepositories in 'uRepositories.pas',
  uAppServices in 'uAppServices.pas',
  uCamera in 'uCamera.pas',
  uAppVersion in 'uAppVersion.pas',
  uOpenXmlXlsx in 'uOpenXmlXlsx.pas',
  uReportTemplates in 'uReportTemplates.pas',
  uResultsXlsxExporter in 'uResultsXlsxExporter.pas',
  uGridXlsxExporter in 'uGridXlsxExporter.pas',
  uTable_Data in 'uTable_Data.pas' {TableDM: TDataModule},
  uWorkTable in 'uWorkTable.pas',
  frmChannelProperties in 'frmChannelProperties.pas' {FrameChannelProperties: TFrame},
  frmWorkTableProperties in 'frmWorkTableProperties.pas' {FrameWorkTableProperties: TFrame},
  frmMeterValueSelect in 'frmMeterValueSelect.pas' {FormMeterValueSelect},
  frmMeterValueEditFrame in 'frmMeterValueEditFrame.pas' {FrameMeterValueEdit: TFrame},
  uControlRegister in 'uControlRegister.pas',
  uSyncSetup in 'uSyncSetup.pas',
  FmxHelper in 'FmxHelper.pas',
  frmGraphsWorkspace in 'frmGraphsWorkspace.pas' {Frame1: TFrame},
  FMX.SimpleChart in 'Components\FP\FMX.SimpleChart.pas';

{$R *.res}


begin
  Application.Initialize;
  InitDebugLog;
  AppServices := TAppServices.Create;
  AppServices.Initialize(
    TPath.Combine(ExtractFilePath(ParamStr(0)), 'DATA\Projects\project.fpp')
  );


  {--------------------------------------------------}
  { Формы }
  {--------------------------------------------------}
 // Application.CreateForm(TFormDeviceSelect, FormDeviceSelect);
 // Application.CreateForm(TFormTypeSelect, FormTypeSelect);
//  Application.CreateForm(TFormTypeEditor, FormTypeEditor);
  Application.CreateForm(TTableMainForm, TableMainForm);
  Application.CreateForm(TFormMeterValues, FormMeterValues);
  //  Application.CreateForm(TFormDeviceEditor, FormDeviceEditor);
//  Application.CreateForm(TDM, DM);
  Application.Run;

  {--------------------------------------------------}
  { Централизованное завершение }
  {--------------------------------------------------}
  if AppServices <> nil then
    AppServices.Shutdown;
  FreeAndNil(AppServices);
  // AppServices освобождается в finalization секции uAppServices.
  // Нельзя уничтожать его здесь: во время завершения FMX/финализации другие
  // объекты ещё могут обращаться к AppServices.DataManager и получать AV
  // на вызове метода у уже освобождённого/обнулённого глобального объекта.
end.
