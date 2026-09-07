unit uCameraFFmpeg;

interface

uses
  FMX.Graphics, System.Classes, System.SyncObjs, System.SysUtils;

type
  TFFmpegBitmapReadyProc = reference to procedure(
    const ABitmap: FMX.Graphics.TBitmap);
  TFFmpegErrorProc = reference to procedure(const AMessage: string);

  TCameraFFmpegBackend = class
  private
    FLock: TCriticalSection;
    FThread: TThread;
    FRunning: Boolean;
    FDestroying: Boolean;
    FDispatchQueued: Boolean;
    FURI: string;
    FUserName: string;
    FPassword: string;
    FFrameRate: Integer;
    FLatestJPEG: TBytes;
    FOnFrame: TFFmpegBitmapReadyProc;
    FOnError: TFFmpegErrorProc;
    FLastError: string;
{$IFDEF MSWINDOWS}
    FProcessHandle: NativeUInt;
{$ENDIF}
    procedure Execute;
    function RunFFmpeg: Boolean;
    procedure SubmitJPEG(const AData: TBytes);
    procedure DeliverLatestFrame;
    procedure ReportError(const AMessage: string);
    function BuildAuthenticatedURI: string;
    class function FindPreparationScript: string; static;
    class function TryPrepareDevelopmentRuntime(
      out AError: string): Boolean; static;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Start(const AURI, AUserName, APassword: string;
      const AFrameRate: Integer; const AOnFrame: TFFmpegBitmapReadyProc;
      const AOnError: TFFmpegErrorProc = nil);
    procedure Stop;
    class function ResolveExecutable: string; static;
    class function RuntimeAvailable(out AError: string): Boolean; static;
    property Running: Boolean read FRunning;
    property LastError: string read FLastError;
  end;

implementation

uses
  System.Math, System.NetEncoding, System.StrUtils
{$IFDEF MSWINDOWS}
  , Winapi.Windows
{$ENDIF}
{$IFDEF POSIX}
  , Posix.Stdio, Posix.Unistd
{$ENDIF}
  ;

type
  TJPEGAccumulator = class
  private
    FBuffer: TBytes;
    function FindMarker(const AFirst, ASecond: Byte;
      const AStart: Integer): Integer;
    procedure RemovePrefix(const ACount: Integer);
  public
    procedure Append(const ABuffer; const ACount: Integer);
    function TryExtract(out AJPEG: TBytes): Boolean;
  end;

