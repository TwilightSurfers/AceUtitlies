unit PreviewForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Menus, Clipbrd, LazUTF8,
  SynEdit, SynEditWrappedView, SynEditHighlighter,
  SynHighlighterPas, SynHighlighterPython, SynHighlighterXML, SynHighlighterHTML,
  SynHighlighterCSS, SynHighlighterJScript, SynHighlighterPHP, SynHighlighterCpp,
  SynHighlighterJava, SynHighlighterSQL, SynHighlighterBat, SynHighlighterIni,
  SynHighlighterDiff, SynHighlighterUnixShellScript, SynHighlighterPerl, SynHighlighterVB,
  SynHighlighterTeX, SynHighlighterLFM, SynHighlighterPo,
  SynGutter, SynGutterBase, SynGutterLineNumber, SynGutterCodeFolding,
  SynHighlighterMarkdown, LConvEncoding, LMessages, LCLType, AcePdf;

type

  { TfrmPreview }

  TfrmPreview = class(TForm)
    pnlTop: TPanel;
    lblFileName: TLabel;
    lblFileMeta: TLabel;
    btnOpenInNotepad: TButton;
    btnClose: TButton;

    pnlContent: TPanel;
    pnlImage: TPanel;
    imgPreview: TImage;
    lblImageDetails: TLabel;
    pnlPdfNav: TPanel;
    btnPdfFirst: TButton;
    btnPdfPrev: TButton;
    lblPdfPage: TLabel;
    btnPdfNext: TButton;
    btnPdfLast: TButton;
    tmrPdfResize: TTimer;

    synPreview: TSynEdit;

    pnlInfo: TPanel;
    imgIcon: TImage;
    lblInfoName: TLabel;
    lblInfoType: TLabel;
    lblInfoSize: TLabel;
    lblInfoModified: TLabel;
    lblHexTitle: TLabel;
    memHex: TMemo;

    popPreview: TPopupMenu;
    miPrevOpenAssociated: TMenuItem;
    miPrevOpenNotepad: TMenuItem;
    miPrevSep0: TMenuItem;
    miPrevCopy: TMenuItem;
    miPrevSep: TMenuItem;
    miPrevSelectAll: TMenuItem;

    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormHide(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormWindowStateChange(Sender: TObject);
    procedure btnOpenInNotepadClick(Sender: TObject);
    procedure btnCloseClick(Sender: TObject);
    procedure miPrevOpenAssociatedClick(Sender: TObject);
    procedure miPrevOpenNotepadClick(Sender: TObject);
    procedure miPrevCopyClick(Sender: TObject);
    procedure miPrevSelectAllClick(Sender: TObject);
    procedure popPreviewPopup(Sender: TObject);
    procedure btnPdfFirstClick(Sender: TObject);
    procedure btnPdfPrevClick(Sender: TObject);
    procedure btnPdfNextClick(Sender: TObject);
    procedure btnPdfLastClick(Sender: TObject);
    procedure PdfNavKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer;
      MousePos: TPoint; var Handled: Boolean);
    procedure imgPreviewResize(Sender: TObject);
    procedure tmrPdfResizeTimer(Sender: TObject);

  protected
    procedure WndProc(var Message: TLMessage); override;

  private
    FCurrentPath: string;
    FDarkMode: Boolean;
    FThemeApplied: Boolean;
    FWrapPlugin: TLazSynEditLineWrapPlugin;

    FHighlighterPas: TSynPasSyn;
    FHighlighterPython: TSynPythonSyn;
    FHighlighterXML: TSynXMLSyn;
    FHighlighterHTML: TSynHTMLSyn;
    FHighlighterPHP: TSynPHPSyn;
    FHighlighterCSS: TSynCssSyn;
    FHighlighterJS: TSynJScriptSyn;
    FHighlighterCpp: TSynCppSyn;
    FHighlighterJava: TSynJavaSyn;
    FHighlighterSQL: TSynSQLSyn;
    FHighlighterBat: TSynBatSyn;
    FHighlighterIni: TSynIniSyn;
    FHighlighterDiff: TSynDiffSyn;
    FHighlighterSh: TSynUNIXShellScriptSyn;
    FHighlighterPerl: TSynPerlSyn;
    FHighlighterVB: TSynVBSyn;
    FHighlighterTeX: TSynTeXSyn;
    FHighlighterLFM: TSynLFMSyn;
    FHighlighterPo: TSynPoSyn;
    FHighlighterMarkdown: TSynMarkdownSyn;

    // PDF preview state (document stays open while its pages are browsed)
    FPdfDoc: TPdfDocument;
    FPdfPage: Integer;
    FPdfSizeStr: string;

    procedure ShowPdf(const APath, AName, ASizeStr, ADateStr, ATypeStr: string; ASizeBytes: Int64);
    procedure RenderPdfPage;
    procedure GoToPdfPage(AIndex: Integer);
    procedure ClosePdf;
    procedure ShowImagePanel(AShowPdfNav: Boolean);
    function GetOrCreateHighlighter(AIndex: Integer): TSynCustomHighlighter;
    procedure ApplySingleHighlighterTheme(AIndex: Integer; ADark: Boolean);
    procedure AutoDetectHighlighter(const AFileName: string);
    procedure ApplyHighlighterTheme(ADark: Boolean);
    function ConvertToUTF8(const S: string): string;
    function LoadPreviewLines(const AFilePath: string; Lines: TStrings; MaxLines: Integer): Boolean;
    procedure ShowInfoCard(const AFilePath, AName, ASizeStr, ADateStr, ATypeStr: string; ASizeBytes: Int64);
    procedure SetWindowsTitleBarDark(AForm: TForm; ADark: Boolean);
    function IsTextFile(const APath: string): Boolean;

  public
    destructor Destroy; override;
    procedure ShowFile(const APath: string; const AName, ASizeStr, ADateStr, ATypeStr: string;
      ASizeBytes: Int64; ADarkMode: Boolean);
    procedure ShowNoActivate;
    procedure ApplyTheme(ADark: Boolean);
    property CurrentPath: string read FCurrentPath;
  end;

var
  frmPreview: TfrmPreview;

implementation

{$R *.lfm}

uses
  {$IFDEF WINDOWS}
  Windows, ShellAPI,
  {$ENDIF}
  LCLIntf, MainForm, AceCore, lazsynedittext;

type
  TDwmSetWindowAttribute = function(hwnd: HWND; dwAttribute: DWORD; pvAttribute: LPCVOID; cbAttribute: DWORD): HRESULT; stdcall;

type
  TSynTextViewsManagerCracker = class
  public
    FTextViewsList: TList;
    FTextBuffer: TSynEditStringListBase;
    FTopViewChangedCallback: TNotifyEvent;
  end;

procedure SafelyFreeWrapPlugin(var APlugin: TLazSynEditLineWrapPlugin; AEditor: TCustomSynEdit);
var
  ViewToRemove: TSynEditStringsLinked;
  Mgr: TSynTextViewsManager;
  Cracker: TSynTextViewsManagerCracker;
  Idx: Integer;
begin
  if APlugin = nil then Exit;
  try
    if (AEditor <> nil) and (not (csDestroying in AEditor.ComponentState)) then
    begin
      ViewToRemove := APlugin.FLineMapView;
      if ViewToRemove <> nil then
      begin
        APlugin.FLineMapView := nil; // Detach from plugin so its destructor won't call buggy RemoveSynTextView
        Mgr := AEditor.TextViewsManager;
        if Mgr <> nil then
        begin
          Cracker := TSynTextViewsManagerCracker(Pointer(Mgr));
          if Cracker.FTextViewsList <> nil then
          begin
            Idx := Cracker.FTextViewsList.IndexOf(ViewToRemove);
            if Idx >= 0 then
            begin
              Cracker.FTextViewsList.Delete(Idx);
              Mgr.ReconnectViews;
            end;
          end;
        end;
        ViewToRemove.Free;
      end;
    end;
  finally
    FreeAndNil(APlugin);
  end;
end;

destructor TfrmPreview.Destroy;
begin
  ClosePdf;
  SafelyFreeWrapPlugin(FWrapPlugin, synPreview);
  inherited Destroy;
