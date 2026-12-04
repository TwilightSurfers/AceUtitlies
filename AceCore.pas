unit AceCore;

{ ----------------------------------------------------------------------------
  Ace's Utilities - UI-independent core logic.

  Everything in this unit is pure (no LCL, no forms, no Win32 handles) so it
  can be exercised directly by the fpcunit suite in tests/AceTests.lpi.
  TfrmMain delegates to these routines.
  ---------------------------------------------------------------------------- }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StrUtils;

const
  // Explorer list column indices (match ShellListViewExplorer.Columns order)
  EXP_COL_NAME = 0;
  EXP_COL_SIZE = 1;
  EXP_COL_TYPE = 2;
  EXP_COL_DATE = 3;

  MAX_RECENT_FILES = 10;
  MAX_NAV_HISTORY = 100;

type
  { Snapshot of the fields the Explorer sort needs from a TShellListItem }
  TExplorerEntry = record
    Name: string;
    IsFolder: Boolean;
    Size: Int64;
    Time: LongInt;   // DOS packed date/time as returned by FindFirst / FileAge
  end;

  { Pure Back/Forward navigation history stack for The Real Explorer }
  TNavHistory = class
  private
    FItems: TStringList;
    FIndex: Integer;
    FMaxEntries: Integer;
    function GetCount: Integer;
    function GetCurrent: string;
    function GetItem(AIndex: Integer): string;
  public
    constructor Create(AMaxEntries: Integer = MAX_NAV_HISTORY);
    destructor Destroy; override;
    procedure Clear;
    // Records a visit; consecutive duplicate paths (case-insensitive, normalized) are ignored.
    procedure Push(const APath: string);
    function CanGoBack: Boolean;
    function CanGoForward: Boolean;
    function BackTarget: string;
    function ForwardTarget: string;
    // Moves back/forward and returns the target path (or '' if at the boundary).
    function GoBack: string;
    function GoForward: string;
    property Count: Integer read GetCount;
    property Index: Integer read FIndex;
    property Current: string read GetCurrent;
    property Items[AIndex: Integer]: string read GetItem; default;
  end;

// Path input normalization: strips any number of leading/trailing quote
// characters (" or ') and surrounding whitespace, e.g. ""C:\x"" -> C:\x
function StripPathQuotes(const APath: string): string;
// Normalizes a directory path for comparison/display (keeps drive roots like C:\,
// strips trailing delimiter on subfolders).
function NormalizeDirPath(const APath: string): string;
// Returns the parent directory of APath, or '' when already at a root (C:\, \\server\share\).
function GetParentDirectory(const APath: string): string;
// Validates a single file or folder name (not a full path) for Rename / New Folder.
function IsValidFileName(const AName: string): Boolean;

// Search pattern handling. Patterns are parsed once (trimmed, empties removed
// and lowercased when ACaseSensitive is False) so the per-file match in the
// traversal loop never allocates per pattern.
procedure ParseSearchPatterns(const APattern: string; ACaseSensitive: Boolean; AList: TStrings);
function MatchesSearchPatterns(const AFileName: string; APatterns: TStrings; ACaseSensitive: Boolean): Boolean;
function MatchWildcard(const AStr, APattern: string): Boolean;

function FormatFileSize(ASize: Int64; IsFolder: Boolean = False): string;
function IsPdfFile(const APath: string): Boolean;
function IsKnownImageExtension(const APath: string): Boolean;
function IsKnownBinaryExtension(const APath: string): Boolean;
function IsKnownTextExtension(const APath: string): Boolean;
// Inspects raw bytes to decide whether a sample is human-readable text rather than binary.
function IsBufferText(ABuf: PByte; ALen: Integer): Boolean;
// Safe, authoritative check for whether a file on disk should be treated as text.
// Rejects known binary/image/PDF extensions immediately and probes file content
// (catching misnamed binaries and extensionless binary blobs).
function IsFileLikelyText(const APath: string; AMaxProbeBytes: Integer = 8192): Boolean;
// Returns True when the file is an image, PDF, or verified text file.
function IsPreviewableFilePath(const APath: string): Boolean;

// Notepad text helpers
function CleanAITells(const AText: string): string;
function SuggestFileName(ALines: TStrings): string;
function StripListMarker(const S: string): string;
function FormatAsNumberedList(const AText: string; AIsHTML: Boolean): string;
function FormatAsBulletList(const AText: string; AIsHTML: Boolean): string;

// Explorer ordering: folders are always grouped first, regardless of direction.
// Ties on the primary key fall back to an ascending name comparison so the
// order is stable and predictable.
function CompareExplorerEntries(const A, B: TExplorerEntry; AColumn: Integer; AAscending: Boolean): Integer;

// Tab cycling: returns the index ADelta steps away from ACurrent, wrapping
// around and skipping entries whose AVisible flag is False.
function CycleTabIndex(ACurrent, ADelta: Integer; const AVisible: array of Boolean): Integer;

// Most-recently-used list maintenance: moves/inserts AFileName at the top,
// removes duplicates (case-insensitive) and trims the list to AMax entries.
procedure AddRecentFile(AList: TStrings; const AFileName: string; AMax: Integer = MAX_RECENT_FILES);

// Shortens a long path for display by replacing middle folders with '...',
// keeping the root and as many trailing folders as fit, e.g.
// C:\Users\me\very\long\path\Project -> C:\...\path\Project
function ShortenPath(const APath: string; AMaxLen: Integer): string;

// Clamps restored window bounds to the available monitor work area so a saved
// window never opens off-screen or smaller than the minimum usable size.
procedure ClampWindowBounds(var ALeft, ATop, AWidth, AHeight: Integer;
  AWorkLeft, AWorkTop, AWorkRight, AWorkBottom: Integer;
  AMinWidth: Integer = 640; AMinHeight: Integer = 420);

implementation