function TJPEGAccumulator.FindMarker(const AFirst, ASecond: Byte;
  const AStart: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := Max(0, AStart) to Length(FBuffer) - 2 do
    if (FBuffer[I] = AFirst) and (FBuffer[I + 1] = ASecond) then
      Exit(I);
end;

procedure TJPEGAccumulator.RemovePrefix(const ACount: Integer);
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

procedure TJPEGAccumulator.Append(const ABuffer; const ACount: Integer);
const
  CMaxBuffer = 32 * 1024 * 1024;
var
  OldLength: Integer;
begin
  if ACount <= 0 then
    Exit;
  OldLength := Length(FBuffer);
  SetLength(FBuffer, OldLength + ACount);
  Move(ABuffer, FBuffer[OldLength], ACount);
  if Length(FBuffer) > CMaxBuffer then
    SetLength(FBuffer, 0);
end;

function TJPEGAccumulator.TryExtract(out AJPEG: TBytes): Boolean;
const
  CMaxBuffer = 32 * 1024 * 1024;
var
  StartPos, EndPos, FrameLength: Integer;
begin
  Result := False;
  SetLength(AJPEG, 0);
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
  SetLength(AJPEG, FrameLength);
  Move(FBuffer[StartPos], AJPEG[0], FrameLength);
  RemovePrefix(EndPos + 2);
  Result := True;
end;

function PercentEncode(const AValue: string): string;
const
  Hex: array[0..15] of Char = '0123456789ABCDEF';
var
  Bytes: TBytes;
  B: Byte;
begin
  Result := '';
  Bytes := TEncoding.UTF8.GetBytes(AValue);
  for B in Bytes do
    if ((B >= Ord('a')) and (B <= Ord('z'))) or
       ((B >= Ord('A')) and (B <= Ord('Z'))) or
       ((B >= Ord('0')) and (B <= Ord('9'))) or
       CharInSet(Char(B), ['-', '.', '_', '~']) then
      Result := Result + Char(B)
    else
      Result := Result + '%' + Hex[B shr 4] + Hex[B and $0F];
end;

function QuoteWindowsArgument(const AValue: string): string;
begin
  Result := '"' + StringReplace(AValue, '"', '\"', [rfReplaceAll]) + '"';
end;

function QuoteShellArgument(const AValue: string): string;
begin
  Result := #39 + StringReplace(AValue, #39,
    #39 + '"' + #39 + '"' + #39, [rfReplaceAll]) + #39;
end;

constructor TCameraFFmpegBackend.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FFrameRate := 5;
end;

destructor TCameraFFmpegBackend.Destroy;
begin
  FDestroying := True;
  Stop;
  FLock.Free;
  inherited;
end;

class function TCameraFFmpegBackend.ResolveExecutable: string;
var
  BasePath, SearchPath, ParentPath, Candidate: string;
  I: Integer;
begin
  BasePath := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
{$IFDEF MSWINDOWS}
  { Installed builds keep the runtime next to FlowServiceX.exe. During a
    RAD Studio run it can also be in the repository-level runtime folder,
    several directories above Win32\Debug or Win32\Release. }
  Candidate := BasePath + 'runtime\ffmpeg\windows\ffmpeg.exe';
  if FileExists(Candidate) then
    Exit(Candidate);
  Candidate := BasePath + 'ffmpeg.exe';
  if FileExists(Candidate) then
    Exit(Candidate);

  SearchPath := ExcludeTrailingPathDelimiter(BasePath);
  for I := 0 to 6 do
  begin
    Candidate := IncludeTrailingPathDelimiter(SearchPath) +
      'runtime\ffmpeg\windows\ffmpeg.exe';
    if FileExists(Candidate) then
      Exit(Candidate);

    ParentPath := ExtractFileDir(SearchPath);
    if (ParentPath = '') or SameText(ParentPath, SearchPath) then
      Break;
    SearchPath := ParentPath;
  end;

  Candidate := FileSearch('ffmpeg.exe', GetEnvironmentVariable('PATH'));
  if Candidate <> '' then
    Exit(Candidate);
  Result := '';
{$ENDIF}
{$IFDEF POSIX}
  Candidate := BasePath + 'runtime/ffmpeg/linux/ffmpeg';
  if (access(PAnsiChar(UTF8String(Candidate)), X_OK) = 0) then
    Exit(Candidate);
  if (access(PAnsiChar(AnsiString('/usr/bin/ffmpeg')), X_OK) = 0) then
    Exit('/usr/bin/ffmpeg');
  if (access(PAnsiChar(AnsiString('/usr/local/bin/ffmpeg')), X_OK) = 0) then
    Exit('/usr/local/bin/ffmpeg');
  Result := '';
{$ENDIF}
{$IFNDEF MSWINDOWS}
{$IFNDEF POSIX}
  Result := '';
{$ENDIF}
{$ENDIF}
end;

class function TCameraFFmpegBackend.FindPreparationScript: string;
var
  SearchPath, ParentPath, Candidate: string;
  I: Integer;
begin
  Result := '';
{$IFDEF MSWINDOWS}
  SearchPath := ExcludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  for I := 0 to 6 do
  begin
    Candidate := IncludeTrailingPathDelimiter(SearchPath) +
      'deployment\windows\prepare_ffmpeg.ps1';
    if FileExists(Candidate) then
      Exit(Candidate);

    ParentPath := ExtractFileDir(SearchPath);
    if (ParentPath = '') or SameText(ParentPath, SearchPath) then
      Break;
    SearchPath := ParentPath;
  end;
{$ENDIF}
end;

class function TCameraFFmpegBackend.TryPrepareDevelopmentRuntime(
  out AError: string): Boolean;
{$IFDEF MSWINDOWS}
var
  ScriptPath, OutputDirectory, CommandLine: string;
  StartupInfo: TStartupInfo;
  ProcessInfo: TProcessInformation;
  ExitCode: Cardinal;
{$ENDIF}
begin
  Result := False;
  AError := '';
{$IFDEF MSWINDOWS}
  ScriptPath := FindPreparationScript;
  if ScriptPath = '' then
  begin
    AError := 'Скрипт deployment\windows\prepare_ffmpeg.ps1 не найден';
    Exit;
  end;

  OutputDirectory := IncludeTrailingPathDelimiter(
    ExtractFilePath(ParamStr(0))) + 'runtime\ffmpeg\windows';
  if not ForceDirectories(OutputDirectory) then
  begin
    AError := 'Не удалось создать каталог FFmpeg: ' + OutputDirectory;
    Exit;
  end;

  CommandLine := 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File ' +
    QuoteWindowsArgument(ScriptPath) + ' -OutputDirectory ' +
    QuoteWindowsArgument(OutputDirectory);
  FillChar(StartupInfo, SizeOf(StartupInfo), 0);
  StartupInfo.cb := SizeOf(StartupInfo);
  StartupInfo.dwFlags := STARTF_USESHOWWINDOW;
  StartupInfo.wShowWindow := SW_HIDE;
  FillChar(ProcessInfo, SizeOf(ProcessInfo), 0);

  if not CreateProcess(nil, PChar(CommandLine), nil, nil, False,
    CREATE_NO_WINDOW, nil, PChar(ExtractFilePath(ScriptPath)),
    StartupInfo, ProcessInfo) then
  begin
    AError := 'Не удалось запустить подготовку FFmpeg: ' +
      SysErrorMessage(GetLastError);
    Exit;
  end;
  CloseHandle(ProcessInfo.hThread);
  try
    WaitForSingleObject(ProcessInfo.hProcess, INFINITE);
    ExitCode := Cardinal(-1);
    if not GetExitCodeProcess(ProcessInfo.hProcess, ExitCode) then
    begin
      AError := 'Не удалось получить код завершения подготовки FFmpeg: ' +
        SysErrorMessage(GetLastError);
      Exit;
    end;
    if ExitCode <> 0 then
    begin
      AError := Format(
        'Скрипт подготовки FFmpeg завершился с кодом %d; Script=%s; Output=%s',
        [ExitCode, ScriptPath, OutputDirectory]);
      Exit;
    end;
  finally
    CloseHandle(ProcessInfo.hProcess);
  end;

  Result := FileExists(
    IncludeTrailingPathDelimiter(OutputDirectory) + 'ffmpeg.exe');
  if not Result then
    AError := 'Скрипт завершился успешно, но ffmpeg.exe не создан: ' +
      OutputDirectory;
{$ELSE}
  AError := 'Автоматическая подготовка FFmpeg поддерживается только в Windows';
{$ENDIF}
end;

class function TCameraFFmpegBackend.RuntimeAvailable(
  out AError: string): Boolean;
var
  PreparationError: string;
begin
  Result := ResolveExecutable <> '';
  PreparationError := '';
  if not Result then
  begin
    Result := TryPrepareDevelopmentRuntime(PreparationError);
    if Result then
      Result := ResolveExecutable <> '';
  end;

  if Result then
    AError := ''
  else
  begin
    AError := 'FFmpeg не найден';
    if PreparationError <> '' then
      AError := AError + '. ' + PreparationError;
  end;
end;

function TCameraFFmpegBackend.BuildAuthenticatedURI: string;
var
  P: Integer;
  Credentials: string;
begin
  Result := Trim(FURI);
  if (FUserName = '') or not StartsText('rtsp://', Result) then
    Exit;
  P := Pos('://', Result);
  if PosEx('@', Result, P + 3) > 0 then
    Exit;
  Credentials := PercentEncode(FUserName);
  if FPassword <> '' then
    Credentials := Credentials + ':' + PercentEncode(FPassword);
  Insert(Credentials + '@', Result, P + 3);
end;

procedure TCameraFFmpegBackend.ReportError(const AMessage: string);
var
  Callback: TFFmpegErrorProc;
begin
  FLastError := AMessage;
  Callback := FOnError;
  if Assigned(Callback) and FRunning and not FDestroying then
    Callback(AMessage);
end;

procedure TCameraFFmpegBackend.SubmitJPEG(const AData: TBytes);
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

procedure TCameraFFmpegBackend.DeliverLatestFrame;
var
  Data: TBytes;
  Callback: TFFmpegBitmapReadyProc;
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

function SanitizeFFmpegMessage(const AMessage: string): string;
var
  SchemePos, CredentialsEnd: Integer;
begin
  Result := AMessage;
  SchemePos := Pos('rtsp://', LowerCase(Result));
  while SchemePos > 0 do
  begin
    CredentialsEnd := PosEx('@', Result, SchemePos + Length('rtsp://'));
    if CredentialsEnd = 0 then
      Break;
    Delete(Result, SchemePos + Length('rtsp://'),
      CredentialsEnd - SchemePos - Length('rtsp://'));
    Insert('***', Result, SchemePos + Length('rtsp://'));
    SchemePos := PosEx('rtsp://', LowerCase(Result),
      SchemePos + Length('rtsp://') + 3);
  end;
  Result := Trim(Result);
end;

function TCameraFFmpegBackend.RunFFmpeg: Boolean;
const
  BufferSize = 64 * 1024;
var
  Executable, URI, CommandLine: string;
  Accumulator: TJPEGAccumulator;
  Buffer: array[0..BufferSize - 1] of Byte;
  JPEG: TBytes;
  FrameReceived: Boolean;
{$IFDEF MSWINDOWS}
  Security: TSecurityAttributes;
  StartupInfo: TStartupInfo;
  ProcessInfo: TProcessInformation;
  FrameReadPipe, FrameWritePipe: THandle;
  ErrorReadPipe, ErrorWritePipe: THandle;
  ErrorThread: TThread;
  BytesRead: Cardinal;
  Created: Boolean;
  ExitCode: Cardinal;
{$ENDIF}
{$IFDEF POSIX}
  PipeFile: PFILE;
  Count: NativeUInt;
  CommandUTF8: UTF8String;
{$ENDIF}
begin
  FrameReceived := False;
  Executable := ResolveExecutable;
  if Executable = '' then
    raise EInvalidOpException.Create('FFmpeg runtime не найден');
  URI := BuildAuthenticatedURI;
  Accumulator := TJPEGAccumulator.Create;
  try
{$IFDEF MSWINDOWS}
    FillChar(Security, SizeOf(Security), 0);
    Security.nLength := SizeOf(Security);
    Security.bInheritHandle := True;
    FrameReadPipe := 0;
    FrameWritePipe := 0;
    ErrorReadPipe := 0;
    ErrorWritePipe := 0;
    ErrorThread := nil;

    if not CreatePipe(FrameReadPipe, FrameWritePipe, @Security, 0) then
      RaiseLastOSError;
    try
      if not CreatePipe(ErrorReadPipe, ErrorWritePipe, @Security, 0) then
        RaiseLastOSError;
      try
        SetHandleInformation(FrameReadPipe, HANDLE_FLAG_INHERIT, 0);
        SetHandleInformation(ErrorReadPipe, HANDLE_FLAG_INHERIT, 0);
        CommandLine := QuoteWindowsArgument(Executable) +
          ' -hide_banner -loglevel error -nostdin -rtsp_transport tcp' +
          ' -timeout 5000000 -i ' +
          QuoteWindowsArgument(URI) +
          ' -an -vf fps=' + FFrameRate.ToString +
          ' -f image2pipe -vcodec mjpeg -q:v 5 pipe:1';
        FillChar(StartupInfo, SizeOf(StartupInfo), 0);
        StartupInfo.cb := SizeOf(StartupInfo);
        StartupInfo.dwFlags := STARTF_USESTDHANDLES or STARTF_USESHOWWINDOW;
        StartupInfo.wShowWindow := SW_HIDE;
        StartupInfo.hStdInput := GetStdHandle(STD_INPUT_HANDLE);
        StartupInfo.hStdOutput := FrameWritePipe;
        StartupInfo.hStdError := ErrorWritePipe;
        FillChar(ProcessInfo, SizeOf(ProcessInfo), 0);
        Created := CreateProcess(nil, PChar(CommandLine), nil, nil, True,
          CREATE_NO_WINDOW, nil, PChar(ExtractFilePath(Executable)),
          StartupInfo, ProcessInfo);
        if not Created then
          RaiseLastOSError;

        CloseHandle(ProcessInfo.hThread);
        CloseHandle(FrameWritePipe);
        FrameWritePipe := 0;
        CloseHandle(ErrorWritePipe);
        ErrorWritePipe := 0;

        FLock.Acquire;
        try
          FProcessHandle := ProcessInfo.hProcess;
        finally
          FLock.Release;
        end;

        { Read stderr independently so FFmpeg diagnostics cannot corrupt the
          JPEG byte stream. Each message is sanitized before it reaches logs. }
        ErrorThread := TThread.CreateAnonymousThread(
          procedure
          var
            ErrorBuffer: TBytes;
            ErrorBytesRead: Cardinal;
            ErrorMessage: string;
          begin
            SetLength(ErrorBuffer, 4096);
            while FRunning do
            begin
              ErrorBytesRead := 0;
              if not ReadFile(ErrorReadPipe, ErrorBuffer[0],
                Length(ErrorBuffer), ErrorBytesRead, nil) then
                Break;
              if ErrorBytesRead = 0 then
                Break;
              ErrorMessage := SanitizeFFmpegMessage(
                TEncoding.UTF8.GetString(
                  System.Copy(ErrorBuffer, 0, ErrorBytesRead)));
              if ErrorMessage <> '' then
                ReportError('FFmpeg: ' + ErrorMessage);
            end;
          end);
        ErrorThread.FreeOnTerminate := False;
        ErrorThread.Start;

        try
          while FRunning do
          begin
            BytesRead := 0;
            if not ReadFile(FrameReadPipe, Buffer[0], SizeOf(Buffer),
              BytesRead, nil) then
              Break;
            if BytesRead = 0 then
              Break;
            Accumulator.Append(Buffer[0], BytesRead);
            while Accumulator.TryExtract(JPEG) do
            begin
              SubmitJPEG(JPEG);
              FrameReceived := True;
            end;
          end;
        finally
          if WaitForSingleObject(ProcessInfo.hProcess, 1000) =
             WAIT_TIMEOUT then
            TerminateProcess(ProcessInfo.hProcess, 0);
          WaitForSingleObject(ProcessInfo.hProcess, 1000);

          if ErrorThread <> nil then
          begin
            ErrorThread.WaitFor;
            FreeAndNil(ErrorThread);
          end;

          ExitCode := $FFFFFFFF;
          if GetExitCodeProcess(ProcessInfo.hProcess, ExitCode) and
             FRunning and not FrameReceived then
            ReportError(Format(
              'FFmpeg завершился без видеокадра; ExitCode=%d',
              [ExitCode]));

          FLock.Acquire;
          try
            if FProcessHandle = NativeUInt(ProcessInfo.hProcess) then
              FProcessHandle := 0;
          finally
            FLock.Release;
          end;
          CloseHandle(ProcessInfo.hProcess);
        end;
      finally
        if ErrorThread <> nil then
        begin
          ErrorThread.Terminate;
          ErrorThread.WaitFor;
          ErrorThread.Free;
        end;
        if ErrorWritePipe <> 0 then
          CloseHandle(ErrorWritePipe);
        if ErrorReadPipe <> 0 then
          CloseHandle(ErrorReadPipe);
      end;
    finally
      if FrameWritePipe <> 0 then
        CloseHandle(FrameWritePipe);
      if FrameReadPipe <> 0 then
        CloseHandle(FrameReadPipe);
    end;
{$ENDIF}
{$IFDEF POSIX}
    CommandLine := QuoteShellArgument(Executable) +
      ' -hide_banner -loglevel error -nostdin -rtsp_transport tcp' +
      ' -timeout 5000000 -i ' +
      QuoteShellArgument(URI) +
      ' -an -vf fps=' + FFrameRate.ToString +
      ' -f image2pipe -vcodec mjpeg -q:v 5 pipe:1 2>&1';
    CommandUTF8 := UTF8String(CommandLine);
    PipeFile := popen(PAnsiChar(CommandUTF8), PAnsiChar(AnsiString('r')));
    if PipeFile = nil then
      raise EInvalidOpException.Create('Не удалось запустить FFmpeg');
    try
      while FRunning do
      begin
        Count := fread(@Buffer[0], 1, SizeOf(Buffer), PipeFile);
        if Count = 0 then
          Break;
        Accumulator.Append(Buffer[0], Integer(Count));
        while Accumulator.TryExtract(JPEG) do
        begin
          SubmitJPEG(JPEG);
          FrameReceived := True;
        end;
      end;
    finally
      pclose(PipeFile);
    end;
{$ENDIF}
  finally
    Accumulator.Free;
  end;
  Result := FrameReceived;
end;

procedure TCameraFFmpegBackend.Execute;
var
  ReceivedFrame: Boolean;
begin
  while FRunning do
  begin
    try
      ReceivedFrame := RunFFmpeg;
      if FRunning then
      begin
        if ReceivedFrame then
          ReportError('RTSP-поток прерван; выполняется переподключение')
        else
          ReportError('FFmpeg завершился без получения видеокадра');
      end;
    except
      on E: Exception do
        if FRunning then
          ReportError(E.ClassName + ': ' + E.Message);
    end;
    if FRunning then
      TThread.Sleep(1000);
  end;
end;

procedure TCameraFFmpegBackend.Start(const AURI, AUserName,
  APassword: string; const AFrameRate: Integer;
  const AOnFrame: TFFmpegBitmapReadyProc; const AOnError: TFFmpegErrorProc);
var
  RuntimeError: string;
begin
  Stop;
  if Trim(AURI) = '' then
    raise EArgumentException.Create('Не задан RTSP URI');
  if not Assigned(AOnFrame) then
    raise EArgumentNilException.Create('AOnFrame');
  if not RuntimeAvailable(RuntimeError) then
    raise EInvalidOpException.Create(RuntimeError);
  FURI := Trim(AURI);
  FUserName := AUserName;
  FPassword := APassword;
  FFrameRate := EnsureRange(AFrameRate, 1, 25);
  FOnFrame := AOnFrame;
  FOnError := AOnError;
  FLastError := '';
  FRunning := True;
  FThread := TThread.CreateAnonymousThread(Execute);
  FThread.FreeOnTerminate := False;
  FThread.Start;
end;

procedure TCameraFFmpegBackend.Stop;
{$IFDEF MSWINDOWS}
var
  ProcessHandle: THandle;
{$ENDIF}
begin
  FRunning := False;
  FOnFrame := nil;
  FOnError := nil;
  if FThread <> nil then
    FThread.Terminate;
{$IFDEF MSWINDOWS}
  FLock.Acquire;
  try
    ProcessHandle := FProcessHandle;
    if ProcessHandle <> 0 then
      TerminateProcess(ProcessHandle, 0);
  finally
    FLock.Release;
  end;
{$ENDIF}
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
  finally
    FLock.Release;
  end;
end;

end.