end;

procedure TfrmPreview.FormCreate(Sender: TObject);
begin
  FCurrentPath := '';
  FDarkMode := True;
  FThemeApplied := False;

  // Highlighters are created lazily on first use (keeps startup fast)

  FormStyle := fsStayOnTop;
  Position := poMainFormCenter;

  DoubleBuffered := True;
  pnlContent.DoubleBuffered := True;
  synPreview.DoubleBuffered := True;

  FWrapPlugin := TLazSynEditLineWrapPlugin.Create(synPreview);
  synPreview.ScrollBars := ssVertical;
  synPreview.Keystrokes.ResetDefaults;
end;

procedure TfrmPreview.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  FormHide(Sender);
end;

procedure TfrmPreview.FormHide(Sender: TObject);
begin
  FCurrentPath := '';
  ClosePdf;
  // Do NOT uncheck frmMain.cbExpPreviewAlways here: hiding/closing the preview
  // window (including on app shutdown or Open in Editor) must not wipe out the
  // user's persistent "Preview Always" preference.
end;

procedure TfrmPreview.btnCloseClick(Sender: TObject);
begin
  Close;
end;

function TfrmPreview.IsTextFile(const APath: string): Boolean;
begin
  // Delegate to AceCore's strict binary-safe text classifier
  Result := IsFileLikelyText(APath);
end;

procedure TfrmPreview.btnOpenInNotepadClick(Sender: TObject);
begin
  if (FCurrentPath = '') or (not FileExists(FCurrentPath)) then Exit;

  // Non-text files (PDFs, images, binaries) open in their associated program
  if not IsTextFile(FCurrentPath) then
  begin
    miPrevOpenAssociatedClick(Sender);
    Exit;
  end;

  if Assigned(frmMain) then
  begin
    frmMain.OpenFileInNotepad(FCurrentPath);
    frmMain.BringToFront;
    Close;
  end;
end;


procedure TfrmPreview.FormWindowStateChange(Sender: TObject);
begin
  if WindowState = wsMinimized then
    WindowState := wsNormal;
end;

procedure TfrmPreview.WndProc(var Message: TLMessage);
begin
  {$IFDEF WINDOWS}
  if (Message.Msg = WM_SYSCOMMAND) and ((Message.wParam and $FFF0) = SC_MINIMIZE) then
  begin
    Message.Result := 0;
    Exit;
  end;
  {$ENDIF}
  inherited WndProc(Message);
end;

procedure TfrmPreview.popPreviewPopup(Sender: TObject);
var
  HasPath, HasSel: Boolean;
begin
  HasPath := (FCurrentPath <> '') and FileExists(FCurrentPath);
  // Only offer text actions while the text view is showing (avoids copying stale text)
  HasSel := synPreview.Visible and (synPreview.SelText <> '');
  miPrevOpenAssociated.Enabled := HasPath;
  miPrevOpenNotepad.Enabled := HasPath and IsTextFile(FCurrentPath);
  miPrevCopy.Enabled := HasSel;
  miPrevSelectAll.Enabled := synPreview.Visible and (synPreview.Lines.Count > 0);
end;

procedure TfrmPreview.miPrevOpenAssociatedClick(Sender: TObject);
begin
  if (FCurrentPath <> '') and FileExists(FCurrentPath) then
  begin
    {$IFDEF WINDOWS}
    ShellExecute(0, 'open', PChar(FCurrentPath), nil, nil, SW_SHOWNORMAL);
    {$ELSE}
    OpenDocument(FCurrentPath);
    {$ENDIF}
  end;
end;

procedure TfrmPreview.miPrevOpenNotepadClick(Sender: TObject);
begin
  btnOpenInNotepadClick(Sender);
end;

procedure TfrmPreview.miPrevCopyClick(Sender: TObject);
begin
  synPreview.CopyToClipboard;
end;

procedure TfrmPreview.miPrevSelectAllClick(Sender: TObject);
begin
  synPreview.SelectAll;
end;

procedure TfrmPreview.SetWindowsTitleBarDark(AForm: TForm; ADark: Boolean);
var
  DwmDll: HMODULE;
  SetAttr: TDwmSetWindowAttribute;
  DwmVal: DWORD;
begin
  {$IFDEF WINDOWS}
  DwmDll := LoadLibrary('dwmapi.dll');
  if DwmDll <> 0 then
  begin
    try
      SetAttr := TDwmSetWindowAttribute(GetProcAddress(DwmDll, 'DwmSetWindowAttribute'));
      if Assigned(SetAttr) then
      begin
        if ADark then DwmVal := 1 else DwmVal := 0;
        if SetAttr(AForm.Handle, 20, @DwmVal, SizeOf(DwmVal)) <> 0 then
          SetAttr(AForm.Handle, 19, @DwmVal, SizeOf(DwmVal));
      end;
    finally
      FreeLibrary(DwmDll);
    end;
  end;
  {$ENDIF}
end;

{$IFDEF WINDOWS}
procedure SafeApplyUxThemeDarkMode(hwnd: HWND; ADark: Boolean);
type
  TSetPreferredAppMode = function(appMode: Integer): Integer; stdcall;
  TAllowDarkModeForWindow = function(hwnd: HWND; allow: BOOL): BOOL; stdcall;
  TFlushMenuThemes = procedure; stdcall;
var
  hUx: HMODULE;
  SetAppMode: TSetPreferredAppMode;
  AllowDarkWnd: TAllowDarkModeForWindow;
  FlushMenus: TFlushMenuThemes;
begin
  hUx := GetModuleHandle('uxtheme.dll');
  if hUx = 0 then
    hUx := LoadLibrary('uxtheme.dll');
  if hUx <> 0 then
  begin
    SetAppMode := TSetPreferredAppMode(GetProcAddress(hUx, MAKEINTRESOURCE(135)));
    if Assigned(SetAppMode) then
    begin
      if ADark then
        SetAppMode(2) // ForceDark
      else
        SetAppMode(3); // ForceLight
    end;

    AllowDarkWnd := TAllowDarkModeForWindow(GetProcAddress(hUx, MAKEINTRESOURCE(133)));
    if Assigned(AllowDarkWnd) and (hwnd <> 0) then
      AllowDarkWnd(hwnd, ADark);

    FlushMenus := TFlushMenuThemes(GetProcAddress(hUx, MAKEINTRESOURCE(136)));
    if Assigned(FlushMenus) then
      FlushMenus();
  end;
end;

procedure SafeSetPreviewControlTheme(hwnd: HWND; ADark: Boolean);
type
  TAllowDarkModeForWindow = function(hwnd: HWND; allow: BOOL): BOOL; stdcall;
  TSetWindowThemeProc = function(hwnd: HWND; pszSubAppName: LPCWSTR; pszSubIdList: LPCWSTR): HRESULT; stdcall;
var
  hUx: HMODULE;
  AllowDarkWnd: TAllowDarkModeForWindow;
  SetWndTheme: TSetWindowThemeProc;
begin
  if hwnd = 0 then Exit;
  hUx := GetModuleHandle('uxtheme.dll');
  if hUx = 0 then
    hUx := LoadLibrary('uxtheme.dll');
  if hUx <> 0 then
  begin
    AllowDarkWnd := TAllowDarkModeForWindow(GetProcAddress(hUx, MAKEINTRESOURCE(133)));
    if Assigned(AllowDarkWnd) then
      AllowDarkWnd(hwnd, ADark);
    SetWndTheme := TSetWindowThemeProc(GetProcAddress(hUx, 'SetWindowTheme'));
    if Assigned(SetWndTheme) then
    begin
      if ADark then
        SetWndTheme(hwnd, 'DarkMode_Explorer', nil)
      else
        SetWndTheme(hwnd, nil, nil);
    end;
    Windows.SendMessage(hwnd, $031A {WM_THEMECHANGED}, 0, 0);
  end;
end;

procedure ApplyPreviewWin32ChildThemes(AParent: TWinControl; ADark: Boolean);
var
  i: Integer;
  Ctrl: TControl;
  WC: TWinControl;