function StripPathQuotes(const APath: string): string;
begin
  Result := Trim(APath);
  while (Length(Result) > 0) and (Result[1] in ['"', '''']) do
    Delete(Result, 1, 1);
  while (Length(Result) > 0) and (Result[Length(Result)] in ['"', '''']) do
    Delete(Result, Length(Result), 1);
  Result := Trim(Result);
end;

function NormalizeDirPath(const APath: string): string;
var
  S: string;
  P: Integer;
begin
  S := StripPathQuotes(APath);
  if S = '' then Exit('');

  // Windows drive root: "C:" or "C:\" -> "C:\"
  if (Length(S) = 2) and (S[2] = ':') then
    Exit(S + PathDelim);
  if (Length(S) = 3) and (S[2] = ':') and (S[3] = PathDelim) then
    Exit(S);

  // Unix root "/"
  if S = PathDelim then
    Exit(S);

  // Strip trailing slashes unless UNC root \\server\share\
  if Copy(S, 1, 2) = PathDelim + PathDelim then
  begin
    while (Length(S) > 2) and (S[Length(S)] = PathDelim) do
      Delete(S, Length(S), 1);
    // Keep trailing slash if it's strictly \\server\share (only one delim after \\)
    P := PosEx(PathDelim, S, 3);
    if (P > 0) and (PosEx(PathDelim, S, P + 1) = 0) then
      Exit(S + PathDelim);
    Exit(S);
  end;

  Result := ExcludeTrailingPathDelimiter(S);
  if (Length(Result) = 2) and (Result[2] = ':') then
    Result := Result + PathDelim;
end;

function GetParentDirectory(const APath: string): string;
var
  Norm, Trimmed: string;
  P: Integer;
begin
  Norm := NormalizeDirPath(APath);
  if Norm = '' then Exit('');

  // Already at drive root (e.g. C:\) or Unix root (/)
  if (Norm = PathDelim) or ((Length(Norm) = 3) and (Norm[2] = ':') and (Norm[3] = PathDelim)) then
    Exit('');

  // Already at UNC share root (\\server\share\)
  if Copy(Norm, 1, 2) = PathDelim + PathDelim then
  begin
    Trimmed := ExcludeTrailingPathDelimiter(Norm);
    P := PosEx(PathDelim, Trimmed, 3);
    if (P = 0) or (PosEx(PathDelim, Trimmed, P + 1) = 0) then
      Exit('');
  end;

  Result := ExtractFileDir(ExcludeTrailingPathDelimiter(Norm));
  if Result = '' then Exit('');
  Result := NormalizeDirPath(Result);
  if SameText(Result, Norm) then
    Result := '';
end;

function IsValidFileName(const AName: string): Boolean;
var
  i: Integer;
  S: string;
const
  IllegalChars: set of Char = ['\', '/', ':', '*', '?', '"', '<', '>', '|'];
begin
  S := Trim(AName);
  if (S = '') or (S = '.') or (S = '..') then
    Exit(False);
  // Windows rejects trailing dots or spaces in filenames
  if AName[Length(AName)] in ['.', ' '] then
    Exit(False);
  for i := 1 to Length(AName) do
    if (AName[i] in IllegalChars) or (Ord(AName[i]) < 32) then
      Exit(False);
  Result := True;
end;

{ TNavHistory }

constructor TNavHistory.Create(AMaxEntries: Integer);
begin
  inherited Create;
  FItems := TStringList.Create;
  FIndex := -1;
  if AMaxEntries < 2 then
    FMaxEntries := 2
  else
    FMaxEntries := AMaxEntries;
end;

destructor TNavHistory.Destroy;
begin
  FItems.Free;
  inherited Destroy;
end;

procedure TNavHistory.Clear;
begin
  FItems.Clear;
  FIndex := -1;
end;

function TNavHistory.GetCount: Integer;
begin
  Result := FItems.Count;
end;

function TNavHistory.GetCurrent: string;
begin
  if (FIndex >= 0) and (FIndex < FItems.Count) then
    Result := FItems[FIndex]
  else
    Result := '';
end;

function TNavHistory.GetItem(AIndex: Integer): string;
begin
  Result := FItems[AIndex];
end;

procedure TNavHistory.Push(const APath: string);
var
  Norm: string;
begin
  Norm := NormalizeDirPath(APath);
  if Norm = '' then Exit;

  // Do not push consecutive duplicate locations
  if (FIndex >= 0) and (FIndex < FItems.Count) and SameText(FItems[FIndex], Norm) then
    Exit;

  // Truncate forward stack
  while FItems.Count > FIndex + 1 do
    FItems.Delete(FItems.Count - 1);

  FItems.Add(Norm);
  while FItems.Count > FMaxEntries do
    FItems.Delete(0);
  FIndex := FItems.Count - 1;
end;

function TNavHistory.CanGoBack: Boolean;
begin
  Result := FIndex > 0;
end;

function TNavHistory.CanGoForward: Boolean;
begin
  Result := (FIndex >= 0) and (FIndex < FItems.Count - 1);
end;

function TNavHistory.BackTarget: string;
begin
  if CanGoBack then
    Result := FItems[FIndex - 1]
  else
    Result := '';
end;

function TNavHistory.ForwardTarget: string;
begin
  if CanGoForward then
    Result := FItems[FIndex + 1]
  else
    Result := '';
end;

function TNavHistory.GoBack: string;
begin
  if CanGoBack then
  begin
    Dec(FIndex);
    Result := FItems[FIndex];
  end
  else
    Result := '';
end;

function TNavHistory.GoForward: string;
begin
  if CanGoForward then
  begin
    Inc(FIndex);
    Result := FItems[FIndex];
  end
  else
    Result := '';
end;

procedure ParseSearchPatterns(const APattern: string; ACaseSensitive: Boolean; AList: TStrings);
var
  Raw: TStringList;
  i: Integer;
  Pat: string;
begin
  AList.Clear;
  Raw := TStringList.Create;
  try
    Raw.Delimiter := ';';
    Raw.StrictDelimiter := True;
    Raw.DelimitedText := APattern;
    for i := 0 to Raw.Count - 1 do
    begin
      Pat := Trim(Raw[i]);
      if Pat = '' then Continue;
      if not ACaseSensitive then
        Pat := LowerCase(Pat);
      AList.Add(Pat);
    end;
  finally
    Raw.Free;
  end;
end;

function MatchesSearchPatterns(const AFileName: string; APatterns: TStrings; ACaseSensitive: Boolean): Boolean;
var
  i: Integer;
  FN, Pat: string;
begin
  if (APatterns = nil) or (APatterns.Count = 0) then Exit(True);

  if ACaseSensitive then
    FN := AFileName
  else
    FN := LowerCase(AFileName);

  for i := 0 to APatterns.Count - 1 do
  begin
    Pat := APatterns[i];
    // Smart match: without wildcards (* or ?) a pattern is a "contains" search
    if (Pos('*', Pat) = 0) and (Pos('?', Pat) = 0) then
    begin
      if Pos(Pat, FN) > 0 then Exit(True);
    end
    else if MatchWildcard(FN, Pat) then
      Exit(True);
  end;
  Result := False;
end;

function MatchWildcard(const AStr, APattern: string): Boolean;
var
  SP, PP: Integer;
  StarP, MatchP: Integer;
begin
  SP := 1;
  PP := 1;
  StarP := 0;
  MatchP := 1;

  while SP <= Length(AStr) do
  begin
    if (PP <= Length(APattern)) and
       ((APattern[PP] = '?') or (APattern[PP] = AStr[SP])) then
    begin
      Inc(SP);
      Inc(PP);
    end
    else if (PP <= Length(APattern)) and (APattern[PP] = '*') then
    begin
      StarP := PP;
      MatchP := SP;
      Inc(PP);
    end
    else if StarP > 0 then
    begin
      PP := StarP + 1;
      Inc(MatchP);
      SP := MatchP;
    end
    else
      Exit(False);
  end;

  while (PP <= Length(APattern)) and (APattern[PP] = '*') do
    Inc(PP);

  Result := PP > Length(APattern);
end;

function FormatFileSize(ASize: Int64; IsFolder: Boolean = False): string;
var
  Val: Double;
begin
  if IsFolder then Exit('');
  if ASize <= 0 then Exit('0 KB');

  if ASize < 1024 then
  begin
    Val := ASize / 1024.0;
    Result := Format('%.2f KB', [Val]);
  end
  else if ASize < 100 * 1024 then
  begin
    Val := ASize / 1024.0;
    if Val >= 10.0 then
      Result := Format('%.1f KB', [Val])
    else
      Result := Format('%.2f KB', [Val]);
  end
  else if ASize < 1024 * 1024 * 1024 then
  begin
    Val := ASize / (1024.0 * 1024.0);
    Result := Format('%.2f MB', [Val]);
  end
  else
  begin
    Val := ASize / (1024.0 * 1024.0 * 1024.0);
    Result := Format('%.2f GB', [Val]);
  end;
end;

function IsPdfFile(const APath: string): Boolean;
begin
  Result := SameText(ExtractFileExt(APath), '.pdf');
end;

function IsKnownImageExtension(const APath: string): Boolean;
var
  Ext: string;
begin
  Ext := LowerCase(ExtractFileExt(APath));
  Result := (Ext = '.png') or (Ext = '.jpg') or (Ext = '.jpeg') or (Ext = '.bmp') or
            (Ext = '.ico') or (Ext = '.gif') or (Ext = '.jfif') or (Ext = '.tif') or
            (Ext = '.tiff') or (Ext = '.xpm');
end;

function IsKnownBinaryExtension(const APath: string): Boolean;
var
  Ext: string;
begin
  Ext := LowerCase(ExtractFileExt(APath));
  if Ext = '' then Exit(False);
  Result :=
    // Executables, libraries, object & bytecode files
    (Ext = '.exe') or (Ext = '.dll') or (Ext = '.sys') or (Ext = '.ocx') or
    (Ext = '.cpl') or (Ext = '.scr') or (Ext = '.msi') or (Ext = '.msp') or
    (Ext = '.cab') or (Ext = '.com') or (Ext = '.drv') or (Ext = '.efi') or
    (Ext = '.so') or (Ext = '.dylib') or (Ext = '.a') or (Ext = '.o') or
    (Ext = '.obj') or (Ext = '.lib') or (Ext = '.ppu') or (Ext = '.dcu') or
    (Ext = '.pyc') or (Ext = '.pyo') or (Ext = '.class') or (Ext = '.jar') or
    (Ext = '.war') or (Ext = '.ear') or (Ext = '.dex') or (Ext = '.apk') or
    (Ext = '.ipa') or (Ext = '.wasm') or (Ext = '.res') or (Ext = '.or') or
    (Ext = '.pdb') or (Ext = '.dmp') or (Ext = '.lnk') or (Ext = '.cur') or
    (Ext = '.ani') or (Ext = '.chm') or (Ext = '.hlp') or
    // Archives & disk images
    (Ext = '.zip') or (Ext = '.7z') or (Ext = '.rar') or (Ext = '.tar') or
    (Ext = '.gz') or (Ext = '.tgz') or (Ext = '.bz2') or (Ext = '.xz') or
    (Ext = '.zst') or (Ext = '.lz4') or (Ext = '.lzma') or (Ext = '.iso') or
    (Ext = '.img') or (Ext = '.vhd') or (Ext = '.vhdx') or (Ext = '.vmdk') or
    (Ext = '.dmg') or (Ext = '.deb') or (Ext = '.rpm') or
    // Audio & Video
    (Ext = '.mp3') or (Ext = '.wav') or (Ext = '.flac') or (Ext = '.ogg') or
    (Ext = '.oga') or (Ext = '.opus') or (Ext = '.aac') or (Ext = '.m4a') or
    (Ext = '.wma') or (Ext = '.mid') or (Ext = '.midi') or
    (Ext = '.mp4') or (Ext = '.m4v') or (Ext = '.mkv') or (Ext = '.avi') or
    (Ext = '.mov') or (Ext = '.wmv') or (Ext = '.flv') or (Ext = '.webm') or
    (Ext = '.mpg') or (Ext = '.mpeg') or (Ext = '.3gp') or
    // Documents, databases, fonts, binary images, raw data
    (Ext = '.pdf') or (Ext = '.doc') or (Ext = '.docx') or (Ext = '.xls') or
    (Ext = '.xlsx') or (Ext = '.ppt') or (Ext = '.pptx') or (Ext = '.odt') or
    (Ext = '.ods') or (Ext = '.odp') or (Ext = '.epub') or (Ext = '.mobi') or
    (Ext = '.db') or (Ext = '.sqlite') or (Ext = '.sqlite3') or (Ext = '.mdb') or
    (Ext = '.accdb') or (Ext = '.ldb') or (Ext = '.pak') or (Ext = '.bin') or
    (Ext = '.dat') or (Ext = '.idx') or (Ext = '.pack') or
    (Ext = '.ttf') or (Ext = '.otf') or (Ext = '.woff') or (Ext = '.woff2') or
    (Ext = '.eot') or (Ext = '.fon') or
    (Ext = '.webp') or (Ext = '.heic') or (Ext = '.heif') or (Ext = '.avif') or
    (Ext = '.psd') or (Ext = '.ai') or (Ext = '.eps') or (Ext = '.raw') or
    (Ext = '.cr2') or (Ext = '.nef') or (Ext = '.dng') or (Ext = '.blend') or
    (Ext = '.fbx') or (Ext = '.glb') or (Ext = '.3ds') or (Ext = '.swf');
end;

function IsKnownTextExtension(const APath: string): Boolean;
var
  Ext, BaseName: string;
begin
  if APath = '' then Exit(False);
  Ext := LowerCase(ExtractFileExt(APath));
  BaseName := LowerCase(ExtractFileName(APath));

  // Common extensionless files & dotfiles
  if (BaseName = 'dockerfile') or (BaseName = 'makefile') or (BaseName = 'gnumakefile') or
     (BaseName = 'cmakelists.txt') or (BaseName = 'license') or (BaseName = 'readme') or
     (BaseName = 'authors') or (BaseName = 'changelog') or (BaseName = 'contributing') or
     (BaseName = 'gemfile') or (BaseName = 'procfile') or (BaseName = 'vagrantfile') or
     (BaseName = 'rakefile') or (BaseName = '.gitignore') or (BaseName = '.gitattributes') or
     (BaseName = '.gitmodules') or (BaseName = '.editorconfig') or (BaseName = '.env') or
     (Pos('.env.', BaseName) = 1) or (BaseName = '.bashrc') or (BaseName = '.bash_profile') or
     (BaseName = '.zshrc') or (BaseName = '.profile') or (BaseName = '.npmrc') or
     (BaseName = '.prettierrc') or (BaseName = '.eslintrc') then
    Exit(True);

  if Ext = '' then Exit(False);

  Result :=
    (Ext = '.txt') or (Ext = '.md') or (Ext = '.markdown') or (Ext = '.mdown') or
    (Ext = '.mkd') or (Ext = '.mkdn') or (Ext = '.mdwn') or (Ext = '.mdtxt') or (Ext = '.mdtext') or
    (Ext = '.pas') or (Ext = '.pp') or (Ext = '.p') or (Ext = '.lpr') or (Ext = '.lfm') or
    (Ext = '.lpi') or (Ext = '.lps') or (Ext = '.dfm') or (Ext = '.fmx') or (Ext = '.inc') or
    (Ext = '.dpr') or (Ext = '.dpk') or (Ext = '.lrs') or
    (Ext = '.py') or (Ext = '.pyw') or (Ext = '.pyi') or (Ext = '.pyx') or (Ext = '.pxd') or
    (Ext = '.html') or (Ext = '.htm') or (Ext = '.xhtml') or (Ext = '.shtml') or (Ext = '.asp') or
    (Ext = '.jsp') or (Ext = '.vue') or (Ext = '.svelte') or (Ext = '.twig') or
    (Ext = '.xml') or (Ext = '.svg') or (Ext = '.xaml') or (Ext = '.plist') or (Ext = '.rss') or
    (Ext = '.atom') or (Ext = '.xsd') or (Ext = '.xsl') or (Ext = '.xslt') or (Ext = '.resx') or
    (Ext = '.manifest') or (Ext = '.pom') or (Ext = '.kml') or (Ext = '.gpx') or (Ext = '.config') or
    (Ext = '.nuspec') or (Ext = '.props') or (Ext = '.targets') or (Ext = '.csproj') or
    (Ext = '.vbproj') or (Ext = '.fsproj') or (Ext = '.vcxproj') or (Ext = '.sln') or
    (Ext = '.php') or (Ext = '.php3') or (Ext = '.php4') or (Ext = '.php5') or (Ext = '.php7') or
    (Ext = '.php8') or (Ext = '.phtml') or (Ext = '.phps') or
    (Ext = '.css') or (Ext = '.scss') or (Ext = '.sass') or (Ext = '.less') or (Ext = '.pcss') or
    (Ext = '.js') or (Ext = '.jsx') or (Ext = '.ts') or (Ext = '.tsx') or (Ext = '.mjs') or
    (Ext = '.cjs') or (Ext = '.json') or (Ext = '.json5') or (Ext = '.jsonc') or (Ext = '.map') or
    (Ext = '.webmanifest') or
    (Ext = '.sql') or (Ext = '.ddl') or (Ext = '.dml') or (Ext = '.pgsql') or (Ext = '.plsql') or
    (Ext = '.bat') or (Ext = '.cmd') or (Ext = '.btm') or
    (Ext = '.ps1') or (Ext = '.psm1') or (Ext = '.psd1') or
    (Ext = '.ini') or (Ext = '.cfg') or (Ext = '.conf') or (Ext = '.inf') or (Ext = '.log') or
    (Ext = '.properties') or (Ext = '.desktop') or (Ext = '.service') or (Ext = '.gitconfig') or
    (Ext = '.toml') or (Ext = '.yaml') or (Ext = '.yml') or (Ext = '.url') or (Ext = '.reg') or
    (Ext = '.csv') or (Ext = '.tsv') or (Ext = '.diff') or (Ext = '.patch') or
    (Ext = '.c') or (Ext = '.cpp') or (Ext = '.cc') or (Ext = '.cxx') or (Ext = '.h') or
    (Ext = '.hpp') or (Ext = '.hxx') or (Ext = '.hh') or (Ext = '.cs') or (Ext = '.ino') or
    (Ext = '.java') or (Ext = '.kt') or (Ext = '.kts') or (Ext = '.groovy') or (Ext = '.gradle') or
    (Ext = '.go') or (Ext = '.rs') or (Ext = '.dart') or (Ext = '.zig') or (Ext = '.lua') or
    (Ext = '.rb') or (Ext = '.r') or (Ext = '.swift') or (Ext = '.m') or (Ext = '.mm') or
    (Ext = '.sh') or (Ext = '.bash') or (Ext = '.zsh') or (Ext = '.fish') or (Ext = '.env') or
    (Ext = '.pl') or (Ext = '.pm') or (Ext = '.cgi') or
    (Ext = '.vb') or (Ext = '.vbs') or (Ext = '.bas') or (Ext = '.cls') or (Ext = '.frm') or
    (Ext = '.vba') or (Ext = '.tex') or (Ext = '.ltx') or (Ext = '.sty') or (Ext = '.bib') or
    (Ext = '.po') or (Ext = '.pot') or (Ext = '.rst') or (Ext = '.adoc') or (Ext = '.cmake');
end;

function HasBinaryMagic(ABuf: PByte; ALen: Integer): Boolean;
begin
  Result := False;
  if (ABuf = nil) or (ALen < 2) then Exit;

  // PE/DOS executable (MZ) - check MZ + typical PE/DOS header markers or binary bytes later
  if (ALen >= 4) then
  begin
    // %PDF-
    if (ALen >= 5) and (ABuf[0] = $25) and (ABuf[1] = $50) and (ABuf[2] = $44) and
       (ABuf[3] = $46) and (ABuf[4] = $2D) then Exit(True);
    // ELF (\x7FELF)
    if (ABuf[0] = $7F) and (ABuf[1] = $45) and (ABuf[2] = $4C) and (ABuf[3] = $46) then Exit(True);
    // ZIP / DOCX / XLSX / JAR (PK\x03\x04 or PK\x05\x06)
    if (ABuf[0] = $50) and (ABuf[1] = $4B) and
       (((ABuf[2] = $03) and (ABuf[3] = $04)) or ((ABuf[2] = $05) and (ABuf[3] = $06))) then Exit(True);
    // PNG (\x89PNG)
    if (ABuf[0] = $89) and (ABuf[1] = $50) and (ABuf[2] = $4E) and (ABuf[3] = $47) then Exit(True);
    // GIF (GIF87a / GIF89a)
    if (ABuf[0] = $47) and (ABuf[1] = $49) and (ABuf[2] = $46) and (ABuf[3] = $38) then Exit(True);
    // JPEG (\xFF\xD8\xFF)
    if (ABuf[0] = $FF) and (ABuf[1] = $D8) and (ABuf[2] = $FF) then Exit(True);
    // RAR (Rar!)
    if (ABuf[0] = $52) and (ABuf[1] = $61) and (ABuf[2] = $72) and (ABuf[3] = $21) then Exit(True);
    // 7z (7z\xBC\xAF)
    if (ABuf[0] = $37) and (ABuf[1] = $7A) and (ABuf[2] = $BC) and (ABuf[3] = $AF) then Exit(True);
    // bzip2 (BZh + digit '1'..'9')
    if (ABuf[0] = $42) and (ABuf[1] = $5A) and (ABuf[2] = $68) and
       (ABuf[3] >= Ord('1')) and (ABuf[3] <= Ord('9')) then Exit(True);
    // gzip (\x1F\x8B\x08)
    if (ABuf[0] = $1F) and (ABuf[1] = $8B) and (ABuf[2] = $08) then Exit(True);
    // zstd (\x28\xB5\x2F\xFD)
    if (ABuf[0] = $28) and (ABuf[1] = $B5) and (ABuf[2] = $2F) and (ABuf[3] = $FD) then Exit(True);
    // xz (\xFD7zXZ)
    if (ALen >= 5) and (ABuf[0] = $FD) and (ABuf[1] = $37) and (ABuf[2] = $7A) and
       (ABuf[3] = $58) and (ABuf[4] = $5A) then Exit(True);
    // OLE2 compound document (doc/xls/ppt/msi)
    if (ABuf[0] = $D0) and (ABuf[1] = $CF) and (ABuf[2] = $11) and (ABuf[3] = $E0) then Exit(True);
    // RIFF (WAV/AVI/WEBP), OggS, fLaC, wOFF, wOF2
    if ((ABuf[0] = $52) and (ABuf[1] = $49) and (ABuf[2] = $46) and (ABuf[3] = $46)) or
       ((ABuf[0] = $4F) and (ABuf[1] = $67) and (ABuf[2] = $67) and (ABuf[3] = $53)) or
       ((ABuf[0] = $66) and (ABuf[1] = $4C) and (ABuf[2] = $61) and (ABuf[3] = $43)) or
       ((ABuf[0] = $77) and (ABuf[1] = $4F) and (ABuf[2] = $46) and ((ABuf[3] = $46) or (ABuf[3] = $32))) then
      Exit(True);
    // Mach-O / Java class (CAFEBABE)
    if (ABuf[0] = $CA) and (ABuf[1] = $FE) and (ABuf[2] = $BA) and (ABuf[3] = $BE) then Exit(True);
    // SQLite header ("SQLite format 3")
    if (ALen >= 15) and (ABuf[0] = Ord('S')) and (ABuf[1] = Ord('Q')) and
       (ABuf[2] = Ord('L')) and (ABuf[3] = Ord('i')) and (ABuf[4] = Ord('t')) and
       (ABuf[5] = Ord('e')) and (ABuf[6] = Ord(' ')) and (ABuf[7] = Ord('f')) then
      Exit(True);
    // ID3 audio tag (ID3 + version byte <= 4)
    if (ABuf[0] = $49) and (ABuf[1] = $44) and (ABuf[2] = $33) and (ABuf[3] <= 4) then
      Exit(True);
  end;
end;

function IsValidUtf16Text(ABuf: PByte; ALen: Integer; BigEndian: Boolean): Boolean;
var
  i, CharCount, BadCount: Integer;
  CodeUnit: Word;
begin
  if ALen < 4 then Exit(True);
  CharCount := 0;
  BadCount := 0;
  i := 2; // skip 2-byte BOM
  while i + 1 < ALen do
  begin
    if BigEndian then
      CodeUnit := (Word(ABuf[i]) shl 8) or Word(ABuf[i + 1])
    else
      CodeUnit := Word(ABuf[i]) or (Word(ABuf[i + 1]) shl 8);
    Inc(CharCount);
    // NUL or disallowed C0 control characters
    if (CodeUnit = 0) or
       ((CodeUnit < 32) and (CodeUnit <> 9) and (CodeUnit <> 10) and (CodeUnit <> 12) and (CodeUnit <> 13)) or
       (CodeUnit = $7F) then
      Inc(BadCount);
    Inc(i, 2);
  end;
  Result := (CharCount = 0) or (BadCount = 0);
end;

function IsBufferText(ABuf: PByte; ALen: Integer): Boolean;
var
  i, StartIdx, HighBytes, BadUtf8Bytes, Utf8SeqLen, j: Integer;
  B, NextB: Byte;
begin
  if (ABuf = nil) or (ALen <= 0) then Exit(False);

  // Check UTF-16 BOMs first (UTF-16 text legitimately contains #0 bytes)
  if (ALen >= 2) and (ABuf[0] = $FF) and (ABuf[1] = $FE) then
  begin
    // Distinguish UTF-32 LE BOM (FF FE 00 00) from UTF-16 LE
    if (ALen >= 4) and (ABuf[2] = 0) and (ABuf[3] = 0) then
      Exit(False);
    Exit(IsValidUtf16Text(ABuf, ALen, False));
  end;
  if (ALen >= 2) and (ABuf[0] = $FE) and (ABuf[1] = $FF) then
    Exit(IsValidUtf16Text(ABuf, ALen, True));

  // Reject well-known binary container/media/archive magic headers
  if HasBinaryMagic(ABuf, ALen) then
    Exit(False);

  StartIdx := 0;
  // Skip UTF-8 BOM if present
  if (ALen >= 3) and (ABuf[0] = $EF) and (ABuf[1] = $BB) and (ABuf[2] = $BF) then
    StartIdx := 3;

  HighBytes := 0;
  BadUtf8Bytes := 0;
  i := StartIdx;
  while i < ALen do
  begin
    B := ABuf[i];

    // NUL byte or disallowed ASCII control characters -> binary
    // Allow TAB ($09), LF ($0A), FF ($0C), CR ($0D), and ESC ($1B) is disallowed as binary indicator
    if (B = 0) or
       ((B < 32) and (B <> 9) and (B <> 10) and (B <> 12) and (B <> 13)) or
       (B = $7F) then
      Exit(False);

    if B >= $80 then
    begin
      // Validate UTF-8 multi-byte sequence
      if (B and $E0) = $C0 then Utf8SeqLen := 2
      else if (B and $F0) = $E0 then Utf8SeqLen := 3
      else if (B and $F8) = $F0 then Utf8SeqLen := 4
      else Utf8SeqLen := 0;

      if (Utf8SeqLen >= 2) and (i + Utf8SeqLen <= ALen) then
      begin
        // Check continuation bytes 10xxxxxx
        for j := 1 to Utf8SeqLen - 1 do
        begin
          NextB := ABuf[i + j];
          if (NextB and $C0) <> $80 then
          begin
            Utf8SeqLen := 0;
            Break;
          end;
        end;
        // Reject overlong 2-byte sequences ($C0, $C1) and out-of-range (> $F4)
        if (Utf8SeqLen = 2) and (B < $C2) then Utf8SeqLen := 0;
        if (Utf8SeqLen = 4) and (B > $F4) then Utf8SeqLen := 0;
      end
      else if (Utf8SeqLen >= 2) and (i + Utf8SeqLen > ALen) then
      begin
        // Truncated valid lead byte right at the end of the probe buffer: allow
        Inc(HighBytes, ALen - i);
        Break;
      end;

      if Utf8SeqLen >= 2 then
      begin
        Inc(HighBytes, Utf8SeqLen);
        Inc(i, Utf8SeqLen);
        Continue;
      end
      else
      begin
        Inc(HighBytes);
        Inc(BadUtf8Bytes);
      end;
    end;

    Inc(i);
  end;

  // High-entropy binary data without NUL/control bytes still produces many invalid UTF-8 bytes
  // (whereas valid UTF-8 has BadUtf8Bytes = 0, and Western ANSI/CP1252 text has occasional accented chars)
  if (BadUtf8Bytes > 0) and (BadUtf8Bytes * 10 > ALen) then
    Exit(False);
  // Also reject short buffers that are mostly invalid UTF-8
  if (BadUtf8Bytes >= 4) and (BadUtf8Bytes * 4 > ALen) then
    Exit(False);

  Result := True;
end;

function IsFileLikelyText(const APath: string; AMaxProbeBytes: Integer): Boolean;
var
  FS: TFileStream;
  Buf: array of Byte;
  BytesRead: Integer;
  KnownText: Boolean;
begin
  if (APath = '') or DirectoryExists(APath) or (not FileExists(APath)) then
    Exit(False);

  // 1. Fast reject known binary, image, and PDF extensions with zero disk I/O
  if IsKnownBinaryExtension(APath) or IsKnownImageExtension(APath) or IsPdfFile(APath) then
    Exit(False);

  KnownText := IsKnownTextExtension(APath);
  if AMaxProbeBytes < 256 then
    AMaxProbeBytes := 256;

  // 2. Probe initial bytes on disk (catches misnamed binaries and extensionless blobs)
  try
    FS := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
    try
      if FS.Size = 0 then
        Exit(KnownText);

      // Refuse absurdly large unknown files (> 50 MB)
      if (not KnownText) and (FS.Size > 50 * 1024 * 1024) then
        Exit(False);

      if FS.Size < AMaxProbeBytes then
        SetLength(Buf, Integer(FS.Size))
      else
        SetLength(Buf, AMaxProbeBytes);

      BytesRead := FS.Read(Buf[0], Length(Buf));
      if BytesRead <= 0 then
        Exit(KnownText);

      Result := IsBufferText(@Buf[0], BytesRead);
    finally
      FS.Free;
    end;
  except
    Result := False;
  end;
end;

function IsPreviewableFilePath(const APath: string): Boolean;
begin
  if (APath = '') or DirectoryExists(APath) or (not FileExists(APath)) then
    Exit(False);
  Result := IsKnownImageExtension(APath) or IsPdfFile(APath) or IsFileLikelyText(APath);
end;

function CleanAITells(const AText: string): string;
begin
  Result := AText;
  if Result = '' then Exit;

  // Em-dash (U+2014), En-dash (U+2013), and Horizontal bar (U+2015) to hyphens (-)
  Result := StringReplace(Result, #$E2#$80#$94, '-', [rfReplaceAll]);
  Result := StringReplace(Result, #$E2#$80#$93, '-', [rfReplaceAll]);
  Result := StringReplace(Result, #$E2#$80#$95, '-', [rfReplaceAll]);

  // Curly double quotes (U+201C, U+201D) and low double quote (U+201E) to straight quotes (")
  Result := StringReplace(Result, #$E2#$80#$9C, '"', [rfReplaceAll]);
  Result := StringReplace(Result, #$E2#$80#$9D, '"', [rfReplaceAll]);
  Result := StringReplace(Result, #$E2#$80#$9E, '"', [rfReplaceAll]);

  // Curly single quotes / apostrophes (U+2018, U+2019), low quote (U+201A),
  // high reversed-9 quote (U+201B), modifier letter apostrophe (U+02BC) to straight apostrophe (')
  Result := StringReplace(Result, #$E2#$80#$98, '''', [rfReplaceAll]);
  Result := StringReplace(Result, #$E2#$80#$99, '''', [rfReplaceAll]);
  Result := StringReplace(Result, #$E2#$80#$9A, '''', [rfReplaceAll]);
  Result := StringReplace(Result, #$E2#$80#$9B, '''', [rfReplaceAll]);
  Result := StringReplace(Result, #$CA#$BC, '''', [rfReplaceAll]);
end;

function SuggestFileName(ALines: TStrings): string;
var
  i, LineIdx: Integer;
  Candidate, RawLine, CleanChars: string;
  C: Char;
const
  IllegalChars: set of Char = ['\', '/', ':', '*', '?', '"', '<', '>', '|'];
begin
  Candidate := '';
  RawLine := '';

  // Scan for the first non-empty line
  if ALines <> nil then
    for LineIdx := 0 to ALines.Count - 1 do
      if Trim(ALines[LineIdx]) <> '' then
      begin
        RawLine := ALines[LineIdx];
        Break;
      end;

  if RawLine <> '' then
  begin
    CleanChars := '';
    for i := 1 to Length(RawLine) do
    begin
      C := RawLine[i];
      if (not (C in IllegalChars)) and (Ord(C) >= 32) then
      begin
        // Skip leading space or period
        if (CleanChars = '') and (C in [' ', '.']) then
          Continue;
        CleanChars := CleanChars + C;
      end;
    end;

    // Take up to 8 characters
    Candidate := Trim(Copy(CleanChars, 1, 8));

    // Remove any trailing periods or spaces
    while (Length(Candidate) > 0) and (Candidate[Length(Candidate)] in ['.', ' ']) do
      Delete(Candidate, Length(Candidate), 1);
  end;

  if Candidate = '' then
    Result := 'Untitled.txt'
  else
    Result := Candidate + '.txt';
end;

function StripListMarker(const S: string): string;
var
  i, len: Integer;
  LowerS: string;
begin
  Result := Trim(S);
  if Result = '' then Exit;

  // Check for HTML <li>...</li>
  LowerS := LowerCase(Result);
  if (Copy(LowerS, 1, 4) = '<li>') and (Copy(LowerS, Length(LowerS) - 4, 5) = '</li>') then
    Result := Trim(Copy(Result, 5, Length(Result) - 9));

  // Check for leading markdown / text bullets: '-', '*', '+', followed by space
  if (Length(Result) >= 2) and (Result[1] in ['-', '*', '+']) and (Result[2] = ' ') then
  begin
    Delete(Result, 1, 2);
    Result := Trim(Result);
    Exit;
  end;

  // UTF-8 Bullet U+2022 is 3 bytes: #$E2#$80#$A2
  if (Length(Result) >= 3) and (Copy(Result, 1, 3) = #$E2#$80#$A2) then
  begin
    Delete(Result, 1, 3);
    Result := Trim(Result);
    Exit;
  end;

  // Check for leading number like '1. ', '1) ', '12. '
  len := Length(Result);
  i := 1;
  while (i <= len) and (Result[i] in ['0'..'9']) do
    Inc(i);
  if (i > 1) and (i <= len) and (Result[i] in ['.', ')', '-']) then
  begin
    Inc(i);
    while (i <= len) and (Result[i] = ' ') do
      Inc(i);
    Result := Copy(Result, i, len - i + 1);
  end;
end;

// Shared list builder. ANumbered selects 1./2./3. (or <ol>) versus bullets (or <ul>).
function FormatAsList(const AText: string; AIsHTML, ANumbered: Boolean): string;
var
  Lines, OutLines: TStringList;
  i, ItemNum: Integer;
  CurLine, LowLine, ListTag: string;
  HasTrailingNL: Boolean;
begin
  if AText = '' then Exit('');

  HasTrailingNL := AText[Length(AText)] in [#10, #13];
  Lines := TStringList.Create;
  OutLines := TStringList.Create;
  try
    Lines.Text := AText;
    ItemNum := 1;

    if AIsHTML then
    begin
      if ANumbered then ListTag := 'ol' else ListTag := 'ul';
      OutLines.Add('<' + ListTag + '>');
      for i := 0 to Lines.Count - 1 do
      begin
        CurLine := Lines[i];
        if Trim(CurLine) = '' then
          Continue;
        LowLine := LowerCase(Trim(CurLine));
        if (LowLine = '<ol>') or (LowLine = '</ol>') or
           (LowLine = '<ul>') or (LowLine = '</ul>') then
          Continue;
        OutLines.Add('  <li>' + StripListMarker(CurLine) + '</li>');
      end;
      OutLines.Add('</' + ListTag + '>');
    end
    else
    begin
      for i := 0 to Lines.Count - 1 do
      begin
        CurLine := Lines[i];
        if Trim(CurLine) = '' then
          OutLines.Add(CurLine)
        else if ANumbered then
        begin
          OutLines.Add(IntToStr(ItemNum) + '. ' + StripListMarker(CurLine));
          Inc(ItemNum);
        end
        else
          OutLines.Add(#$E2#$80#$A2' ' + StripListMarker(CurLine));
      end;
    end;

    Result := OutLines.Text;
    if (not HasTrailingNL) and (Length(Result) >= Length(LineEnding)) and
       (Copy(Result, Length(Result) - Length(LineEnding) + 1, Length(LineEnding)) = LineEnding) then
      SetLength(Result, Length(Result) - Length(LineEnding));
  finally
    Lines.Free;
    OutLines.Free;
  end;
end;

function FormatAsNumberedList(const AText: string; AIsHTML: Boolean): string;
begin
  Result := FormatAsList(AText, AIsHTML, True);
end;

function FormatAsBulletList(const AText: string; AIsHTML: Boolean): string;
begin
  Result := FormatAsList(AText, AIsHTML, False);
end;

function CompareExplorerEntries(const A, B: TExplorerEntry; AColumn: Integer; AAscending: Boolean): Integer;
begin
  // Folders always grouped first
  if A.IsFolder and (not B.IsFolder) then Exit(-1);
  if (not A.IsFolder) and B.IsFolder then Exit(1);

  case AColumn of
    EXP_COL_SIZE:
      if A.Size < B.Size then Result := -1
      else if A.Size > B.Size then Result := 1
      else Result := 0;
    EXP_COL_TYPE:
      Result := CompareText(ExtractFileExt(A.Name), ExtractFileExt(B.Name));
    EXP_COL_DATE:
      // Compare unsigned: DOS timestamps from 2044 on set the sign bit
      if LongWord(A.Time) < LongWord(B.Time) then Result := -1
      else if LongWord(A.Time) > LongWord(B.Time) then Result := 1
      else Result := 0;
    else
      Result := CompareText(A.Name, B.Name);
  end;

  if not AAscending then
    Result := -Result;

  if Result = 0 then
    Result := CompareText(A.Name, B.Name);
end;

function CycleTabIndex(ACurrent, ADelta: Integer; const AVisible: array of Boolean): Integer;
var
  Count, Steps, Idx: Integer;
begin
  Result := ACurrent;
  Count := Length(AVisible);
  if (Count = 0) or (ADelta = 0) then Exit;

  Idx := ACurrent;
  if (Idx < 0) or (Idx >= Count) then Idx := 0;
  for Steps := 1 to Count do
  begin
    Idx := ((Idx + ADelta) mod Count + Count) mod Count;
    if AVisible[Idx] then Exit(Idx);
  end;
end;

procedure AddRecentFile(AList: TStrings; const AFileName: string; AMax: Integer);
var
  i: Integer;
begin
  if (AList = nil) or (Trim(AFileName) = '') then Exit;
  for i := AList.Count - 1 downto 0 do
    if SameText(AList[i], AFileName) then
      AList.Delete(i);
  AList.Insert(0, AFileName);
  while AList.Count > AMax do
    AList.Delete(AList.Count - 1);
end;

function ShortenPath(const APath: string; AMaxLen: Integer): string;
var
  RootLen, P: Integer;
  Root, Tail: string;
begin
  Result := APath;
  if Length(APath) <= AMaxLen then Exit;

  // Root: "C:\" or, for UNC paths, "\\server\share\"
  RootLen := Pos(PathDelim, APath);
  if Copy(APath, 1, 2) = PathDelim + PathDelim then
  begin
    P := PosEx(PathDelim, APath, 3);             // end of server
    if P > 0 then
      P := PosEx(PathDelim, APath, P + 1);       // end of share
    if P > 0 then
      RootLen := P;
  end;
  if RootLen = 0 then
    Exit('...' + Copy(APath, Length(APath) - AMaxLen + 4, MaxInt));
  Root := Copy(APath, 1, RootLen);

  // Keep whole trailing segments while they fit after "<root>...\"
  Tail := Copy(APath, RootLen + 1, MaxInt);
  while (Length(Root) + 4 + Length(Tail) > AMaxLen) and (Pos(PathDelim, Tail) > 0) do
    Tail := Copy(Tail, Pos(PathDelim, Tail) + 1, MaxInt);
  Result := Root + '...' + PathDelim + Tail;
  // A single last segment that is still too long is cut from the left
  if Length(Result) > AMaxLen then
    Result := Root + '...' + Copy(Tail, Length(Tail) - (AMaxLen - Length(Root) - 3) + 1, MaxInt);
end;

procedure ClampWindowBounds(var ALeft, ATop, AWidth, AHeight: Integer;
  AWorkLeft, AWorkTop, AWorkRight, AWorkBottom: Integer;
  AMinWidth: Integer; AMinHeight: Integer);
var
  WorkW, WorkH: Integer;
begin
  WorkW := AWorkRight - AWorkLeft;
  WorkH := AWorkBottom - AWorkTop;
  if (WorkW <= 0) or (WorkH <= 0) then Exit;

  if AWidth < AMinWidth then AWidth := AMinWidth;
  if AHeight < AMinHeight then AHeight := AMinHeight;
  if AWidth > WorkW then AWidth := WorkW;
  if AHeight > WorkH then AHeight := WorkH;

  if ALeft < AWorkLeft then ALeft := AWorkLeft;
  if ATop < AWorkTop then ATop := AWorkTop;
  if ALeft + AWidth > AWorkRight then
    ALeft := AWorkRight - AWidth;
  if ATop + AHeight > AWorkBottom then
    ATop := AWorkBottom - AHeight;
  if ALeft < AWorkLeft then ALeft := AWorkLeft;
  if ATop < AWorkTop then ATop := AWorkTop;
end;

end.