begin
  if AParent = nil then Exit;
  for i := 0 to AParent.ControlCount - 1 do
  begin
    Ctrl := AParent.Controls[i];
    if not (Ctrl is TWinControl) then Continue;
    WC := TWinControl(Ctrl);
    if WC.HandleAllocated and ((WC is TButton) or (WC is TCustomEdit) or (WC is TSynEdit)) then
    begin
      SafeSetPreviewControlTheme(WC.Handle, ADark);
      WC.Invalidate;
    end;
    if WC is TCustomPanel then
      ApplyPreviewWin32ChildThemes(WC, ADark);
  end;
end;
{$ENDIF}

procedure ApplyPreviewLabelTheme(ALbl: TLabel; ATextColor: TColor);
begin
  if ALbl = nil then Exit;
  ALbl.ParentFont := False;
  ALbl.Font.Color := ATextColor;
end;

procedure ApplySynEditGutterTheme(ASynEdit: TSynEdit; ADark: Boolean; AGutterBg: TColor);
var
  i: Integer;
  LineNumCol, ActiveLineNumCol: TColor;
  LinePart: TSynGutterLineNumber;
  SepPart: TSynGutterSeparator;
  FoldPart: TSynGutterCodeFolding;
begin
  if ASynEdit = nil then Exit;

  if ADark then
  begin
    LineNumCol := $00858585;        // Clean, readable muted slate-gray for line numbers (VS Code style)
    ActiveLineNumCol := $00FFFFFF;  // Bright crisp white for current active line number
  end
  else
  begin
    LineNumCol := $00707070;        // Readable neutral gray for line numbers
    ActiveLineNumCol := $00000000;  // Solid black for current active line number
  end;

  ASynEdit.Gutter.Color := AGutterBg;

  // Update background of all gutter parts (Marks, Changes, LineNumber, Separator, CodeFolding)
  // so the entire gutter surface follows the dark/light palette instead of staying clBtnFace
  for i := 0 to ASynEdit.Gutter.Parts.Count - 1 do
  begin
    if ASynEdit.Gutter.Parts[i] <> nil then
      ASynEdit.Gutter.Parts[i].MarkupInfo.Background := AGutterBg;
  end;

  // Explicitly configure line number part colors for crystal clarity in both modes
  LinePart := ASynEdit.Gutter.LineNumberPart;
  if LinePart <> nil then
  begin
    LinePart.MarkupInfo.Background := AGutterBg;
    LinePart.MarkupInfo.Foreground := LineNumCol;
    LinePart.MarkupInfoCurrentLine.Background := AGutterBg;
    LinePart.MarkupInfoCurrentLine.Foreground := ActiveLineNumCol;
  end;

  // Configure separator line between gutter and editor canvas
  SepPart := ASynEdit.Gutter.SeparatorPart;
  if SepPart <> nil then
  begin
    SepPart.MarkupInfo.Background := AGutterBg;
    if ADark then
      SepPart.MarkupInfo.Foreground := $003C3834
    else
      SepPart.MarkupInfo.Foreground := clBtnShadow;
  end;

  // Configure code folding markers to remain visible against the gutter background
  FoldPart := ASynEdit.Gutter.CodeFoldPart;
  if FoldPart <> nil then
  begin
    FoldPart.MarkupInfo.Background := AGutterBg;
    if ADark then
      FoldPart.MarkupInfo.Foreground := $00858585
    else
      FoldPart.MarkupInfo.Foreground := clGrayText;
  end;

  // Keep right gutter synchronized if ever enabled
  ASynEdit.RightGutter.Color := AGutterBg;
  for i := 0 to ASynEdit.RightGutter.Parts.Count - 1 do
  begin
    if ASynEdit.RightGutter.Parts[i] <> nil then
      ASynEdit.RightGutter.Parts[i].MarkupInfo.Background := AGutterBg;
  end;

  ASynEdit.InvalidateGutter;
  ASynEdit.Repaint;
end;

procedure TfrmPreview.ApplyTheme(ADark: Boolean);
var
  BgColor, PanelColor, HeaderBg, EditBg, TextColor, GutterBg: TColor;
begin
  FDarkMode := ADark;
  FThemeApplied := True;

  if ADark then
  begin
    BgColor := $001A1816;
    PanelColor := $0024211E;
    HeaderBg := $002D2925;
    EditBg := $0034302B;
    TextColor := $00F0F0F0;
    GutterBg := $00201E1C;
  end
  else
  begin
    BgColor := clBtnFace;
    PanelColor := clBtnFace;
    HeaderBg := $00EBEBEB;
    EditBg := clWindow;
    TextColor := clWindowText;
    GutterBg := clBtnFace;
  end;

  SetWindowsTitleBarDark(Self, ADark);
  {$IFDEF WINDOWS}
  if HandleAllocated then
    SafeApplyUxThemeDarkMode(Handle, ADark);
  {$ENDIF}

  Color := BgColor;
  Self.Font.Color := TextColor;

  pnlTop.Color := HeaderBg;
  pnlTop.Font.Color := TextColor;
  ApplyPreviewLabelTheme(lblFileName, TextColor);
  ApplyPreviewLabelTheme(lblFileMeta, TextColor);

  pnlContent.Color := PanelColor;
  pnlContent.Font.Color := TextColor;
  pnlImage.Color := PanelColor;
  pnlImage.Font.Color := TextColor;
  ApplyPreviewLabelTheme(lblImageDetails, TextColor);
  pnlPdfNav.Color := HeaderBg;
  pnlPdfNav.Font.Color := TextColor;
  ApplyPreviewLabelTheme(lblPdfPage, TextColor);

  pnlInfo.Color := PanelColor;
  pnlInfo.Font.Color := TextColor;
  ApplyPreviewLabelTheme(lblInfoName, TextColor);
  ApplyPreviewLabelTheme(lblInfoType, TextColor);
  ApplyPreviewLabelTheme(lblInfoSize, TextColor);
  ApplyPreviewLabelTheme(lblInfoModified, TextColor);
  ApplyPreviewLabelTheme(lblHexTitle, TextColor);

  memHex.Color := EditBg;
  memHex.Font.Color := TextColor;

  synPreview.Color := EditBg;
  synPreview.Font.Color := TextColor;
  if ADark then
  begin
    synPreview.SelectedColor.Background := $006B4D2B;
    synPreview.SelectedColor.Foreground := clWhite;
  end
  else
  begin
    synPreview.SelectedColor.Background := clHighlight;
    synPreview.SelectedColor.Foreground := clHighlightText;
  end;
  ApplySynEditGutterTheme(synPreview, ADark, GutterBg);

  {$IFDEF WINDOWS}
  if HandleAllocated then
    ApplyPreviewWin32ChildThemes(Self, ADark);
  {$ENDIF}

  ApplyHighlighterTheme(ADark);
end;

function TfrmPreview.ConvertToUTF8(const S: string): string;
var
  Enc: string;
  Dummy: Boolean;
  Clean: string;
begin
  if S = '' then Exit('');
  Clean := S;
  // Strip UTF-8 BOM if present
  if (Length(Clean) >= 3) and (Clean[1] = #$EF) and (Clean[2] = #$BB) and (Clean[3] = #$BF) then
    Delete(Clean, 1, 3);

  // If already valid UTF-8, DO NOT convert (prevents double-encoding mojibake on em-dash, emojis, smart quotes)
  if FindInvalidUTF8Codepoint(PChar(Clean), Length(Clean)) = -1 then
    Exit(Clean);

  // Check for UTF-16 LE BOM
  if (Length(S) >= 2) and (S[1] = #$FF) and (S[2] = #$FE) then
    Exit(ConvertEncodingToUTF8(S, 'ucs-2le', Dummy));

  // Check for UTF-16 BE BOM
  if (Length(S) >= 2) and (S[1] = #$FE) and (S[2] = #$FF) then
    Exit(ConvertEncodingToUTF8(S, 'ucs-2be', Dummy));

  Enc := GuessEncoding(Clean);
  if (Enc = '') or (SameText(Enc, 'utf-8')) or (SameText(Enc, 'utf8')) then
    Result := Clean
  else
    Result := ConvertEncodingToUTF8(Clean, Enc, Dummy);
end;

procedure TfrmPreview.ApplySingleHighlighterTheme(AIndex: Integer; ADark: Boolean);
var
  CommentCol, KeyCol, StringCol, NumberCol, SymbolCol, BracketCol, TagCol, AttrCol, ValCol: TColor;
  DiffAddCol, DiffDelCol, DiffModCol: TColor;

  procedure ResetHighlighterBackgrounds(AHL: TSynCustomHighlighter);
  var
    i: Integer;
  begin
    if AHL = nil then Exit;
    for i := 0 to AHL.AttrCount - 1 do
      AHL.Attribute[i].Background := clNone;
  end;

begin
  if ADark then
  begin
    CommentCol := $0068AA68;
    KeyCol     := $00569CD6;
    StringCol  := $009CDCFE;
    NumberCol  := $0070DF90;
    SymbolCol  := $00D4D4D4;
    BracketCol := $0050D0FF;
    TagCol     := $004EC9B0;
    AttrCol    := $009CDCFE;
    ValCol     := $00CE9178;
    DiffAddCol := $0070DF90;
    DiffDelCol := $007070FF;
    DiffModCol := $0050D0FF;
  end
  else
  begin
    CommentCol := $00008000;
    KeyCol     := $00B00000;
    StringCol  := $00007700;
    NumberCol  := $000060C0;
    SymbolCol  := $00202020;
    BracketCol := $00800080;
    TagCol     := $00800000;
    AttrCol    := $00804000;
    ValCol     := $00007700;
    DiffAddCol := $00007700;
    DiffDelCol := $000000C0;
    DiffModCol := $000060C0;
  end;

  case AIndex of
    1: if FHighlighterPas <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterPas);
      FHighlighterPas.CommentAttri.Foreground := CommentCol;
      FHighlighterPas.KeyAttri.Foreground := KeyCol;
      FHighlighterPas.StringAttri.Foreground := StringCol;
      FHighlighterPas.NumberAttri.Foreground := NumberCol;
      FHighlighterPas.SymbolAttri.Foreground := SymbolCol;
    end;
    2: if FHighlighterPython <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterPython);
      FHighlighterPython.CommentAttri.Foreground := CommentCol;
      FHighlighterPython.KeyAttri.Foreground := KeyCol;
      FHighlighterPython.NonKeyAttri.Foreground := TagCol;
      FHighlighterPython.SystemAttri.Foreground := ValCol;
      FHighlighterPython.StringAttri.Foreground := StringCol;
      FHighlighterPython.DocStringAttri.Foreground := StringCol;
      FHighlighterPython.NumberAttri.Foreground := NumberCol;
      FHighlighterPython.HexAttri.Foreground := NumberCol;
      FHighlighterPython.FloatAttri.Foreground := NumberCol;
      FHighlighterPython.SymbolAttri.Foreground := SymbolCol;
    end;
    3: if FHighlighterJS <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterJS);
      FHighlighterJS.CommentAttri.Foreground := CommentCol;
      FHighlighterJS.KeyAttri.Foreground := KeyCol;
      FHighlighterJS.NonReservedKeyAttri.Foreground := TagCol;
      FHighlighterJS.EventAttri.Foreground := ValCol;
      FHighlighterJS.IdentifierAttri.Foreground := SymbolCol;
      FHighlighterJS.StringAttri.Foreground := StringCol;
      FHighlighterJS.NumberAttri.Foreground := NumberCol;
      FHighlighterJS.SymbolAttri.Foreground := SymbolCol;
      FHighlighterJS.BracketAttri.Foreground := BracketCol;
    end;
    4: if FHighlighterHTML <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterHTML);
      FHighlighterHTML.CommentAttri.Foreground := CommentCol;
      FHighlighterHTML.KeyAttri.Foreground := TagCol;
      FHighlighterHTML.UndefKeyAttri.Foreground := TagCol;
      FHighlighterHTML.IdentifierAttri.Foreground := AttrCol;
      FHighlighterHTML.ValueAttri.Foreground := ValCol;
      FHighlighterHTML.TextAttri.Foreground := SymbolCol;
      FHighlighterHTML.SymbolAttri.Foreground := SymbolCol;
      FHighlighterHTML.AndAttri.Foreground := NumberCol;
      FHighlighterHTML.DOCTYPEAttri.Foreground := KeyCol;
      FHighlighterHTML.CDATAAttri.Foreground := ValCol;
      FHighlighterHTML.ASPAttri.Foreground := ValCol;
    end;
    5: if FHighlighterXML <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterXML);
      FHighlighterXML.CommentAttri.Foreground := CommentCol;
      FHighlighterXML.ElementAttri.Foreground := TagCol;
      FHighlighterXML.AttributeAttri.Foreground := AttrCol;
      FHighlighterXML.AttributeValueAttri.Foreground := ValCol;
      FHighlighterXML.NamespaceAttributeAttri.Foreground := AttrCol;
      FHighlighterXML.NamespaceAttributeValueAttri.Foreground := ValCol;
      FHighlighterXML.TextAttri.Foreground := SymbolCol;
      FHighlighterXML.SymbolAttri.Foreground := SymbolCol;
      FHighlighterXML.ProcessingInstructionAttri.Foreground := KeyCol;
      FHighlighterXML.DocTypeAttri.Foreground := KeyCol;
      FHighlighterXML.CDATAAttri.Foreground := ValCol;
      FHighlighterXML.EntityRefAttri.Foreground := NumberCol;
    end;
    6: if FHighlighterCSS <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterCSS);
      FHighlighterCSS.CommentAttri.Foreground := CommentCol;
      FHighlighterCSS.SelectorAttri.Foreground := TagCol;
      FHighlighterCSS.KeyAttri.Foreground := KeyCol;
      FHighlighterCSS.IdentifierAttri.Foreground := AttrCol;
      FHighlighterCSS.MeasurementUnitAttri.Foreground := NumberCol;
      FHighlighterCSS.StringAttri.Foreground := StringCol;
      FHighlighterCSS.NumberAttri.Foreground := NumberCol;
      FHighlighterCSS.SymbolAttri.Foreground := SymbolCol;
    end;
    7: if FHighlighterPHP <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterPHP);
      FHighlighterPHP.CommentAttri.Foreground := CommentCol;
      FHighlighterPHP.KeyAttri.Foreground := KeyCol;
      FHighlighterPHP.VariableAttri.Foreground := AttrCol;
      FHighlighterPHP.IdentifierAttri.Foreground := TagCol;
      FHighlighterPHP.StringAttri.Foreground := StringCol;
      FHighlighterPHP.NumberAttri.Foreground := NumberCol;
      FHighlighterPHP.SymbolAttri.Foreground := SymbolCol;
    end;
    8: if FHighlighterCpp <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterCpp);
      FHighlighterCpp.CommentAttri.Foreground := CommentCol;
      FHighlighterCpp.KeyAttri.Foreground := KeyCol;
      FHighlighterCpp.StringAttri.Foreground := StringCol;
      FHighlighterCpp.NumberAttri.Foreground := NumberCol;
      FHighlighterCpp.DirecAttri.Foreground := TagCol;
      FHighlighterCpp.SymbolAttri.Foreground := SymbolCol;
    end;
    9: if FHighlighterJava <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterJava);
      FHighlighterJava.CommentAttri.Foreground := CommentCol;
      FHighlighterJava.KeyAttri.Foreground := KeyCol;
      FHighlighterJava.IdentifierAttri.Foreground := SymbolCol;
      FHighlighterJava.StringAttri.Foreground := StringCol;
      FHighlighterJava.NumberAttri.Foreground := NumberCol;
      FHighlighterJava.SymbolAttri.Foreground := SymbolCol;
    end;
    10: if FHighlighterSQL <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterSQL);
      FHighlighterSQL.CommentAttri.Foreground := CommentCol;
      FHighlighterSQL.KeyAttri.Foreground := KeyCol;
      FHighlighterSQL.DataTypeAttri.Foreground := TagCol;
      FHighlighterSQL.FunctionAttri.Foreground := TagCol;
      FHighlighterSQL.TableNameAttri.Foreground := AttrCol;
      FHighlighterSQL.VariableAttri.Foreground := AttrCol;
      FHighlighterSQL.StringAttri.Foreground := StringCol;
      FHighlighterSQL.NumberAttri.Foreground := NumberCol;
      FHighlighterSQL.SymbolAttri.Foreground := SymbolCol;
    end;
    11: if FHighlighterBat <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterBat);
      FHighlighterBat.CommentAttri.Foreground := CommentCol;
      FHighlighterBat.KeyAttri.Foreground := KeyCol;
      FHighlighterBat.VariableAttri.Foreground := AttrCol;
      FHighlighterBat.NumberAttri.Foreground := NumberCol;
    end;
    12: if FHighlighterIni <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterIni);
      FHighlighterIni.CommentAttri.Foreground := CommentCol;
      FHighlighterIni.SectionAttri.Foreground := TagCol;
      FHighlighterIni.KeyAttri.Foreground := AttrCol;
      FHighlighterIni.StringAttri.Foreground := StringCol;
      FHighlighterIni.NumberAttri.Foreground := NumberCol;
      FHighlighterIni.SymbolAttri.Foreground := SymbolCol;
    end;
    13: if FHighlighterSh <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterSh);
      FHighlighterSh.CommentAttri.Foreground := CommentCol;
      FHighlighterSh.KeyAttri.Foreground := KeyCol;
      FHighlighterSh.SecondKeyAttri.Foreground := KeyCol;
      FHighlighterSh.VarAttri.Foreground := AttrCol;
      FHighlighterSh.IdentifierAttri.Foreground := SymbolCol;
      FHighlighterSh.StringAttri.Foreground := StringCol;
      FHighlighterSh.NumberAttri.Foreground := NumberCol;
      FHighlighterSh.SymbolAttri.Foreground := SymbolCol;
    end;
    14: if FHighlighterPerl <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterPerl);
      FHighlighterPerl.CommentAttri.Foreground := CommentCol;
      FHighlighterPerl.KeyAttri.Foreground := KeyCol;
      FHighlighterPerl.PragmaAttri.Foreground := TagCol;
      FHighlighterPerl.VariableAttri.Foreground := AttrCol;
      FHighlighterPerl.OperatorAttri.Foreground := SymbolCol;
      FHighlighterPerl.IdentifierAttri.Foreground := SymbolCol;
      FHighlighterPerl.StringAttri.Foreground := StringCol;
      FHighlighterPerl.NumberAttri.Foreground := NumberCol;
      FHighlighterPerl.SymbolAttri.Foreground := SymbolCol;
    end;
    15: if FHighlighterVB <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterVB);
      FHighlighterVB.CommentAttri.Foreground := CommentCol;
      FHighlighterVB.KeyAttri.Foreground := KeyCol;
      FHighlighterVB.IdentifierAttri.Foreground := SymbolCol;
      FHighlighterVB.StringAttri.Foreground := StringCol;
      FHighlighterVB.NumberAttri.Foreground := NumberCol;
      FHighlighterVB.SymbolAttri.Foreground := SymbolCol;
    end;
    16: if FHighlighterDiff <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterDiff);
      FHighlighterDiff.OrigFileAttri.Foreground := TagCol;
      FHighlighterDiff.NewFileAttri.Foreground := TagCol;
      FHighlighterDiff.ChunkMarkerAttri.Foreground := BracketCol;
      FHighlighterDiff.ChunkNewAttri.Foreground := DiffAddCol;
      FHighlighterDiff.ChunkOldAttri.Foreground := DiffDelCol;
      FHighlighterDiff.ChunkMixedAttri.Foreground := DiffModCol;
      FHighlighterDiff.LineAddedAttri.Foreground := DiffAddCol;
      FHighlighterDiff.LineRemovedAttri.Foreground := DiffDelCol;
      FHighlighterDiff.LineChangedAttri.Foreground := DiffModCol;
      FHighlighterDiff.LineContextAttri.Foreground := SymbolCol;
    end;
    17: if FHighlighterTeX <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterTeX);
      FHighlighterTeX.CommentAttri.Foreground := CommentCol;
      FHighlighterTeX.ControlSequenceAttri.Foreground := TagCol;
      FHighlighterTeX.MathmodeAttri.Foreground := ValCol;
      FHighlighterTeX.TextAttri.Foreground := SymbolCol;
      FHighlighterTeX.BraceAttri.Foreground := BracketCol;
      FHighlighterTeX.BracketAttri.Foreground := BracketCol;
    end;
    18: if FHighlighterLFM <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterLFM);
      FHighlighterLFM.CommentAttri.Foreground := CommentCol;
      FHighlighterLFM.KeyAttri.Foreground := KeyCol;
      FHighlighterLFM.IdentifierAttri.Foreground := TagCol;
      FHighlighterLFM.StringAttri.Foreground := StringCol;
      FHighlighterLFM.NumberAttri.Foreground := NumberCol;
    end;
    19: if FHighlighterPo <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterPo);
      FHighlighterPo.CommentAttri.Foreground := CommentCol;
      FHighlighterPo.KeyAttri.Foreground := KeyCol;
      FHighlighterPo.TextAttri.Foreground := StringCol;
    end;
    20: if FHighlighterMarkdown <> nil then
    begin
      ResetHighlighterBackgrounds(FHighlighterMarkdown);
      FHighlighterMarkdown.HeaderAttri.Foreground := KeyCol;
      FHighlighterMarkdown.HeaderAttri.Style := [fsBold];
      FHighlighterMarkdown.CodeBlockAttri.Foreground := ValCol;
      FHighlighterMarkdown.InlineCodeAttri.Foreground := ValCol;
      FHighlighterMarkdown.BlockQuoteAttri.Foreground := SymbolCol;
      FHighlighterMarkdown.BlockQuoteAttri.Style := [fsItalic];
      FHighlighterMarkdown.ListAttri.Foreground := BracketCol;
      FHighlighterMarkdown.ListAttri.Style := [fsBold];
      if ADark then
      begin
        FHighlighterMarkdown.BoldAttri.Foreground := clWhite;
        FHighlighterMarkdown.ItalicAttri.Foreground := StringCol;
        FHighlighterMarkdown.LinkTextAttri.Foreground := TagCol;
        FHighlighterMarkdown.LinkUrlAttri.Foreground := $00808080;
      end
      else
      begin
        FHighlighterMarkdown.BoldAttri.Foreground := clBlack;
        FHighlighterMarkdown.ItalicAttri.Foreground := $00303030;
        FHighlighterMarkdown.LinkTextAttri.Foreground := KeyCol;
        FHighlighterMarkdown.LinkUrlAttri.Foreground := $00707070;
      end;
      FHighlighterMarkdown.BoldAttri.Style := [fsBold];
      FHighlighterMarkdown.ItalicAttri.Style := [fsItalic];
      FHighlighterMarkdown.LinkTextAttri.Style := [fsUnderline];
      FHighlighterMarkdown.RuleAttri.Foreground := CommentCol;
      FHighlighterMarkdown.TagAttri.Foreground := TagCol;
      FHighlighterMarkdown.CommentAttri.Foreground := CommentCol;
      FHighlighterMarkdown.CommentAttri.Style := [fsItalic];
      FHighlighterMarkdown.TextAttri.Foreground := SymbolCol;
    end;
  end;
end;

function TfrmPreview.GetOrCreateHighlighter(AIndex: Integer): TSynCustomHighlighter;
begin
  Result := nil;
  case AIndex of
    1: begin if FHighlighterPas = nil then begin FHighlighterPas := TSynPasSyn.Create(Self); ApplySingleHighlighterTheme(1, FDarkMode); end; Result := FHighlighterPas; end;
    2: begin if FHighlighterPython = nil then begin FHighlighterPython := TSynPythonSyn.Create(Self); ApplySingleHighlighterTheme(2, FDarkMode); end; Result := FHighlighterPython; end;
    3: begin if FHighlighterJS = nil then begin FHighlighterJS := TSynJScriptSyn.Create(Self); ApplySingleHighlighterTheme(3, FDarkMode); end; Result := FHighlighterJS; end;
    4: begin if FHighlighterHTML = nil then begin FHighlighterHTML := TSynHTMLSyn.Create(Self); ApplySingleHighlighterTheme(4, FDarkMode); end; Result := FHighlighterHTML; end;
    5: begin if FHighlighterXML = nil then begin FHighlighterXML := TSynXMLSyn.Create(Self); ApplySingleHighlighterTheme(5, FDarkMode); end; Result := FHighlighterXML; end;
    6: begin if FHighlighterCSS = nil then begin FHighlighterCSS := TSynCssSyn.Create(Self); ApplySingleHighlighterTheme(6, FDarkMode); end; Result := FHighlighterCSS; end;
    7: begin if FHighlighterPHP = nil then begin FHighlighterPHP := TSynPHPSyn.Create(Self); ApplySingleHighlighterTheme(7, FDarkMode); end; Result := FHighlighterPHP; end;
    8: begin if FHighlighterCpp = nil then begin FHighlighterCpp := TSynCppSyn.Create(Self); ApplySingleHighlighterTheme(8, FDarkMode); end; Result := FHighlighterCpp; end;
    9: begin if FHighlighterJava = nil then begin FHighlighterJava := TSynJavaSyn.Create(Self); ApplySingleHighlighterTheme(9, FDarkMode); end; Result := FHighlighterJava; end;
    10: begin if FHighlighterSQL = nil then begin FHighlighterSQL := TSynSQLSyn.Create(Self); ApplySingleHighlighterTheme(10, FDarkMode); end; Result := FHighlighterSQL; end;
    11: begin if FHighlighterBat = nil then begin FHighlighterBat := TSynBatSyn.Create(Self); ApplySingleHighlighterTheme(11, FDarkMode); end; Result := FHighlighterBat; end;
    12: begin if FHighlighterIni = nil then begin FHighlighterIni := TSynIniSyn.Create(Self); ApplySingleHighlighterTheme(12, FDarkMode); end; Result := FHighlighterIni; end;
    13: begin if FHighlighterSh = nil then begin FHighlighterSh := TSynUNIXShellScriptSyn.Create(Self); ApplySingleHighlighterTheme(13, FDarkMode); end; Result := FHighlighterSh; end;
    14: begin if FHighlighterPerl = nil then begin FHighlighterPerl := TSynPerlSyn.Create(Self); ApplySingleHighlighterTheme(14, FDarkMode); end; Result := FHighlighterPerl; end;
    15: begin if FHighlighterVB = nil then begin FHighlighterVB := TSynVBSyn.Create(Self); ApplySingleHighlighterTheme(15, FDarkMode); end; Result := FHighlighterVB; end;
    16: begin if FHighlighterDiff = nil then begin FHighlighterDiff := TSynDiffSyn.Create(Self); ApplySingleHighlighterTheme(16, FDarkMode); end; Result := FHighlighterDiff; end;
    17: begin if FHighlighterTeX = nil then begin FHighlighterTeX := TSynTeXSyn.Create(Self); ApplySingleHighlighterTheme(17, FDarkMode); end; Result := FHighlighterTeX; end;
    18: begin if FHighlighterLFM = nil then begin FHighlighterLFM := TSynLFMSyn.Create(Self); ApplySingleHighlighterTheme(18, FDarkMode); end; Result := FHighlighterLFM; end;
    19: begin if FHighlighterPo = nil then begin FHighlighterPo := TSynPoSyn.Create(Self); ApplySingleHighlighterTheme(19, FDarkMode); end; Result := FHighlighterPo; end;
    20: begin if FHighlighterMarkdown = nil then begin FHighlighterMarkdown := TSynMarkdownSyn.Create(Self); ApplySingleHighlighterTheme(20, FDarkMode); end; Result := FHighlighterMarkdown; end;
  end;
end;

procedure TfrmPreview.ApplyHighlighterTheme(ADark: Boolean);
var
  i: Integer;
begin
  for i := 1 to 20 do
    ApplySingleHighlighterTheme(i, ADark);
end;

procedure TfrmPreview.AutoDetectHighlighter(const AFileName: string);
var
  Ext, BaseName: string;
  Idx: Integer;
begin
  Ext := LowerCase(ExtractFileExt(AFileName));
  BaseName := LowerCase(ExtractFileName(AFileName));
  Idx := 0;

  // Special extensionless or dot-files
  if (BaseName = 'dockerfile') or (BaseName = 'makefile') or (BaseName = 'gnumakefile') then
    Idx := 13
  else if (BaseName = '.gitignore') or (BaseName = '.gitattributes') or (BaseName = '.gitmodules') or
          (BaseName = '.editorconfig') then
    Idx := 12
  else if (BaseName = '.env') or (Pos('.env.', BaseName) = 1) or (BaseName = '.bashrc') or
          (BaseName = '.bash_profile') or (BaseName = '.zshrc') or (BaseName = '.profile') then
    Idx := 13
  else if (Ext = '.pas') or (Ext = '.pp') or (Ext = '.p') or (Ext = '.inc') or
          (Ext = '.lpr') or (Ext = '.dpr') or (Ext = '.dpk') then
    Idx := 1
  else if (Ext = '.py') or (Ext = '.pyw') or (Ext = '.pyi') or (Ext = '.pyx') or
          (Ext = '.pxd') or (Ext = '.tac') or (Ext = '.wsgi') then
    Idx := 2
  else if (Ext = '.js') or (Ext = '.jsx') or (Ext = '.ts') or (Ext = '.tsx') or
          (Ext = '.mjs') or (Ext = '.cjs') or (Ext = '.json') or (Ext = '.json5') or
          (Ext = '.jsonc') or (Ext = '.map') or (Ext = '.webmanifest') then
    Idx := 3
  else if (Ext = '.html') or (Ext = '.htm') or (Ext = '.xhtml') or (Ext = '.shtml') or
          (Ext = '.asp') or (Ext = '.jsp') or (Ext = '.vue') or (Ext = '.svelte') or
          (Ext = '.twig') then
    Idx := 4
  else if (Ext = '.xml') or (Ext = '.svg') or (Ext = '.xaml') or (Ext = '.plist') or
          (Ext = '.rss') or (Ext = '.atom') or (Ext = '.xsd') or (Ext = '.xsl') or
          (Ext = '.xslt') or (Ext = '.resx') or (Ext = '.manifest') or (Ext = '.pom') or
          (Ext = '.kml') or (Ext = '.gpx') or (Ext = '.config') or (Ext = '.nuspec') or
          (Ext = '.props') or (Ext = '.targets') or (Ext = '.wxs') or (Ext = '.wxi') or
          (Ext = '.csproj') or (Ext = '.vbproj') or (Ext = '.fsproj') or (Ext = '.vcxproj') or
          (Ext = '.lpi') or (Ext = '.lps') then
    Idx := 5
  else if (Ext = '.css') or (Ext = '.scss') or (Ext = '.sass') or (Ext = '.less') or (Ext = '.pcss') then
    Idx := 6
  else if (Ext = '.php') or (Ext = '.php3') or (Ext = '.php4') or (Ext = '.php5') or
          (Ext = '.php7') or (Ext = '.php8') or (Ext = '.phtml') or (Ext = '.phps') then
    Idx := 7
  else if (Ext = '.c') or (Ext = '.cpp') or (Ext = '.cc') or (Ext = '.cxx') or
          (Ext = '.h') or (Ext = '.hpp') or (Ext = '.hxx') or (Ext = '.hh') or
          (Ext = '.cs') or (Ext = '.ino') or (Ext = '.cu') or (Ext = '.cuh') or
          (Ext = '.m') or (Ext = '.mm') or (Ext = '.idl') or (Ext = '.go') or (Ext = '.rs') then
    Idx := 8
  else if (Ext = '.java') or (Ext = '.kt') or (Ext = '.kts') or (Ext = '.groovy') or (Ext = '.gradle') then
    Idx := 9
  else if (Ext = '.sql') or (Ext = '.ddl') or (Ext = '.dml') or (Ext = '.pgsql') or
          (Ext = '.plsql') or (Ext = '.cql') then
    Idx := 10
  else if (Ext = '.bat') or (Ext = '.cmd') or (Ext = '.btm') then
    Idx := 11
  else if (Ext = '.ini') or (Ext = '.cfg') or (Ext = '.conf') or (Ext = '.inf') or
          (Ext = '.properties') or (Ext = '.desktop') or (Ext = '.service') or
          (Ext = '.gitconfig') or (Ext = '.toml') or (Ext = '.yaml') or (Ext = '.yml') then
    Idx := 12
  else if (Ext = '.sh') or (Ext = '.bash') or (Ext = '.zsh') or (Ext = '.ksh') or
          (Ext = '.csh') or (Ext = '.tcsh') or (Ext = '.fish') or
          (Ext = '.ps1') or (Ext = '.psm1') or (Ext = '.psd1') then
    Idx := 13
  else if (Ext = '.pl') or (Ext = '.pm') or (Ext = '.t') or (Ext = '.pod') or (Ext = '.cgi') then
    Idx := 14
  else if (Ext = '.vb') or (Ext = '.vbs') or (Ext = '.bas') or (Ext = '.cls') or
          (Ext = '.frm') or (Ext = '.vba') then
    Idx := 15
  else if (Ext = '.diff') or (Ext = '.patch') then
    Idx := 16
  else if (Ext = '.tex') or (Ext = '.ltx') or (Ext = '.sty') or
          (Ext = '.bib') or (Ext = '.dtx') or (Ext = '.ins') then
    Idx := 17
  else if (Ext = '.lfm') or (Ext = '.dfm') or (Ext = '.fmx') then
    Idx := 18
  else if (Ext = '.po') or (Ext = '.pot') then
    Idx := 19
  else if (Ext = '.md') or (Ext = '.markdown') or (Ext = '.mdown') or (Ext = '.mkd') or
          (Ext = '.mkdn') or (Ext = '.mdwn') or (Ext = '.mdtxt') or (Ext = '.mdtext') then
    Idx := 20;

  synPreview.Highlighter := GetOrCreateHighlighter(Idx);
end;

function TfrmPreview.LoadPreviewLines(const AFilePath: string; Lines: TStrings; MaxLines: Integer): Boolean;
const
  MAX_PREVIEW_BYTES = 128 * 1024; // Read at most 128 KB so huge files preview instantaneously
var
  FS: TFileStream;
  SL: TStringList;
  RawBytes, CleanStr: string;
  ToRead, BytesRead, i: Integer;
begin
  Result := False;
  Lines.BeginUpdate;
  try
    Lines.Clear;
    SL := TStringList.Create;
    try
      FS := TFileStream.Create(AFilePath, fmOpenRead or fmShareDenyNone);
      try
        if FS.Size > MAX_PREVIEW_BYTES then
        begin
          ToRead := MAX_PREVIEW_BYTES;
          Result := True;
        end
        else
          ToRead := Integer(FS.Size);

        SetLength(RawBytes, ToRead);
        if ToRead > 0 then
        begin
          BytesRead := FS.Read(RawBytes[1], ToRead);
          if BytesRead < ToRead then
            SetLength(RawBytes, BytesRead);
        end;
      finally
        FS.Free;
      end;

      CleanStr := ConvertToUTF8(RawBytes);
      SL.Text := CleanStr;

      if SL.Count > MaxLines then
        Result := True;

      for i := 0 to SL.Count - 1 do
      begin
        if i >= MaxLines then Break;
        Lines.Add(SL[i]);
      end;
    finally
      SL.Free;
    end;
  finally
    Lines.EndUpdate;
  end;
end;

procedure TfrmPreview.ShowInfoCard(const AFilePath, AName, ASizeStr, ADateStr, ATypeStr: string; ASizeBytes: Int64);
var
  {$IFDEF WINDOWS}
  ShInfo: TSHFileInfo;
  {$ENDIF}
begin
  pnlImage.Visible := False;
  synPreview.Visible := False;
  pnlInfo.Visible := True;

  lblInfoName.Caption := AName;
  lblInfoType.Caption := ATypeStr;
  lblInfoSize.Caption := 'Size: ' + ASizeStr + Format(' (%d bytes)', [ASizeBytes]);
  lblInfoModified.Caption := 'Modified: ' + ADateStr;

  // Load Windows Shell Icon
  imgIcon.Picture.Clear;
  {$IFDEF WINDOWS}
  FillChar(ShInfo, SizeOf(ShInfo), 0);
  if SHGetFileInfo(PChar(AFilePath), 0, ShInfo, SizeOf(ShInfo), SHGFI_ICON or SHGFI_LARGEICON) <> 0 then
    imgIcon.Picture.Icon.Handle := ShInfo.hIcon;
  {$ENDIF}

  if IsKnownBinaryExtension(AFilePath) then
    lblHexTitle.Caption := 'Binary file — preview skipped. Click "Open File" to launch its associated app.'
  else
    lblHexTitle.Caption := 'No preview available for this file type.';
  memHex.Text := '';
  memHex.Visible := False;
end;

procedure TfrmPreview.ShowNoActivate;
begin
  if Visible then Exit;
  if not FThemeApplied then
    ApplyTheme(FDarkMode);
  {$IFDEF WINDOWS}
  HandleNeeded;
  SetWindowsTitleBarDark(Self, FDarkMode);
  SafeApplyUxThemeDarkMode(Handle, FDarkMode);
  ApplyPreviewWin32ChildThemes(Self, FDarkMode);
  // Show without stealing keyboard focus from Explorer / Search lists
  ShowWindow(Handle, SW_SHOWNOACTIVATE);
  Visible := True;
  {$ELSE}
  Show;
  {$ENDIF}
end;

procedure TfrmPreview.ShowFile(const APath: string; const AName, ASizeStr, ADateStr, ATypeStr: string;
  ASizeBytes: Int64; ADarkMode: Boolean);
var
  IsText, Truncated: Boolean;
begin
  // Guard against duplicate loads if this file is already displayed
  if (FCurrentPath = APath) and Visible then
    Exit;

  FCurrentPath := APath;

  // Apply theme on first display or when the theme changed
  if (not FThemeApplied) or (FDarkMode <> ADarkMode) then
    ApplyTheme(ADarkMode);

  lblFileName.Caption := AName;
  lblFileMeta.Caption := Format('%s | %s | %s', [ATypeStr, ASizeStr, ADateStr]);
  Caption := 'Preview - ' + AName;

  // Always stay on top and prevent minimized state
  FormStyle := fsStayOnTop;
  if WindowState = wsMinimized then
    WindowState := wsNormal;

  // Center on main form if not already visible
  if not Visible then
  begin
    if Assigned(frmMain) and frmMain.Visible then
    begin
      Left := frmMain.Left + (frmMain.Width - Width) div 2;
      Top := frmMain.Top + (frmMain.Height - Height) div 2;
    end;
  end;

  // Release any previously open PDF before switching files
  ClosePdf;

  if not FileExists(APath) then
  begin
    btnOpenInNotepad.Visible := False;
    btnOpenInNotepad.Enabled := False;
    pnlImage.Visible := False;
    synPreview.Visible := False;
    pnlInfo.Visible := True;
    lblInfoName.Caption := AName;
    lblInfoType.Caption := 'File not found';
    lblInfoSize.Caption := '';
    lblInfoModified.Caption := '';
    lblHexTitle.Caption := '';
    memHex.Text := '';
    memHex.Visible := False;
    Exit;
  end;

  btnOpenInNotepad.Visible := True;
  btnOpenInNotepad.Enabled := True;

  // 1. PDF Document Preview
  if IsPdfFile(APath) then
  begin
    btnOpenInNotepad.Caption := 'Open File';
    ShowPdf(APath, AName, ASizeStr, ADateStr, ATypeStr, ASizeBytes);
    Exit;
  end;

  // 2. Image Preview
  if IsKnownImageExtension(APath) then
  begin
    btnOpenInNotepad.Caption := 'Open File';
    try
      imgPreview.Picture.Clear;
      imgPreview.Picture.LoadFromFile(APath);
      lblImageDetails.Caption := Format('%d x %d pixels | %s', [
        imgPreview.Picture.Width, imgPreview.Picture.Height, ASizeStr]);
      ShowImagePanel(False);
    except
      on E: Exception do
      begin
        pnlImage.Visible := False;
        ShowInfoCard(APath, AName, ASizeStr, ADateStr, ATypeStr, ASizeBytes);
      end;
    end;
    Exit;
  end;

  // 3. Text, Code, Scripts, Markdown Preview (strict binary-safe probe)
  IsText := IsTextFile(APath);
  if IsText then
  begin
    btnOpenInNotepad.Caption := 'Open in Editor';
    try
      AutoDetectHighlighter(APath);
      Truncated := LoadPreviewLines(APath, synPreview.Lines, 300);
      if Truncated then
        lblFileMeta.Caption := Format('%s | %s | %s (first 300 lines)', [ATypeStr, ASizeStr, ADateStr]);
      synPreview.TopLine := 1;
      synPreview.Invalidate;
      pnlImage.Visible := False;
      synPreview.Visible := True;
      pnlInfo.Visible := False;
    except
      ShowInfoCard(APath, AName, ASizeStr, ADateStr, ATypeStr, ASizeBytes);
    end;
    Exit;
  end;

  // 4. Binary / unknown format -> clean Info Card (never renders binary garbage)
  btnOpenInNotepad.Caption := 'Open File';
  ShowInfoCard(APath, AName, ASizeStr, ADateStr, ATypeStr, ASizeBytes);
end;

{ ----------------------------------------------------------------------------
  PDF Preview
  ---------------------------------------------------------------------------- }

procedure TfrmPreview.ShowImagePanel(AShowPdfNav: Boolean);
begin
  pnlInfo.Visible := False;
  synPreview.Visible := False;
  pnlPdfNav.Visible := AShowPdfNav;
  pnlImage.Visible := True;
end;

procedure TfrmPreview.ShowPdf(const APath, AName, ASizeStr, ADateStr, ATypeStr: string; ASizeBytes: Int64);
var
  ErrMsg: string;
  {$IFDEF WINDOWS}
  Thumb: Graphics.TBitmap;
  {$ENDIF}
begin
  ErrMsg := '';
  FPdfSizeStr := ASizeStr;

  // 1. Full multi-page rendering through PDFium
  if PdfiumAvailable then
  begin
    try
      FPdfDoc := TPdfDocument.Create(APath);
      if FPdfDoc.PageCount < 1 then
        raise EPdfError.CreateCode(PDF_ERR_PAGE, 'This PDF document has no pages.');
      FPdfPage := 0;
      imgPreview.Picture.Clear;
      ShowImagePanel(True);
      // Lay out the navigation bar first so the page renders at its final size
      pnlImage.HandleNeeded;
      pnlImage.ReAlign;
      RenderPdfPage;
      Exit;
    except
      on E: Exception do
      begin
        ClosePdf;
        ErrMsg := E.Message;
      end;
    end;
  end;

  // 2. Library missing: first page via the Windows Shell thumbnail provider
  {$IFDEF WINDOWS}
  if ErrMsg = '' then
  begin
    Thumb := Graphics.TBitmap.Create;
    try
      if LoadShellThumbnail(APath, 1024, Thumb) then
      begin
        imgPreview.Picture.Assign(Thumb);
        lblImageDetails.Caption := 'First page (Windows thumbnail) | ' + ASizeStr +
          ' | add ' + PdfiumLibraryName + ' for multi-page preview';
        ShowImagePanel(False);
        Exit;
      end;
    finally
      Thumb.Free;
    end;
  end;
  {$ENDIF}

  // 3. Info card explaining why the document could not be shown
  ShowInfoCard(APath, AName, ASizeStr, ADateStr, ATypeStr, ASizeBytes);
  if ErrMsg <> '' then
    lblHexTitle.Caption := ErrMsg
  else
    lblHexTitle.Caption := 'PDF preview needs ' + PdfiumLibraryName +
      ' next to AceUtils.exe (run tools\fetch-pdfium.ps1).';
end;

procedure TfrmPreview.RenderPdfPage;
var
  Bmp: Graphics.TBitmap;
  PageW, PageH: Double;
  MaxW, MaxH: Integer;
begin
  if FPdfDoc = nil then Exit;
  tmrPdfResize.Enabled := False;

  // Small margin so the white page stands out against the panel background
  MaxW := imgPreview.Width - 12;
  MaxH := imgPreview.Height - 12;
  if MaxW < 64 then MaxW := 64;
  if MaxH < 64 then MaxH := 64;

  Bmp := Graphics.TBitmap.Create;
  try
    try
      FPdfDoc.RenderPage(FPdfPage, Bmp, MaxW, MaxH);
      imgPreview.Picture.Assign(Bmp);
      FPdfDoc.GetPageSize(FPdfPage, PageW, PageH);
      lblImageDetails.Caption := Format('PDF | %.0f x %.0f pt | %s',
        [PageW, PageH, FPdfSizeStr]);
    except
      on E: Exception do
        lblImageDetails.Caption := 'Could not render page: ' + E.Message;
    end;
  finally
    Bmp.Free;
  end;

  lblPdfPage.Caption := Format('Page %d of %d', [FPdfPage + 1, FPdfDoc.PageCount]);
  btnPdfFirst.Enabled := FPdfPage > 0;
  btnPdfPrev.Enabled := FPdfPage > 0;
  btnPdfNext.Enabled := FPdfPage < FPdfDoc.PageCount - 1;
  btnPdfLast.Enabled := FPdfPage < FPdfDoc.PageCount - 1;
end;

procedure TfrmPreview.GoToPdfPage(AIndex: Integer);
begin
  if FPdfDoc = nil then Exit;
  if AIndex < 0 then AIndex := 0;
  if AIndex > FPdfDoc.PageCount - 1 then AIndex := FPdfDoc.PageCount - 1;
  if AIndex = FPdfPage then Exit;
  FPdfPage := AIndex;
  RenderPdfPage;
end;

procedure TfrmPreview.ClosePdf;
begin
  if Assigned(tmrPdfResize) then
    tmrPdfResize.Enabled := False;
  FreeAndNil(FPdfDoc);
  FPdfPage := 0;
  if Assigned(pnlPdfNav) then
    pnlPdfNav.Visible := False;
end;

procedure TfrmPreview.btnPdfFirstClick(Sender: TObject);
begin
  GoToPdfPage(0);
end;

procedure TfrmPreview.btnPdfPrevClick(Sender: TObject);
begin
  GoToPdfPage(FPdfPage - 1);
end;

procedure TfrmPreview.btnPdfNextClick(Sender: TObject);
begin
  GoToPdfPage(FPdfPage + 1);
end;

procedure TfrmPreview.btnPdfLastClick(Sender: TObject);
begin
  if FPdfDoc <> nil then
    GoToPdfPage(FPdfDoc.PageCount - 1);
end;

procedure TfrmPreview.PdfNavKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if FPdfDoc = nil then Exit;
  case Key of
    VK_NEXT, VK_RIGHT, VK_DOWN:
      begin
        GoToPdfPage(FPdfPage + 1);
        Key := 0;
      end;
    VK_PRIOR, VK_LEFT, VK_UP:
      begin
        GoToPdfPage(FPdfPage - 1);
        Key := 0;
      end;
    VK_HOME:
      begin
        GoToPdfPage(0);
        Key := 0;
      end;
    VK_END:
      begin
        GoToPdfPage(FPdfDoc.PageCount - 1);
        Key := 0;
      end;
  end;
end;

procedure TfrmPreview.FormMouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin
  if (FPdfDoc = nil) or (not pnlImage.Visible) then Exit;
  if WheelDelta < 0 then
    GoToPdfPage(FPdfPage + 1)
  else if WheelDelta > 0 then
    GoToPdfPage(FPdfPage - 1);
  Handled := True;
end;

procedure TfrmPreview.imgPreviewResize(Sender: TObject);
begin
  // Debounce: re-render once the user stops resizing instead of on every pixel
  if FPdfDoc <> nil then
  begin
    tmrPdfResize.Enabled := False;
    tmrPdfResize.Enabled := True;
  end;
end;

procedure TfrmPreview.tmrPdfResizeTimer(Sender: TObject);
begin
  tmrPdfResize.Enabled := False;
  RenderPdfPage;
end;

end.
