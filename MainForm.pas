unit MainForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, ShellCtrls, Menus, IniFiles, Registry, Clipbrd,
  SynEdit, SynEditTypes, SynEditWrappedView, SynEditHighlighter,
  SynHighlighterPas, SynHighlighterPython, SynHighlighterXML, SynHighlighterHTML,
  SynHighlighterCSS, SynHighlighterJScript, SynHighlighterPHP, SynHighlighterCpp,
  SynHighlighterJava, SynHighlighterSQL, SynHighlighterBat, SynHighlighterIni,
  SynHighlighterDiff, SynHighlighterUnixShellScript, SynHighlighterPerl, SynHighlighterVB,
  SynHighlighterTeX, SynHighlighterLFM, SynHighlighterPo,
  SynGutter, SynGutterBase, SynGutterLineNumber, SynGutterCodeFolding,
  LConvEncoding, LazUTF8, LCLType,
  ImgList, LCLIntf, SynHighlighterMarkdown, LMessages, AceCore;

const
  ACE_IPC_MAGIC = $41434531; // 'ACE1'
  ACE_WINDOW_PROP = 'AceUtils_MainWindow';

type
  PResultInfo = ^TResultInfo;
  TResultInfo = record
    Size: Int64;
    Date: TDateTime;
    IsFolder: Boolean;
  end;

  TMemoryTransferMode = (mtmInsertOrCaret, mtmAppend, mtmNewDocument);

  TMemoryFragment = record
    ID: Integer;
    Content: string;
    Timestamp: TDateTime;
    CharCount: Integer;
    LineCount: Integer;
    Preview: string;
  end;

  { TfrmMain }

  TfrmMain = class(TForm)
    // Top Bar
    pnlHeader: TPanel;
    lblAppTitle: TLabel;
    cbRunInTray: TCheckBox;
    btnRegisterAssoc: TButton;
    btnToggleDarkMode: TButton;
    btnTabStyle: TButton;

    // Page Control
    PageControl1: TPageControl;
    tabSearch: TTabSheet;
    tabNotepad: TTabSheet;

    // Tab 1: Search Controls
    pnlSearchTop: TPanel;
    lblPattern: TLabel;
    edtPattern: TEdit;
    lblSearchIn: TLabel;
    edtSearchPath: TEdit;
    btnBrowse: TButton;
    lblContent: TLabel;
    edtContent: TEdit;
    btnSearch: TButton;
    btnStop: TButton;
    btnClear: TButton;
    btnOpenInNotepad: TButton;
    cbSubfolders: TCheckBox;
    cbCaseSensitive: TCheckBox;
    cbIncludeFolders: TCheckBox;
    cbEnablePreview: TCheckBox;

    pnlSearchProgress: TPanel;
    lblActivity: TLabel;
    ProgressBar1: TProgressBar;

    pnlSearchBody: TPanel;
    pnlLeft: TPanel;
    pnlLeftHeader: TPanel;
    lblFolders: TLabel;
    btnDriveC: TButton;
    btnUserHome: TButton;
    btnDesktop: TButton;
    ShellTreeView1: TShellTreeView;
    splMain: TSplitter;

    pnlRight: TPanel;
    lvResults: TListView;

    // Tab 2: Notepad Controls
    pnlNotepadToolbar: TPanel;
    btnNewFile: TButton;
    btnOpenFile: TButton;
    btnSaveFile: TButton;
    btnSaveAs: TButton;
    btnUndo: TButton;
    btnRedo: TButton;
    btnFindDialog: TButton;
    cbWordWrap: TCheckBox;
    lblSyntax: TLabel;
    cmbSyntax: TComboBox;
    btnFontColor: TButton;
    lblCurrentFile: TLabel;

    pnlFindReplace: TPanel;
    lblFindText: TLabel;
    edtFindText: TEdit;
    btnFindNext: TButton;
    lblReplaceText: TLabel;
    edtReplaceText: TEdit;
    btnReplaceNext: TButton;
    btnReplaceAll: TButton;
    cbMatchCase: TCheckBox;
    cbWholeWord: TCheckBox;
    btnCloseFind: TButton;

    pnlEditorHeader: TPanel;
    cbReplaceAITells: TCheckBox;
    cbFormatHTML: TCheckBox;
    btnFormatNumbered: TButton;
    btnFormatBullet: TButton;
    btnCloseFile: TButton;

    SynEdit1: TSynEdit;

    pnlNotepadStatus: TPanel;
    lblNotepadStatus: TLabel;

    // Global Status Bar
    StatusBar1: TStatusBar;

    // Dialogs & Menus
    OpenDialog1: TOpenDialog;
    SaveDialog1: TSaveDialog;
    SelectDirectoryDialog1: TSelectDirectoryDialog;
    ColorDialog1: TColorDialog;
    pmResults: TPopupMenu;
    miOpenInNotepad: TMenuItem;
    miRevealInExplorer: TMenuItem;
    miOpenFile: TMenuItem;
    miSepResults1: TMenuItem;
    miCopyFileName: TMenuItem;
    miCopyFilePath: TMenuItem;
    miCopyFullPath: TMenuItem;

    TrayIcon1: TTrayIcon;
    pmTray: TPopupMenu;
    miTrayOpen: TMenuItem;
    miTrayNotepad: TMenuItem;
    miTraySep: TMenuItem;
    miTrayExit: TMenuItem;
    popTabOptions: TPopupMenu;
    miTabStyleTabs: TMenuItem;
    miTabStyleFlat: TMenuItem;
    miTabStyleButtons: TMenuItem;
    miTabSep1: TMenuItem;
    miTabHighlightDot: TMenuItem;
    miTabTallHeight: TMenuItem;

    popNotepad: TPopupMenu;
    miNotepadSave: TMenuItem;
    miNotepadSaveAs: TMenuItem;
    miNotepadClose: TMenuItem;
    miSepNotepad0: TMenuItem;
    miCut: TMenuItem;
    miCopy: TMenuItem;
    miPaste: TMenuItem;
    miDelete: TMenuItem;
    miSepNotepad1: TMenuItem;
    miSelectAll: TMenuItem;
    miSepNotepad2: TMenuItem;
    miUndo: TMenuItem;
    miRedo: TMenuItem;
    miSepNotepad3: TMenuItem;
    miFormatMenu: TMenuItem;
    miFormatNumbered: TMenuItem;
    miFormatBullet: TMenuItem;
    miSepFormat1: TMenuItem;
    miFormatHTML: TMenuItem;

    // Tab 3: Memory & Notes Controls
    tabMemory: TTabSheet;
    pnlMemoryTop: TPanel;
    lblMemoryManager: TLabel;
    cmbMemoryLimit: TComboBox;
    lblMemoryBadge: TLabel;
    btnMemoryTransferNotepad: TButton;
    btnMemoryCopy: TButton;
    btnMemorySendToNotes: TButton;
    btnMemoryDelete: TButton;
    btnClearMemory: TButton;

    pnlMemoryClient: TPanel;
    pnlMemoryLeft: TPanel;
    pnlMemListHeader: TPanel;
    lblMemListTitle: TLabel;
    lblMemCount: TLabel;
    lvMemory: TListView;
    splMemPreview: TSplitter;
    pnlMemPreview: TPanel;
    pnlMemPreviewHeader: TPanel;
    lblMemPreviewTitle: TLabel;
    lblMemPreviewInfo: TLabel;
    mmoMemPreview: TMemo;

    splMemoryNotes: TSplitter;
    pnlMemoryRight: TPanel;
    pnlNotesHeader: TPanel;
    lblNotesTitle: TLabel;
    btnNotesTransferNotepad: TButton;
    btnNotesCopy: TButton;
    btnNotesClear: TButton;
    pnlNotesInfo: TPanel;
    lblNotesStatus: TLabel;
    lblNotesStats: TLabel;
    mmoQuickNotes: TMemo;

    popMemory: TPopupMenu;
    miMemTransferNotepad: TMenuItem;
    miMemTransferNotepadAppend: TMenuItem;
    miMemTransferNotepadNew: TMenuItem;
    miMemSep1: TMenuItem;
    miMemCopyToClip: TMenuItem;
    miMemSendToNotes: TMenuItem;
    miMemSep2: TMenuItem;
    miMemDelete: TMenuItem;
    miMemClearAll: TMenuItem;

    tmrClipboard: TTimer;

    // Context Menu Tab Components
    tabContextMenu: TTabSheet;
    pnlContextMenuToolbar: TPanel;
    btnRefreshContextMenu: TButton;
    btnDeleteContextVerb: TButton;
    btnCleanStaleVerbs: TButton;
    btnTakeoverAssoc: TButton;
    lblContextMenuStatus: TLabel;
    pnlContextMenuBottom: TPanel;
    lblEditVerbLabel: TLabel;
    edtEditVerbLabel: TEdit;
    lblEditVerbCmd: TLabel;
    edtEditVerbCmd: TEdit;
    btnBrowseRemapExe: TButton;
    btnApplyRemap: TButton;
    lblRemapHelp: TLabel;
    lvContextMenu: TListView;
    ImageList1: TImageList;

    // The Real Explorer Components
    tabExplorer: TTabSheet;
    pnlExplorerTop: TPanel;
    pnlExplorerNav: TPanel;
    btnExpBack: TButton;
    btnExpForward: TButton;
    btnExpUp: TButton;
    btnExpRefresh: TButton;
    btnExpDefault: TButton;
    edtExpPath: TEdit;
    btnExpGo: TButton;
    btnExpSetDefault: TButton;
    btnExpPreview: TButton;
    btnExpNewFolder: TButton;
    pnlExpQuickBar: TPanel;
    lblExpQuick: TLabel;
    btnJumpDesktop: TButton;
    btnJumpDownloads: TButton;
    btnJumpDocuments: TButton;
    btnJumpPictures: TButton;
    btnJumpDriveC: TButton;
    btnJumpUserHome: TButton;
    cbExpPreviewAlways: TCheckBox;
    pnlExpBody: TPanel;
    pnlExpLeft: TPanel;
    ShellTreeViewExplorer: TShellTreeView;
    splExplorer: TSplitter;
    pnlExpRight: TPanel;
    ShellListViewExplorer: TShellListView;
    popExplorer: TPopupMenu;
    miExpOpen: TMenuItem;
    miExpOpenAssociated: TMenuItem;
    miExpNotepad: TMenuItem;
    miExpPreview: TMenuItem;
    miExpReveal: TMenuItem;
    miExpSep1: TMenuItem;
    miExpCopyPath: TMenuItem;
    miExpCopyName: TMenuItem;
    miExpSep2: TMenuItem;
    miExpNewFolder: TMenuItem;
    miExpRename: TMenuItem;
    miExpDelete: TMenuItem;

    // About Tab Components
    tabAbout: TTabSheet;
    pnlAboutHeader: TPanel;
    lblAboutTitle: TLabel;
    lblAboutSubtitle: TLabel;
    lblAboutAuthor: TLabel;
    pnlAboutLinks: TPanel;
    pnlLinkWeb: TPanel;
    pnlImgContainerWeb: TPanel;
    imgLinkWeb: TImage;
    lblLinkWebTitle: TLabel;
    lblLinkWebUrl: TLabel;
    pnlLinkFavAmp: TPanel;
    pnlImgContainerFavAmp: TPanel;
    imgLinkFavAmp: TImage;
    lblLinkFavAmpTitle: TLabel;
    lblLinkFavAmpUrl: TLabel;
    pnlLinkRankGalactic: TPanel;
    pnlImgContainerRankGalactic: TPanel;
    imgLinkRankGalactic: TImage;
    lblLinkRankGalacticTitle: TLabel;
    lblLinkRankGalacticUrl: TLabel;
    pnlLinkX: TPanel;
    pnlImgContainerX: TPanel;
    imgLinkX: TImage;
    lblLinkXTitle: TLabel;
    lblLinkXUrl: TLabel;
    pnlLinkGithub: TPanel;
    pnlImgContainerGithub: TPanel;
    imgLinkGithub: TImage;
    lblLinkGithubTitle: TLabel;
    lblLinkGithubUrl: TLabel;
    pcAboutInfo: TPageControl;
    tabAboutFeatures: TTabSheet;
    mmoAboutFeatures: TMemo;
    tabAboutBuildLog: TTabSheet;
    mmoAboutBuildLog: TMemo;
    tabAboutLicense: TTabSheet;
    mmoAboutLicense: TMemo;
    tmrStatus: TTimer;

    // Main Menu
    MainMenu1: TMainMenu;
    miFile: TMenuItem;
    miFileNew: TMenuItem;
    miFileOpen: TMenuItem;
    miFileRecent: TMenuItem;
    miFileSave: TMenuItem;
    miFileSaveAs: TMenuItem;
    miFileClose: TMenuItem;
    miFileExit: TMenuItem;
    miEdit: TMenuItem;
    miEditUndo: TMenuItem;
    miEditRedo: TMenuItem;
    miEditCut: TMenuItem;
    miEditCopy: TMenuItem;
    miEditPaste: TMenuItem;
    miEditSelectAll: TMenuItem;
    miEditFind: TMenuItem;
    miEditFindNext: TMenuItem;
    miEditFindPrev: TMenuItem;
    miEditReplace: TMenuItem;
    miEditGoToLine: TMenuItem;
    miEditWordWrap: TMenuItem;
    miEditReplaceAITells: TMenuItem;
    miEditFormat: TMenuItem;
    miEditFormatNumbered: TMenuItem;
    miEditFormatBullet: TMenuItem;
    miEditFormatHTML: TMenuItem;
    miEditFontColor: TMenuItem;
    miView: TMenuItem;
    miViewExplorer: TMenuItem;
    miViewSearch: TMenuItem;
    miViewNotepad: TMenuItem;
    miViewMemory: TMenuItem;
    miViewContextMenu: TMenuItem;
    miViewAbout: TMenuItem;
    miViewNextTab: TMenuItem;
    miViewPrevTab: TMenuItem;
    miViewPreview: TMenuItem;
    miViewDarkMode: TMenuItem;
    miViewTabStyle: TMenuItem;
    miViewTabClassic: TMenuItem;
    miViewTabFlat: TMenuItem;
    miViewTabButtons: TMenuItem;
    miViewTabDot: TMenuItem;
    miViewTabTall: TMenuItem;
    miGo: TMenuItem;
    miGoBack: TMenuItem;
    miGoForward: TMenuItem;
    miGoUp: TMenuItem;
    miGoRefresh: TMenuItem;
    miGoAddress: TMenuItem;
    miGoDefault: TMenuItem;
    miGoDesktop: TMenuItem;
    miGoDownloads: TMenuItem;
    miGoDocuments: TMenuItem;
    miGoPictures: TMenuItem;
    miGoDriveC: TMenuItem;
    miGoUserHome: TMenuItem;
    miGoSortBy: TMenuItem;
    miSortName: TMenuItem;
    miSortType: TMenuItem;
    miSortSize: TMenuItem;
    miSortDate: TMenuItem;
    miSortAscending: TMenuItem;
    miSortDescending: TMenuItem;
    miGoNewFolder: TMenuItem;
    miGoSetDefault: TMenuItem;
    miTools: TMenuItem;
    miToolsFindFiles: TMenuItem;
    miToolsStopSearch: TMenuItem;
    miToolsAssociate: TMenuItem;
    miToolsTakeover: TMenuItem;
    miToolsRescan: TMenuItem;
    miToolsRunInTray: TMenuItem;
    miHelp: TMenuItem;
    miHelpShortcuts: TMenuItem;
    miHelpAbout: TMenuItem;
    miMainSep1: TMenuItem;
    miMainSep2: TMenuItem;
    miMainSep3: TMenuItem;
    miMainSep4: TMenuItem;
    miMainSep5: TMenuItem;
    miMainSep6: TMenuItem;
    miMainSep7: TMenuItem;
    miMainSep8: TMenuItem;
    miMainSep9: TMenuItem;
    miMainSep10: TMenuItem;
    miMainSep11: TMenuItem;
    miMainSep12: TMenuItem;
    miMainSep13: TMenuItem;
    miMainSep14: TMenuItem;

    // Form Events
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormResize(Sender: TObject);
    procedure tmrStatusTimer(Sender: TObject);
    procedure StatusBar1DrawPanel(StatusBar: TStatusBar; Panel: TStatusPanel; const Rect: TRect);

    // About Tab Events
    procedure pnlLinkWebClick(Sender: TObject);
    procedure pnlLinkFavAmpClick(Sender: TObject);
    procedure pnlLinkRankGalacticClick(Sender: TObject);
    procedure pnlLinkXClick(Sender: TObject);
    procedure pnlLinkGithubClick(Sender: TObject);

    // The Real Explorer Events
    procedure btnExpBackClick(Sender: TObject);
    procedure btnExpForwardClick(Sender: TObject);
    procedure btnExpUpClick(Sender: TObject);
    procedure btnExpRefreshClick(Sender: TObject);
    procedure btnExpDefaultClick(Sender: TObject);
    procedure edtExpPathKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnExpGoClick(Sender: TObject);
    procedure btnExpSetDefaultClick(Sender: TObject);
    procedure btnExpPreviewClick(Sender: TObject);
    procedure cbExpPreviewAlwaysChange(Sender: TObject);
    procedure miExpPreviewClick(Sender: TObject);
    procedure btnExpNewFolderClick(Sender: TObject);
    procedure btnJumpDesktopClick(Sender: TObject);
    procedure btnJumpDownloadsClick(Sender: TObject);
    procedure btnJumpDocumentsClick(Sender: TObject);
    procedure btnJumpPicturesClick(Sender: TObject);
    procedure btnJumpDriveCClick(Sender: TObject);
    procedure btnJumpUserHomeClick(Sender: TObject);
    procedure ShellTreeViewExplorerSelectionChanged(Sender: TObject);
    procedure ShellListViewExplorerDblClick(Sender: TObject);
    procedure ShellListViewExplorerSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure ShellListViewExplorerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure popExplorerPopup(Sender: TObject);
    procedure miExpOpenClick(Sender: TObject);
    procedure miExpOpenAssociatedClick(Sender: TObject);
    procedure miExpNotepadClick(Sender: TObject);
    procedure miExpRevealClick(Sender: TObject);
    procedure miExpCopyPathClick(Sender: TObject);
    procedure miExpCopyNameClick(Sender: TObject);
    procedure miExpRenameClick(Sender: TObject);
    procedure miExpDeleteClick(Sender: TObject);
    procedure ShellListViewExplorerColumnClick(Sender: TObject; Column: TListColumn);
    procedure ShellListViewExplorerCompare(Sender: TObject; Item1, Item2: TListItem; Data: Integer; var Compare: Integer);
    procedure ShellListViewExplorerFileAdded(Sender: TObject; Item: TListItem);

    // Header & Tray Events
    procedure btnToggleDarkModeClick(Sender: TObject);
    procedure btnRegisterAssocClick(Sender: TObject);
    procedure btnTabStyleClick(Sender: TObject);
    procedure miTabStyleClick(Sender: TObject);
    procedure miTabHighlightDotClick(Sender: TObject);
    procedure miTabTallHeightClick(Sender: TObject);
    procedure popTabOptionsPopup(Sender: TObject);
    procedure cbRunInTrayChange(Sender: TObject);
    procedure TrayIcon1Click(Sender: TObject);
    procedure miTrayOpenClick(Sender: TObject);
    procedure miTrayNotepadClick(Sender: TObject);
    procedure miTrayExitClick(Sender: TObject);

    // Search Tab Events
    procedure btnBrowseClick(Sender: TObject);
    procedure btnSearchClick(Sender: TObject);
    procedure btnStopClick(Sender: TObject);
    procedure btnClearClick(Sender: TObject);
    procedure btnOpenInNotepadClick(Sender: TObject);
    procedure btnDriveCClick(Sender: TObject);
    procedure btnUserHomeClick(Sender: TObject);
    procedure btnDesktopClick(Sender: TObject);
    procedure ShellTreeView1SelectionChanged(Sender: TObject);
    procedure SearchOptionChanged(Sender: TObject);
    procedure cbEnablePreviewChange(Sender: TObject);
    procedure lvResultsClick(Sender: TObject);
    procedure lvResultsDblClick(Sender: TObject);
    procedure lvResultsSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure lvResultsColumnClick(Sender: TObject; Column: TListColumn);
    procedure lvResultsCompare(Sender: TObject; Item1, Item2: TListItem; Data: Integer; var Compare: Integer);
    procedure lvResultsDeletion(Sender: TObject; Item: TListItem);
    procedure lvResultsContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
    procedure miOpenInNotepadClick(Sender: TObject);
    procedure miRevealInExplorerClick(Sender: TObject);
    procedure miOpenFileClick(Sender: TObject);
    procedure miCopyFileNameClick(Sender: TObject);
    procedure miCopyFilePathClick(Sender: TObject);
    procedure miCopyFullPathClick(Sender: TObject);

    // Context Menu Management Events
    procedure PageControl1Change(Sender: TObject);
    procedure btnRefreshContextMenuClick(Sender: TObject);
    procedure btnDeleteContextVerbClick(Sender: TObject);
    procedure btnCleanStaleVerbsClick(Sender: TObject);
    procedure btnTakeoverAssocClick(Sender: TObject);
    procedure btnBrowseRemapExeClick(Sender: TObject);
    procedure btnApplyRemapClick(Sender: TObject);
    procedure lvContextMenuSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure lvContextMenuCustomDrawItem(Sender: TCustomListView; Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure ListViewCustomDrawItem(Sender: TCustomListView; Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure ListViewCustomDrawSubItem(Sender: TCustomListView; Item: TListItem; SubItem: Integer; State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure ShellTreeViewCustomDrawItem(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure EnsureListViewHeaderSubclassed(ALV: TCustomListView; ASubclassId: UINT_PTR);
    procedure RefreshListViewTheme(ALV: TCustomListView; ASubclassId: UINT_PTR);
    procedure RefreshTreeViewTheme(ATV: TCustomTreeView);
    function IsContextMenuRowStale(AIndex: Integer): Boolean;
    procedure EnsureTabControlSubclassed(APC: TPageControl; ASubclassId: UINT_PTR);
    procedure ApplyTabChildThemes(ATab: TTabSheet; AForce: Boolean = False);
    procedure SplitterDarkPaint(Sender: TObject);
    procedure lvContextMenuColumnClick(Sender: TObject; Column: TListColumn);
    procedure lvContextMenuCompare(Sender: TObject; Item1, Item2: TListItem; Data: Integer; var Compare: Integer);

    // Notepad Tab Events
    procedure btnNewFileClick(Sender: TObject);
    procedure btnOpenFileClick(Sender: TObject);
    procedure btnSaveFileClick(Sender: TObject);
    procedure btnSaveAsClick(Sender: TObject);
    procedure btnUndoClick(Sender: TObject);
    procedure btnRedoClick(Sender: TObject);
    procedure btnFindDialogClick(Sender: TObject);
    procedure cbWordWrapClick(Sender: TObject);
    procedure cbReplaceAITellsClick(Sender: TObject);
    procedure cbFormatHTMLClick(Sender: TObject);
    procedure btnFormatNumberedClick(Sender: TObject);
    procedure btnFormatBulletClick(Sender: TObject);
    procedure miFormatHTMLClick(Sender: TObject);
    procedure SynEdit1Paste(Sender: TObject; var AText: String;
      var AMode: TSynSelectionMode; ALogStartPos: TPoint;
      var AnAction: TSynCopyPasteAction);
    procedure btnFontColorClick(Sender: TObject);
    procedure cmbSyntaxChange(Sender: TObject);
    procedure btnFindNextClick(Sender: TObject);
    procedure btnReplaceNextClick(Sender: TObject);
    procedure btnReplaceAllClick(Sender: TObject);
    procedure btnCloseFindClick(Sender: TObject);
    procedure btnCloseFileClick(Sender: TObject);
    procedure SynEdit1Change(Sender: TObject);
    procedure SynEdit1Enter(Sender: TObject);
    procedure SynEdit1Exit(Sender: TObject);
    procedure SynEdit1StatusChange(Sender: TObject; Changes: TSynStatusChanges);
    procedure miCutClick(Sender: TObject);
    procedure miCopyClick(Sender: TObject);
    procedure miPasteClick(Sender: TObject);
    procedure miDeleteClick(Sender: TObject);
    procedure miSelectAllClick(Sender: TObject);
    procedure miUndoClick(Sender: TObject);
    procedure miRedoClick(Sender: TObject);
    procedure popNotepadPopup(Sender: TObject);

    // Memory & Notes Handlers
    procedure cmbMemoryLimitChange(Sender: TObject);
    procedure btnMemoryTransferNotepadClick(Sender: TObject);
    procedure btnMemoryCopyClick(Sender: TObject);
    procedure btnMemorySendToNotesClick(Sender: TObject);
    procedure btnMemoryDeleteClick(Sender: TObject);
    procedure btnClearMemoryClick(Sender: TObject);
    procedure lvMemorySelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure lvMemoryDblClick(Sender: TObject);
    procedure btnNotesTransferNotepadClick(Sender: TObject);
    procedure btnNotesCopyClick(Sender: TObject);
    procedure btnNotesClearClick(Sender: TObject);
    procedure mmoQuickNotesChange(Sender: TObject);
    procedure miMemTransferNotepadClick(Sender: TObject);
    procedure miMemTransferNotepadAppendClick(Sender: TObject);
    procedure miMemTransferNotepadNewClick(Sender: TObject);
    procedure miMemCopyToClipClick(Sender: TObject);
    procedure miMemSendToNotesClick(Sender: TObject);
    procedure miMemDeleteClick(Sender: TObject);
    procedure miMemClearAllClick(Sender: TObject);
    procedure tmrClipboardTimer(Sender: TObject);

    // Main Menu Handlers
    procedure miFileMenuClick(Sender: TObject);
    procedure miEditMenuClick(Sender: TObject);
    procedure miViewMenuClick(Sender: TObject);
    procedure miGoMenuClick(Sender: TObject);
    procedure miToolsMenuClick(Sender: TObject);
    procedure miRecentFileClick(Sender: TObject);
    procedure miRecentClearClick(Sender: TObject);
    procedure miEditUndoClick(Sender: TObject);
    procedure miEditRedoClick(Sender: TObject);
    procedure miEditCutClick(Sender: TObject);
    procedure miEditCopyClick(Sender: TObject);
    procedure miEditPasteClick(Sender: TObject);
    procedure miEditSelectAllClick(Sender: TObject);
    procedure miEditFindClick(Sender: TObject);
    procedure miEditFindPrevClick(Sender: TObject);
    procedure miEditReplaceClick(Sender: TObject);
    procedure miEditGoToLineClick(Sender: TObject);
    procedure miEditWordWrapClick(Sender: TObject);
    procedure miEditReplaceAITellsClick(Sender: TObject);
    procedure miViewTabClick(Sender: TObject);
    procedure miViewNextTabClick(Sender: TObject);
    procedure miViewPrevTabClick(Sender: TObject);
    procedure miViewPreviewClick(Sender: TObject);
    procedure miGoRefreshClick(Sender: TObject);
    procedure miGoAddressClick(Sender: TObject);
    procedure miGoJumpClick(Sender: TObject);
    procedure miSortByClick(Sender: TObject);
    procedure miSortDirectionClick(Sender: TObject);
    procedure miToolsFindFilesClick(Sender: TObject);
    procedure miToolsRunInTrayClick(Sender: TObject);
    procedure miHelpShortcutsClick(Sender: TObject);
    procedure SearchFieldKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FindBarKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);

  private
    // Search Engine State
    FStopSearch: Boolean;
    FFileCount: Integer;
    FDirCount: Integer;
    FSearching: Boolean;
    FSelectedPath: string;
    FSortColumn: Integer;
    FSortAscending: Boolean;

    // Context Menu State
    FContextSortColumn: Integer;
    FContextSortAscending: Boolean;

    // Notepad State
    FCurrentFileName: string;
    FIsModified: Boolean;
    FWrapPlugin: TLazSynEditLineWrapPlugin;
    FCustomFontColor: TColor;
    FCachedCharCount: Integer;
    FDefaultOpenFilter: string;

    // Dark Mode & Lazy Init State
    FDarkMode: Boolean;
    FStartupThemeApplied: Boolean;
    FContextMenuScanned: Boolean;
    FAboutLoaded: Boolean;
    FExplorerInitialized: Boolean;
    FExpNeedsSort: Boolean;
    FAllowClose: Boolean;
    FCheckBoxLabels: array of TLabel;
    FThemedLVResults: PtrUInt;
    FThemedLVExplorer: PtrUInt;
    FThemedLVMemory: PtrUInt;
    FThemedLVContext: PtrUInt;
    FThemedTVSearch: PtrUInt;
    FThemedTVExplorer: PtrUInt;
    FTabControlsThemed: array[0..5] of ShortInt;

    // Highlighters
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

    // Search Helpers
    procedure DoSearch(const APath, APattern, AContent: string; ARecursive, ACaseSensitive, AIncludeFolders: Boolean);
    procedure AddResult(const AFileName, AFolder: string; ASize: Int64; ADate: TDateTime; const AType: string);
    procedure SetStatus(const AMsg: string);
    procedure SetActivity(const AMsg: string);
    procedure SetCounts;
    procedure SetSearching(AValue: Boolean);
    function FileContainsText(const AFilePath, AText: string; ACaseSensitive: Boolean): Boolean;
    function SafeFileDateToDateTime(ATime: LongInt): TDateTime;
    function IsImageFile(const APath: string): Boolean;
    function IsTextFile(const APath: string): Boolean;
    function IsPreviewableFile(const APath: string): Boolean;
    procedure TriggerFilePreview(Item: TListItem);

    // Application & Tray State
    procedure AppMinimize(Sender: TObject);

    // Notepad Helpers
    function SaveCurrentFile: Boolean;
    function PromptSaveIfModified: Boolean;
    procedure ApplyListFormatting(ANumbered: Boolean);
    procedure RecalcNotepadCharCount;
    procedure UpdateNotepadStatus;
    procedure UpdateSaveButtonState;
    function GetOrCreateHighlighter(AIndex: Integer): TSynCustomHighlighter;
    procedure ApplySingleHighlighterTheme(AIndex: Integer; ADark: Boolean);
    procedure AutoDetectHighlighter(const AFileName: string);
    procedure ApplySyntax(Index: Integer);
    procedure ApplyHighlighterTheme(ADark: Boolean);
    function ConvertToUTF8(const S: string): string;

    // Dark Mode Helpers
    procedure ApplyTheme(ADark: Boolean);
    procedure SetWindowsTitleBarDark(AForm: TForm; ADark: Boolean);
    function DetectWindowsDarkMode: Boolean;
    procedure EnsureCheckBoxLabels;
    procedure LinkedLabelClick(Sender: TObject);

    // Config & Shell Helpers
    function GetIniPath: string;
    procedure LoadAllOptions;
    procedure SaveAllOptions;

    // Context Menu Management Helpers
    procedure ScanContextMenuEntries;
    procedure DeleteKeyRecurse(const AKeyPath: string);
    function ExtractExecutableFromCommand(const Cmd: string): string;
    function ValidateCommandTarget(const Cmd: string): Boolean;
    procedure EnsureTrayIconLoaded;
    procedure CheckAndPromptFileAssociation;
    procedure RegisterFileAssociations(ARegister: Boolean);

    // Status Bar & About Helpers
    procedure UpdateKeyboardAndTimerStatus;
    procedure LoadAboutContent;

  protected
    procedure WndProc(var Message: TLMessage); override;

  private
    // The Real Explorer State & Helpers
    FExpDefaultFolder: string;
    FExpHistory: TNavHistory;
    FExpNavigating: Boolean;
    FExpSortColumn: Integer;
    FExpSortAscending: Boolean;
    FExpPreviewSyncing: Boolean;
    FExpIconCache: TStringList;
    FExpFolderIconIndex: Integer;

    // Tab Styling & Highlighting State & Helpers
    FTabStyle: Integer;
    FHighlightActiveTab: Boolean;
    FTallTabs: Boolean;

    procedure UpdateTabHighlight;
    procedure SetTabStyle(AStyle: Integer);
    procedure UpdateTabOptionsMenu;

  private
    // Tab navigation, menus & recent files
    FRecentFiles: TStringList;
    procedure ActivateTab(ATab: TTabSheet);
    procedure CycleTab(ADelta: Integer);
    function TabForMenuItem(AItem: TObject): TTabSheet;
    procedure RebuildRecentMenu;
    procedure RememberRecentFile(const AFileName: string);
    procedure ShowFindBar(AFocusReplace: Boolean);
    procedure FindInEditor(ABackwards: Boolean);
    procedure UpdateExplorerSortIndicators;
    procedure SetExplorerSort(AColumn: Integer; AAscending: Boolean);
    procedure SortExplorerList;
    procedure DeferredExplorerSort(Data: PtrInt);
    procedure ApplyMainMenuTheme(ADark: Boolean);
    procedure MainMenuBarDrawItem(Sender: TObject; ACanvas: TCanvas; ARect: TRect; AState: TOwnerDrawState);

    procedure EnsureExplorerSystemImageList;
    procedure EnsureExplorerInitialized;
    procedure RefreshExplorerView(const ASelectName: string = '');
    function GetExplorerIconIndex(const APath: string; AIsFolder: Boolean): Integer;
    procedure NavigateExplorerTo(const APath: string; AddToHistory: Boolean = True);
    procedure UpdateExplorerNavButtons;
    procedure PreviewExplorerFile(const APath: string; AAutoTriggered: Boolean = False);
    function GetExplorerSelectedPath: string;
    function GetExplorerSelectedItemPath: string;
    function GetUserDesktopPath: string;
    function GetUserSpecialPath(const AFoId: string): string;

  private
    FLoadingSettings: Boolean;
    FNormalBounds: TRect;
    FHasNormalBounds: Boolean;

    // Memory & Notes State & Helpers
    FMemoryFragments: array of TMemoryFragment;
    FMemoryLimit: Integer;
    FLastClipboardSeq: DWORD;
    FMemoryIdCounter: Integer;
    FNotesModified: Boolean;
    FNotesDirtyTick: QWord;
    FPendingOpenFiles: TStringList;

    {$IFDEF WINDOWS}
    function GetWinClipboardText(out AText: string; out AOpened: Boolean): Boolean;
    {$ENDIF}
    function CheckAndCollectClipboard: Boolean;
    procedure AddMemoryFragment(const AText: string);
    procedure DeleteMemoryFragmentInternal(AIndex: Integer);
    procedure PruneMemoryFragments;
    procedure RefreshMemoryListView(ASelectFirst: Boolean = False);
    procedure UpdateMemoryStatusUI;
    procedure UpdateMemoryButtonStates;
    procedure TransferMemoryToNotepad(const AText: string; AMode: TMemoryTransferMode = mtmInsertOrCaret);
    function GetMemoryCapacityFromIndex(AIndex: Integer): Integer;
    function GetMemoryIndexFromCapacity(ACapacity: Integer): Integer;
    function GetNotesPath: string;
    procedure LoadQuickNotes;
    procedure SaveQuickNotes;
    procedure FlushQuickNotesIfDirty(AForce: Boolean);
    function CountLines(const S: string): Integer;
    function MakeSnippet(const S: string): string;
    procedure ProcessPendingOpenFiles(Data: PtrInt);
  public
    procedure AutoFitListViewColumns(ALV: TWinControl; AColumns: TListColumns;
      MaxColWidth: Integer = 450; ADeferRedraw: Boolean = False);
    procedure OpenFileInNotepad(const AFileName: string);
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.lfm}

uses
  {$IFDEF WINDOWS}
  Windows, ShellAPI, ShlObj, CommCtrl,
  {$ENDIF}
  LResources, DateUtils, Math, PreviewForm, lazsynedittext, SynEditKeyCmds;

const
  FILE_ATTRIBUTE_REPARSE_POINT = $00000400;

  // Dark menu bar palette
  DARK_MENUBAR_BG = $002D2925;      // same as HeaderBg
  DARK_MENUBAR_HOT = $00473F38;
  DARK_MENUBAR_TEXT = $00F0F0F0;
  DARK_MENUBAR_DISABLED = $00909090;

type
  TDwmSetWindowAttribute = function(hwnd: HWND; dwAttribute: DWORD; pvAttribute: LPCVOID; cbAttribute: DWORD): HRESULT; stdcall;

{$IFDEF WINDOWS}
var
  WM_ACEUTILS_RESTORE: UINT = 0;
  DarkMenuBarBrush: HBRUSH = 0;

function GetClipboardSequenceNumber: DWORD; stdcall; external 'user32.dll';

procedure EnableWindowMessagesForElevation(hWnd: HWND);
type
  TChangeWindowMessageFilterEx = function(hwnd: HWND; message: UINT; action: DWORD; pChangeFilterStruct: Pointer): BOOL; stdcall;
var
  hUser32: HMODULE;
  ChangeFilterEx: TChangeWindowMessageFilterEx;
const
  MSGFLT_ALLOW = 1;
begin
  hUser32 := GetModuleHandle('user32.dll');
  if hUser32 <> 0 then
  begin
    ChangeFilterEx := TChangeWindowMessageFilterEx(GetProcAddress(hUser32, 'ChangeWindowMessageFilterEx'));
    if Assigned(ChangeFilterEx) then
    begin
      ChangeFilterEx(hWnd, WM_COPYDATA, MSGFLT_ALLOW, nil);
      if WM_ACEUTILS_RESTORE <> 0 then
        ChangeFilterEx(hWnd, WM_ACEUTILS_RESTORE, MSGFLT_ALLOW, nil);
      ChangeFilterEx(hWnd, $0049 {WM_COPYGLOBALDATA}, MSGFLT_ALLOW, nil);
    end;
  end;
end;
{$ENDIF}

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

function CleanTabCaption(const ACap: string): string;
begin
  Result := StringReplace(ACap, '● ', '', [rfReplaceAll]);
  Result := StringReplace(Result, '▶ ', '', [rfReplaceAll]);
  Result := StringReplace(Result, '■ ', '', [rfReplaceAll]);
  Result := Trim(Result);
end;

// Caption as stored in AceUtils.ini: indicator removed and '&&' (literal
// ampersand in an LCL caption) folded back to '&'
function TabSettingName(const ACap: string): string;
begin
  Result := StringReplace(CleanTabCaption(ACap), '&&', '&', [rfReplaceAll]);
end;

{ ----------------------------------------------------------------------------
  Lifecycle & Initialization
  ---------------------------------------------------------------------------- }

procedure TfrmMain.EnsureTrayIconLoaded;
var
  IcoPath: string;
  {$IFDEF WINDOWS}
  H: HICON;
  {$ENDIF}
  Bmp: Graphics.TBitmap;
begin
  IcoPath := ExtractFilePath(Application.ExeName) + 'aceutils.ico';
  if FileExists(IcoPath) then
  begin
    try
      TrayIcon1.Icon.LoadFromFile(IcoPath);
      Application.Icon.Assign(TrayIcon1.Icon);
      Self.Icon.Assign(TrayIcon1.Icon);
    except
      // Continue to fallbacks if file fails to load
    end;
  end;

  // Fallback 1: Windows API LoadIcon
  {$IFDEF WINDOWS}
  if TrayIcon1.Icon.Empty then
  begin
    H := LoadIcon(MainInstance, 'MAINICON');
    if H = 0 then
      H := LoadIcon(0, IDI_APPLICATION);
    if H <> 0 then
    begin
      TrayIcon1.Icon.Handle := H;
      if Application.Icon.Empty then
        Application.Icon.Handle := H;
      if Self.Icon.Empty then
        Self.Icon.Handle := H;
    end;
  end;
  {$ENDIF}

  // Fallback 2: Generate sharp in-memory icon
  if TrayIcon1.Icon.Empty then
  begin
    Bmp := Graphics.TBitmap.Create;
    try
      Bmp.SetSize(32, 32);
      Bmp.Canvas.Brush.Color := $000F172A; // Deep Slate
      Bmp.Canvas.FillRect(0, 0, 32, 32);
      Bmp.Canvas.Pen.Color := $00E9A50E;   // Electric Blue border
      Bmp.Canvas.Pen.Width := 2;
      Bmp.Canvas.Ellipse(2, 2, 30, 30);
      Bmp.Canvas.Font.Color := clWhite;
      Bmp.Canvas.Font.Name := 'Segoe UI';
      Bmp.Canvas.Font.Size := 13;
      Bmp.Canvas.Font.Style := [fsBold];
      Bmp.Canvas.TextOut(8, 5, 'A');
      TrayIcon1.Icon.Assign(Bmp);
      if Application.Icon.Empty then
        Application.Icon.Assign(Bmp);
    finally
      Bmp.Free;
    end;
  end;
end;

procedure TfrmMain.LoadAllOptions;
var
  Ini: TIniFile;
  UserPrefersDark: Boolean;
  ColorStr: string;
  i, WinL, WinT, WinW, WinH, PaneW: Integer;
  WA: TRect;
begin
  FLoadingSettings := True;
  try
    Ini := TIniFile.Create(GetIniPath);
    try
      // General Options
      UserPrefersDark := Ini.ReadBool('General', 'DarkMode', DetectWindowsDarkMode);
      FDarkMode := UserPrefersDark;
      cbRunInTray.Checked := Ini.ReadBool('General', 'RunInTray', False);
      FTabStyle := Ini.ReadInteger('General', 'TabStyle', 0);
      FHighlightActiveTab := Ini.ReadBool('General', 'HighlightActiveTab', True);
      FTallTabs := Ini.ReadBool('General', 'TallTabs', True);

      if FTallTabs then
        PageControl1.TabHeight := 28
      else
        PageControl1.TabHeight := 0;

      case FTabStyle of
        1: PageControl1.Style := tsButtons;
        2: PageControl1.Style := tsFlatButtons;
        else
        begin
          FTabStyle := 0;
          PageControl1.Style := tsTabs;
        end;
      end;

      // Window Geometry & Splitters
      if Ini.ValueExists('Window', 'Width') and Ini.ValueExists('Window', 'Height') then
      begin
        WinL := Ini.ReadInteger('Window', 'Left', Left);
        WinT := Ini.ReadInteger('Window', 'Top', Top);
        WinW := Ini.ReadInteger('Window', 'Width', Width);
        WinH := Ini.ReadInteger('Window', 'Height', Height);
        WA := Screen.WorkAreaRect;
        ClampWindowBounds(WinL, WinT, WinW, WinH, WA.Left, WA.Top, WA.Right, WA.Bottom);
        Position := poDesigned;
        SetBounds(WinL, WinT, WinW, WinH);
        FNormalBounds := BoundsRect;
        FHasNormalBounds := True;
        if Ini.ReadBool('Window', 'Maximized', False) then
          WindowState := wsMaximized;
      end;
      PaneW := Ini.ReadInteger('Window', 'SearchTreeWidth', 0);
      if (PaneW >= 120) and (PaneW <= 700) then
        pnlLeft.Width := PaneW;
      PaneW := Ini.ReadInteger('Window', 'ExplorerTreeWidth', 0);
      if (PaneW >= 120) and (PaneW <= 700) then
        pnlExpLeft.Width := PaneW;
      PaneW := Ini.ReadInteger('Window', 'MemoryListWidth', 0);
      if (PaneW >= 160) and (PaneW <= 900) then
        pnlMemoryLeft.Width := PaneW;

      // Active Tab (defaults to The Real Explorer on initial launch)
      ColorStr := Ini.ReadString('General', 'ActiveTab', 'The Real Explorer');
      for i := 0 to PageControl1.PageCount - 1 do
        if SameText(TabSettingName(PageControl1.Pages[i].Caption), TabSettingName(ColorStr)) then
        begin
          PageControl1.ActivePageIndex := i;
          Break;
        end;

      // Search Options
      cbSubfolders.Checked := Ini.ReadBool('Search', 'Subfolders', True);
      cbCaseSensitive.Checked := Ini.ReadBool('Search', 'CaseSensitive', False);
      cbIncludeFolders.Checked := Ini.ReadBool('Search', 'IncludeFolders', False);
      cbEnablePreview.Checked := Ini.ReadBool('Search', 'EnablePreview', True);
      FSelectedPath := Ini.ReadString('Search', 'LastSearchPath', 'C:\');
      if DirectoryExists(FSelectedPath) then
        edtSearchPath.Text := FSelectedPath
      else
        edtSearchPath.Text := 'C:\';

      // Notepad Options
      cbWordWrap.Checked := Ini.ReadBool('Notepad', 'WordWrap', True);
      cbReplaceAITells.Checked := Ini.ReadBool('Notepad', 'ReplaceAITells', False);
      cbFormatHTML.Checked := Ini.ReadBool('Notepad', 'FormatHTML', False);
      btnFormatBullet.Visible := cbFormatHTML.Checked;
      ColorStr := Ini.ReadString('Notepad', 'FontColor', '');
      if ColorStr <> '' then
      begin
        try
          FCustomFontColor := StringToColor(ColorStr);
        except
          FCustomFontColor := clNone;
        end;
      end
      else
        FCustomFontColor := clNone;

      // Explorer Options (actual folder load is deferred until Explorer tab is shown)
      FExpDefaultFolder := Ini.ReadString('Explorer', 'DefaultFolder', '');
      if (FExpDefaultFolder = '') or (not DirectoryExists(FExpDefaultFolder)) then
        FExpDefaultFolder := GetUserDesktopPath;
      cbExpPreviewAlways.Checked := Ini.ReadBool('Explorer', 'PreviewAlways', False);
      if Assigned(miExpPreview) then
        miExpPreview.Checked := cbExpPreviewAlways.Checked;
      FExpSortColumn := Ini.ReadInteger('Explorer', 'SortColumn', EXP_COL_TYPE);
      if (FExpSortColumn < EXP_COL_NAME) or (FExpSortColumn > EXP_COL_DATE) then
        FExpSortColumn := EXP_COL_TYPE;
      FExpSortAscending := Ini.ReadBool('Explorer', 'SortAscending', True);
      UpdateExplorerSortIndicators;
      edtExpPath.Text := FExpDefaultFolder;

      // Recent Files (most recent first)
      FRecentFiles.Clear;
      for i := 1 to MAX_RECENT_FILES do
      begin
        ColorStr := Ini.ReadString('RecentFiles', 'File' + IntToStr(i), '');
        if ColorStr <> '' then
          FRecentFiles.Add(ColorStr);
      end;
      RebuildRecentMenu;

      // Memory & Notes Options
      FMemoryLimit := Ini.ReadInteger('Memory', 'ManagerLimit', 5);
      cmbMemoryLimit.ItemIndex := GetMemoryIndexFromCapacity(FMemoryLimit);
      FMemoryLimit := GetMemoryCapacityFromIndex(cmbMemoryLimit.ItemIndex);
      tmrClipboard.Enabled := (FMemoryLimit > 0);

    finally
      Ini.Free;
    end;

    // Apply WordWrap
    if cbWordWrap.Checked then
    begin
      if FWrapPlugin = nil then
        FWrapPlugin := TLazSynEditLineWrapPlugin.Create(SynEdit1);
      SynEdit1.ScrollBars := ssVertical;
    end
    else
    begin
      SafelyFreeWrapPlugin(FWrapPlugin, SynEdit1);
      SynEdit1.ScrollBars := ssBoth;
    end;

    // Apply Tray & Theme (once at startup)
    EnsureTrayIconLoaded;
    TrayIcon1.Visible := cbRunInTray.Checked;
    ApplyTheme(UserPrefersDark);
    FStartupThemeApplied := True;
    UpdateTabHighlight;
    UpdateTabOptionsMenu;
    UpdateMemoryStatusUI;
    LoadQuickNotes;
  finally
    FLoadingSettings := False;
  end;
end;

procedure TfrmMain.SaveAllOptions;
var
  Ini: TIniFile;
  i: Integer;
  SaveRect: TRect;
begin
  if FLoadingSettings or (not FStartupThemeApplied) or (csLoading in ComponentState) then Exit;
  Ini := TIniFile.Create(GetIniPath);
  try
    // General Options
    Ini.WriteBool('General', 'DarkMode', FDarkMode);
    Ini.WriteBool('General', 'RunInTray', cbRunInTray.Checked);
    Ini.WriteInteger('General', 'TabStyle', FTabStyle);
    Ini.WriteBool('General', 'HighlightActiveTab', FHighlightActiveTab);
    Ini.WriteBool('General', 'TallTabs', FTallTabs);
    if Assigned(PageControl1.ActivePage) then
      Ini.WriteString('General', 'ActiveTab', TabSettingName(PageControl1.ActivePage.Caption));

    // Window Geometry & Splitters
    if WindowState = wsNormal then
      SaveRect := BoundsRect
    else if FHasNormalBounds then
      SaveRect := FNormalBounds
    else
      SaveRect := BoundsRect;
    if (SaveRect.Right - SaveRect.Left >= 300) and (SaveRect.Bottom - SaveRect.Top >= 200) then
    begin
      Ini.WriteInteger('Window', 'Left', SaveRect.Left);
      Ini.WriteInteger('Window', 'Top', SaveRect.Top);
      Ini.WriteInteger('Window', 'Width', SaveRect.Right - SaveRect.Left);
      Ini.WriteInteger('Window', 'Height', SaveRect.Bottom - SaveRect.Top);
    end;
    Ini.WriteBool('Window', 'Maximized', WindowState = wsMaximized);
    Ini.WriteInteger('Window', 'SearchTreeWidth', pnlLeft.Width);
    Ini.WriteInteger('Window', 'ExplorerTreeWidth', pnlExpLeft.Width);
    Ini.WriteInteger('Window', 'MemoryListWidth', pnlMemoryLeft.Width);

    // Search Options
    Ini.WriteBool('Search', 'Subfolders', cbSubfolders.Checked);
    Ini.WriteBool('Search', 'CaseSensitive', cbCaseSensitive.Checked);
    Ini.WriteBool('Search', 'IncludeFolders', cbIncludeFolders.Checked);
    Ini.WriteBool('Search', 'EnablePreview', cbEnablePreview.Checked);
    if (edtSearchPath.Text <> '') and DirectoryExists(edtSearchPath.Text) then
      Ini.WriteString('Search', 'LastSearchPath', edtSearchPath.Text);

    // Notepad Options
    Ini.WriteBool('Notepad', 'WordWrap', cbWordWrap.Checked);
    Ini.WriteBool('Notepad', 'ReplaceAITells', cbReplaceAITells.Checked);
    Ini.WriteBool('Notepad', 'FormatHTML', cbFormatHTML.Checked);
    if FCustomFontColor <> clNone then
      Ini.WriteString('Notepad', 'FontColor', ColorToString(FCustomFontColor))
    else
      Ini.DeleteKey('Notepad', 'FontColor');

    // Explorer Options
    Ini.WriteString('Explorer', 'DefaultFolder', FExpDefaultFolder);
    Ini.WriteBool('Explorer', 'PreviewAlways', cbExpPreviewAlways.Checked);
    Ini.WriteInteger('Explorer', 'SortColumn', FExpSortColumn);
    Ini.WriteBool('Explorer', 'SortAscending', FExpSortAscending);

    // Recent Files
    if FRecentFiles <> nil then
    begin
      Ini.EraseSection('RecentFiles');
      for i := 0 to FRecentFiles.Count - 1 do
        Ini.WriteString('RecentFiles', 'File' + IntToStr(i + 1), FRecentFiles[i]);
    end;

    // Memory & Notes Options
    Ini.WriteInteger('Memory', 'ManagerLimit', FMemoryLimit);
    Ini.UpdateFile;
  finally
    Ini.Free;
  end;
  FlushQuickNotesIfDirty(True);
end;

type
  TShellListViewCracker = class(TShellListView);

{$IFDEF WINDOWS}
const
  SUBCLASS_ID_LVRESULTS = 101;
  SUBCLASS_ID_SHELLEXPLORER = 102;
  SUBCLASS_ID_LVMEMORY = 103;
  SUBCLASS_ID_LVCONTEXT = 104;
  SUBCLASS_ID_MAINFORM = 105;
  SUBCLASS_ID_STATUSBAR = 106;
  SUBCLASS_ID_LVPARENT_RESULTS = 107;
  SUBCLASS_ID_LVPARENT_EXPLORER = 108;
  SUBCLASS_ID_LVPARENT_MEMORY = 109;
  SUBCLASS_ID_LVPARENT_CONTEXT = 110;
  SUBCLASS_ID_TAB_MAIN = 111;
  SUBCLASS_ID_TAB_ABOUT = 112;
  SUBCLASS_ID_TV_SEARCH = 113;
  SUBCLASS_ID_TV_EXPLORER = 114;
  HDM_GETITEM_W = $120B;

function MainFormSubclassProc(hWnd: HWND; uMsg: UINT; wParam: WPARAM; lParam: LPARAM;
  uISubClass: UINT_PTR; dwRefData: DWORD_PTR): LRESULT; stdcall; forward;
function ListViewHeaderSubclassProc(hWnd: HWND; uMsg: UINT; wParam: WPARAM; lParam: LPARAM;
  uISubClass: UINT_PTR; dwRefData: DWORD_PTR): LRESULT; stdcall; forward;
function ListViewParentSubclassProc(hWnd: HWND; uMsg: UINT; wParam: WPARAM; lParam: LPARAM;
  uISubClass: UINT_PTR; dwRefData: DWORD_PTR): LRESULT; stdcall; forward;
function StatusBarGripSubclassProc(hWnd: HWND; uMsg: UINT; wParam: WPARAM; lParam: LPARAM;
  uISubClass: UINT_PTR; dwRefData: DWORD_PTR): LRESULT; stdcall; forward;
function TabControlDarkSubclassProc(hWnd: HWND; uMsg: UINT; wParam: WPARAM; lParam: LPARAM;
  uISubClass: UINT_PTR; dwRefData: DWORD_PTR): LRESULT; stdcall; forward;
function TreeViewDarkCornerSubclassProc(hWnd: HWND; uMsg: UINT; wParam: WPARAM; lParam: LPARAM;
  uISubClass: UINT_PTR; dwRefData: DWORD_PTR): LRESULT; stdcall; forward;
function SafeSetWindowTheme(hwnd: HWND; pszSubAppName: LPCWSTR; pszSubIdList: LPCWSTR): HRESULT; forward;
procedure SafeApplyUxThemeDarkMode(hwnd: HWND; ADark: Boolean); forward;
procedure SafeAllowDarkModeForWindow(hwnd: HWND; ADark: Boolean); forward;
procedure ApplyWin32ChildControlThemes(AParent: TWinControl; ADark: Boolean); forward;
{$ENDIF}

procedure TfrmMain.FormCreate(Sender: TObject);
var
  i: Integer;
begin
  FPendingOpenFiles := TStringList.Create;
  {$IFDEF WINDOWS}
  WM_ACEUTILS_RESTORE := RegisterWindowMessage('AceUtils_Restore_SingleInstance');
  {$ENDIF}
  FStopSearch := False;
  FSearching := False;
  FSelectedPath := 'C:\';
  FCurrentFileName := '';
  FIsModified := False;
  FSortColumn := -1;
  FSortAscending := True;
  FContextSortColumn := -1;
  FContextSortAscending := True;
  FCustomFontColor := clNone;
  FWrapPlugin := nil;
  FCachedCharCount := 0;
  FDefaultOpenFilter := OpenDialog1.Filter;
  FStartupThemeApplied := False;
  FContextMenuScanned := False;
  FAboutLoaded := False;
  FExplorerInitialized := False;
  FExpNeedsSort := False;
  FThemedLVResults := 0;
  FThemedLVExplorer := 0;
  FThemedLVMemory := 0;
  FThemedLVContext := 0;
  FThemedTVSearch := 0;
  FThemedTVExplorer := 0;

  // Highlighters are instantiated lazily on demand (fast startup)

  cmbSyntax.ItemIndex := 0;
  SynEdit1.Highlighter := nil;
  SynEdit1.ScrollBars := ssBoth;
  SynEdit1.Options := [
    eoAutoIndent,
    eoBracketHighlight,
    eoGroupUndo,
    eoTabIndent,
    eoEnhanceHomeKey
  ];
  SynEdit1.Options2 := [
    eoEnhanceEndKey,
    eoOverwriteBlock
  ];
  SynEdit1.WantTabs := True;
  SynEdit1.TabWidth := 4;
  SynEdit1.Keystrokes.ResetDefaults;
  // Windows convention: Ctrl+Y is Redo (SynEdit's default maps it to "delete line")
  i := SynEdit1.Keystrokes.FindKeycode(VK_Y, [ssCtrl]);
  if i >= 0 then
    SynEdit1.Keystrokes[i].Command := ecRedo;
  SynEdit1.OnPaste := @SynEdit1Paste;

  // Default Search Status
  ProgressBar1.Style := pbstMarquee;
  ProgressBar1.Visible := False;
  lblActivity.Caption := 'Ready.';
  StatusBar1.SimplePanel := False;
  for i := 0 to StatusBar1.Panels.Count - 1 do
    StatusBar1.Panels[i].Style := psOwnerDraw;
  StatusBar1.OnDrawPanel := @StatusBar1DrawPanel;
  FormResize(Self);
  StatusBar1.Panels[0].Text := ' Ready. Enter pattern or select folder to search.';
  StatusBar1.Panels[1].Text := 'Files: 0';
  StatusBar1.Panels[2].Text := 'Dirs: 0';
  UpdateNotepadStatus;

  {$IFNDEF WINDOWS}
  tabContextMenu.TabVisible := False;
  {$ENDIF}

  FAllowClose := False;
  Application.OnMinimize := @AppMinimize;

  // Initialize tab glyphs into ImageList1
  ImageList1.Clear;
  ImageList1.Width := 16;
  ImageList1.Height := 16;
  ImageList1.AddLazarusResource('chaicon-search');      // 0
  ImageList1.AddLazarusResource('chaicon-page-edit');   // 1
  ImageList1.AddLazarusResource('chaicon-clipboard');   // 2
  ImageList1.AddLazarusResource('chaicon-settings');    // 3
  ImageList1.AddLazarusResource('chaicon-folder-open'); // 4
  ImageList1.AddLazarusResource('chaicon-info');        // 5
  PageControl1.Images := ImageList1;
  tabSearch.ImageIndex := 0;
  tabNotepad.ImageIndex := 1;
  tabMemory.ImageIndex := 2;
  tabContextMenu.ImageIndex := 3;
  tabExplorer.ImageIndex := 4;
  tabAbout.ImageIndex := 5;

  // Tab order follows everyday use: browse, search, edit, then the utilities.
  // Ctrl+1..Ctrl+6 and the View menu follow this same order.
  tabExplorer.PageIndex := 0;
  tabSearch.PageIndex := 1;
  tabNotepad.PageIndex := 2;
  tabMemory.PageIndex := 3;
  tabContextMenu.PageIndex := 4;
  tabAbout.PageIndex := 5;
  FRecentFiles := TStringList.Create;

  // Initialize Memory & Notes state
  SetLength(FMemoryFragments, 0);
  FMemoryLimit := 5;
  FMemoryIdCounter := 0;
  FNotesModified := False;
  FNotesDirtyTick := 0;
  {$IFDEF WINDOWS}
  FLastClipboardSeq := 0;
  {$ENDIF}
  tmrClipboard.Enabled := False;

  // Initialize The Real Explorer state
  FExpHistory := TNavHistory.Create(MAX_NAV_HISTORY);
  FExpIconCache := TStringList.Create;
  FExpIconCache.Sorted := True;
  FExpIconCache.Duplicates := dupIgnore;
  FExpIconCache.CaseSensitive := False;
  FExpFolderIconIndex := -1;
  FExpNavigating := False;
  // Sorted from the very first listing (overridden by the saved preference in LoadAllOptions)
  FExpSortColumn := EXP_COL_TYPE;
  FExpSortAscending := True;
  FExpPreviewSyncing := False;
  FExpDefaultFolder := GetUserDesktopPath;

  ShellListViewExplorer.AutoSizeColumns := False;

  // Ensure Explorer has 4 standard columns: Name, Size, Type, Date Modified
  while ShellListViewExplorer.Columns.Count < 4 do
    ShellListViewExplorer.Columns.Add;
  ShellListViewExplorer.Columns[0].Caption := 'Name';
  ShellListViewExplorer.Columns[0].Width := 260;
  ShellListViewExplorer.Columns[1].Caption := 'Size';
  ShellListViewExplorer.Columns[1].Width := 90;
  ShellListViewExplorer.Columns[1].Alignment := taRightJustify;
  ShellListViewExplorer.Columns[2].Caption := 'Type';
  ShellListViewExplorer.Columns[2].Width := 100;
  ShellListViewExplorer.Columns[3].Caption := 'Date Modified';
  ShellListViewExplorer.Columns[3].Width := 140;

  ShellListViewExplorer.OnFileAdded := @ShellListViewExplorerFileAdded;

  // TShellListView.PopulateWithRoot ends with Sort, which is a no-op while
  // SortType = stNone; that left folders and files in raw enumeration order.
  // With a SortType set, every populate (navigate, refresh, rename, delete)
  // runs through ShellListViewExplorerCompare. AutoSort stays off because the
  // column-click handler owns the sort state.
  TShellListViewCracker(ShellListViewExplorer).AutoSort := False;
  ShellListViewExplorer.SortType := stText;

  // Discoverable shortcuts on the Explorer toolbar
  btnExpBack.Hint := 'Back (Alt+Left)';
  btnExpForward.Hint := 'Forward (Alt+Right)';
  btnExpUp.Hint := 'Up one level (Alt+Up / Backspace)';
  btnExpRefresh.Hint := 'Refresh (F5)';
  btnExpDefault.Hint := 'Default folder (Alt+Home)';
  edtExpPath.Hint := 'Address bar (Ctrl+L) - paste a folder or file path and press Enter';
  btnExpNewFolder.Hint := 'New folder (Ctrl+Shift+N)';
  btnExpPreview.Hint := 'Toggle preview window (Ctrl+Shift+P)';
  btnSearch.Hint := 'Start search (Enter in any search field, or F5)';
  btnStop.Hint := 'Stop search (Esc)';
  btnFindDialog.Hint := 'Find (Ctrl+F) / Replace (Ctrl+H)';
  for i := 0 to pnlExplorerNav.ControlCount - 1 do
    pnlExplorerNav.Controls[i].ShowHint := True;
  btnSearch.ShowHint := True;
  btnStop.ShowHint := True;
  btnFindDialog.ShowHint := True;

  // About tab content is loaded lazily on first visit to tabAbout
  UpdateKeyboardAndTimerStatus;

  // Load and apply all saved settings before allocating Win32 window handles
  LoadAllOptions;

  // Now attach Win32 single-instance IPC property, subclasses, and titlebar theme
  {$IFDEF WINDOWS}
  SetProp(Handle, PChar(ACE_WINDOW_PROP), 1);
  EnableWindowMessagesForElevation(Handle);
  SetWindowSubclass(Handle, @MainFormSubclassProc, SUBCLASS_ID_MAINFORM, DWORD_PTR(Self));
  SetWindowSubclass(StatusBar1.Handle, @StatusBarGripSubclassProc, SUBCLASS_ID_STATUSBAR, DWORD_PTR(Self));
  SetWindowsTitleBarDark(Self, FDarkMode);
  SafeApplyUxThemeDarkMode(Handle, FDarkMode);
  {$ENDIF}

  // Seed initial clipboard fragment non-blockingly if active
  if FMemoryLimit > 0 then
  begin
    {$IFDEF WINDOWS}
    FLastClipboardSeq := GetClipboardSequenceNumber;
    {$ENDIF}
    CheckAndCollectClipboard;
  end;

  UpdateSaveButtonState;
end;

procedure TfrmMain.FormShow(Sender: TObject);
var
  CleanArg: string;
  HandledCli: Boolean;
begin
  HandledCli := False;

  // Check command-line arguments
  if ParamCount >= 1 then
  begin
    CleanArg := StripPathQuotes(ParamStr(1));

    if SameText(CleanArg, '/register') or SameText(CleanArg, '-register') or SameText(CleanArg, '--register') then
    begin
      RegisterFileAssociations(True);
      Application.Terminate;
      Exit;
    end
    else if SameText(CleanArg, '/unregister') or SameText(CleanArg, '-unregister') or SameText(CleanArg, '--unregister') then
    begin
      RegisterFileAssociations(False);
      Application.Terminate;
      Exit;
    end
    else
    begin
      if (CleanArg <> '') and (CleanArg[1] <> '/') and (CleanArg[1] <> '-') then
        CleanArg := ExpandFileName(CleanArg);

      if FileExists(CleanArg) then
      begin
        OpenFileInNotepad(CleanArg);
        HandledCli := True;
      end
      else if DirectoryExists(CleanArg) then
      begin
        FExplorerInitialized := True;
        NavigateExplorerTo(CleanArg, True);
        ActivateTab(tabExplorer);
        HandledCli := True;
      end;
    end;
  end;

  // Check file association prompt from INI
  CheckAndPromptFileAssociation;

  // Initialize only the active tab on startup (Context Menu, About, and Explorer
  // tabs load lazily on first visit, cutting cold-start time dramatically)
  if PageControl1.ActivePage = tabExplorer then
  begin
    if not HandledCli then
      EnsureExplorerInitialized;
    {$IFDEF WINDOWS}
    RefreshTreeViewTheme(ShellTreeViewExplorer);
    RefreshListViewTheme(ShellListViewExplorer, SUBCLASS_ID_SHELLEXPLORER);
    {$ENDIF}
    Application.QueueAsyncCall(@DeferredExplorerSort, 0);
  end
  else if PageControl1.ActivePage = tabSearch then
  begin
    {$IFDEF WINDOWS}
    RefreshTreeViewTheme(ShellTreeView1);
    RefreshListViewTheme(lvResults, SUBCLASS_ID_LVRESULTS);
    {$ENDIF}
  end
  else if PageControl1.ActivePage = tabContextMenu then
  begin
    {$IFDEF WINDOWS}
    RefreshListViewTheme(lvContextMenu, SUBCLASS_ID_LVCONTEXT);
    if not FContextMenuScanned then
      ScanContextMenuEntries;
    {$ENDIF}
  end
  else if PageControl1.ActivePage = tabMemory then
  begin
    {$IFDEF WINDOWS}
    RefreshListViewTheme(lvMemory, SUBCLASS_ID_LVMEMORY);
    {$ENDIF}
  end
  else if PageControl1.ActivePage = tabAbout then
  begin
    if not FAboutLoaded then
      LoadAboutContent;
  end;

  // Ensure menu bar, page control, active tab child controls & status bar dark theme are applied now that handles exist
  ApplyMainMenuTheme(FDarkMode);
  {$IFDEF WINDOWS}
  if PageControl1.HandleAllocated then
  begin
    SafeAllowDarkModeForWindow(PageControl1.Handle, FDarkMode);
    if FDarkMode then
      SafeSetWindowTheme(PageControl1.Handle, 'DarkMode_Explorer', nil)
    else
      SafeSetWindowTheme(PageControl1.Handle, nil, nil);
    EnsureTabControlSubclassed(PageControl1, SUBCLASS_ID_TAB_MAIN);
    PageControl1.Invalidate;
  end;
  if pcAboutInfo.HandleAllocated then
  begin
    SafeAllowDarkModeForWindow(pcAboutInfo.Handle, FDarkMode);
    if FDarkMode then
      SafeSetWindowTheme(pcAboutInfo.Handle, 'DarkMode_Explorer', nil)
    else
      SafeSetWindowTheme(pcAboutInfo.Handle, nil, nil);
    EnsureTabControlSubclassed(pcAboutInfo, SUBCLASS_ID_TAB_ABOUT);
    pcAboutInfo.Invalidate;
  end;
  if StatusBar1.HandleAllocated then
  begin
    if FDarkMode then
      SafeSetWindowTheme(StatusBar1.Handle, ' ', ' ')
    else
      SafeSetWindowTheme(StatusBar1.Handle, nil, nil);
  end;
  ApplyTabChildThemes(PageControl1.ActivePage, True);
  {$ENDIF}
end;

procedure TfrmMain.DeferredExplorerSort(Data: PtrInt);
begin
  if not FExplorerInitialized then Exit;
  if FExpNeedsSort then
  begin
    {$IFDEF WINDOWS}
    if ShellListViewExplorer.HandleAllocated then
      SendMessage(ShellListViewExplorer.Handle, WM_SETREDRAW, WPARAM(False), 0);
    {$ENDIF}
    try
      EnsureExplorerSystemImageList;
      SortExplorerList;
      AutoFitListViewColumns(ShellListViewExplorer, ShellListViewExplorer.Columns, 450, True);
      FExpNeedsSort := False;
    finally
      {$IFDEF WINDOWS}
      if ShellListViewExplorer.HandleAllocated then
      begin
        SendMessage(ShellListViewExplorer.Handle, WM_SETREDRAW, WPARAM(True), 0);
        RedrawWindow(ShellListViewExplorer.Handle, nil, 0,
          RDW_ERASE or RDW_FRAME or RDW_INVALIDATE or RDW_ALLCHILDREN);
      end;
      {$ENDIF}
    end;
  end;
end;

procedure TfrmMain.FormDestroy(Sender: TObject);
begin
  FlushQuickNotesIfDirty(True);
  {$IFDEF WINDOWS}
  if HandleAllocated then
  begin
    RemoveWindowSubclass(Handle, @MainFormSubclassProc, SUBCLASS_ID_MAINFORM);
    RemoveProp(Handle, PChar(ACE_WINDOW_PROP));
  end;
  if lvResults.HandleAllocated then
    RemoveWindowSubclass(lvResults.Handle, @ListViewHeaderSubclassProc, SUBCLASS_ID_LVRESULTS);
  if (lvResults.Parent <> nil) and lvResults.Parent.HandleAllocated then
    RemoveWindowSubclass(lvResults.Parent.Handle, @ListViewParentSubclassProc, SUBCLASS_ID_LVPARENT_RESULTS);
  if ShellListViewExplorer.HandleAllocated then
    RemoveWindowSubclass(ShellListViewExplorer.Handle, @ListViewHeaderSubclassProc, SUBCLASS_ID_SHELLEXPLORER);
  if (ShellListViewExplorer.Parent <> nil) and ShellListViewExplorer.Parent.HandleAllocated then
    RemoveWindowSubclass(ShellListViewExplorer.Parent.Handle, @ListViewParentSubclassProc, SUBCLASS_ID_LVPARENT_EXPLORER);
  if lvMemory.HandleAllocated then
    RemoveWindowSubclass(lvMemory.Handle, @ListViewHeaderSubclassProc, SUBCLASS_ID_LVMEMORY);
  if (lvMemory.Parent <> nil) and lvMemory.Parent.HandleAllocated then
    RemoveWindowSubclass(lvMemory.Parent.Handle, @ListViewParentSubclassProc, SUBCLASS_ID_LVPARENT_MEMORY);
  if lvContextMenu.HandleAllocated then
    RemoveWindowSubclass(lvContextMenu.Handle, @ListViewHeaderSubclassProc, SUBCLASS_ID_LVCONTEXT);
  if (lvContextMenu.Parent <> nil) and lvContextMenu.Parent.HandleAllocated then
    RemoveWindowSubclass(lvContextMenu.Parent.Handle, @ListViewParentSubclassProc, SUBCLASS_ID_LVPARENT_CONTEXT);
  if PageControl1.HandleAllocated then
  begin
    RemoveProp(PageControl1.Handle, 'AceTabHot');
    RemoveWindowSubclass(PageControl1.Handle, @TabControlDarkSubclassProc, SUBCLASS_ID_TAB_MAIN);
  end;
  if pcAboutInfo.HandleAllocated then
  begin
    RemoveProp(pcAboutInfo.Handle, 'AceTabHot');
    RemoveWindowSubclass(pcAboutInfo.Handle, @TabControlDarkSubclassProc, SUBCLASS_ID_TAB_ABOUT);
  end;
  if ShellTreeView1.HandleAllocated then
    RemoveWindowSubclass(ShellTreeView1.Handle, @TreeViewDarkCornerSubclassProc, SUBCLASS_ID_TV_SEARCH);
  if ShellTreeViewExplorer.HandleAllocated then
    RemoveWindowSubclass(ShellTreeViewExplorer.Handle, @TreeViewDarkCornerSubclassProc, SUBCLASS_ID_TV_EXPLORER);
  if StatusBar1.HandleAllocated then
    RemoveWindowSubclass(StatusBar1.Handle, @StatusBarGripSubclassProc, SUBCLASS_ID_STATUSBAR);
  {$ENDIF}
  FreeAndNil(FPendingOpenFiles);
  FreeAndNil(FExpHistory);
  FreeAndNil(FExpIconCache);
  SafelyFreeWrapPlugin(FWrapPlugin, SynEdit1);
  SaveAllOptions;
  FreeAndNil(FRecentFiles);
  {$IFDEF WINDOWS}
  if DarkMenuBarBrush <> 0 then
  begin
    DeleteObject(DarkMenuBarBrush);
    DarkMenuBarBrush := 0;
  end;
  {$ENDIF}
end;

procedure TfrmMain.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if FSearching then
  begin
    FStopSearch := True;
    Application.ProcessMessages;
  end;
  if cbRunInTray.Checked and (not FAllowClose) then
  begin
    CanClose := False;
    SaveAllOptions;
    EnsureTrayIconLoaded;
    Hide;
    TrayIcon1.Show;
    Exit;
  end;
  CanClose := PromptSaveIfModified;
  if CanClose then
    SaveAllOptions; // Persist live state before child/secondary forms tear down
end;

procedure TfrmMain.AppMinimize(Sender: TObject);
begin
  if cbRunInTray.Checked then
  begin
    EnsureTrayIconLoaded;
    Hide;
    TrayIcon1.Show;
  end;
end;

procedure TfrmMain.cbRunInTrayChange(Sender: TObject);
begin
  if FLoadingSettings then Exit;
  EnsureTrayIconLoaded;
  TrayIcon1.Visible := cbRunInTray.Checked;
  SaveAllOptions;
end;

procedure TfrmMain.TrayIcon1Click(Sender: TObject);
begin
  Show;
  WindowState := wsNormal;
  BringToFront;
end;

procedure TfrmMain.miTrayOpenClick(Sender: TObject);
begin
  Show;
  WindowState := wsNormal;
  BringToFront;
end;

procedure TfrmMain.miTrayNotepadClick(Sender: TObject);
begin
  Show;
  WindowState := wsNormal;
  BringToFront;
  ActivateTab(tabNotepad);
end;

procedure TfrmMain.miTrayExitClick(Sender: TObject);
begin
  FAllowClose := True;
  Close;
end;

procedure TfrmMain.WndProc(var Message: TLMessage);
{$IFDEF WINDOWS}
var
  FWI: FLASHWINFO;
  PCDS: PCopyDataStruct;
  RecvStr: string;
{$ENDIF}
begin
{$IFDEF WINDOWS}
  if Message.Msg = WM_COPYDATA then
  begin
    PCDS := PCopyDataStruct(Message.lParam);
    if (PCDS <> nil) and (PCDS^.dwData = ACE_IPC_MAGIC) and
       (PCDS^.cbData > 0) and (PCDS^.lpData <> nil) then
    begin
      SetLength(RecvStr, PCDS^.cbData div SizeOf(Char));
      Move(PCDS^.lpData^, RecvStr[1], PCDS^.cbData);
      RecvStr := PChar(RecvStr);
      RecvStr := StripPathQuotes(RecvStr);

      if (RecvStr <> '') and (FPendingOpenFiles <> nil) then
      begin
        FPendingOpenFiles.Add(RecvStr);
        Application.QueueAsyncCall(@ProcessPendingOpenFiles, 0);
      end;

      // Restore window even if minimized or hidden in the system tray
      if not Visible then
        Show;
      if WindowState = wsMinimized then
        WindowState := wsNormal;
      Application.Restore;
      Show;
      WindowState := wsNormal;
      BringToFront;

      SetWindowPos(Handle, HWND_TOPMOST, 0, 0, 0, 0,
        SWP_NOMOVE or SWP_NOSIZE or SWP_SHOWWINDOW);
      SetWindowPos(Handle, HWND_NOTOPMOST, 0, 0, 0, 0,
        SWP_NOMOVE or SWP_NOSIZE or SWP_SHOWWINDOW);
      SetForegroundWindow(Handle);
      BringWindowToTop(Handle);

      Message.Result := 1;
      Exit;
    end;
  end;

  if (WM_ACEUTILS_RESTORE <> 0) and (Message.Msg = WM_ACEUTILS_RESTORE) then
  begin
    // Restore window even if minimized or hidden in the system tray
    if not Visible then
      Show;
    if WindowState = wsMinimized then
      WindowState := wsNormal;
    Application.Restore;
    Show;
    WindowState := wsNormal;
    BringToFront;

    // Force to the front of the screen stack (Z-order)
    SetWindowPos(Handle, HWND_TOPMOST, 0, 0, 0, 0,
      SWP_NOMOVE or SWP_NOSIZE or SWP_SHOWWINDOW);
    SetWindowPos(Handle, HWND_NOTOPMOST, 0, 0, 0, 0,
      SWP_NOMOVE or SWP_NOSIZE or SWP_SHOWWINDOW);
    SetForegroundWindow(Handle);
    BringWindowToTop(Handle);

    // Flash the window title and taskbar to alert the user
    FillChar(FWI, SizeOf(FWI), 0);
    FWI.cbSize := SizeOf(FWI);
    FWI.hwnd := Handle;
    FWI.dwFlags := FLASHW_ALL or FLASHW_TIMERNOFG;
    FWI.uCount := 4;
    FWI.dwTimeout := 0;
    FlashWindowEx(@FWI);

    Message.Result := 1;
    Exit;
  end;
{$ENDIF}
  inherited WndProc(Message);
end;

procedure TfrmMain.ProcessPendingOpenFiles(Data: PtrInt);
var
  TargetFile: string;
begin
  while (FPendingOpenFiles <> nil) and (FPendingOpenFiles.Count > 0) do
  begin
    TargetFile := FPendingOpenFiles[0];
    FPendingOpenFiles.Delete(0);

    if SameText(TargetFile, '/register') or SameText(TargetFile, '-register') or SameText(TargetFile, '--register') then
    begin
      RegisterFileAssociations(True);
      SetStatus(' File associations registered.');
    end
    else if SameText(TargetFile, '/unregister') or SameText(TargetFile, '-unregister') or SameText(TargetFile, '--unregister') then
    begin
      RegisterFileAssociations(False);
      SetStatus(' File associations unregistered.');
    end
    else if FileExists(TargetFile) then
    begin
      OpenFileInNotepad(TargetFile);
    end
    else if DirectoryExists(TargetFile) then
    begin
      NavigateExplorerTo(TargetFile, True);
      ActivateTab(tabExplorer);
    end;
  end;
end;

function TfrmMain.GetIniPath: string;
begin
  Result := ExtractFilePath(Application.ExeName) + 'AceUtils.ini';
end;

{ ----------------------------------------------------------------------------
  Shell Integration & INI Logic
  ---------------------------------------------------------------------------- }

procedure TfrmMain.CheckAndPromptFileAssociation;
var
  Ini: TIniFile;
  Prompted: Boolean;
begin
  Ini := TIniFile.Create(GetIniPath);
  try
    Prompted := Ini.ReadBool('FileAssociations', 'Prompted', False);
    if not Prompted then
    begin
      // Ask user to add associations and context menu
      if MessageDlg('File Association',
        'Would you like to associate .txt and .md files with Ace''s Utilities and add Explorer context menu integration?' + sLineBreak + sLineBreak +
        '(This enables opening .txt and .md files directly in Ace''s Utilities and bypasses the Windows 11 Notepad.)',
        mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      begin
        RegisterFileAssociations(True);
        Ini.WriteBool('FileAssociations', 'Registered', True);
      end
      else
        Ini.WriteBool('FileAssociations', 'Registered', False);

      Ini.WriteBool('FileAssociations', 'Prompted', True);
    end;
  finally
    Ini.Free;
  end;
end;

procedure TfrmMain.DeleteKeyRecurse(const AKeyPath: string);
{$IFDEF WINDOWS}
var
  LReg: TRegistry;
  SubKeys: TStringList;
  i: Integer;
begin
  LReg := TRegistry.Create(KEY_ALL_ACCESS);
  try
    LReg.RootKey := HKEY_CURRENT_USER;
    if LReg.OpenKey(AKeyPath, False) then
    begin
      SubKeys := TStringList.Create;
      try
        LReg.GetKeyNames(SubKeys);
        for i := 0 to SubKeys.Count - 1 do
          DeleteKeyRecurse(AKeyPath + '\' + SubKeys[i]);
      finally
        SubKeys.Free;
      end;
      LReg.CloseKey;
    end;
    LReg.DeleteKey(AKeyPath);
  finally
    LReg.Free;
  end;
end;
{$ELSE}
begin
end;
{$ENDIF}

procedure TfrmMain.RegisterFileAssociations(ARegister: Boolean);
var
  Reg: TRegistry;
  AppExe, ExeTitle, CmdStr: string;

  procedure RegisterProgId(const AProgId, ADescription: string);
  begin
    // HKCU\Software\Classes\<ProgId>
    if Reg.OpenKey('Software\Classes\' + AProgId, True) then
    begin
      Reg.WriteString('', ADescription);
      Reg.CloseKey;
    end;
    if Reg.OpenKey('Software\Classes\' + AProgId + '\DefaultIcon', True) then
    begin
      Reg.WriteString('', AppExe + ',0');
      Reg.CloseKey;
    end;
    if Reg.OpenKey('Software\Classes\' + AProgId + '\shell\open', True) then
    begin
      Reg.WriteString('', 'Open with ' + ExeTitle);
      Reg.CloseKey;
    end;
    if Reg.OpenKey('Software\Classes\' + AProgId + '\shell\open\command', True) then
    begin
      Reg.WriteString('', CmdStr);
      Reg.CloseKey;
    end;
  end;

  procedure AssociateExtension(const AExt, AProgId, AContentType: string);
  begin
    // HKCU\Software\Classes\<ext>
    if Reg.OpenKey('Software\Classes\' + AExt, True) then
    begin
      Reg.WriteString('', AProgId);
      Reg.WriteString('PerceivedType', 'text');
      if AContentType <> '' then
        Reg.WriteString('Content Type', AContentType);
      Reg.CloseKey;
    end;

    // Direct shell\open\command under HKCU\Software\Classes\<ext> for maximum reliability
    if Reg.OpenKey('Software\Classes\' + AExt + '\shell\open', True) then
    begin
      Reg.WriteString('', 'Open with ' + ExeTitle);
      Reg.CloseKey;
    end;
    if Reg.OpenKey('Software\Classes\' + AExt + '\shell\open\command', True) then
    begin
      Reg.WriteString('', CmdStr);
      Reg.CloseKey;
    end;

    // HKCU\Software\Classes\<ext>\OpenWithProgids
    if Reg.OpenKey('Software\Classes\' + AExt + '\OpenWithProgids', True) then
    begin
      Reg.WriteString(AProgId, '');
      Reg.CloseKey;
    end;

    // HKCU\Software\Classes\SystemFileAssociations\<ext>\shell\AceUtils
    if Reg.OpenKey('Software\Classes\SystemFileAssociations\' + AExt + '\shell\AceUtils', True) then
    begin
      Reg.WriteString('', 'Open with ' + ExeTitle);
      Reg.WriteString('Icon', AppExe);
      Reg.CloseKey;
    end;
    if Reg.OpenKey('Software\Classes\SystemFileAssociations\' + AExt + '\shell\AceUtils\command', True) then
    begin
      Reg.WriteString('', CmdStr);
      Reg.CloseKey;
    end;

    // Windows 11 Explorer overrides: remove UserChoice and UserChoiceLatest to prevent modern Notepad hijacking
    DeleteKeyRecurse('Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\' + AExt + '\UserChoiceLatest');
    DeleteKeyRecurse('Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\' + AExt + '\UserChoice');

    // Add to FileExts\<ext>\OpenWithProgids
    if Reg.OpenKey('Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\' + AExt + '\OpenWithProgids', True) then
    begin
      Reg.WriteString(AProgId, '');
      Reg.CloseKey;
    end;
  end;

  procedure UnassociateExtension(const AExt, AProgId: string);
  var
    CurVal: string;
  begin
    // Remove ProgID association if it matches ours
    if Reg.OpenKey('Software\Classes\' + AExt, False) then
    begin
      CurVal := Reg.ReadString('');
      Reg.CloseKey;
      if CurVal = AProgId then
      begin
        if Reg.OpenKey('Software\Classes\' + AExt, False) then
        begin
          Reg.DeleteValue('');
          Reg.CloseKey;
        end;
      end;
    end;

    DeleteKeyRecurse('Software\Classes\' + AExt + '\shell\open');

    if Reg.OpenKey('Software\Classes\' + AExt + '\OpenWithProgids', False) then
    begin
      Reg.DeleteValue(AProgId);
      Reg.CloseKey;
    end;

    if Reg.OpenKey('Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\' + AExt + '\OpenWithProgids', False) then
    begin
      Reg.DeleteValue(AProgId);
      Reg.CloseKey;
    end;

    DeleteKeyRecurse('Software\Classes\SystemFileAssociations\' + AExt + '\shell\AceUtils');
  end;

begin
  AppExe := Application.ExeName;
  ExeTitle := 'Ace''s Utilities';
  CmdStr := '"' + AppExe + '" "%1"';

  Reg := TRegistry.Create(KEY_ALL_ACCESS);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if ARegister then
    begin
      // Clean up stale AceFileSearch registrations if any exist
      DeleteKeyRecurse('Software\Classes\SystemFileAssociations\.txt\shell\AceFileSearch');
      DeleteKeyRecurse('Software\Classes\SystemFileAssociations\.md\shell\AceFileSearch');
      DeleteKeyRecurse('Software\Classes\*\shell\AceFileSearch');

      // 1. Register ProgIDs for markdown and text files
      RegisterProgId('AceUtils.AssocFile.md', 'Markdown Document');
      RegisterProgId('AceUtils.AssocFile.txt', 'Text Document');

      // 2. Associate Extensions (.md, .markdown, .txt)
      AssociateExtension('.md', 'AceUtils.AssocFile.md', 'text/markdown');
      AssociateExtension('.markdown', 'AceUtils.AssocFile.md', 'text/markdown');
      AssociateExtension('.txt', 'AceUtils.AssocFile.txt', 'text/plain');

      // 3. Register Application under HKCU\Software\Classes\Applications\<exe>
      if Reg.OpenKey('Software\Classes\Applications\' + ExtractFileName(AppExe) + '\shell\open\command', True) then
      begin
        Reg.WriteString('', CmdStr);
        Reg.CloseKey;
      end;
      if Reg.OpenKey('Software\Classes\Applications\' + ExtractFileName(AppExe) + '\SupportedTypes', True) then
      begin
        Reg.WriteString('.md', '');
        Reg.WriteString('.markdown', '');
        Reg.WriteString('.txt', '');
        Reg.CloseKey;
      end;

      // 4. Global context menu under *
      if Reg.OpenKey('Software\Classes\*\shell\AceUtils', True) then
      begin
        Reg.WriteString('', 'Open with ' + ExeTitle);
        Reg.WriteString('Icon', AppExe);
        Reg.CloseKey;
      end;
      if Reg.OpenKey('Software\Classes\*\shell\AceUtils\command', True) then
      begin
        Reg.WriteString('', CmdStr);
        Reg.CloseKey;
      end;
    end
    else
    begin
      // 1. Unassociate Extensions
      UnassociateExtension('.md', 'AceUtils.AssocFile.md');
      UnassociateExtension('.markdown', 'AceUtils.AssocFile.md');
      UnassociateExtension('.txt', 'AceUtils.AssocFile.txt');

      // 2. Delete ProgIDs
      DeleteKeyRecurse('Software\Classes\AceUtils.AssocFile.md');
      DeleteKeyRecurse('Software\Classes\AceUtils.AssocFile.txt');

      // 3. Delete Application registration
      DeleteKeyRecurse('Software\Classes\Applications\' + ExtractFileName(AppExe));

      // 4. Delete global context menu
      DeleteKeyRecurse('Software\Classes\*\shell\AceUtils');
      DeleteKeyRecurse('Software\Classes\*\shell\AceFileSearch');
    end;
  finally
    Reg.Free;
  end;

  {$IFDEF WINDOWS}
  SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, nil, nil);
  {$ENDIF}
end;

procedure TfrmMain.btnRegisterAssocClick(Sender: TObject);
var
  Ini: TIniFile;
  IsReg: Boolean;
begin
  Ini := TIniFile.Create(GetIniPath);
  try
    IsReg := Ini.ReadBool('FileAssociations', 'Registered', False);
    if IsReg then
    begin
      if MessageDlg('File Association',
        '"Open with Ace''s Utilities" and file associations are currently enabled.' + sLineBreak +
        'Would you like to REMOVE associations for .txt and .md files?',
        mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      begin
        RegisterFileAssociations(False);
        Ini.WriteBool('FileAssociations', 'Registered', False);
        ShowMessage('File associations and context menu integration removed.');
      end;
    end
    else
    begin
      if MessageDlg('File Association',
        'Would you like to associate .txt and .md files with Ace''s Utilities?' + sLineBreak + sLineBreak +
        'This enables opening .txt and .md files in Ace''s Utilities and overcomes Windows 11 Notepad hijacking.',
        mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      begin
        RegisterFileAssociations(True);
        Ini.WriteBool('FileAssociations', 'Registered', True);
        ShowMessage('File association enabled!' + sLineBreak + '.txt and .md files will now open in Ace''s Utilities.');
      end;
    end;
  finally
    Ini.Free;
  end;
end;

procedure TfrmMain.UpdateTabHighlight;
var
  i: Integer;
  BaseCap: string;
begin
  for i := 0 to PageControl1.PageCount - 1 do
  begin
    BaseCap := CleanTabCaption(PageControl1.Pages[i].Caption);
    if FHighlightActiveTab and (PageControl1.Pages[i] = PageControl1.ActivePage) then
      PageControl1.Pages[i].Caption := '● ' + BaseCap
    else
      PageControl1.Pages[i].Caption := BaseCap;
  end;
end;

procedure TfrmMain.SetTabStyle(AStyle: Integer);
var
  SavedIndex: Integer;
begin
  FTabStyle := AStyle;
  case AStyle of
    1: PageControl1.Style := tsButtons;
    2: PageControl1.Style := tsFlatButtons;
    else
    begin
      FTabStyle := 0;
      PageControl1.Style := tsTabs;
    end;
  end;

  if PageControl1.HandleAllocated then
  begin
    SavedIndex := PageControl1.ActivePageIndex;
    RecreateWnd(PageControl1);
    if (SavedIndex >= 0) and (SavedIndex < PageControl1.PageCount) then
      PageControl1.ActivePageIndex := SavedIndex;
    {$IFDEF WINDOWS}
    if PageControl1.HandleAllocated then
    begin
      SafeAllowDarkModeForWindow(PageControl1.Handle, FDarkMode);
      if FDarkMode then
        SafeSetWindowTheme(PageControl1.Handle, 'DarkMode_Explorer', nil)
      else
        SafeSetWindowTheme(PageControl1.Handle, nil, nil);
      EnsureTabControlSubclassed(PageControl1, SUBCLASS_ID_TAB_MAIN);
    end;
    {$ENDIF}
    PageControl1.Realign;
    PageControl1.Invalidate;
    PageControl1.Repaint;
    Self.Invalidate;
    Self.Repaint;
    Application.ProcessMessages;
  end;

  UpdateTabOptionsMenu;
  SaveAllOptions;
end;

procedure TfrmMain.UpdateTabOptionsMenu;
begin
  if Assigned(miTabStyleTabs) then
    miTabStyleTabs.Checked := (FTabStyle = 0);
  if Assigned(miTabStyleFlat) then
    miTabStyleFlat.Checked := (FTabStyle = 2);
  if Assigned(miTabStyleButtons) then
    miTabStyleButtons.Checked := (FTabStyle = 1);
  if Assigned(miTabHighlightDot) then
    miTabHighlightDot.Checked := FHighlightActiveTab;
  if Assigned(miTabTallHeight) then
    miTabTallHeight.Checked := FTallTabs;

  // Main menu mirror (View > Tab Style)
  if Assigned(miViewTabClassic) then
  begin
    miViewTabClassic.Checked := (FTabStyle = 0);
    miViewTabFlat.Checked := (FTabStyle = 2);
    miViewTabButtons.Checked := (FTabStyle = 1);
    miViewTabDot.Checked := FHighlightActiveTab;
    miViewTabTall.Checked := FTallTabs;
  end;
end;

procedure TfrmMain.btnTabStyleClick(Sender: TObject);
var
  P: TPoint;
begin
  UpdateTabOptionsMenu;
  P.X := 0;
  P.Y := btnTabStyle.Height;
  P := btnTabStyle.ClientToScreen(P);
  popTabOptions.PopUp(P.X, P.Y);
end;

procedure TfrmMain.miTabStyleClick(Sender: TObject);
begin
  if (Sender = miTabStyleButtons) or (Sender = miViewTabButtons) then
    SetTabStyle(1)
  else if (Sender = miTabStyleFlat) or (Sender = miViewTabFlat) then
    SetTabStyle(2)
  else
    SetTabStyle(0);
end;

procedure TfrmMain.miTabHighlightDotClick(Sender: TObject);
begin
  FHighlightActiveTab := not FHighlightActiveTab;
  UpdateTabOptionsMenu;
  UpdateTabHighlight;
  PageControl1.Invalidate;
  PageControl1.Repaint;
  SaveAllOptions;
end;

procedure TfrmMain.miTabTallHeightClick(Sender: TObject);
begin
  FTallTabs := not FTallTabs;
  if FTallTabs then
    PageControl1.TabHeight := 28
  else
    PageControl1.TabHeight := 0;
  PageControl1.Invalidate;
  PageControl1.Repaint;
  Self.Invalidate;
  Self.Repaint;
  Application.ProcessMessages;
  UpdateTabOptionsMenu;
  SaveAllOptions;
end;

procedure TfrmMain.popTabOptionsPopup(Sender: TObject);
begin
  UpdateTabOptionsMenu;
end;

{ ----------------------------------------------------------------------------
  Dark Mode & Modern Theming
  ---------------------------------------------------------------------------- }

function TfrmMain.DetectWindowsDarkMode: Boolean;
var
  Reg: TRegistry;
begin
  Result := True; // Default to dark mode on modern Windows
  Reg := TRegistry.Create(KEY_READ);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly('Software\Microsoft\Windows\CurrentVersion\Themes\Personalize') then
    begin
      if Reg.ValueExists('AppsUseLightTheme') then
        Result := (Reg.ReadInteger('AppsUseLightTheme') = 0);
      Reg.CloseKey;
    end;
  finally
    Reg.Free;
  end;
end;

procedure TfrmMain.SetWindowsTitleBarDark(AForm: TForm; ADark: Boolean);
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
        // 20 = DWMWA_USE_IMMERSIVE_DARK_MODE (Windows 10 19041+ & Windows 11)
        if SetAttr(AForm.Handle, 20, @DwmVal, SizeOf(DwmVal)) <> 0 then
        begin
          // 19 = older Windows 10 fallback
          SetAttr(AForm.Handle, 19, @DwmVal, SizeOf(DwmVal));
        end;
      end;
    finally
      FreeLibrary(DwmDll);
    end;
  end;
  {$ENDIF}
end;

{$IFDEF WINDOWS}
function SafeSetWindowTheme(hwnd: HWND; pszSubAppName: LPCWSTR; pszSubIdList: LPCWSTR): HRESULT;
type
  TSetWindowThemeProc = function(hwnd: HWND; pszSubAppName: LPCWSTR; pszSubIdList: LPCWSTR): HRESULT; stdcall;
var
  hUx: HMODULE;
  pFunc: TSetWindowThemeProc;
begin
  Result := S_FALSE;
  hUx := GetModuleHandle('uxtheme.dll');
  if hUx = 0 then
    hUx := LoadLibrary('uxtheme.dll');
  if hUx <> 0 then
  begin
    pFunc := TSetWindowThemeProc(GetProcAddress(hUx, 'SetWindowTheme'));
    if Assigned(pFunc) then
      Result := pFunc(hwnd, pszSubAppName, pszSubIdList);
  end;
end;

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
        SetAppMode(3); // ForceLight (overrides OS Dark Mode cleanly when user chooses Light)
    end;

    AllowDarkWnd := TAllowDarkModeForWindow(GetProcAddress(hUx, MAKEINTRESOURCE(133)));
    if Assigned(AllowDarkWnd) and (hwnd <> 0) then
      AllowDarkWnd(hwnd, ADark);

    FlushMenus := TFlushMenuThemes(GetProcAddress(hUx, MAKEINTRESOURCE(136)));
    if Assigned(FlushMenus) then
      FlushMenus();
  end;
end;

procedure SafeAllowDarkModeForWindow(hwnd: HWND; ADark: Boolean);
type
  TAllowDarkModeForWindow = function(hwnd: HWND; allow: BOOL): BOOL; stdcall;
var
  hUx: HMODULE;
  AllowDarkWnd: TAllowDarkModeForWindow;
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
  end;
end;

{ Dark menu bar support.
  LCL owner-draws the menu bar items (see TfrmMain.MainMenuBarDrawItem); the
  bar background comes from MENUINFO.hbrBack, and Windows still paints a 1px
  light line between the bar and the client area, which is covered in
  WM_NCPAINT / WM_NCACTIVATE below. }
type
  TAceMenuInfo = record
    cbSize: DWORD;
    fMask: DWORD;
    dwStyle: DWORD;
    cyMax: UINT;
    hbrBack: HBRUSH;
    dwContextHelpID: DWORD;
    dwMenuData: ULONG_PTR;
  end;

  TAceMenuBarInfo = record
    cbSize: DWORD;
    rcBar: Windows.RECT;
    hMenu: HMENU;
    hwndMenu: HWND;
    fFlags: DWORD;
  end;

const
  ACE_MIM_BACKGROUND = $00000002;
  ACE_OBJID_MENU = LONG($FFFFFFFD);

function AceSetMenuInfo(hMenu: HMENU; const lpcmi: TAceMenuInfo): BOOL; stdcall;
  external 'user32.dll' name 'SetMenuInfo';
function AceGetMenuBarInfo(hWnd: HWND; idObject, idItem: LONG; var pmbi: TAceMenuBarInfo): BOOL; stdcall;
  external 'user32.dll' name 'GetMenuBarInfo';

procedure PaintMenuBarBottomLine(hWnd: HWND);
var
  mbi: TAceMenuBarInfo;
  rcClient, rcWindow, rcLine: Windows.RECT;
  DC: HDC;
begin
  if DarkMenuBarBrush = 0 then Exit;
  FillChar(mbi, SizeOf(mbi), 0);
  mbi.cbSize := SizeOf(mbi);
  if not AceGetMenuBarInfo(hWnd, ACE_OBJID_MENU, 0, mbi) then Exit;
  GetClientRect(hWnd, rcClient);
  MapWindowPoints(hWnd, 0, @rcClient, 2);
  GetWindowRect(hWnd, rcWindow);
  OffsetRect(rcClient, -rcWindow.Left, -rcWindow.Top);
  rcLine := rcClient;
  rcLine.Bottom := rcLine.Top;
  rcLine.Top := rcLine.Top - 1;
  DC := GetWindowDC(hWnd);
  if DC <> 0 then
  begin
    FillRect(DC, rcLine, DarkMenuBarBrush);
    ReleaseDC(hWnd, DC);
  end;
end;

function MainFormSubclassProc(hWnd: HWND; uMsg: UINT; wParam: WPARAM; lParam: LPARAM;
  uISubClass: UINT_PTR; dwRefData: DWORD_PTR): LRESULT; stdcall;
var
  frm: TfrmMain;
  PCDS: PCopyDataStruct;
  RecvStr: string;
  FWI: FLASHWINFO;
begin
  frm := TfrmMain(Pointer(dwRefData));
  if frm <> nil then
  begin
    if frm.FDarkMode and ((uMsg = WM_NCPAINT) or (uMsg = WM_NCACTIVATE)) then
    begin
      Result := DefSubclassProc(hWnd, uMsg, wParam, lParam);
      PaintMenuBarBottomLine(hWnd);
      Exit;
    end;

    // Support mouse Back/Forward thumb buttons (WM_APPCOMMAND) in The Real Explorer
    if uMsg = $0319 {WM_APPCOMMAND} then
    begin
      if (frm.PageControl1 <> nil) and (frm.PageControl1.ActivePage = frm.tabExplorer) then
      begin
        case (HiWord(DWORD(lParam)) and $0FFF) of
          1 {APPCOMMAND_BROWSER_BACKWARD}:
            begin
              frm.btnExpBackClick(nil);
              Result := 1;
              Exit;
            end;
          2 {APPCOMMAND_BROWSER_FORWARD}:
            begin
              frm.btnExpForwardClick(nil);
              Result := 1;
              Exit;
            end;
        end;
      end;
    end;

    if uMsg = WM_COPYDATA then
    begin
      PCDS := PCopyDataStruct(Pointer(lParam));
      if (PCDS <> nil) and (PCDS^.dwData = ACE_IPC_MAGIC) and
         (PCDS^.cbData > 0) and (PCDS^.lpData <> nil) then
      begin
        SetLength(RecvStr, PCDS^.cbData div SizeOf(Char));
        Move(PCDS^.lpData^, RecvStr[1], PCDS^.cbData);
        RecvStr := PChar(RecvStr);
        RecvStr := StripPathQuotes(RecvStr);

        if (RecvStr <> '') and (frm.FPendingOpenFiles <> nil) then
        begin
          frm.FPendingOpenFiles.Add(RecvStr);
          Application.QueueAsyncCall(@frm.ProcessPendingOpenFiles, 0);
        end;

        if not frm.Visible then
          frm.Show;
        if frm.WindowState = wsMinimized then
          frm.WindowState := wsNormal;
        Application.Restore;
        frm.Show;
        frm.WindowState := wsNormal;
        frm.BringToFront;

        SetWindowPos(hWnd, HWND_TOPMOST, 0, 0, 0, 0,
          SWP_NOMOVE or SWP_NOSIZE or SWP_SHOWWINDOW);
        SetWindowPos(hWnd, HWND_NOTOPMOST, 0, 0, 0, 0,
          SWP_NOMOVE or SWP_NOSIZE or SWP_SHOWWINDOW);
        SetForegroundWindow(hWnd);
        BringWindowToTop(hWnd);

        Result := 1;
        Exit;
      end;
    end;

    if (WM_ACEUTILS_RESTORE <> 0) and (uMsg = WM_ACEUTILS_RESTORE) then
    begin
      if not frm.Visible then
        frm.Show;
      if frm.WindowState = wsMinimized then
        frm.WindowState := wsNormal;
      Application.Restore;
      frm.Show;
      frm.WindowState := wsNormal;
      frm.BringToFront;

      SetWindowPos(hWnd, HWND_TOPMOST, 0, 0, 0, 0,
        SWP_NOMOVE or SWP_NOSIZE or SWP_SHOWWINDOW);
      SetWindowPos(hWnd, HWND_NOTOPMOST, 0, 0, 0, 0,
        SWP_NOMOVE or SWP_NOSIZE or SWP_SHOWWINDOW);
      SetForegroundWindow(hWnd);
      BringWindowToTop(hWnd);

      FillChar(FWI, SizeOf(FWI), 0);
      FWI.cbSize := SizeOf(FWI);
      FWI.hwnd := hWnd;
      FWI.dwFlags := FLASHW_ALL or FLASHW_TIMERNOFG;
      FWI.uCount := 4;
      FWI.dwTimeout := 0;
      FlashWindowEx(@FWI);

      Result := 1;
      Exit;
    end;
  end;

  Result := DefSubclassProc(hWnd, uMsg, wParam, lParam);
end;

{ The native SysStatus32 size grip (bottom-right drag handle) and Win95-style
  3D panel bevels (when themed off via SetWindowTheme(' ', ' ')) paint bright
  light-mode highlights regardless of Dark Mode. In dark mode, let the control
  paint normally, then paint clean dark top/bottom borders, subtle panel seams,
  and the dark dot-triangle size grip. Native WM_NCHITTEST is untouched. }
function StatusBarGripSubclassProc(hWnd: HWND; uMsg: UINT; wParam: WPARAM; lParam: LPARAM;
  uISubClass: UINT_PTR; dwRefData: DWORD_PTR): LRESULT; stdcall;
const
  ACE_SB_GETRECT = $040A;
var
  frm: TfrmMain;
  rc, rGrip, rDot, rPanel, rLine: Windows.RECT;
  DC: HDC;
  BgBrush, SepBrush, DotBrush: HBRUSH;
  GripSize, DotSize, Pitch, Col, Row, p, PanelCnt: Integer;
begin
  frm := TfrmMain(Pointer(dwRefData));
  if (uMsg = WM_ERASEBKGND) and (frm <> nil) and frm.FDarkMode then
  begin
    GetClientRect(hWnd, rc);
    BgBrush := CreateSolidBrush(ColorToRGB(frm.StatusBar1.Color));
    Windows.FillRect(HDC(wParam), rc, BgBrush);
    DeleteObject(BgBrush);
    Result := 1;
    Exit;
  end;

  Result := DefSubclassProc(hWnd, uMsg, wParam, lParam);
  if (uMsg <> WM_PAINT) or (frm = nil) or (not frm.FDarkMode) then
    Exit;

  GetClientRect(hWnd, rc);
  if (rc.Right <= rc.Left) or (rc.Bottom <= rc.Top) then Exit;

  DC := GetDC(hWnd);
  if DC = 0 then Exit;
  BgBrush := CreateSolidBrush(ColorToRGB(frm.StatusBar1.Color));
  SepBrush := CreateSolidBrush($003C3834);
  DotBrush := CreateSolidBrush($00787878);
  try
    // Replace bright top/bottom/left/right Win95 3D sunken edges with clean dark chrome
    rLine := rc; rLine.Bottom := rLine.Top + 1;
    Windows.FillRect(DC, rLine, SepBrush);
    rLine := rc; rLine.Top := rc.Top + 1; rLine.Bottom := rc.Top + 3;
    Windows.FillRect(DC, rLine, BgBrush);
    rLine := rc; rLine.Top := rc.Bottom - 2;
    Windows.FillRect(DC, rLine, BgBrush);
    rLine := rc; rLine.Right := rc.Left + 2;
    Windows.FillRect(DC, rLine, BgBrush);

    // Cover bright 3D sunken panel seam borders with clean dark dividers
    PanelCnt := frm.StatusBar1.Panels.Count;
    for p := 0 to PanelCnt - 1 do
    begin
      FillChar(rPanel, SizeOf(rPanel), 0);
      if Windows.SendMessage(hWnd, ACE_SB_GETRECT, PtrUInt(p), PtrInt(@rPanel)) <> 0 then
      begin
        // Clear 2px top/bottom inside/around panel bevel
        rLine.Left := rPanel.Left - 2;
        rLine.Right := rPanel.Right + 2;
        rLine.Top := rPanel.Top - 1;
        rLine.Bottom := rPanel.Top + 1;
        Windows.FillRect(DC, rLine, BgBrush);

        rLine.Top := rPanel.Bottom - 1;
        rLine.Bottom := rc.Bottom;
        Windows.FillRect(DC, rLine, BgBrush);

        // Cover the 3D seam between this panel and the next
        rLine.Left := rPanel.Right - 1;
        rLine.Right := rPanel.Right + 3;
        rLine.Top := rc.Top + 1;
        rLine.Bottom := rc.Bottom;
        Windows.FillRect(DC, rLine, BgBrush);

        // Draw subtle 1px dark vertical divider between panels
        if p < PanelCnt - 1 then
        begin
          rLine.Left := rPanel.Right;
          rLine.Right := rPanel.Right + 1;
          rLine.Top := rc.Top + 4;
          rLine.Bottom := rc.Bottom - 4;
          Windows.FillRect(DC, rLine, SepBrush);
        end;
      end;
    end;

    // Paint dark dot-triangle size grip when not maximized
    if frm.StatusBar1.SizeGrip and (frm.WindowState <> wsMaximized) then
    begin
      GripSize := rc.Bottom - rc.Top;
      if GripSize > 0 then
      begin
        rGrip := rc;
        rGrip.Top := rc.Top + 1;
        rGrip.Left := rc.Right - GripSize;
        Windows.FillRect(DC, rGrip, BgBrush);
        // Six dots in a bottom-right triangle, scaled with the bar height (DPI)
        DotSize := Max(2, GripSize div 11);
        Pitch := DotSize * 2;
        for Row := 0 to 2 do
          for Col := 0 to 2 do
            if Col + Row >= 2 then
            begin
              rDot.Right := rc.Right - DotSize div 2 - (2 - Col) * Pitch;
              rDot.Bottom := rc.Bottom - DotSize div 2 - (2 - Row) * Pitch;
              rDot.Left := rDot.Right - DotSize;
              rDot.Top := rDot.Bottom - DotSize;
              Windows.FillRect(DC, rDot, DotBrush);
            end;
      end;
    end;
  finally
    DeleteObject(DotBrush);
    DeleteObject(SepBrush);
    DeleteObject(BgBrush);
    ReleaseDC(hWnd, DC);
  end;
end;

function ListViewHeaderSubclassProc(hWnd: HWND; uMsg: UINT; wParam: WPARAM; lParam: LPARAM;
  uISubClass: UINT_PTR; dwRefData: DWORD_PTR): LRESULT; stdcall;
var
  pnmh: PNMHDR;
  lpcd: PNMCUSTOMDRAW;
  hHdr: HWND;
  frm: TfrmMain;
  HdItem: HDITEMW;
  Buf: array[0..255] of WideChar;
  hHeaderBrush, hBorderBrush: HBRUSH;
  TextRc, LineRc: Windows.RECT;
  DrawFlags: UINT;
  hFont, OldFont: HGDIOBJ;
begin
  if uMsg = WM_NOTIFY then
  begin
    pnmh := PNMHDR(Pointer(lParam));
    if (pnmh <> nil) and (Integer(pnmh^.code) = -12) then
    begin
      hHdr := ListView_GetHeader(hWnd);
      if (hHdr <> 0) and (pnmh^.hwndFrom = hHdr) then
      begin
        frm := TfrmMain(Pointer(dwRefData));
        if (frm <> nil) and frm.FDarkMode then
        begin
          lpcd := PNMCUSTOMDRAW(Pointer(lParam));
          case lpcd^.dwDrawStage of
            CDDS_PREPAINT:
            begin
              // Paint the entire header background to cover any empty space past the last column
              hHeaderBrush := CreateSolidBrush($0024211E);
              Windows.FillRect(lpcd^.hdc, lpcd^.rc, hHeaderBrush);
              DeleteObject(hHeaderBrush);

              // Bottom border line across whole header
              LineRc := lpcd^.rc;
              LineRc.Top := LineRc.Bottom - 1;
              hBorderBrush := CreateSolidBrush($003C3834);
              Windows.FillRect(lpcd^.hdc, LineRc, hBorderBrush);
              DeleteObject(hBorderBrush);

              Result := CDRF_NOTIFYITEMDRAW;
              Exit;
            end;
            CDDS_ITEMPREPAINT:
            begin
              // Paint background accounting for hover/pressed states
              if (lpcd^.uItemState and CDIS_SELECTED) <> 0 then
                hHeaderBrush := CreateSolidBrush($001B1816)
              else if (lpcd^.uItemState and CDIS_HOT) <> 0 then
                hHeaderBrush := CreateSolidBrush($00322E2A)
              else
                hHeaderBrush := CreateSolidBrush($0025211E);

              Windows.FillRect(lpcd^.hdc, lpcd^.rc, hHeaderBrush);
              DeleteObject(hHeaderBrush);

              // Subtle right separator line
              LineRc := lpcd^.rc;
              LineRc.Left := LineRc.Right - 1;
              hBorderBrush := CreateSolidBrush($003C3834);
              Windows.FillRect(lpcd^.hdc, LineRc, hBorderBrush);
              // Bottom separator line
              LineRc := lpcd^.rc;
              LineRc.Top := LineRc.Bottom - 1;
              Windows.FillRect(lpcd^.hdc, LineRc, hBorderBrush);
              DeleteObject(hBorderBrush);

              // Retrieve column text and format from header
              FillChar(Buf, SizeOf(Buf), 0);
              FillChar(HdItem, SizeOf(HdItem), 0);
              HdItem.mask := HDI_TEXT or HDI_FORMAT;
              HdItem.pszText := @Buf[0];
              HdItem.cchTextMax := High(Buf);
              Windows.SendMessageW(hHdr, HDM_GETITEM_W, PtrUInt(lpcd^.dwItemSpec), PtrInt(@HdItem));

              SetBkMode(lpcd^.hdc, Windows.TRANSPARENT);
              SetTextColor(lpcd^.hdc, $00F0F0F0); // Crisp light silver header title

              hFont := HGDIOBJ(Pointer(SendMessage(hHdr, WM_GETFONT, 0, 0)));
              if hFont <> 0 then
                OldFont := SelectObject(lpcd^.hdc, hFont)
              else
                OldFont := SelectObject(lpcd^.hdc, GetStockObject(DEFAULT_GUI_FONT));

              TextRc := lpcd^.rc;
              Inc(TextRc.Left, 6);
              Dec(TextRc.Right, 6);

              DrawFlags := DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS;
              if (HdItem.fmt and HDF_RIGHT) <> 0 then
                DrawFlags := DrawFlags or DT_RIGHT
              else if (HdItem.fmt and HDF_CENTER) <> 0 then
                DrawFlags := DrawFlags or DT_CENTER
              else
                DrawFlags := DrawFlags or DT_LEFT;

              DrawTextW(lpcd^.hdc, Buf, -1, @TextRc, DrawFlags);

              if OldFont <> 0 then
                SelectObject(lpcd^.hdc, OldFont);

              Result := CDRF_SKIPDEFAULT;
              Exit;
            end;
          end;
        end;
      end;
    end;
  end;

  Result := DefSubclassProc(hWnd, uMsg, wParam, lParam);
end;

{ Parent WM_NOTIFY subclass for ListViews (lvResults, ShellListViewExplorer,
  lvMemory, lvContextMenu).
  CRITICAL: LCL's win32wscustomlistview.inc unconditionally overwrites
  DrawInfo^.clrTextBk := ColorToRGB(ALV.Canvas.Brush.Color) whenever
  OnCustomDrawItem / OnCustomDrawSubItem are assigned, which breaks
  DarkMode_Explorer's alpha-buffered selection highlights and punches opaque
  #000000 boxes behind every cell's text. By detaching LCL's events and handling
  NM_CUSTOMDRAW directly here with clrTextBk := CLR_NONE ($FFFFFFFF), native
  Windows row hover, focused selection, and unfocused selection render
  seamlessly across the full row with crisp high-contrast text in every column. }
function ListViewParentSubclassProc(hWnd: HWND; uMsg: UINT; wParam: WPARAM; lParam: LPARAM;
  uISubClass: UINT_PTR; dwRefData: DWORD_PTR): LRESULT; stdcall;
const
  ACE_LVM_GETITEMSTATE = $102C;
  ACE_LVIS_SELECTED    = $0002;
  ACE_CLR_NONE         = COLORREF($FFFFFFFF);
var
  pnmh: PNMHDR;
  lvcd: PNMLVCustomDraw;
  frm: TfrmMain;
  IsTargetLV, IsCtx, IsSel, IsStale: Boolean;
begin
  if uMsg = WM_NOTIFY then
  begin
    pnmh := PNMHDR(Pointer(lParam));
    if (pnmh <> nil) and (Integer(pnmh^.code) = -12 {NM_CUSTOMDRAW}) then
    begin
      frm := TfrmMain(Pointer(dwRefData));
      if frm <> nil then
      begin
        IsCtx := frm.lvContextMenu.HandleAllocated and (pnmh^.hwndFrom = frm.lvContextMenu.Handle);
        IsTargetLV := IsCtx or
          (frm.lvResults.HandleAllocated and (pnmh^.hwndFrom = frm.lvResults.Handle)) or
          (frm.ShellListViewExplorer.HandleAllocated and (pnmh^.hwndFrom = frm.ShellListViewExplorer.Handle)) or
          (frm.lvMemory.HandleAllocated and (pnmh^.hwndFrom = frm.lvMemory.Handle));

        if IsTargetLV then
        begin
          // In Light Mode, leave non-ContextMenu ListViews 100% pure native Windows Explorer
          if (not frm.FDarkMode) and (not IsCtx) then
          begin
            Result := CDRF_DODEFAULT;
            Exit;
          end;

          lvcd := PNMLVCustomDraw(Pointer(lParam));
          case lvcd^.nmcd.dwDrawStage of
            CDDS_PREPAINT:
              begin
                Result := CDRF_NOTIFYITEMDRAW;
                Exit;
              end;
            CDDS_ITEMPREPAINT:
              begin
                if frm.FDarkMode then
                begin
                  Result := CDRF_NOTIFYSUBITEMDRAW;
                  Exit;
                end
                else
                begin
                  // Light Mode Context Menu: tint STALE rows crimson with transparent text bg
                  if IsCtx and frm.IsContextMenuRowStale(Integer(lvcd^.nmcd.dwItemSpec)) then
                  begin
                    lvcd^.clrText := $000000C8;
                    lvcd^.clrTextBk := ACE_CLR_NONE;
                    Result := CDRF_NEWFONT;
                  end
                  else
                    Result := CDRF_DODEFAULT;
                  Exit;
                end;
              end;
            CDDS_ITEMPREPAINT or CDDS_SUBITEM:
              begin
                // Always keep text background transparent so full-row highlight has ZERO cell cutouts
                lvcd^.clrTextBk := ACE_CLR_NONE;

                // Query authoritative row selection state (uItemState often omits CDIS_SELECTED on subitems)
                IsSel := (Windows.SendMessage(pnmh^.hwndFrom, ACE_LVM_GETITEMSTATE,
                           PtrUInt(lvcd^.nmcd.dwItemSpec), PtrInt(ACE_LVIS_SELECTED)) and ACE_LVIS_SELECTED) <> 0;
                IsStale := IsCtx and frm.IsContextMenuRowStale(Integer(lvcd^.nmcd.dwItemSpec));

                if IsStale then
                begin
                  if IsSel then
                    lvcd^.clrText := $00B8B8FF  // Bright legible light-coral on selection
                  else
                    lvcd^.clrText := $008080FF; // Crisp coral-red on dark background
                end
                else if IsSel then
                  lvcd^.clrText := $00FFFFFF    // Crisp white across ALL columns on selected row
                else if lvcd^.iSubItem = 0 then
                  lvcd^.clrText := $00F0F0F0    // Primary item column
                else
                  lvcd^.clrText := $00D0D0D0;   // Metadata subitems

                Result := CDRF_NEWFONT;
                Exit;
              end;
          end;
        end;
      end;
    end;
  end;

  Result := DefSubclassProc(hWnd, uMsg, wParam, lParam);
end;

{ Custom dark-mode painter for SysTabControl32 (PageControl1 and pcAboutInfo).
  Win32 SysTabControl32 has no native dark visual style; in dark mode we paint
  clean charcoal tabs with icons, hover states, and an active accent bar, while
  in light mode we pass straight through to native Windows rendering. }
type
  TAceTCItemW = record
    mask: UINT;
    dwState: DWORD;
    dwStateMask: DWORD;
    pszText: PWideChar;
    cchTextMax: Integer;
    iImage: Integer;
    lParam: LPARAM;
  end;

function TabControlDarkSubclassProc(hWnd: HWND; uMsg: UINT; wParam: WPARAM; lParam: LPARAM;
  uISubClass: UINT_PTR; dwRefData: DWORD_PTR): LRESULT; stdcall;
const
  ACE_TCM_GETIMAGELIST = $1302;
  ACE_TCM_GETITEMCOUNT = $1304;
  ACE_TCM_GETITEMRECT  = $130A;
  ACE_TCM_GETCURSEL    = $130B;
  ACE_TCM_GETITEMW     = $133C;
  ACE_TCIF_TEXT        = $0001;
  ACE_TCIF_IMAGE       = $0002;
  ACE_DT_HIDEPREFIX    = $00100000;
  DARK_TAB_STRIP_BG    = $001C1917;
  DARK_TAB_NORMAL_BG   = $0023201D;
  DARK_TAB_HOT_BG      = $00322E2A;
  DARK_TAB_ACTIVE_BG   = $002D2925;
  DARK_TAB_BORDER      = $003C3834;
  DARK_TAB_ACTIVE_BDR  = $00504A44;
  DARK_TAB_ACCENT      = $00D69C56; // Steel blue accent bar on active tab
  DARK_TAB_TEXT        = $00C2C2C2;
  DARK_TAB_HOT_TEXT    = $00F0F0F0;
  DARK_TAB_ACTIVE_TEXT = $00FFFFFF;
var
  frm: TfrmMain;
  PS: PAINTSTRUCT;
  ClientRc, TabRc, FillRc, LineRc, TextRc, CalcRc, StripRc: Windows.RECT;
  MemDC: HDC;
  MemBmp, OldBmp: HBITMAP;
  hFillBrush, hBorderBrush, hAccentBrush: HBRUSH;
  hFont, OldFont: HGDIOBJ;
  hImgList: HIMAGELIST;
  TabCount, CurSel, HotIdx, OldHot, i, IconW, IconH, TextW, TotalW, DrawX, IconY: Integer;
  Pt: Windows.TPoint;
  TME: TTrackMouseEvent;
  Item: TAceTCItemW;
  Buf: array[0..255] of WideChar;
  StripBottom: Integer;
  IsButtonStyle: Boolean;
begin
  frm := TfrmMain(Pointer(dwRefData));
  if (frm = nil) or (not frm.FDarkMode) then
  begin
    Result := DefSubclassProc(hWnd, uMsg, wParam, lParam);
    Exit;
  end;

  case uMsg of
    WM_ERASEBKGND:
      begin
        // CRITICAL: Always invoke DefSubclassProc first so Lazarus LCL's
        // win32callback.inc DoMsgEraseBkgnd pops any pending ecDiscard entry
        // pushed by a child TTabSheet onto the global EraseBkgndStack!
        Result := DefSubclassProc(hWnd, uMsg, wParam, lParam);
        if Result <> 0 then
        begin
          GetClientRect(hWnd, ClientRc);
          hFillBrush := CreateSolidBrush(DARK_TAB_STRIP_BG);
          Windows.FillRect(HDC(wParam), ClientRc, hFillBrush);
          DeleteObject(hFillBrush);
          Result := 1;
        end;
        Exit;
      end;

    $0318 {WM_PRINTCLIENT}:
      begin
        // Called by UxTheme DrawThemeParentBackground for child panels/labels on TabSheets;
        // paint dark panel charcoal instead of native light TABP_BODY white!
        GetClientRect(hWnd, ClientRc);
        hFillBrush := CreateSolidBrush($0024211E);
        Windows.FillRect(HDC(wParam), ClientRc, hFillBrush);
        DeleteObject(hFillBrush);
        Result := 0;
        Exit;
      end;

    WM_MOUSEMOVE:
      begin
        FillChar(TME, SizeOf(TME), 0);
        TME.cbSize := SizeOf(TME);
        TME.dwFlags := TME_LEAVE;
        TME.hwndTrack := hWnd;
        Windows.TrackMouseEvent(@TME);

        Pt.X := SmallInt(lParam and $FFFF);
        Pt.Y := SmallInt((lParam shr 16) and $FFFF);
        TabCount := Windows.SendMessage(hWnd, ACE_TCM_GETITEMCOUNT, 0, 0);
        HotIdx := -1;
        StripBottom := 36;
        for i := 0 to TabCount - 1 do
        begin
          if Windows.SendMessage(hWnd, ACE_TCM_GETITEMRECT, PtrUInt(i), PtrInt(@TabRc)) <> 0 then
          begin
            if TabRc.Bottom + 4 > StripBottom then
              StripBottom := TabRc.Bottom + 4;
            if PtInRect(TabRc, Pt) then
              HotIdx := i;
          end;
        end;
        OldHot := Integer(GetProp(hWnd, 'AceTabHot')) - 1;
        if HotIdx <> OldHot then
        begin
          SetProp(hWnd, 'AceTabHot', HANDLE(PtrInt(HotIdx + 1)));
          GetClientRect(hWnd, StripRc);
          StripRc.Bottom := StripBottom;
          InvalidateRect(hWnd, @StripRc, False);
        end;
      end;

    WM_MOUSELEAVE:
      begin
        OldHot := Integer(GetProp(hWnd, 'AceTabHot')) - 1;
        if OldHot <> -1 then
        begin
          SetProp(hWnd, 'AceTabHot', 0);
          GetClientRect(hWnd, StripRc);
          StripRc.Bottom := 48;
          InvalidateRect(hWnd, @StripRc, False);
        end;
      end;

    WM_PAINT:
      begin
        BeginPaint(hWnd, PS);
        try
          GetClientRect(hWnd, ClientRc);
          if (ClientRc.Right > ClientRc.Left) and (ClientRc.Bottom > ClientRc.Top) then
          begin
            MemDC := CreateCompatibleDC(PS.hdc);
            MemBmp := CreateCompatibleBitmap(PS.hdc, ClientRc.Right - ClientRc.Left, ClientRc.Bottom - ClientRc.Top);
            OldBmp := SelectObject(MemDC, MemBmp);
            try
              // Base fill for the tab strip & frame
              hFillBrush := CreateSolidBrush(DARK_TAB_STRIP_BG);
              Windows.FillRect(MemDC, ClientRc, hFillBrush);
              DeleteObject(hFillBrush);

              TabCount := Windows.SendMessage(hWnd, ACE_TCM_GETITEMCOUNT, 0, 0);
              CurSel := Windows.SendMessage(hWnd, ACE_TCM_GETCURSEL, 0, 0);
              hImgList := HIMAGELIST(Windows.SendMessage(hWnd, ACE_TCM_GETIMAGELIST, 0, 0));
              HotIdx := Integer(GetProp(hWnd, 'AceTabHot')) - 1;
              IsButtonStyle := (GetWindowLong(hWnd, GWL_STYLE) and TCS_BUTTONS) <> 0;

              hFont := HGDIOBJ(Pointer(Windows.SendMessage(hWnd, WM_GETFONT, 0, 0)));
              if hFont <> 0 then
                OldFont := SelectObject(MemDC, hFont)
              else
                OldFont := SelectObject(MemDC, GetStockObject(DEFAULT_GUI_FONT));

              // Determine strip bottom so we can draw a clean horizontal baseline under all tabs
              StripBottom := 0;
              for i := 0 to TabCount - 1 do
                if Windows.SendMessage(hWnd, ACE_TCM_GETITEMRECT, PtrUInt(i), PtrInt(@TabRc)) <> 0 then
                  if TabRc.Bottom > StripBottom then
                    StripBottom := TabRc.Bottom;

              hBorderBrush := CreateSolidBrush(DARK_TAB_BORDER);
              hAccentBrush := CreateSolidBrush(DARK_TAB_ACCENT);
              try
                if StripBottom > 0 then
                begin
                  LineRc := ClientRc;
                  LineRc.Top := StripBottom;
                  LineRc.Bottom := StripBottom + 1;
                  Windows.FillRect(MemDC, LineRc, hBorderBrush);
                end;

                SetBkMode(MemDC, Windows.TRANSPARENT);

                for i := 0 to TabCount - 1 do
                begin
                  if Windows.SendMessage(hWnd, ACE_TCM_GETITEMRECT, PtrUInt(i), PtrInt(@TabRc)) = 0 then
                    Continue;

                  FillRc := TabRc;
                  if IsButtonStyle then
                    InflateRect(FillRc, -1, -1)
                  else if i = CurSel then
                  begin
                    // Active classic tab connects seamlessly to the content area below
                    Inc(FillRc.Bottom, 1);
                  end;

                  // Tab fill
                  if i = CurSel then
                    hFillBrush := CreateSolidBrush(DARK_TAB_ACTIVE_BG)
                  else if i = HotIdx then
                    hFillBrush := CreateSolidBrush(DARK_TAB_HOT_BG)
                  else
                    hFillBrush := CreateSolidBrush(DARK_TAB_NORMAL_BG);
                  Windows.FillRect(MemDC, FillRc, hFillBrush);
                  DeleteObject(hFillBrush);

                  // Subtle dark border around tab
                  if i = CurSel then
                  begin
                    DeleteObject(hBorderBrush);
                    hBorderBrush := CreateSolidBrush(DARK_TAB_ACTIVE_BDR);
                  end;
                  // Left border
                  LineRc := FillRc; LineRc.Right := LineRc.Left + 1;
                  Windows.FillRect(MemDC, LineRc, hBorderBrush);
                  // Right border
                  LineRc := FillRc; LineRc.Left := LineRc.Right - 1;
                  Windows.FillRect(MemDC, LineRc, hBorderBrush);
                  // Top border (or crisp 2px accent bar on selected tab!)
                  if i = CurSel then
                  begin
                    LineRc := FillRc; LineRc.Bottom := LineRc.Top + 2;
                    Windows.FillRect(MemDC, LineRc, hAccentBrush);
                  end
                  else
                  begin
                    LineRc := FillRc; LineRc.Bottom := LineRc.Top + 1;
                    Windows.FillRect(MemDC, LineRc, hBorderBrush);
                  end;
                  // Bottom border for button styles or inactive tabs
                  if IsButtonStyle or (i <> CurSel) then
                  begin
                    LineRc := FillRc; LineRc.Top := LineRc.Bottom - 1;
                    Windows.FillRect(MemDC, LineRc, hBorderBrush);
                  end;
                  if i = CurSel then
                  begin
                    DeleteObject(hBorderBrush);
                    hBorderBrush := CreateSolidBrush(DARK_TAB_BORDER);
                  end;

                  // Query tab text & icon index
                  FillChar(Buf, SizeOf(Buf), 0);
                  FillChar(Item, SizeOf(Item), 0);
                  Item.mask := ACE_TCIF_TEXT or ACE_TCIF_IMAGE;
                  Item.pszText := @Buf[0];
                  Item.cchTextMax := High(Buf);
                  Item.iImage := -1;
                  Windows.SendMessageW(hWnd, ACE_TCM_GETITEMW, PtrUInt(i), PtrInt(@Item));

                  if i = CurSel then
                    SetTextColor(MemDC, DARK_TAB_ACTIVE_TEXT)
                  else if i = HotIdx then
                    SetTextColor(MemDC, DARK_TAB_HOT_TEXT)
                  else
                    SetTextColor(MemDC, DARK_TAB_TEXT);

                  IconW := 0;
                  IconH := 0;
                  if (hImgList <> 0) and (Item.iImage >= 0) then
                    ImageList_GetIconSize(hImgList, IconW, IconH);

                  // Measure text to center icon + label cleanly inside the tab
                  CalcRc := FillRc;
                  DrawTextW(MemDC, Buf, -1, @CalcRc, DT_CALCRECT or DT_SINGLELINE or ACE_DT_HIDEPREFIX);
                  TextW := CalcRc.Right - CalcRc.Left;

                  if (IconW > 0) and (IconH > 0) then
                  begin
                    TotalW := IconW + 5 + TextW;
                    DrawX := FillRc.Left + Max(6, ((FillRc.Right - FillRc.Left) - TotalW) div 2);
                    IconY := FillRc.Top + ((FillRc.Bottom - FillRc.Top) - IconH) div 2;
                    ImageList_Draw(hImgList, Item.iImage, MemDC, DrawX, IconY, ILD_TRANSPARENT);

                    TextRc := FillRc;
                    TextRc.Left := DrawX + IconW + 5;
                    Dec(TextRc.Right, 4);
                    DrawTextW(MemDC, Buf, -1, @TextRc,
                      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or ACE_DT_HIDEPREFIX);
                  end
                  else
                  begin
                    TextRc := FillRc;
                    Inc(TextRc.Left, 6);
                    Dec(TextRc.Right, 6);
                    DrawTextW(MemDC, Buf, -1, @TextRc,
                      DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or ACE_DT_HIDEPREFIX);
                  end;
                end;
              finally
                DeleteObject(hAccentBrush);
                DeleteObject(hBorderBrush);
              end;

              if OldFont <> 0 then
                SelectObject(MemDC, OldFont);

              BitBlt(PS.hdc, PS.rcPaint.Left, PS.rcPaint.Top,
                PS.rcPaint.Right - PS.rcPaint.Left, PS.rcPaint.Bottom - PS.rcPaint.Top,
                MemDC, PS.rcPaint.Left, PS.rcPaint.Top, SRCCOPY);
            finally
              SelectObject(MemDC, OldBmp);
              DeleteObject(MemBmp);
              DeleteDC(MemDC);
            end;
          end;
        finally
          EndPaint(hWnd, PS);
        end;
        Result := 0;
        Exit;
      end;
  end;

  Result := DefSubclassProc(hWnd, uMsg, wParam, lParam);
end;

{ Covers the bright Win32 COLOR_BTNFACE dead corner between horizontal and
  vertical scrollbars on LCL custom-drawn TreeViews in Dark Mode. }
function TreeViewDarkCornerSubclassProc(hWnd: HWND; uMsg: UINT; wParam: WPARAM; lParam: LPARAM;
  uISubClass: UINT_PTR; dwRefData: DWORD_PTR): LRESULT; stdcall;
var
  frm: TfrmMain;
  Style: LONG;
  WndRc, CornerRc: Windows.RECT;
  DC: HDC;
  hCornerBrush: HBRUSH;
  CxV, CyH, Bdr: Integer;
begin
  Result := DefSubclassProc(hWnd, uMsg, wParam, lParam);
  frm := TfrmMain(Pointer(dwRefData));
  if (uMsg <> WM_NCPAINT) or (frm = nil) or (not frm.FDarkMode) then
    Exit;

  Style := GetWindowLong(hWnd, GWL_STYLE);
  if (Style and (WS_HSCROLL or WS_VSCROLL)) <> (WS_HSCROLL or WS_VSCROLL) then
    Exit;

  GetWindowRect(hWnd, WndRc);
  CxV := GetSystemMetrics(SM_CXVSCROLL);
  CyH := GetSystemMetrics(SM_CYHSCROLL);
  if (GetWindowLong(hWnd, GWL_EXSTYLE) and WS_EX_CLIENTEDGE) <> 0 then
    Bdr := GetSystemMetrics(SM_CXEDGE)
  else if (Style and WS_BORDER) <> 0 then
    Bdr := GetSystemMetrics(SM_CXBORDER)
  else
    Bdr := 0;

  CornerRc.Right := (WndRc.Right - WndRc.Left) - Bdr;
  CornerRc.Bottom := (WndRc.Bottom - WndRc.Top) - Bdr;
  CornerRc.Left := CornerRc.Right - CxV;
  CornerRc.Top := CornerRc.Bottom - CyH;
  if (CornerRc.Right <= CornerRc.Left) or (CornerRc.Bottom <= CornerRc.Top) then
    Exit;

  DC := GetWindowDC(hWnd);
  if DC <> 0 then
  begin
    hCornerBrush := CreateSolidBrush($002D2925);
    Windows.FillRect(DC, CornerRc, hCornerBrush);
    DeleteObject(hCornerBrush);
    ReleaseDC(hWnd, DC);
  end;
end;

{ Recursively applies native Windows 10/11 DarkMode_Explorer / DarkMode_CFD
  visual themes to standard Win32 child controls (buttons, comboboxes, edits,
  memos, checkboxes, SynEdit scrollbars) without creating unallocated handles. }
procedure ApplyWin32ChildControlThemes(AParent: TWinControl; ADark: Boolean);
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

    if WC.HandleAllocated then
    begin
      if WC is TCustomComboBox then
      begin
        SafeAllowDarkModeForWindow(WC.Handle, ADark);
        if ADark then
          SafeSetWindowTheme(WC.Handle, 'DarkMode_CFD', nil)
        else
          SafeSetWindowTheme(WC.Handle, nil, nil);
        Windows.SendMessage(WC.Handle, $031A {WM_THEMECHANGED}, 0, 0);
        WC.Invalidate;
      end
      else if (WC is TButton) or (WC is TCustomCheckBox) or
              (WC is TCustomEdit) or (WC is TSynEdit) then
      begin
        SafeAllowDarkModeForWindow(WC.Handle, ADark);
        if ADark then
          SafeSetWindowTheme(WC.Handle, 'DarkMode_Explorer', nil)
        else
          SafeSetWindowTheme(WC.Handle, nil, nil);
        Windows.SendMessage(WC.Handle, $031A {WM_THEMECHANGED}, 0, 0);
        WC.Invalidate;
      end;
    end;

    // Recurse into containers (panels, tabsheets, nested pagecontrols)
    if (WC is TCustomPanel) or (WC is TTabSheet) or (WC is TPageControl) then
      ApplyWin32ChildControlThemes(WC, ADark);
  end;
end;
{$ENDIF}

procedure ApplyCheckBoxTheme(ACB: TCheckBox; ADark: Boolean; APanelColor, ATextColor: TColor);
begin
  if ACB = nil then Exit;
  ACB.ParentColor := False;
  ACB.ParentFont := False;
  ACB.Color := APanelColor;
  ACB.Font.Color := ATextColor;
  {$IFDEF WINDOWS}
  if ACB.HandleAllocated then
  begin
    SafeAllowDarkModeForWindow(ACB.Handle, ADark);
    if ADark then
      SafeSetWindowTheme(ACB.Handle, 'DarkMode_Explorer', nil)
    else
      SafeSetWindowTheme(ACB.Handle, nil, nil);
  end;
  {$ENDIF}
end;

procedure ApplyLabelTheme(ALbl: TLabel; ATextColor: TColor);
begin
  if ALbl = nil then Exit;
  ALbl.ParentFont := False;
  ALbl.Font.Color := ATextColor;
end;

procedure TfrmMain.LinkedLabelClick(Sender: TObject);
var
  CB: TCheckBox;
begin
  if (Sender is TLabel) and (TLabel(Sender).Tag <> 0) then
  begin
    CB := TCheckBox(Pointer(TLabel(Sender).Tag));
    if Assigned(CB) and CB.Enabled then
    begin
      CB.Checked := not CB.Checked;
      if CB.CanFocus then
        CB.SetFocus;
    end;
  end;
end;

procedure TfrmMain.EnsureCheckBoxLabels;
  procedure AttachLabel(ACB: TCheckBox);
  var
    Lbl: TLabel;
    OrigLeft: Integer;
    OrigAnchors: TAnchors;
  begin
    if ACB = nil then Exit;
    if ACB.Tag = 9999 then Exit; // already attached
    if ACB.Caption = '' then Exit;

    OrigLeft := ACB.Left;
    OrigAnchors := ACB.Anchors;

    Lbl := TLabel.Create(Self);
    Lbl.Parent := ACB.Parent;
    Lbl.Caption := ACB.Caption;
    Lbl.Font.Assign(ACB.Font);
    Lbl.ParentFont := False;
    Lbl.Cursor := crDefault;
    Lbl.Layout := tlCenter;
    Lbl.AutoSize := True;
    Lbl.Tag := PtrInt(Pointer(ACB));
    Lbl.OnClick := @LinkedLabelClick;
    Lbl.OnDblClick := @LinkedLabelClick;

    // Temporarily anchor top-left so changing Width does not shift Left when akRight is present
    ACB.Anchors := [akTop, akLeft];
    ACB.Caption := '';
    ACB.Width := Scale96ToForm(18);
    ACB.Left := OrigLeft;
    ACB.Anchors := OrigAnchors;

    Lbl.AnchorSide[akLeft].Control := ACB;
    Lbl.AnchorSide[akLeft].Side := asrRight;
    Lbl.BorderSpacing.Left := 4;
    Lbl.AnchorSide[akTop].Control := ACB;
    Lbl.AnchorSide[akTop].Side := asrCenter;
    Lbl.Anchors := [akTop, akLeft];

    SetLength(FCheckBoxLabels, Length(FCheckBoxLabels) + 1);
    FCheckBoxLabels[High(FCheckBoxLabels)] := Lbl;

    ACB.Tag := 9999;
  end;
begin
  AttachLabel(cbSubfolders);
  AttachLabel(cbCaseSensitive);
  AttachLabel(cbIncludeFolders);
  AttachLabel(cbEnablePreview);
  AttachLabel(cbExpPreviewAlways);
  AttachLabel(cbRunInTray);
  AttachLabel(cbWordWrap);
  AttachLabel(cbReplaceAITells);
  AttachLabel(cbFormatHTML);
  AttachLabel(cbMatchCase);
  AttachLabel(cbWholeWord);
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

procedure TfrmMain.ApplyTheme(ADark: Boolean);
var
  BgColor, PanelColor, EditBg, TextColor, GutterBg, HeaderBg: TColor;
  i: Integer;
  LockRedraw: Boolean;
begin
  FDarkMode := ADark;

  // Reset cached themed handles so every control updates cleanly on mode toggle
  FThemedLVResults := 0;
  FThemedLVExplorer := 0;
  FThemedLVMemory := 0;
  FThemedLVContext := 0;
  FThemedTVSearch := 0;
  FThemedTVExplorer := 0;
  for i := Low(FTabControlsThemed) to High(FTabControlsThemed) do
    FTabControlsThemed[i] := -1;

  LockRedraw := False;
  {$IFDEF WINDOWS}
  if Visible and HandleAllocated then
  begin
    LockRedraw := True;
    SendMessage(Handle, WM_SETREDRAW, WPARAM(False), 0);
  end;
  {$ENDIF}
  try
    if ADark then
  begin
    // Modern Dark Charcoal / Slate Palette
    BgColor := $001A1816;
    PanelColor := $0024211E;
    HeaderBg := $002D2925;
    EditBg := $0034302B;
    TextColor := $00F0F0F0;
    GutterBg := $00201E1C;

    btnToggleDarkMode.Caption := '🌙 Dark Mode: ON';
  end
  else
  begin
    // Standard Light Theme
    BgColor := clBtnFace;
    PanelColor := clBtnFace;
    HeaderBg := $00EBEBEB;
    EditBg := clWindow;
    TextColor := clWindowText;
    GutterBg := clBtnFace;

    btnToggleDarkMode.Caption := '☀️ Dark Mode: OFF';
  end;

  // Window Title Bar & UxTheme Dark Mode (skip handle creation before LoadAllOptions completes)
  {$IFDEF WINDOWS}
  if HandleAllocated then
  begin
    SetWindowsTitleBarDark(Self, ADark);
    SafeApplyUxThemeDarkMode(Handle, ADark);
  end;
  {$ENDIF}

  // Form & Panels
  Color := BgColor;
  Self.Font.Color := TextColor;

  pnlHeader.Color := HeaderBg;
  pnlHeader.Font.Color := TextColor;
  ApplyLabelTheme(lblAppTitle, TextColor);

  pnlSearchTop.Color := PanelColor;
  pnlSearchTop.Font.Color := TextColor;
  pnlSearchProgress.Color := PanelColor;
  pnlSearchProgress.Font.Color := TextColor;
  pnlSearchBody.Color := PanelColor;
  pnlSearchBody.Font.Color := TextColor;
  pnlLeft.Color := PanelColor;
  pnlLeft.Font.Color := TextColor;
  pnlLeftHeader.Color := HeaderBg;
  pnlLeftHeader.Font.Color := TextColor;
  pnlRight.Color := PanelColor;
  pnlRight.Font.Color := TextColor;
  pnlNotepadToolbar.Color := HeaderBg;
  pnlNotepadToolbar.Font.Color := TextColor;
  pnlFindReplace.Color := PanelColor;
  pnlFindReplace.Font.Color := TextColor;
  pnlEditorHeader.Color := HeaderBg;
  pnlEditorHeader.Font.Color := TextColor;
  pnlNotepadStatus.Color := HeaderBg;
  pnlNotepadStatus.Font.Color := TextColor;

  // Splitters (custom clean dark bar in dark mode so default light-mode grip dots don't glare)
  splMain.Color := PanelColor;
  splMemPreview.Color := PanelColor;
  splMemoryNotes.Color := PanelColor;
  splExplorer.Color := PanelColor;
  if ADark then
  begin
    splMain.OnPaint := @SplitterDarkPaint;
    splMemPreview.OnPaint := @SplitterDarkPaint;
    splMemoryNotes.OnPaint := @SplitterDarkPaint;
    splExplorer.OnPaint := @SplitterDarkPaint;
  end
  else
  begin
    splMain.OnPaint := nil;
    splMemPreview.OnPaint := nil;
    splMemoryNotes.OnPaint := nil;
    splExplorer.OnPaint := nil;
  end;

  // TabSheets & PageControls
  PageControl1.Font.Color := TextColor;
  pcAboutInfo.Font.Color := TextColor;
  tabSearch.Color := PanelColor;
  tabNotepad.Color := PanelColor;
  tabMemory.Color := PanelColor;
  tabContextMenu.Color := PanelColor;
  tabExplorer.Color := PanelColor;
  tabAbout.Color := PanelColor;
  tabAboutFeatures.Color := PanelColor;
  tabAboutBuildLog.Color := PanelColor;
  tabAboutLicense.Color := PanelColor;

  // Global Status Bar
  StatusBar1.Color := HeaderBg;
  StatusBar1.Font.Color := TextColor;
  {$IFDEF WINDOWS}
  if StatusBar1.HandleAllocated then
  begin
    if ADark then
      SafeSetWindowTheme(StatusBar1.Handle, ' ', ' ')
    else
      SafeSetWindowTheme(StatusBar1.Handle, nil, nil);
  end;
  {$ENDIF}
  StatusBar1.Invalidate;
  StatusBar1.Repaint;

  // Memory & Notes Tab
  pnlMemoryTop.Color := HeaderBg;
  pnlMemoryTop.Font.Color := TextColor;
  pnlMemoryClient.Color := PanelColor;
  pnlMemoryClient.Font.Color := TextColor;
  pnlMemoryLeft.Color := PanelColor;
  pnlMemoryLeft.Font.Color := TextColor;
  pnlMemListHeader.Color := HeaderBg;
  pnlMemListHeader.Font.Color := TextColor;
  pnlMemPreview.Color := PanelColor;
  pnlMemPreview.Font.Color := TextColor;
  pnlMemPreviewHeader.Color := HeaderBg;
  pnlMemPreviewHeader.Font.Color := TextColor;
  pnlMemoryRight.Color := PanelColor;
  pnlMemoryRight.Font.Color := TextColor;
  pnlNotesHeader.Color := HeaderBg;
  pnlNotesHeader.Font.Color := TextColor;
  pnlNotesInfo.Color := PanelColor;
  pnlNotesInfo.Font.Color := TextColor;
  lvMemory.Color := EditBg;
  lvMemory.Font.Color := TextColor;
  mmoMemPreview.Color := EditBg;
  mmoMemPreview.Font.Color := TextColor;
  mmoQuickNotes.Color := EditBg;
  mmoQuickNotes.Font.Color := TextColor;
  cmbMemoryLimit.Color := EditBg;
  cmbMemoryLimit.Font.Color := TextColor;

  ApplyLabelTheme(lblMemoryManager, TextColor);
  ApplyLabelTheme(lblMemListTitle, TextColor);
  ApplyLabelTheme(lblMemPreviewTitle, TextColor);
  ApplyLabelTheme(lblNotesTitle, TextColor);

  if ADark then
  begin
    ApplyLabelTheme(lblMemCount, $00A0A0A0);
    ApplyLabelTheme(lblMemPreviewInfo, $00A0A0A0);
    ApplyLabelTheme(lblNotesStatus, $00A0A0A0);
    ApplyLabelTheme(lblNotesStats, $00A0A0A0);
    if FMemoryLimit > 0 then
      ApplyLabelTheme(lblMemoryBadge, $0034D399)
    else
      ApplyLabelTheme(lblMemoryBadge, $00808080);
  end
  else
  begin
    ApplyLabelTheme(lblMemCount, clGray);
    ApplyLabelTheme(lblMemPreviewInfo, clGray);
    ApplyLabelTheme(lblNotesStatus, clGray);
    ApplyLabelTheme(lblNotesStats, clGray);
    if FMemoryLimit > 0 then
      ApplyLabelTheme(lblMemoryBadge, $00059669)
    else
      ApplyLabelTheme(lblMemoryBadge, clGray);
  end;

  // Context Menu Management Tab
  pnlContextMenuToolbar.Color := HeaderBg;
  pnlContextMenuToolbar.Font.Color := TextColor;
  pnlContextMenuBottom.Color := HeaderBg;
  pnlContextMenuBottom.Font.Color := TextColor;
  lvContextMenu.Color := EditBg;
  lvContextMenu.Font.Color := TextColor;
  edtEditVerbLabel.Color := EditBg;
  edtEditVerbLabel.Font.Color := TextColor;
  edtEditVerbCmd.Color := EditBg;
  edtEditVerbCmd.Font.Color := TextColor;
  ApplyLabelTheme(lblContextMenuStatus, TextColor);
  ApplyLabelTheme(lblEditVerbLabel, TextColor);
  ApplyLabelTheme(lblEditVerbCmd, TextColor);
  if ADark then
    ApplyLabelTheme(lblRemapHelp, $00A0A0A0)
  else
    ApplyLabelTheme(lblRemapHelp, clGray);

  // About Tab (flat elevated dark cards in Dark Mode instead of bright 3D bvRaised borders)
  pnlAboutHeader.Color := HeaderBg;
  pnlAboutHeader.Font.Color := TextColor;
  if ADark then
  begin
    pnlAboutLinks.Color := PanelColor;
    pnlAboutLinks.Font.Color := TextColor;
    pnlLinkWeb.Color := HeaderBg;
    pnlLinkWeb.BevelOuter := bvNone;
    pnlLinkFavAmp.Color := HeaderBg;
    pnlLinkFavAmp.BevelOuter := bvNone;
    pnlLinkRankGalactic.Color := HeaderBg;
    pnlLinkRankGalactic.BevelOuter := bvNone;
    pnlLinkX.Color := HeaderBg;
    pnlLinkX.BevelOuter := bvNone;
    pnlLinkGithub.Color := HeaderBg;
    pnlLinkGithub.BevelOuter := bvNone;
  end
  else
  begin
    pnlAboutLinks.Color := HeaderBg;
    pnlAboutLinks.Font.Color := TextColor;
    pnlLinkWeb.Color := PanelColor;
    pnlLinkWeb.BevelOuter := bvRaised;
    pnlLinkFavAmp.Color := PanelColor;
    pnlLinkFavAmp.BevelOuter := bvRaised;
    pnlLinkRankGalactic.Color := PanelColor;
    pnlLinkRankGalactic.BevelOuter := bvRaised;
    pnlLinkX.Color := PanelColor;
    pnlLinkX.BevelOuter := bvRaised;
    pnlLinkGithub.Color := PanelColor;
    pnlLinkGithub.BevelOuter := bvRaised;
  end;
  pnlLinkWeb.Font.Color := TextColor;
  pnlLinkFavAmp.Font.Color := TextColor;
  pnlLinkRankGalactic.Font.Color := TextColor;
  pnlLinkX.Font.Color := TextColor;
  pnlLinkGithub.Font.Color := TextColor;

  if ADark then
  begin
    pnlImgContainerWeb.Color := $002E2E2E;
    pnlImgContainerFavAmp.Color := $002E2E2E;
    pnlImgContainerRankGalactic.Color := $002E2E2E;
    pnlImgContainerX.Color := $002E2E2E;
    pnlImgContainerGithub.Color := $002E2E2E;

    ApplyLabelTheme(lblAboutSubtitle, $00C0C0C0);
    ApplyLabelTheme(lblAboutAuthor, $00A0A0A0);
    ApplyLabelTheme(lblLinkWebUrl, $00FFB060);
    ApplyLabelTheme(lblLinkFavAmpUrl, $00FFB060);
    ApplyLabelTheme(lblLinkRankGalacticUrl, $00FFB060);
    ApplyLabelTheme(lblLinkXUrl, $00FFB060);
    ApplyLabelTheme(lblLinkGithubUrl, $00FFB060);
  end
  else
  begin
    pnlImgContainerWeb.Color := $00E8E8E8;
    pnlImgContainerFavAmp.Color := $00E8E8E8;
    pnlImgContainerRankGalactic.Color := $00E8E8E8;
    pnlImgContainerX.Color := $00E8E8E8;
    pnlImgContainerGithub.Color := $00E8E8E8;

    ApplyLabelTheme(lblAboutSubtitle, clGray);
    ApplyLabelTheme(lblAboutAuthor, clGray);
    ApplyLabelTheme(lblLinkWebUrl, clHighlight);
    ApplyLabelTheme(lblLinkFavAmpUrl, clHighlight);
    ApplyLabelTheme(lblLinkRankGalacticUrl, clHighlight);
    ApplyLabelTheme(lblLinkXUrl, clHighlight);
    ApplyLabelTheme(lblLinkGithubUrl, clHighlight);
  end;

  ApplyLabelTheme(lblAboutTitle, TextColor);
  ApplyLabelTheme(lblLinkWebTitle, TextColor);
  ApplyLabelTheme(lblLinkFavAmpTitle, TextColor);
  ApplyLabelTheme(lblLinkRankGalacticTitle, TextColor);
  ApplyLabelTheme(lblLinkXTitle, TextColor);
  ApplyLabelTheme(lblLinkGithubTitle, TextColor);
  mmoAboutFeatures.Color := EditBg;
  mmoAboutFeatures.Font.Color := TextColor;
  mmoAboutBuildLog.Color := EditBg;
  mmoAboutBuildLog.Font.Color := TextColor;
  mmoAboutLicense.Color := EditBg;
  mmoAboutLicense.Font.Color := TextColor;

  // The Real Explorer Tab
  pnlExplorerTop.Color := HeaderBg;
  pnlExplorerTop.Font.Color := TextColor;
  pnlExplorerNav.Color := HeaderBg;
  pnlExplorerNav.Font.Color := TextColor;
  pnlExpQuickBar.Color := PanelColor;
  pnlExpQuickBar.Font.Color := TextColor;
  ApplyLabelTheme(lblExpQuick, TextColor);
  edtExpPath.Color := EditBg;
  edtExpPath.Font.Color := TextColor;
  pnlExpBody.Color := PanelColor;
  pnlExpBody.Font.Color := TextColor;
  pnlExpLeft.Color := PanelColor;
  pnlExpLeft.Font.Color := TextColor;
  pnlExpRight.Color := PanelColor;
  pnlExpRight.Font.Color := TextColor;
  ShellTreeViewExplorer.Color := EditBg;
  ShellTreeViewExplorer.Font.Color := TextColor;
  ShellListViewExplorer.Color := EditBg;
  ShellListViewExplorer.Font.Color := TextColor;

  // Search & Notepad Labels
  ApplyLabelTheme(lblPattern, TextColor);
  ApplyLabelTheme(lblSearchIn, TextColor);
  ApplyLabelTheme(lblContent, TextColor);
  ApplyLabelTheme(lblActivity, TextColor);
  ApplyLabelTheme(lblFolders, TextColor);
  ApplyLabelTheme(lblSyntax, TextColor);
  ApplyLabelTheme(lblCurrentFile, TextColor);
  ApplyLabelTheme(lblFindText, TextColor);
  ApplyLabelTheme(lblReplaceText, TextColor);
  ApplyLabelTheme(lblNotepadStatus, TextColor);

  // Edits
  edtPattern.Color := EditBg;
  edtPattern.Font.Color := TextColor;
  edtSearchPath.Color := EditBg;
  edtSearchPath.Font.Color := TextColor;
  edtContent.Color := EditBg;
  edtContent.Font.Color := TextColor;
  edtFindText.Color := EditBg;
  edtFindText.Font.Color := TextColor;
  edtReplaceText.Color := EditBg;
  edtReplaceText.Font.Color := TextColor;

  // ComboBoxes
  cmbSyntax.Color := EditBg;
  cmbSyntax.Font.Color := TextColor;

  // Checkboxes (Ensure dedicated high-contrast labels and dark background)
  EnsureCheckBoxLabels;
  for i := 0 to High(FCheckBoxLabels) do
    ApplyLabelTheme(FCheckBoxLabels[i], TextColor);

  ApplyCheckBoxTheme(cbSubfolders, ADark, PanelColor, TextColor);
  ApplyCheckBoxTheme(cbCaseSensitive, ADark, PanelColor, TextColor);
  ApplyCheckBoxTheme(cbIncludeFolders, ADark, PanelColor, TextColor);
  ApplyCheckBoxTheme(cbEnablePreview, ADark, PanelColor, TextColor);
  ApplyCheckBoxTheme(cbExpPreviewAlways, ADark, PanelColor, TextColor);
  ApplyCheckBoxTheme(cbRunInTray, ADark, HeaderBg, TextColor);
  ApplyCheckBoxTheme(cbWordWrap, ADark, HeaderBg, TextColor);
  ApplyCheckBoxTheme(cbReplaceAITells, ADark, HeaderBg, TextColor);
  ApplyCheckBoxTheme(cbFormatHTML, ADark, HeaderBg, TextColor);
  ApplyCheckBoxTheme(cbMatchCase, ADark, PanelColor, TextColor);
  ApplyCheckBoxTheme(cbWholeWord, ADark, PanelColor, TextColor);

  // TreeViews & ListViews
  ShellTreeView1.Color := EditBg;
  ShellTreeView1.Font.Color := TextColor;
  ShellTreeViewExplorer.Color := EditBg;
  ShellTreeViewExplorer.Font.Color := TextColor;

  if ADark then
  begin
    ShellTreeView1.Options := ShellTreeView1.Options - [tvoThemedDraw];
    ShellTreeViewExplorer.Options := ShellTreeViewExplorer.Options - [tvoThemedDraw];
    ShellTreeView1.SelectionColor := $006B4D2B;
    ShellTreeView1.SelectionFontColor := clWhite;
    ShellTreeView1.TreeLineColor := $004A4642;
    ShellTreeView1.ExpandSignColor := $00B0B0B0;
    ShellTreeViewExplorer.SelectionColor := $006B4D2B;
    ShellTreeViewExplorer.SelectionFontColor := clWhite;
    ShellTreeViewExplorer.TreeLineColor := $004A4642;
    ShellTreeViewExplorer.ExpandSignColor := $00B0B0B0;

    ShellTreeView1.OnCustomDrawItem := @ShellTreeViewCustomDrawItem;
    ShellTreeViewExplorer.OnCustomDrawItem := @ShellTreeViewCustomDrawItem;
  end
  else
  begin
    ShellTreeView1.Options := ShellTreeView1.Options + [tvoThemedDraw];
    ShellTreeViewExplorer.Options := ShellTreeViewExplorer.Options + [tvoThemedDraw];
    ShellTreeView1.SelectionColor := clHighlight;
    ShellTreeView1.SelectionFontColor := clHighlightText;
    ShellTreeView1.TreeLineColor := clWindowFrame;
    ShellTreeView1.ExpandSignColor := clWindowFrame;
    ShellTreeViewExplorer.SelectionColor := clHighlight;
    ShellTreeViewExplorer.SelectionFontColor := clHighlightText;
    ShellTreeViewExplorer.TreeLineColor := clWindowFrame;
    ShellTreeViewExplorer.ExpandSignColor := clWindowFrame;

    ShellTreeView1.OnCustomDrawItem := nil;
    ShellTreeViewExplorer.OnCustomDrawItem := nil;
  end;

  lvResults.Color := EditBg;
  lvResults.Font.Color := TextColor;
  lvResults.GridLines := not ADark;
  ShellListViewExplorer.Color := EditBg;
  ShellListViewExplorer.Font.Color := TextColor;
  lvMemory.Color := EditBg;
  lvMemory.Font.Color := TextColor;
  lvMemory.GridLines := not ADark;
  lvContextMenu.Color := EditBg;
  lvContextMenu.Font.Color := TextColor;
  lvContextMenu.GridLines := not ADark;

  // Keep LCL's OnCustomDrawItem/SubItem detached on Windows so LCL never forces
  // an opaque clrTextBk over DarkMode_Explorer row highlights; item/subitem text
  // colors are handled directly in ListViewParentSubclassProc with CLR_NONE.
  {$IFDEF WINDOWS}
  lvResults.OnCustomDrawItem := nil;
  lvResults.OnCustomDrawSubItem := nil;
  TShellListViewCracker(ShellListViewExplorer).OnCustomDrawItem := nil;
  TShellListViewCracker(ShellListViewExplorer).OnCustomDrawSubItem := nil;
  lvMemory.OnCustomDrawItem := nil;
  lvMemory.OnCustomDrawSubItem := nil;
  lvContextMenu.OnCustomDrawItem := nil;
  lvContextMenu.OnCustomDrawSubItem := nil;
  {$ELSE}
  if ADark then
  begin
    lvResults.OnCustomDrawItem := @ListViewCustomDrawItem;
    lvResults.OnCustomDrawSubItem := @ListViewCustomDrawSubItem;
    TShellListViewCracker(ShellListViewExplorer).OnCustomDrawItem := @ListViewCustomDrawItem;
    TShellListViewCracker(ShellListViewExplorer).OnCustomDrawSubItem := @ListViewCustomDrawSubItem;
    lvMemory.OnCustomDrawItem := @ListViewCustomDrawItem;
    lvMemory.OnCustomDrawSubItem := @ListViewCustomDrawSubItem;
    lvContextMenu.OnCustomDrawItem := @lvContextMenuCustomDrawItem;
    lvContextMenu.OnCustomDrawSubItem := @ListViewCustomDrawSubItem;
  end
  else
  begin
    lvResults.OnCustomDrawItem := nil;
    lvResults.OnCustomDrawSubItem := nil;
    TShellListViewCracker(ShellListViewExplorer).OnCustomDrawItem := nil;
    TShellListViewCracker(ShellListViewExplorer).OnCustomDrawSubItem := nil;
    lvMemory.OnCustomDrawItem := nil;
    lvMemory.OnCustomDrawSubItem := nil;
    lvContextMenu.OnCustomDrawItem := @lvContextMenuCustomDrawItem;
    lvContextMenu.OnCustomDrawSubItem := nil;
  end;
  {$ENDIF}

  {$IFDEF WINDOWS}
  RefreshListViewTheme(lvResults, SUBCLASS_ID_LVRESULTS);
  RefreshListViewTheme(ShellListViewExplorer, SUBCLASS_ID_SHELLEXPLORER);
  RefreshListViewTheme(lvMemory, SUBCLASS_ID_LVMEMORY);
  RefreshListViewTheme(lvContextMenu, SUBCLASS_ID_LVCONTEXT);
  RefreshTreeViewTheme(ShellTreeView1);
  RefreshTreeViewTheme(ShellTreeViewExplorer);

  // Only re-populate Explorer on an interactive Dark/Light switch, not during startup
  if FStartupThemeApplied and FExplorerInitialized and ShellListViewExplorer.HandleAllocated and
     (ShellListViewExplorer.Items.Count > 0) then
  begin
    RefreshExplorerView;
  end;

  if PageControl1.HandleAllocated then
  begin
    SafeAllowDarkModeForWindow(PageControl1.Handle, ADark);
    if ADark then
      SafeSetWindowTheme(PageControl1.Handle, 'DarkMode_Explorer', nil)
    else
      SafeSetWindowTheme(PageControl1.Handle, nil, nil);
    EnsureTabControlSubclassed(PageControl1, SUBCLASS_ID_TAB_MAIN);
    PageControl1.Invalidate;
  end;
  if pcAboutInfo.HandleAllocated then
  begin
    SafeAllowDarkModeForWindow(pcAboutInfo.Handle, ADark);
    if ADark then
      SafeSetWindowTheme(pcAboutInfo.Handle, 'DarkMode_Explorer', nil)
    else
      SafeSetWindowTheme(pcAboutInfo.Handle, nil, nil);
    EnsureTabControlSubclassed(pcAboutInfo, SUBCLASS_ID_TAB_ABOUT);
    pcAboutInfo.Invalidate;
  end;

  // Apply native dark/light visual themes to all buttons, combos, edits, memos, panels & SynEdit scrollbars
  ApplyWin32ChildControlThemes(Self, ADark);
  {$ENDIF}

  // SynEdit
  SynEdit1.Color := EditBg;
  if FCustomFontColor <> clNone then
    SynEdit1.Font.Color := FCustomFontColor
  else
    SynEdit1.Font.Color := TextColor;
  if ADark then
  begin
    SynEdit1.SelectedColor.Background := $006B4D2B;
    SynEdit1.SelectedColor.Foreground := clWhite;
  end
  else
  begin
    SynEdit1.SelectedColor.Background := clHighlight;
    SynEdit1.SelectedColor.Foreground := clHighlightText;
  end;
  ApplySynEditGutterTheme(SynEdit1, ADark, GutterBg);

  ApplyHighlighterTheme(ADark);
  ApplyMainMenuTheme(ADark);

  if Assigned(frmPreview) and (frmPreview.Visible or frmPreview.HandleAllocated) then
    frmPreview.ApplyTheme(ADark);
  finally
    {$IFDEF WINDOWS}
    if LockRedraw and HandleAllocated then
    begin
      SendMessage(Handle, WM_SETREDRAW, WPARAM(True), 0);
      RedrawWindow(Handle, nil, 0,
        RDW_ERASE or RDW_FRAME or RDW_INVALIDATE or RDW_ALLCHILDREN);
    end;
    {$ENDIF}
  end;
end;

procedure TfrmMain.ApplyMainMenuTheme(ADark: Boolean);
var
  i: Integer;
  {$IFDEF WINDOWS}
  MI: TAceMenuInfo;
  {$ENDIF}
begin
  if MainMenu1 = nil then Exit;

  // Only the top-level bar items are custom drawn; dropdowns keep the
  // native themed drawing (dark via SetPreferredAppMode in dark mode).
  for i := 0 to MainMenu1.Items.Count - 1 do
    if ADark then
      MainMenu1.Items[i].OnDrawItem := @MainMenuBarDrawItem
    else
      MainMenu1.Items[i].OnDrawItem := nil;

  {$IFDEF WINDOWS}
  if ADark and (DarkMenuBarBrush = 0) then
    DarkMenuBarBrush := CreateSolidBrush(DARK_MENUBAR_BG);
  if HandleAllocated then
  begin
    FillChar(MI, SizeOf(MI), 0);
    MI.cbSize := SizeOf(MI);
    MI.fMask := ACE_MIM_BACKGROUND;
    if ADark then
      MI.hbrBack := DarkMenuBarBrush
    else
      MI.hbrBack := 0; // system default
    AceSetMenuInfo(MainMenu1.Handle, MI);
    DrawMenuBar(Handle);
    // Repaint the non-client area so the line under the bar updates too
    SetWindowPos(Handle, 0, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or
      SWP_NOACTIVATE or SWP_FRAMECHANGED);
  end;
  {$ENDIF}
end;

procedure TfrmMain.MainMenuBarDrawItem(Sender: TObject; ACanvas: TCanvas; ARect: TRect;
  AState: LCLType.TOwnerDrawState);
const
  DT_HIDEPREFIX_FLAG = $00100000;
var
  Cap: string;
  Flags: Cardinal;
begin
  if (LCLType.odSelected in AState) or (LCLType.odHotLight in AState) then
    ACanvas.Brush.Color := DARK_MENUBAR_HOT
  else
    ACanvas.Brush.Color := DARK_MENUBAR_BG;
  ACanvas.FillRect(ARect);

  ACanvas.Font.Assign(Screen.MenuFont);
  if (LCLType.odDisabled in AState) or (LCLType.odGrayed in AState) or (LCLType.odInactive in AState) then
    ACanvas.Font.Color := DARK_MENUBAR_DISABLED
  else
    ACanvas.Font.Color := DARK_MENUBAR_TEXT;
  ACanvas.Brush.Style := bsClear;

  Cap := TMenuItem(Sender).Caption;
  Flags := DT_CENTER or DT_VCENTER or DT_SINGLELINE;
  if LCLType.odNoAccel in AState then
    Flags := Flags or DT_HIDEPREFIX_FLAG;
  LCLIntf.DrawText(ACanvas.Handle, PChar(Cap), Length(Cap), ARect, Flags);
end;

function TfrmMain.ConvertToUTF8(const S: string): string;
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

procedure TfrmMain.ApplySingleHighlighterTheme(AIndex: Integer; ADark: Boolean);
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

function TfrmMain.GetOrCreateHighlighter(AIndex: Integer): TSynCustomHighlighter;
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

procedure TfrmMain.ApplyHighlighterTheme(ADark: Boolean);
var
  i: Integer;
begin
  for i := 1 to 20 do
    ApplySingleHighlighterTheme(i, ADark);
end;

procedure TfrmMain.btnToggleDarkModeClick(Sender: TObject);
begin
  ApplyTheme(not FDarkMode);
  SaveAllOptions;
end;

{ ----------------------------------------------------------------------------
  Search Tab Implementation
  ---------------------------------------------------------------------------- }

procedure TfrmMain.btnBrowseClick(Sender: TObject);
begin
  SelectDirectoryDialog1.InitialDir := edtSearchPath.Text;
  if SelectDirectoryDialog1.Execute then
  begin
    edtSearchPath.Text := SelectDirectoryDialog1.FileName;
    FSelectedPath := SelectDirectoryDialog1.FileName;
  end;
end;

procedure TfrmMain.btnDriveCClick(Sender: TObject);
begin
  edtSearchPath.Text := 'C:\';
  FSelectedPath := 'C:\';
end;

procedure TfrmMain.btnUserHomeClick(Sender: TObject);
var
  HomeDir: string;
begin
  HomeDir := SysUtils.GetEnvironmentVariable('USERPROFILE');
  if HomeDir = '' then
    HomeDir := GetUserDir;
  if HomeDir <> '' then
  begin
    edtSearchPath.Text := HomeDir;
    FSelectedPath := HomeDir;
  end;
end;

procedure TfrmMain.btnDesktopClick(Sender: TObject);
var
  DesktopDir: string;
begin
  DesktopDir := GetUserDesktopPath;
  if DirectoryExists(DesktopDir) then
  begin
    edtSearchPath.Text := DesktopDir;
    FSelectedPath := DesktopDir;
  end;
end;

procedure TfrmMain.ShellTreeView1SelectionChanged(Sender: TObject);
var
  NodePath: string;
begin
  if ShellTreeView1.Selected <> nil then
  begin
    NodePath := ShellTreeView1.GetPathFromNode(ShellTreeView1.Selected);
    if NodePath <> '' then
    begin
      FSelectedPath := NodePath;
      edtSearchPath.Text := NodePath;
      SetStatus(' Selected: ' + NodePath);
    end;
  end;
end;

procedure TfrmMain.btnSearchClick(Sender: TObject);
var
  SearchPath, Pattern, Content: string;
begin
  Pattern := Trim(edtPattern.Text);
  if Pattern = '' then
  begin
    MessageDlg('Please enter a search pattern (e.g. *.png, readme, or *.*)',
      mtWarning, [mbOK], 0);
    Exit;
  end;

  SearchPath := StripPathQuotes(edtSearchPath.Text);

  if SearchPath = '' then
    SearchPath := FSelectedPath;
  if SearchPath = '' then
    SearchPath := 'C:\';

  // If user pasted a file path instead of folder, extract directory
  if FileExists(SearchPath) and (not DirectoryExists(SearchPath)) then
  begin
    SearchPath := ExtractFileDir(SearchPath);
    edtSearchPath.Text := SearchPath;
  end;

  SearchPath := IncludeTrailingPathDelimiter(SearchPath);

  if not DirectoryExists(SearchPath) then
  begin
    MessageDlg('Directory does not exist: ' + SearchPath, mtError, [mbOK], 0);
    Exit;
  end;

  Content := Trim(edtContent.Text);
  FSelectedPath := ExcludeTrailingPathDelimiter(SearchPath);
  SaveAllOptions;

  // Clear previous results
  lvResults.Items.BeginUpdate;
  try
    lvResults.Items.Clear;
  finally
    lvResults.Items.EndUpdate;
  end;

  FFileCount := 0;
  FDirCount := 0;
  FStopSearch := False;
  SetSearching(True);
  SetActivity('Starting search in ' + SearchPath + ' ...');
  SetStatus(' Searching...');
  Application.ProcessMessages;

  try
    DoSearch(SearchPath, Pattern, Content, cbSubfolders.Checked,
      cbCaseSensitive.Checked, cbIncludeFolders.Checked);
  finally
    Application.ProcessMessages; // Drain any clicks queued while search was running
    SetSearching(False);
    SetCounts;
    if lvResults.Items.Count > 0 then
      AutoFitListViewColumns(lvResults, lvResults.Columns, 380);
    if FStopSearch then
    begin
      SetActivity(Format('Search stopped. Found %d item(s) across %d folder(s).', [FFileCount, FDirCount]));
      SetStatus(Format(' Stopped. %d item(s) found, %d folder(s) scanned.', [FFileCount, FDirCount]));
    end
    else
    begin
      if FFileCount = 0 then
        SetActivity(Format('Search complete. No matches found in %d folder(s).', [FDirCount]))
      else
        SetActivity(Format('Search complete. Found %d match(es) across %d folder(s).', [FFileCount, FDirCount]));
      SetStatus(Format(' Done. %d item(s) found, %d folder(s) scanned.', [FFileCount, FDirCount]));
    end;
  end;
end;

procedure TfrmMain.btnStopClick(Sender: TObject);
begin
  FStopSearch := True;
  btnStop.Enabled := False;
  SetActivity('Stopping search...');
  SetStatus(' Stopping...');
end;

procedure TfrmMain.btnClearClick(Sender: TObject);
begin
  lvResults.Items.BeginUpdate;
  try
    lvResults.Items.Clear;
  finally
    lvResults.Items.EndUpdate;
  end;
  AutoFitListViewColumns(lvResults, lvResults.Columns, 380);
  FFileCount := 0;
  FDirCount := 0;
  SetCounts;
  SetActivity('Ready.');
  SetStatus(' Results cleared.');
end;

procedure TfrmMain.btnOpenInNotepadClick(Sender: TObject);
begin
  miOpenInNotepadClick(Sender);
end;

function TfrmMain.IsImageFile(const APath: string): Boolean;
begin
  if (APath = '') or DirectoryExists(APath) then Exit(False);
  Result := IsKnownImageExtension(APath);
end;

function TfrmMain.IsTextFile(const APath: string): Boolean;
begin
  Result := IsFileLikelyText(APath);
end;

function TfrmMain.IsPreviewableFile(const APath: string): Boolean;
begin
  Result := IsPreviewableFilePath(APath);
end;

procedure TfrmMain.TriggerFilePreview(Item: TListItem);
var
  FullPath, SizeStr, DateStr, TypeStr: string;
  SizeBytes: Int64;
  Info: PResultInfo;
begin
  if not cbEnablePreview.Checked then Exit;
  if Item = nil then
    Item := lvResults.Selected;
  if Item = nil then Exit;

  // Do not preview folders
  if (Item.SubItems.Count > 3) and (Item.SubItems[3] = 'Folder') then
    Exit;

  FullPath := IncludeTrailingPathDelimiter(Item.SubItems[0]) + Item.Caption;
  if not FileExists(FullPath) then Exit;

  // STRICTLY only preview files we can safely preview (never binaries)
  if not IsPreviewableFile(FullPath) then
    Exit;

  // Deduplication guard: if already visible and displaying this file, avoid duplicate reload
  if Assigned(frmPreview) and frmPreview.Visible and (frmPreview.CurrentPath = FullPath) then
    Exit;

  Info := PResultInfo(Item.Data);
  if Info <> nil then
    SizeBytes := Info^.Size
  else
    SizeBytes := 0;

  if Item.SubItems.Count > 1 then
    SizeStr := Item.SubItems[1]
  else
    SizeStr := '';

  if Item.SubItems.Count > 2 then
    DateStr := Item.SubItems[2]
  else
    DateStr := '';

  if Item.SubItems.Count > 3 then
    TypeStr := Item.SubItems[3]
  else
    TypeStr := 'File';

  if Assigned(frmPreview) then
  begin
    frmPreview.ShowFile(FullPath, Item.Caption, SizeStr, DateStr, TypeStr, SizeBytes, FDarkMode);
    if not frmPreview.Visible then
      frmPreview.ShowNoActivate;
  end;
end;

procedure TfrmMain.SearchOptionChanged(Sender: TObject);
begin
  if (not FLoadingSettings) and FStartupThemeApplied and (not (csLoading in ComponentState)) then
    SaveAllOptions;
end;

procedure TfrmMain.cbEnablePreviewChange(Sender: TObject);
begin
  if FLoadingSettings then Exit;
  if not cbEnablePreview.Checked then
  begin
    if Assigned(frmPreview) then
      frmPreview.Hide;
  end
  else
  begin
    if lvResults.Selected <> nil then
      TriggerFilePreview(lvResults.Selected);
  end;
  SaveAllOptions;
end;

procedure TfrmMain.lvResultsClick(Sender: TObject);
begin
  TriggerFilePreview(lvResults.Selected);
end;

procedure TfrmMain.lvResultsDblClick(Sender: TObject);
var
  FullPath: string;
begin
  if lvResults.Selected <> nil then
  begin
    FullPath := IncludeTrailingPathDelimiter(lvResults.Selected.SubItems[0]) + lvResults.Selected.Caption;
    if IsTextFile(FullPath) then
      miOpenInNotepadClick(Sender)
    else if FileExists(FullPath) then
      miOpenFileClick(Sender)
    else if DirectoryExists(FullPath) then
    begin
      edtSearchPath.Text := FullPath;
      ActivateTab(tabSearch);
    end;
  end;
end;

procedure TfrmMain.lvResultsSelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
begin
  if Selected and (Item <> nil) then
    TriggerFilePreview(Item);
end;

procedure TfrmMain.lvResultsColumnClick(Sender: TObject; Column: TListColumn);
var
  i: Integer;
  BaseCaption: string;
begin
  if FSortColumn = Column.Index then
    FSortAscending := not FSortAscending
  else
  begin
    FSortColumn := Column.Index;
    FSortAscending := True;
  end;

  // Update column header captions with ▲ / ▼
  for i := 0 to lvResults.Columns.Count - 1 do
  begin
    BaseCaption := lvResults.Columns[i].Caption;
    BaseCaption := StringReplace(BaseCaption, ' ▲', '', [rfReplaceAll]);
    BaseCaption := StringReplace(BaseCaption, ' ▼', '', [rfReplaceAll]);
    if i = FSortColumn then
    begin
      if FSortAscending then
        BaseCaption := BaseCaption + ' ▲'
      else
        BaseCaption := BaseCaption + ' ▼';
    end;
    lvResults.Columns[i].Caption := BaseCaption;
  end;

  // Sort list view using OnCompare
  lvResults.AlphaSort;
  AutoFitListViewColumns(lvResults, lvResults.Columns, 380);
end;

procedure TfrmMain.lvResultsCompare(Sender: TObject; Item1, Item2: TListItem;
  Data: Integer; var Compare: Integer);
var
  Info1, Info2: PResultInfo;
begin
  Compare := 0;
  if (Item1 = nil) or (Item2 = nil) then Exit;

  Info1 := PResultInfo(Item1.Data);
  Info2 := PResultInfo(Item2.Data);

  case FSortColumn of
    0: // File Name
      Compare := CompareText(Item1.Caption, Item2.Caption);

    1: // Folder
      if (Item1.SubItems.Count > 0) and (Item2.SubItems.Count > 0) then
        Compare := CompareText(Item1.SubItems[0], Item2.SubItems[0]);

    2: // Size (Int64 numeric)
      begin
        if (Info1 <> nil) and (Info2 <> nil) then
        begin
          if Info1^.IsFolder and (not Info2^.IsFolder) then
            Compare := -1
          else if (not Info1^.IsFolder) and Info2^.IsFolder then
            Compare := 1
          else if Info1^.Size < Info2^.Size then
            Compare := -1
          else if Info1^.Size > Info2^.Size then
            Compare := 1
          else
            Compare := 0;
        end;
      end;

    3: // Modified Date
      begin
        if (Info1 <> nil) and (Info2 <> nil) then
        begin
          if Info1^.Date < Info2^.Date then
            Compare := -1
          else if Info1^.Date > Info2^.Date then
            Compare := 1
          else
            Compare := 0;
        end;
      end;

    4: // Type
      if (Item1.SubItems.Count > 3) and (Item2.SubItems.Count > 3) then
        Compare := CompareText(Item1.SubItems[3], Item2.SubItems[3]);
  end;

  if not FSortAscending then
    Compare := -Compare;
end;

procedure TfrmMain.lvResultsDeletion(Sender: TObject; Item: TListItem);
begin
  if (Item <> nil) and (Item.Data <> nil) then
  begin
    Dispose(PResultInfo(Item.Data));
    Item.Data := nil;
  end;
end;

procedure TfrmMain.miOpenInNotepadClick(Sender: TObject);
var
  FullPath: string;
begin
  if lvResults.Selected <> nil then
  begin
    FullPath := IncludeTrailingPathDelimiter(lvResults.Selected.SubItems[0]) + lvResults.Selected.Caption;
    if FileExists(FullPath) then
    begin
      if not IsTextFile(FullPath) then
      begin
        MessageDlg('Notepad',
          'Only text-based and source code files can be opened in Notepad.' + sLineBreak + sLineBreak +
          'Selected file: ' + ExtractFileName(FullPath) + ' (' + UpperCase(ExtractFileExt(FullPath)) + ')',
          mtInformation, [mbOK], 0);
        Exit;
      end;
      OpenFileInNotepad(FullPath);
    end
    else if DirectoryExists(FullPath) then
    begin
      edtSearchPath.Text := FullPath;
      ActivateTab(tabSearch);
    end;
  end;
end;

procedure TfrmMain.miRevealInExplorerClick(Sender: TObject);
var
  FullPath: string;
begin
  {$IFDEF WINDOWS}
  if lvResults.Selected <> nil then
  begin
    FullPath := IncludeTrailingPathDelimiter(lvResults.Selected.SubItems[0]) + lvResults.Selected.Caption;
    ShellExecute(0, 'open', 'explorer.exe', PChar('/select,"' + FullPath + '"'), nil, SW_SHOWNORMAL);
  end;
  {$ENDIF}
end;

procedure TfrmMain.miOpenFileClick(Sender: TObject);
var
  FullPath: string;
begin
  if lvResults.Selected <> nil then
  begin
    FullPath := IncludeTrailingPathDelimiter(lvResults.Selected.SubItems[0]) + lvResults.Selected.Caption;
    {$IFDEF WINDOWS}
    ShellExecute(0, 'open', PChar(FullPath), nil, nil, SW_SHOWNORMAL);
    {$ELSE}
    OpenDocument(FullPath);
    {$ENDIF}
  end;
end;

procedure TfrmMain.lvResultsContextPopup(Sender: TObject; MousePos: TPoint;
  var Handled: Boolean);
var
  Item: TListItem;
  HasSelection: Boolean;
begin
  if (MousePos.X <> -1) and (MousePos.Y <> -1) then
  begin
    Item := lvResults.GetItemAt(MousePos.X, MousePos.Y);
    if Item <> nil then
      lvResults.Selected := Item;
  end;

  HasSelection := (lvResults.Selected <> nil);
  miOpenInNotepad.Enabled := HasSelection;
  miRevealInExplorer.Enabled := HasSelection;
  miOpenFile.Enabled := HasSelection;
  if Assigned(miCopyFileName) then miCopyFileName.Enabled := HasSelection;
  if Assigned(miCopyFilePath) then miCopyFilePath.Enabled := HasSelection;
  if Assigned(miCopyFullPath) then miCopyFullPath.Enabled := HasSelection;
end;

procedure TfrmMain.miCopyFileNameClick(Sender: TObject);
var
  S: string;
  i: Integer;
  SL: TStringList;
begin
  if lvResults.Selected = nil then Exit;

  if lvResults.SelCount > 1 then
  begin
    SL := TStringList.Create;
    try
      for i := 0 to lvResults.Items.Count - 1 do
        if lvResults.Items[i].Selected then
          SL.Add(lvResults.Items[i].Caption);
      Clipboard.AsText := SL.Text;
      SetStatus(Format(' %d filenames copied to clipboard', [SL.Count]));
    finally
      SL.Free;
    end;
  end
  else
  begin
    S := lvResults.Selected.Caption;
    Clipboard.AsText := S;
    SetStatus(' Filename copied to clipboard: ' + S);
  end;
end;

procedure TfrmMain.miCopyFilePathClick(Sender: TObject);
var
  S: string;
  i: Integer;
  SL: TStringList;
begin
  if lvResults.Selected = nil then Exit;

  if lvResults.SelCount > 1 then
  begin
    SL := TStringList.Create;
    try
      for i := 0 to lvResults.Items.Count - 1 do
        if lvResults.Items[i].Selected and (lvResults.Items[i].SubItems.Count > 0) then
          SL.Add(lvResults.Items[i].SubItems[0]);
      Clipboard.AsText := SL.Text;
      SetStatus(Format(' %d file paths copied to clipboard', [SL.Count]));
    finally
      SL.Free;
    end;
  end
  else
  begin
    if lvResults.Selected.SubItems.Count > 0 then
      S := lvResults.Selected.SubItems[0]
    else
      S := '';
    Clipboard.AsText := S;
    SetStatus(' File path copied to clipboard: ' + S);
  end;
end;

procedure TfrmMain.miCopyFullPathClick(Sender: TObject);
var
  S: string;
  i: Integer;
  SL: TStringList;
begin
  if lvResults.Selected = nil then Exit;

  if lvResults.SelCount > 1 then
  begin
    SL := TStringList.Create;
    try
      for i := 0 to lvResults.Items.Count - 1 do
        if lvResults.Items[i].Selected then
        begin
          if lvResults.Items[i].SubItems.Count > 0 then
            SL.Add(IncludeTrailingPathDelimiter(lvResults.Items[i].SubItems[0]) + lvResults.Items[i].Caption)
          else
            SL.Add(lvResults.Items[i].Caption);
        end;
      Clipboard.AsText := SL.Text;
      SetStatus(Format(' %d full paths copied to clipboard', [SL.Count]));
    finally
      SL.Free;
    end;
  end
  else
  begin
    if lvResults.Selected.SubItems.Count > 0 then
      S := IncludeTrailingPathDelimiter(lvResults.Selected.SubItems[0]) + lvResults.Selected.Caption
    else
      S := lvResults.Selected.Caption;
    Clipboard.AsText := S;
    SetStatus(' Path and filename copied to clipboard: ' + S);
  end;
end;

{ ----------------------------------------------------------------------------
  Context Menu Management Implementation
  ---------------------------------------------------------------------------- }

procedure TfrmMain.PageControl1Change(Sender: TObject);
begin
  FlushQuickNotesIfDirty(True);
  UpdateTabHighlight;
  UpdateSaveButtonState;
  if PageControl1.ActivePage = tabNotepad then
  begin
    if SynEdit1.CanFocus then
      SynEdit1.SetFocus;
  end
  else if PageControl1.ActivePage = tabMemory then
  begin
    {$IFDEF WINDOWS}
    RefreshListViewTheme(lvMemory, SUBCLASS_ID_LVMEMORY);
    {$ENDIF}
    CheckAndCollectClipboard;
    UpdateMemoryStatusUI;
    UpdateMemoryButtonStates;
  end
  else if PageControl1.ActivePage = tabAbout then
  begin
    if not FAboutLoaded then
      LoadAboutContent;
    {$IFDEF WINDOWS}
    if pcAboutInfo.HandleAllocated then
    begin
      SafeAllowDarkModeForWindow(pcAboutInfo.Handle, FDarkMode);
      if FDarkMode then
        SafeSetWindowTheme(pcAboutInfo.Handle, 'DarkMode_Explorer', nil)
      else
        SafeSetWindowTheme(pcAboutInfo.Handle, nil, nil);
      EnsureTabControlSubclassed(pcAboutInfo, SUBCLASS_ID_TAB_ABOUT);
      pcAboutInfo.Invalidate;
    end;
    {$ENDIF}
  end;
  {$IFDEF WINDOWS}
  ApplyTabChildThemes(PageControl1.ActivePage);
  if PageControl1.ActivePage = tabContextMenu then
  begin
    RefreshListViewTheme(lvContextMenu, SUBCLASS_ID_LVCONTEXT);
    if not FContextMenuScanned then
      ScanContextMenuEntries;
  end
  else if PageControl1.ActivePage = tabExplorer then
  begin
    EnsureExplorerInitialized;
    RefreshTreeViewTheme(ShellTreeViewExplorer);
    RefreshListViewTheme(ShellListViewExplorer, SUBCLASS_ID_SHELLEXPLORER);
    if FExpNeedsSort then
    begin
      EnsureExplorerSystemImageList;
      SortExplorerList;
      AutoFitListViewColumns(ShellListViewExplorer, ShellListViewExplorer.Columns);
      FExpNeedsSort := False;
    end;
    if cbExpPreviewAlways.Checked and (ShellListViewExplorer.Selected <> nil) then
      PreviewExplorerFile(GetExplorerSelectedItemPath, True);
  end
  else if PageControl1.ActivePage = tabSearch then
  begin
    RefreshTreeViewTheme(ShellTreeView1);
    RefreshListViewTheme(lvResults, SUBCLASS_ID_LVRESULTS);
  end;
  {$ENDIF}
  if not FLoadingSettings then
    SaveAllOptions;
end;

function TfrmMain.ExtractExecutableFromCommand(const Cmd: string): string;
var
  S: string;
  P: Integer;
begin
  Result := '';
  S := Trim(Cmd);
  if S = '' then Exit;

  if S[1] = '"' then
  begin
    Delete(S, 1, 1);
    P := Pos('"', S);
    if P > 0 then
      Result := Copy(S, 1, P - 1)
    else
      Result := S;
  end
  else
  begin
    P := Pos(' ', S);
    if P > 0 then
      Result := Copy(S, 1, P - 1)
    else
      Result := S;
  end;
end;

function TfrmMain.ValidateCommandTarget(const Cmd: string): Boolean;
{$IFDEF WINDOWS}
var
  ExePath, Expanded: string;
  WideIn: UnicodeString;
  WideOut: array[0..MAX_PATH * 2] of WideChar;
  Len: DWORD;
begin
  ExePath := ExtractExecutableFromCommand(Cmd);
  if ExePath = '' then
    Exit(False);

  // Expand Windows environment variables like %SystemRoot%, %ProgramFiles%, %LocalAppData%
  if Pos('%', ExePath) > 0 then
  begin
    WideIn := UTF8Decode(ExePath);
    Len := ExpandEnvironmentStringsW(PWideChar(WideIn), @WideOut[0], Length(WideOut));
    if (Len > 0) and (Len < DWORD(Length(WideOut))) then
    begin
      Expanded := UTF8Encode(UnicodeString(PWideChar(@WideOut[0])));
      if Expanded <> '' then
        ExePath := Expanded;
    end;
  end;

  if FileExists(ExePath) or DirectoryExists(ExePath) then
    Exit(True);

  if (ExtractFileExt(ExePath) = '') and FileExists(ExePath + '.exe') then
    Exit(True);

  if ExtractFilePath(ExePath) = '' then
  begin
    if FileExists('C:\Windows\System32\' + ExePath) or
       FileExists('C:\Windows\System32\' + ExePath + '.exe') or
       FileExists('C:\Windows\' + ExePath) or
       FileExists('C:\Windows\' + ExePath + '.exe') then
      Exit(True);
  end;

  Result := False;
end;
{$ELSE}
begin
  Result := True;
end;
{$ENDIF}

procedure TfrmMain.ScanContextMenuEntries;
{$IFDEF WINDOWS}
var
  Reg: TRegistry;
  StaleCount: Integer;

  procedure ScanShellKey(const ARootPath, AScopeName: string);
  var
    Verbs: TStringList;
    i: Integer;
    VerbKey, VerbPath, MenuText, CmdStr: string;
    Item: TListItem;
    IsValid: Boolean;
  begin
    if not Reg.OpenKeyReadOnly(ARootPath) then Exit;
    Verbs := TStringList.Create;
    try
      Reg.GetKeyNames(Verbs);
      Reg.CloseKey;

      for i := 0 to Verbs.Count - 1 do
      begin
        VerbKey := Verbs[i];
        VerbPath := ARootPath + '\' + VerbKey;

        MenuText := '';
        CmdStr := '';

        if Reg.OpenKeyReadOnly(VerbPath) then
        begin
          if Reg.ValueExists('') then
            MenuText := Reg.ReadString('');
          if (MenuText = '') and Reg.ValueExists('MUIVerb') then
            MenuText := Reg.ReadString('MUIVerb');
          Reg.CloseKey;
        end;

        if MenuText = '' then
          MenuText := VerbKey;

        if Reg.OpenKeyReadOnly(VerbPath + '\command') then
        begin
          if Reg.ValueExists('') then
            CmdStr := Reg.ReadString('');
          Reg.CloseKey;
        end;

        Item := lvContextMenu.Items.Add;
        Item.Caption := AScopeName;              // Col 0: Scope
        Item.SubItems.Add(VerbKey);              // Col 1: Verb Key
        Item.SubItems.Add(MenuText);             // Col 2: Display Text
        Item.SubItems.Add(CmdStr);               // Col 3: Command
        if CmdStr <> '' then
        begin
          IsValid := ValidateCommandTarget(CmdStr);
          if IsValid then
            Item.SubItems.Add('Active (OK)')
          else
          begin
            Item.SubItems.Add('STALE - File missing!');
            Inc(StaleCount);
          end;
        end
        else
        begin
          Item.SubItems.Add('No Command');
          Inc(StaleCount);
        end;
        Item.SubItems.Add(VerbPath);             // Col 5: SubKey Path
      end;
    finally
      Verbs.Free;
      Reg.CloseKey;
    end;
  end;

  procedure ScanApplications;
  var
    Apps: TStringList;
    i: Integer;
    AppKey, AppPath, CmdStr: string;
    Item: TListItem;
    IsValid: Boolean;
  begin
    if not Reg.OpenKeyReadOnly('Software\Classes\Applications') then Exit;
    Apps := TStringList.Create;
    try
      Reg.GetKeyNames(Apps);
      Reg.CloseKey;

      for i := 0 to Apps.Count - 1 do
      begin
        AppKey := Apps[i];
        AppPath := 'Software\Classes\Applications\' + AppKey + '\shell\open';
        if Reg.KeyExists(AppPath + '\command') then
        begin
          CmdStr := '';
          if Reg.OpenKeyReadOnly(AppPath + '\command') then
          begin
            if Reg.ValueExists('') then
              CmdStr := Reg.ReadString('');
            Reg.CloseKey;
          end;

          Item := lvContextMenu.Items.Add;
          Item.Caption := 'Applications';
          Item.SubItems.Add(AppKey);
          Item.SubItems.Add('Open with ' + AppKey);
          Item.SubItems.Add(CmdStr);
          if CmdStr <> '' then
          begin
            IsValid := ValidateCommandTarget(CmdStr);
            if IsValid then
              Item.SubItems.Add('Active (OK)')
            else
            begin
              Item.SubItems.Add('STALE - File missing!');
              Inc(StaleCount);
            end;
          end
          else
          begin
            Item.SubItems.Add('No Command');
            Inc(StaleCount);
          end;
          Item.SubItems.Add('Software\Classes\Applications\' + AppKey);
        end;
      end;
    finally
      Apps.Free;
      Reg.CloseKey;
    end;
  end;

begin
  lvContextMenu.Items.BeginUpdate;
  try
    lvContextMenu.Items.Clear;
    StaleCount := 0;

    Reg := TRegistry.Create(KEY_READ);
    try
      Reg.RootKey := HKEY_CURRENT_USER;

      ScanShellKey('Software\Classes\*\shell', 'All Files (*)');
      ScanShellKey('Software\Classes\Directory\shell', 'Folders (Directory)');
      ScanShellKey('Software\Classes\Directory\Background\shell', 'Desktop / Folder BG');
      ScanShellKey('Software\Classes\SystemFileAssociations\.txt\shell', 'Text Files (.txt)');
      ScanShellKey('Software\Classes\SystemFileAssociations\.md\shell', 'Markdown (.md)');
      ScanApplications;
    finally
      Reg.Free;
    end;
  finally
    lvContextMenu.Items.EndUpdate;
  end;

  if StaleCount > 0 then
    lblContextMenuStatus.Caption := Format('Total: %d entries found (%d STALE / broken targets)', [lvContextMenu.Items.Count, StaleCount])
  else
    lblContextMenuStatus.Caption := Format('Total: %d entries found (all targets valid)', [lvContextMenu.Items.Count]);

  if FContextSortColumn >= 0 then
    lvContextMenu.AlphaSort;
  FContextMenuScanned := True;
end;
{$ELSE}
begin
  lblContextMenuStatus.Caption := 'Context menu management is only available on Windows.';
end;
{$ENDIF}

procedure TfrmMain.btnRefreshContextMenuClick(Sender: TObject);
begin
  ScanContextMenuEntries;
  SetStatus(' Context menu list refreshed.');
end;

procedure TfrmMain.lvContextMenuSelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
begin
  if Selected and (Item <> nil) and (Item.SubItems.Count >= 3) then
  begin
    edtEditVerbLabel.Text := Item.SubItems[1]; // Display Text
    edtEditVerbCmd.Text := Item.SubItems[2];   // Command
  end
  else
  begin
    edtEditVerbLabel.Text := '';
    edtEditVerbCmd.Text := '';
  end;
end;

procedure TfrmMain.ListViewCustomDrawItem(Sender: TCustomListView;
  Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
begin
  if not FDarkMode then
  begin
    if (Sender = lvContextMenu) and (Item <> nil) and (Item.SubItems.Count >= 4) and (Pos('STALE', Item.SubItems[3]) > 0) then
      Sender.Canvas.Font.Color := $000000C8;
    DefaultDraw := True;
    Exit;
  end;

  if (Sender = lvContextMenu) and (Item <> nil) and (Item.SubItems.Count >= 4) and (Pos('STALE', Item.SubItems[3]) > 0) then
  begin
    Sender.Canvas.Font.Color := $008080FF;
    DefaultDraw := True;
    Exit;
  end;

  if cdsSelected in State then
  begin
    Sender.Canvas.Brush.Color := $006B4D2B;
    Sender.Canvas.Font.Color := clWhite;
  end
  else
  begin
    Sender.Canvas.Brush.Color := Sender.Color;
    Sender.Canvas.Font.Color := $00F0F0F0;
  end;
  DefaultDraw := True;
end;

procedure TfrmMain.ListViewCustomDrawSubItem(Sender: TCustomListView;
  Item: TListItem; SubItem: Integer; State: TCustomDrawState; var DefaultDraw: Boolean);
begin
  if not FDarkMode then
  begin
    DefaultDraw := True;
    Exit;
  end;

  if (Sender = lvContextMenu) and (Item <> nil) and (Item.SubItems.Count >= 4) and (Pos('STALE', Item.SubItems[3]) > 0) then
  begin
    Sender.Canvas.Font.Color := $008080FF;
    DefaultDraw := True;
    Exit;
  end;

  if cdsSelected in State then
  begin
    Sender.Canvas.Brush.Color := $006B4D2B;
    Sender.Canvas.Font.Color := clWhite;
  end
  else
  begin
    Sender.Canvas.Brush.Color := Sender.Color;
    Sender.Canvas.Font.Color := $00D8D8D8;
  end;
  DefaultDraw := True;
end;

procedure TfrmMain.ShellTreeViewCustomDrawItem(Sender: TCustomTreeView;
  Node: TTreeNode; State: TCustomDrawState; var DefaultDraw: Boolean);
var
  IsSelectedNode: Boolean;
begin
  if not FDarkMode then
  begin
    DefaultDraw := True;
    Exit;
  end;

  IsSelectedNode := (cdsSelected in State) or ((Node <> nil) and Node.Selected);
  if IsSelectedNode then
  begin
    if Sender.Focused then
      Sender.Canvas.Brush.Color := $006B4D2B
    else
      Sender.Canvas.Brush.Color := $004A3F35; // Muted unfocused selection
    Sender.Canvas.Font.Color := clWhite;
  end
  else
  begin
    Sender.Canvas.Brush.Color := Sender.Color;
    Sender.Canvas.Font.Color := $00F0F0F0;
  end;
  DefaultDraw := True;
end;

function TfrmMain.IsContextMenuRowStale(AIndex: Integer): Boolean;
var
  Item: TListItem;
begin
  Result := False;
  if (lvContextMenu = nil) or (AIndex < 0) or (AIndex >= lvContextMenu.Items.Count) then
    Exit;
  Item := lvContextMenu.Items[AIndex];
  Result := (Item <> nil) and (Item.SubItems.Count >= 4) and (Pos('STALE', Item.SubItems[3]) > 0);
end;

procedure TfrmMain.EnsureTabControlSubclassed(APC: TPageControl; ASubclassId: UINT_PTR);
{$IFDEF WINDOWS}
begin
  if (APC <> nil) and APC.HandleAllocated then
    SetWindowSubclass(APC.Handle, @TabControlDarkSubclassProc, ASubclassId, DWORD_PTR(Self));
end;
{$ELSE}
begin
end;
{$ENDIF}

procedure TfrmMain.ApplyTabChildThemes(ATab: TTabSheet; AForce: Boolean);
{$IFDEF WINDOWS}
var
  Idx: Integer;
  TargetMode: ShortInt;
begin
  if (ATab = nil) or (not ATab.HandleAllocated) then Exit;
  if ATab = tabExplorer then Idx := 0
  else if ATab = tabSearch then Idx := 1
  else if ATab = tabNotepad then Idx := 2
  else if ATab = tabMemory then Idx := 3
  else if ATab = tabContextMenu then Idx := 4
  else if ATab = tabAbout then Idx := 5
  else Exit;

  if FDarkMode then TargetMode := 1 else TargetMode := 0;
  if (not AForce) and (FTabControlsThemed[Idx] = TargetMode) then Exit;

  ApplyWin32ChildControlThemes(ATab, FDarkMode);
  FTabControlsThemed[Idx] := TargetMode;
end;
{$ELSE}
begin
end;
{$ENDIF}

procedure TfrmMain.SplitterDarkPaint(Sender: TObject);
var
  Spl: TSplitter;
  Mid: Integer;
begin
  if not (Sender is TSplitter) then Exit;
  Spl := TSplitter(Sender);
  Spl.Canvas.Brush.Color := $0024211E;
  Spl.Canvas.FillRect(Spl.ClientRect);
  Spl.Canvas.Pen.Color := $003C3834;
  if Spl.Align in [alLeft, alRight] then
  begin
    Mid := Spl.ClientWidth div 2;
    Spl.Canvas.Line(Mid, 0, Mid, Spl.ClientHeight);
  end
  else
  begin
    Mid := Spl.ClientHeight div 2;
    Spl.Canvas.Line(0, Mid, Spl.ClientWidth, Mid);
  end;
end;

procedure TfrmMain.EnsureListViewHeaderSubclassed(ALV: TCustomListView; ASubclassId: UINT_PTR);
{$IFDEF WINDOWS}
var
  ParentSubclassId: UINT_PTR;
begin
  if (ALV <> nil) and ALV.HandleAllocated then
  begin
    SetWindowSubclass(ALV.Handle, @ListViewHeaderSubclassProc, ASubclassId, DWORD_PTR(Self));
    if (ALV.Parent <> nil) and ALV.Parent.HandleAllocated then
    begin
      case ASubclassId of
        SUBCLASS_ID_LVRESULTS:     ParentSubclassId := SUBCLASS_ID_LVPARENT_RESULTS;
        SUBCLASS_ID_SHELLEXPLORER: ParentSubclassId := SUBCLASS_ID_LVPARENT_EXPLORER;
        SUBCLASS_ID_LVMEMORY:      ParentSubclassId := SUBCLASS_ID_LVPARENT_MEMORY;
        SUBCLASS_ID_LVCONTEXT:     ParentSubclassId := SUBCLASS_ID_LVPARENT_CONTEXT;
      else
        ParentSubclassId := 0;
      end;
      if ParentSubclassId <> 0 then
        SetWindowSubclass(ALV.Parent.Handle, @ListViewParentSubclassProc, ParentSubclassId, DWORD_PTR(Self));
    end;
  end;
end;
{$ELSE}
begin
end;
{$ENDIF}

procedure TfrmMain.RefreshListViewTheme(ALV: TCustomListView; ASubclassId: UINT_PTR);
{$IFDEF WINDOWS}
const
  ACE_LVM_SETEXTENDEDLISTVIEWSTYLE = $1036;
  ACE_LVS_EX_DOUBLEBUFFER          = $00010000;
var
  hHdr: HWND;
  CurHandle: PtrUInt;
begin
  if (ALV = nil) or (not ALV.HandleAllocated) then Exit;
  CurHandle := PtrUInt(ALV.Handle);
  // Skip redundant SetWindowTheme / WM_THEMECHANGED / Repaint on tab switch if already themed
  if ((ALV = lvResults) and (FThemedLVResults = CurHandle)) or
     ((ALV = ShellListViewExplorer) and (FThemedLVExplorer = CurHandle)) or
     ((ALV = lvMemory) and (FThemedLVMemory = CurHandle)) or
     ((ALV = lvContextMenu) and (FThemedLVContext = CurHandle)) then
    Exit;

  // Enable Win32 double-buffered ListView rendering for smooth flicker-free hover & selection
  Windows.SendMessage(ALV.Handle, ACE_LVM_SETEXTENDEDLISTVIEWSTYLE,
    WPARAM(ACE_LVS_EX_DOUBLEBUFFER), LPARAM(ACE_LVS_EX_DOUBLEBUFFER));

  hHdr := ListView_GetHeader(ALV.Handle);
  SafeAllowDarkModeForWindow(ALV.Handle, FDarkMode);
  if hHdr <> 0 then
    SafeAllowDarkModeForWindow(hHdr, FDarkMode);
  if FDarkMode then
  begin
    SafeSetWindowTheme(ALV.Handle, 'DarkMode_Explorer', nil);
    if hHdr <> 0 then
      SafeSetWindowTheme(hHdr, 'DarkMode_ItemsView', nil);
    Windows.SendMessage(ALV.Handle, $1001 {LVM_SETBKCOLOR}, 0, ColorToRGB(ALV.Color));
    Windows.SendMessage(ALV.Handle, $1026 {LVM_SETTEXTBKCOLOR}, 0, $FFFFFFFF {CLR_NONE});
    Windows.SendMessage(ALV.Handle, $1024 {LVM_SETTEXTCOLOR}, 0, ColorToRGB(ALV.Font.Color));
  end
  else
  begin
    SafeSetWindowTheme(ALV.Handle, 'Explorer', nil);
    if hHdr <> 0 then
      SafeSetWindowTheme(hHdr, 'ItemsView', nil);
    Windows.SendMessage(ALV.Handle, $1001 {LVM_SETBKCOLOR}, 0, ColorToRGB(clWindow));
    Windows.SendMessage(ALV.Handle, $1026 {LVM_SETTEXTBKCOLOR}, 0, $FFFFFFFF {CLR_NONE});
    Windows.SendMessage(ALV.Handle, $1024 {LVM_SETTEXTCOLOR}, 0, ColorToRGB(clWindowText));
  end;

  SetWindowPos(ALV.Handle, 0, 0, 0, 0, 0,
    SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or SWP_FRAMECHANGED);
  Windows.SendMessage(ALV.Handle, $031A {WM_THEMECHANGED}, 0, 0);

  if hHdr <> 0 then
  begin
    SetWindowPos(hHdr, 0, 0, 0, 0, 0,
      SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or SWP_FRAMECHANGED);
    Windows.SendMessage(hHdr, $031A {WM_THEMECHANGED}, 0, 0);
    InvalidateRect(hHdr, nil, True);
  end;

  EnsureListViewHeaderSubclassed(ALV, ASubclassId);
  if ALV = lvResults then FThemedLVResults := CurHandle
  else if ALV = ShellListViewExplorer then FThemedLVExplorer := CurHandle
  else if ALV = lvMemory then FThemedLVMemory := CurHandle
  else if ALV = lvContextMenu then FThemedLVContext := CurHandle;
  ALV.Invalidate;
end;
{$ELSE}
begin
end;
{$ENDIF}

procedure TfrmMain.RefreshTreeViewTheme(ATV: TCustomTreeView);
{$IFDEF WINDOWS}
var
  CurHandle: PtrUInt;
begin
  if (ATV = nil) or (not ATV.HandleAllocated) then Exit;
  CurHandle := PtrUInt(ATV.Handle);
  if ((ATV = ShellTreeView1) and (FThemedTVSearch = CurHandle)) or
     ((ATV = ShellTreeViewExplorer) and (FThemedTVExplorer = CurHandle)) then
    Exit;

  SafeAllowDarkModeForWindow(ATV.Handle, FDarkMode);
  if FDarkMode then
    SafeSetWindowTheme(ATV.Handle, 'DarkMode_Explorer', nil)
  else
    SafeSetWindowTheme(ATV.Handle, 'Explorer', nil);

  SetWindowPos(ATV.Handle, 0, 0, 0, 0, 0,
    SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or SWP_FRAMECHANGED);
  Windows.SendMessage(ATV.Handle, $031A {WM_THEMECHANGED}, 0, 0);

  if ATV = ShellTreeView1 then
  begin
    SetWindowSubclass(ATV.Handle, @TreeViewDarkCornerSubclassProc, SUBCLASS_ID_TV_SEARCH, DWORD_PTR(Self));
    FThemedTVSearch := CurHandle;
  end
  else if ATV = ShellTreeViewExplorer then
  begin
    SetWindowSubclass(ATV.Handle, @TreeViewDarkCornerSubclassProc, SUBCLASS_ID_TV_EXPLORER, DWORD_PTR(Self));
    FThemedTVExplorer := CurHandle;
  end;
  ATV.Invalidate;
end;
{$ELSE}
begin
end;
{$ENDIF}

procedure TfrmMain.lvContextMenuCustomDrawItem(Sender: TCustomListView;
  Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
begin
  ListViewCustomDrawItem(Sender, Item, State, DefaultDraw);
end;

procedure TfrmMain.lvContextMenuColumnClick(Sender: TObject; Column: TListColumn);
var
  i: Integer;
  BaseCaption: string;
begin
  if FContextSortColumn = Column.Index then
    FContextSortAscending := not FContextSortAscending
  else
  begin
    FContextSortColumn := Column.Index;
    FContextSortAscending := True;
  end;

  // Update column header captions with ▲ / ▼
  for i := 0 to lvContextMenu.Columns.Count - 1 do
  begin
    BaseCaption := lvContextMenu.Columns[i].Caption;
    BaseCaption := StringReplace(BaseCaption, ' ▲', '', [rfReplaceAll]);
    BaseCaption := StringReplace(BaseCaption, ' ▼', '', [rfReplaceAll]);
    if i = FContextSortColumn then
    begin
      if FContextSortAscending then
        BaseCaption := BaseCaption + ' ▲'
      else
        BaseCaption := BaseCaption + ' ▼';
    end;
    lvContextMenu.Columns[i].Caption := BaseCaption;
  end;

  // Sort list view using OnCompare
  lvContextMenu.AlphaSort;
end;

procedure TfrmMain.lvContextMenuCompare(Sender: TObject; Item1, Item2: TListItem;
  Data: Integer; var Compare: Integer);
var
  S1, S2: string;
  Idx: Integer;
begin
  Compare := 0;
  if (Item1 = nil) or (Item2 = nil) then Exit;

  if FContextSortColumn = 0 then
  begin
    S1 := Item1.Caption;
    S2 := Item2.Caption;
  end
  else
  begin
    Idx := FContextSortColumn - 1;
    if Idx < Item1.SubItems.Count then S1 := Item1.SubItems[Idx] else S1 := '';
    if Idx < Item2.SubItems.Count then S2 := Item2.SubItems[Idx] else S2 := '';
  end;

  Compare := CompareText(S1, S2);

  if not FContextSortAscending then
    Compare := -Compare;
end;

procedure TfrmMain.btnDeleteContextVerbClick(Sender: TObject);
{$IFDEF WINDOWS}
var
  SubKeyPath, VerbName: string;
begin
  if (lvContextMenu.Selected = nil) or (lvContextMenu.Selected.SubItems.Count < 5) then
  begin
    MessageDlg('Please select a context menu entry to remove.', mtInformation, [mbOK], 0);
    Exit;
  end;

  VerbName := lvContextMenu.Selected.SubItems[0];
  SubKeyPath := lvContextMenu.Selected.SubItems[4];

  if MessageDlg('Remove Context Menu Entry',
    Format('Are you sure you want to delete "%s"?' + sLineBreak + sLineBreak +
           'Registry SubKey: HKCU\%s' + sLineBreak + sLineBreak +
           'This only removes the per-user entry and requires no reboot.', [VerbName, SubKeyPath]),
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    DeleteKeyRecurse(SubKeyPath);
    SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, nil, nil);
    ScanContextMenuEntries;
    SetStatus(' Context menu entry removed: ' + VerbName);
  end;
end;
{$ELSE}
begin
  ShowMessage('Context menu management is only available on Windows.');
end;
{$ENDIF}

procedure TfrmMain.btnCleanStaleVerbsClick(Sender: TObject);
{$IFDEF WINDOWS}
var
  i, RemovedCount: Integer;
  Item: TListItem;
  SubKeyPath: string;
begin
  RemovedCount := 0;
  for i := 0 to lvContextMenu.Items.Count - 1 do
    if (lvContextMenu.Items[i].SubItems.Count >= 4) and
       (Pos('STALE', lvContextMenu.Items[i].SubItems[3]) > 0) then
      Inc(RemovedCount);

  if RemovedCount = 0 then
  begin
    ShowMessage('No stale or orphaned context menu entries found.');
    Exit;
  end;

  if MessageDlg('Clean Stale Entries',
    Format('Found %d stale context menu entries with missing target executables.' + sLineBreak + sLineBreak +
           'Would you like to remove all of them from HKCU now?', [RemovedCount]),
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    for i := lvContextMenu.Items.Count - 1 downto 0 do
    begin
      Item := lvContextMenu.Items[i];
      if (Item.SubItems.Count >= 5) and (Pos('STALE', Item.SubItems[3]) > 0) then
      begin
        SubKeyPath := Item.SubItems[4];
        DeleteKeyRecurse(SubKeyPath);
      end;
    end;

    SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, nil, nil);
    ScanContextMenuEntries;
    ShowMessage(Format('Successfully cleaned %d stale context menu entries.', [RemovedCount]));
    SetStatus(Format(' Cleaned %d stale context menu entries.', [RemovedCount]));
  end;
end;
{$ELSE}
begin
  ShowMessage('Context menu management is only available on Windows.');
end;
{$ENDIF}

procedure TfrmMain.btnApplyRemapClick(Sender: TObject);
{$IFDEF WINDOWS}
var
  ScopeName, SubKeyPath, CmdKeyPath, NewLabel, NewCmd: string;
  Reg: TRegistry;
begin
  if (lvContextMenu.Selected = nil) or (lvContextMenu.Selected.SubItems.Count < 5) then
  begin
    MessageDlg('Please select an entry to edit.', mtInformation, [mbOK], 0);
    Exit;
  end;

  ScopeName := lvContextMenu.Selected.Caption;
  SubKeyPath := lvContextMenu.Selected.SubItems[4];
  NewLabel := Trim(edtEditVerbLabel.Text);
  NewCmd := Trim(edtEditVerbCmd.Text);

  if NewCmd = '' then
  begin
    MessageDlg('Command line cannot be empty.', mtWarning, [mbOK], 0);
    Exit;
  end;

  if SameText(ScopeName, 'Applications') then
    CmdKeyPath := SubKeyPath + '\shell\open\command'
  else
    CmdKeyPath := SubKeyPath + '\command';

  Reg := TRegistry.Create(KEY_WRITE);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if (not SameText(ScopeName, 'Applications')) and Reg.OpenKey(SubKeyPath, False) then
    begin
      if NewLabel <> '' then
        Reg.WriteString('', NewLabel);
      Reg.CloseKey;
    end;

    if Reg.OpenKey(CmdKeyPath, True) then
    begin
      Reg.WriteString('', NewCmd);
      Reg.CloseKey;
    end;
  finally
    Reg.Free;
  end;

  SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, nil, nil);
  ScanContextMenuEntries;
  ShowMessage('Context menu entry updated successfully.');
  SetStatus(' Updated context menu entry: ' + SubKeyPath);
end;
{$ELSE}
begin
  ShowMessage('Context menu management is only available on Windows.');
end;
{$ENDIF}

procedure TfrmMain.btnBrowseRemapExeClick(Sender: TObject);
var
  OldTitle, OldFilter: string;
begin
  OldTitle := OpenDialog1.Title;
  OldFilter := OpenDialog1.Filter;
  try
    OpenDialog1.Title := 'Select Target Executable';
    OpenDialog1.Filter := 'Executable Files (*.exe;*.bat;*.cmd)|*.exe;*.bat;*.cmd|All Files (*.*)|*.*';
    if OpenDialog1.Execute then
      edtEditVerbCmd.Text := '"' + OpenDialog1.FileName + '" "%1"';
  finally
    OpenDialog1.Title := OldTitle;
    OpenDialog1.Filter := OldFilter;
  end;
end;

procedure TfrmMain.btnTakeoverAssocClick(Sender: TObject);
{$IFDEF WINDOWS}
var
  Ini: TIniFile;
begin
  if MessageDlg('Take Back File Associations',
    'Enforce Ace''s Utilities as default handler for .txt and .md files?' + sLineBreak + sLineBreak +
    'This removes Windows 11 UserChoice overrides that redirect files to UWP Notepad, ' +
    'registers clean ProgIDs, and refreshes the Windows shell without admin rights.',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    RegisterFileAssociations(True);
    Ini := TIniFile.Create(ExtractFilePath(Application.ExeName) + 'AceUtils.ini');
    try
      Ini.WriteBool('FileAssociations', 'Registered', True);
    finally
      Ini.Free;
    end;
    ScanContextMenuEntries;
    ShowMessage('File associations reclaimed successfully!' + sLineBreak +
                '.txt and .md files will now open in Ace''s Utilities.');
    SetStatus(' File associations enforced for .txt and .md.');
  end;
end;
{$ELSE}
begin
  ShowMessage('File associations are only available on Windows.');
end;
{$ENDIF}

{ ----------------------------------------------------------------------------
  Core Search Engine
  ---------------------------------------------------------------------------- }

procedure TfrmMain.DoSearch(const APath, APattern, AContent: string;
  ARecursive, ACaseSensitive, AIncludeFolders: Boolean);
type
  TPendingResult = record
    FileName: string;
    Folder: string;
    Size: Int64;
    Date: TDateTime;
    ItemType: string;
  end;
var
  DirQueue: TStringList;
  PatternList: TStringList;
  Pending: array of TPendingResult;
  PendingCount: Integer;
  SR: TSearchRec;
  CurrentDir, FullFilePath, ContentQuery: string;
  QueueIndex: Integer;
  TickCount, LastTick: QWord;
  HasContentFilter: Boolean;
  IsFolder, NameMatches: Boolean;
  FilesScannedInDir: Integer;

  procedure EnqueueResult(const AFileName, AFolder: string; ASize: Int64;
    ADate: TDateTime; const AType: string);
  begin
    if PendingCount >= Length(Pending) then
      SetLength(Pending, Max(64, Length(Pending) * 2));
    Pending[PendingCount].FileName := AFileName;
    Pending[PendingCount].Folder := AFolder;
    Pending[PendingCount].Size := ASize;
    Pending[PendingCount].Date := ADate;
    Pending[PendingCount].ItemType := AType;
    Inc(PendingCount);
  end;

  procedure FlushPending;
  var
    k: Integer;
  begin
    if PendingCount = 0 then Exit;
    lvResults.Items.BeginUpdate;
    try
      for k := 0 to PendingCount - 1 do
        AddResult(Pending[k].FileName, Pending[k].Folder, Pending[k].Size,
          Pending[k].Date, Pending[k].ItemType);
    finally
      lvResults.Items.EndUpdate;
    end;
    PendingCount := 0;
  end;

begin
  HasContentFilter := (AContent <> '');
  if HasContentFilter and (not ACaseSensitive) then
    ContentQuery := LowerCase(AContent)
  else
    ContentQuery := AContent;

  PendingCount := 0;
  SetLength(Pending, 64);
  DirQueue := TStringList.Create;
  PatternList := TStringList.Create;
  try
    // Parsed (trimmed / lowercased) once so the traversal loop never allocates per pattern
    ParseSearchPatterns(APattern, ACaseSensitive, PatternList);

    DirQueue.Add(APath);
    QueueIndex := 0;
    LastTick := GetTickCount64;

    while (QueueIndex < DirQueue.Count) and (not FStopSearch) do
    begin
      CurrentDir := IncludeTrailingPathDelimiter(DirQueue[QueueIndex]);
      Inc(QueueIndex);
      Inc(FDirCount);

      // Periodically flush batched results, update UI, and process cancellation
      TickCount := GetTickCount64;
      if (TickCount - LastTick) >= 60 then
      begin
        LastTick := TickCount;
        FlushPending;
        SetActivity('Scanning: ' + CurrentDir + ' (' + IntToStr(FFileCount) + ' found)');
        SetCounts;
        Application.ProcessMessages;
        if FStopSearch then Break;
      end;

      if FStopSearch then Break;

      FilesScannedInDir := 0;

      // Scan folder
      if FindFirst(CurrentDir + '*', faAnyFile, SR) = 0 then
      begin
        try
          repeat
            if FStopSearch then Break;

            // Keep UI responsive during folder enumeration even when files do not match
            Inc(FilesScannedInDir);
            if (FilesScannedInDir and 31 = 0) then
            begin
              TickCount := GetTickCount64;
              if (TickCount - LastTick) >= 60 then
              begin
                LastTick := TickCount;
                FlushPending;
                SetActivity('Scanning: ' + CurrentDir + ' (' + IntToStr(FFileCount) + ' found)');
                SetCounts;
                Application.ProcessMessages;
                if FStopSearch then Break;
              end;
            end;

            // Skip '.' and '..'
            if (SR.Name = '.') or (SR.Name = '..') then
              Continue;

            IsFolder := (SR.Attr and faDirectory) <> 0;

            if IsFolder then
            begin
              // Check folder name if user requested folder inclusion
              if AIncludeFolders and (not HasContentFilter) then
              begin
                if MatchesSearchPatterns(SR.Name, PatternList, ACaseSensitive) then
                begin
                  EnqueueResult(SR.Name, CurrentDir, 0, SafeFileDateToDateTime(SR.Time), 'Folder');
                  Inc(FFileCount);
                end;
              end;

              // Enqueue subfolders if recursive and NOT a reparse point (avoids junction infinite loops in Win11)
              if ARecursive and ((SR.Attr and FILE_ATTRIBUTE_REPARSE_POINT) = 0) then
                DirQueue.Add(CurrentDir + SR.Name);
            end
            else
            begin
              // File checks
              NameMatches := MatchesSearchPatterns(SR.Name, PatternList, ACaseSensitive);
              if NameMatches then
              begin
                if FStopSearch then Break;
                FullFilePath := CurrentDir + SR.Name;
                if (not HasContentFilter) or FileContainsText(FullFilePath, ContentQuery, ACaseSensitive) then
                begin
                  EnqueueResult(SR.Name, CurrentDir, SR.Size, SafeFileDateToDateTime(SR.Time), 'File');
                  Inc(FFileCount);

                  if (PendingCount >= 200) or ((GetTickCount64 - LastTick) >= 60) then
                  begin
                    LastTick := GetTickCount64;
                    FlushPending;
                    SetActivity('Scanning: ' + CurrentDir + ' (' + IntToStr(FFileCount) + ' found)');
                    SetCounts;
                    Application.ProcessMessages;
                    if FStopSearch then Break;
                  end;
                end;
              end;
            end;

          until FindNext(SR) <> 0;
        finally
          SysUtils.FindClose(SR);
        end;
      end;
    end;

    FlushPending;
  finally
    PatternList.Free;
    DirQueue.Free;
  end;
end;

function TfrmMain.SafeFileDateToDateTime(ATime: LongInt): TDateTime;
begin
  try
    Result := FileDateToDateTime(ATime);
  except
    Result := 0;
  end;
end;

procedure TfrmMain.AddResult(const AFileName, AFolder: string; ASize: Int64;
  ADate: TDateTime; const AType: string);
var
  Item: TListItem;
  DateStr: string;
  Info: PResultInfo;
begin
  if ADate > 0 then
    DateStr := FormatDateTime('yyyy-mm-dd hh:nn:ss', ADate)
  else
    DateStr := '-';

  New(Info);
  Info^.Size := ASize;
  Info^.Date := ADate;
  Info^.IsFolder := (AType = 'Folder');

  Item := lvResults.Items.Add;
  Item.Data := Info;
  Item.Caption := AFileName;
  Item.SubItems.Add(ExcludeTrailingPathDelimiter(AFolder));
  if AType = 'Folder' then
    Item.SubItems.Add('')
  else
    Item.SubItems.Add(FormatFileSize(ASize, False));
  Item.SubItems.Add(DateStr);
  Item.SubItems.Add(AType);
end;

procedure TfrmMain.SetStatus(const AMsg: string);
begin
  StatusBar1.Panels[0].Text := AMsg;
end;

procedure TfrmMain.SetActivity(const AMsg: string);
begin
  lblActivity.Caption := AMsg;
end;

procedure TfrmMain.SetCounts;
begin
  StatusBar1.Panels[1].Text := Format('Files: %d', [FFileCount]);
  StatusBar1.Panels[2].Text := Format('Dirs: %d', [FDirCount]);
end;

procedure TfrmMain.SetSearching(AValue: Boolean);
begin
  FSearching := AValue;
  btnSearch.Enabled := not AValue;
  btnStop.Enabled := AValue;
  btnClear.Enabled := not AValue;
  edtPattern.Enabled := not AValue;
  edtSearchPath.Enabled := not AValue;
  edtContent.Enabled := not AValue;
  btnBrowse.Enabled := not AValue;
  ShellTreeView1.Enabled := not AValue;
  ProgressBar1.Visible := AValue;
  if AValue then
    Screen.Cursor := crHourGlass
  else
    Screen.Cursor := crDefault;
end;

function TfrmMain.FileContainsText(const AFilePath, AText: string;
  ACaseSensitive: Boolean): Boolean;
const
  CHUNK_SIZE = 64 * 1024;
  MAX_SCAN_BYTES = 30 * 1024 * 1024;
var
  FS: TFileStream;
  Chunk, Window, Tail, TargetText: string;
  BytesRead, OverlapLen, i: Integer;
  TotalRead: Int64;
  FirstChunk: Boolean;
begin
  Result := False;
  if FStopSearch or (AText = '') then Exit(False);

  // Skip known binary/media/archive files so content search stays fast
  if IsKnownBinaryExtension(AFilePath) or IsKnownImageExtension(AFilePath) then
    Exit(False);

  if ACaseSensitive then
    TargetText := AText
  else
    TargetText := LowerCase(AText);

  OverlapLen := Length(TargetText) - 1;
  if OverlapLen < 0 then OverlapLen := 0;

  try
    FS := TFileStream.Create(AFilePath, fmOpenRead or fmShareDenyNone);
    try
      if FS.Size <= 0 then Exit(False);

      SetLength(Chunk, CHUNK_SIZE);
      Tail := '';
      TotalRead := 0;
      FirstChunk := True;

      while (TotalRead < MAX_SCAN_BYTES) and (not FStopSearch) do
      begin
        BytesRead := FS.Read(Chunk[1], CHUNK_SIZE);
        if BytesRead <= 0 then Break;
        Inc(TotalRead, BytesRead);

        // Quick binary check on the first chunk: skip files containing NUL bytes
        // (unless UTF-16 BOM is present)
        if FirstChunk then
        begin
          FirstChunk := False;
          if not ((BytesRead >= 2) and
                  (((Byte(Chunk[1]) = $FF) and (Byte(Chunk[2]) = $FE)) or
                   ((Byte(Chunk[1]) = $FE) and (Byte(Chunk[2]) = $FF)))) then
          begin
            for i := 1 to Min(BytesRead, 4096) do
              if Chunk[i] = #0 then
                Exit(False);
          end;
        end;

        Window := Tail + Copy(Chunk, 1, BytesRead);
        if not ACaseSensitive then
          Window := LowerCase(Window);

        if Pos(TargetText, Window) > 0 then
          Exit(True);

        if (OverlapLen > 0) and (Length(Window) >= OverlapLen) then
          Tail := Copy(Window, Length(Window) - OverlapLen + 1, OverlapLen)
        else
          Tail := Window;
      end;
    finally
      FS.Free;
    end;
  except
    Result := False;
  end;
end;

{ ----------------------------------------------------------------------------
  Notepad Tab Implementation
  ---------------------------------------------------------------------------- }

procedure TfrmMain.RecalcNotepadCharCount;
var
  i, Total, EndLen: Integer;
begin
  Total := 0;
  EndLen := Length(LineEnding);
  for i := 0 to SynEdit1.Lines.Count - 1 do
  begin
    Inc(Total, Length(SynEdit1.Lines[i]));
    if i > 0 then
      Inc(Total, EndLen);
  end;
  FCachedCharCount := Total;
end;

procedure TfrmMain.OpenFileInNotepad(const AFileName: string);
const
  WARN_FILE_BYTES = 20 * 1024 * 1024;
var
  FS: TFileStream;
  RawBytes, CleanStr: string;
begin
  if (AFileName = '') or (not FileExists(AFileName)) then Exit;

  // Guard against opening binary files in the text editor
  if IsKnownBinaryExtension(AFileName) or IsKnownImageExtension(AFileName) or
     (not IsFileLikelyText(AFileName)) then
  begin
    MessageDlg('Cannot Open Binary File',
      'This file appears to be a binary or non-text file and cannot be edited in Notepad:' +
      LineEnding + LineEnding + AFileName, mtInformation, [mbOK], 0);
    Exit;
  end;

  if not PromptSaveIfModified then Exit;

  try
    FS := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
    try
      if FS.Size > WARN_FILE_BYTES then
      begin
        if MessageDlg('Large File',
          Format('"%s" is %s. Opening very large files in the editor may take a moment. Continue?',
            [ExtractFileName(AFileName), FormatFileSize(FS.Size)]),
          mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
          Exit;
      end;
      SetLength(RawBytes, FS.Size);
      if FS.Size > 0 then
        FS.ReadBuffer(RawBytes[1], FS.Size);
    finally
      FS.Free;
    end;

    CleanStr := ConvertToUTF8(RawBytes);
    if cbReplaceAITells.Checked then
      CleanStr := CleanAITells(CleanStr);
    AutoDetectHighlighter(AFileName);
    SynEdit1.Text := CleanStr;
    SynEdit1.Modified := False;
    SynEdit1.ClearUndo;
    SynEdit1.Invalidate;
    RecalcNotepadCharCount;

    FCurrentFileName := AFileName;
    FIsModified := False;
    lblCurrentFile.Caption := ExtractFileName(AFileName) + ' (' + AFileName + ')';
    Caption := 'Ace''s Utilities - ' + ExtractFileName(AFileName);
    RememberRecentFile(AFileName);
    ActivateTab(tabNotepad);
    UpdateNotepadStatus;
    UpdateSaveButtonState;
    if SynEdit1.CanFocus then
      SynEdit1.SetFocus;
    SetStatus(' Opened file: ' + AFileName);
  except
    on E: Exception do
      MessageDlg('Error opening file: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

function TfrmMain.SaveCurrentFile: Boolean;
begin
  if FCurrentFileName = '' then
  begin
    btnSaveAsClick(nil);
    Result := (FCurrentFileName <> '');
  end
  else
  begin
    try
      SynEdit1.Lines.SaveToFile(FCurrentFileName);
      FIsModified := False;
      lblCurrentFile.Caption := ExtractFileName(FCurrentFileName) + ' (' + FCurrentFileName + ')';
      Caption := 'Ace''s Utilities - ' + ExtractFileName(FCurrentFileName);
      UpdateNotepadStatus;
      UpdateSaveButtonState;
      SetStatus(' File saved: ' + FCurrentFileName);
      Result := True;
    except
      on E: Exception do
      begin
        MessageDlg('Error saving file: ' + E.Message, mtError, [mbOK], 0);
        Result := False;
      end;
    end;
  end;
end;

function TfrmMain.PromptSaveIfModified: Boolean;
var
  Res: Integer;
begin
  Result := True;
  if FIsModified then
  begin
    Res := MessageDlg('Save Changes',
      'The current document has unsaved modifications. Would you like to save before continuing?',
      mtConfirmation, [mbYes, mbNo, mbCancel], 0);
    if Res = mrYes then
      Result := SaveCurrentFile
    else if Res = mrCancel then
      Result := False;
  end;
end;

procedure TfrmMain.UpdateNotepadStatus;
var
  ModStr, NewCap: string;
begin
  if FIsModified then ModStr := 'Modified' else ModStr := 'Saved';
  NewCap := Format('Line: %d  Col: %d | Lines: %d | Chars: %d | UTF-8 | %s',
    [SynEdit1.CaretY, SynEdit1.CaretX, SynEdit1.Lines.Count, FCachedCharCount, ModStr]);
  if lblNotepadStatus.Caption <> NewCap then
    lblNotepadStatus.Caption := NewCap;
end;

procedure TfrmMain.UpdateSaveButtonState;
var
  OnNotepadTab: Boolean;
  HasContent: Boolean;
  CanSave: Boolean;
  CanSaveAs: Boolean;
  CanClose: Boolean;
begin
  OnNotepadTab := (PageControl1.ActivePage = tabNotepad);
  HasContent := (SynEdit1.Lines.Count > 1) or ((SynEdit1.Lines.Count = 1) and (Trim(SynEdit1.Lines[0]) <> ''));

  // Save is enabled if on Notepad tab and there are unsaved changes or an existing file is loaded
  CanSave := OnNotepadTab and (FIsModified or (FCurrentFileName <> ''));

  // Save As is always enabled on Notepad tab so empty/new files can be created/saved
  CanSaveAs := OnNotepadTab;

  // Close is enabled whenever a file is open or editor has content or modifications
  CanClose := (FCurrentFileName <> '') or HasContent or FIsModified;

  btnSaveFile.Enabled := CanSave;
  btnSaveAs.Enabled := CanSaveAs;
  btnUndo.Enabled := OnNotepadTab and SynEdit1.CanUndo;
  btnRedo.Enabled := OnNotepadTab and SynEdit1.CanRedo;
  if Assigned(btnCloseFile) then
    btnCloseFile.Enabled := CanClose;

  if Assigned(miNotepadSave) then
    miNotepadSave.Enabled := CanSave;
  if Assigned(miNotepadSaveAs) then
    miNotepadSaveAs.Enabled := CanSaveAs;
  if Assigned(miNotepadClose) then
    miNotepadClose.Enabled := CanClose;
end;

procedure TfrmMain.AutoDetectHighlighter(const AFileName: string);
var
  Ext, BaseName: string;
begin
  Ext := LowerCase(ExtractFileExt(AFileName));
  BaseName := LowerCase(ExtractFileName(AFileName));

  // Special extensionless or dot-files
  if (BaseName = 'dockerfile') or (BaseName = 'makefile') or (BaseName = 'gnumakefile') then
    cmbSyntax.ItemIndex := 13 // Shell Script
  else if (BaseName = '.gitignore') or (BaseName = '.gitattributes') or (BaseName = '.gitmodules') or
          (BaseName = '.editorconfig') then
    cmbSyntax.ItemIndex := 12 // INI / Config
  else if (BaseName = '.env') or (Pos('.env.', BaseName) = 1) or (BaseName = '.bashrc') or
          (BaseName = '.bash_profile') or (BaseName = '.zshrc') or (BaseName = '.profile') then
    cmbSyntax.ItemIndex := 13 // Shell Script

  // 1. Pascal / Delphi / Free Pascal
  else if (Ext = '.pas') or (Ext = '.pp') or (Ext = '.p') or (Ext = '.inc') or
          (Ext = '.lpr') or (Ext = '.dpr') or (Ext = '.dpk') then
    cmbSyntax.ItemIndex := 1

  // 2. Python
  else if (Ext = '.py') or (Ext = '.pyw') or (Ext = '.pyi') or (Ext = '.pyx') or
          (Ext = '.pxd') or (Ext = '.tac') or (Ext = '.wsgi') then
    cmbSyntax.ItemIndex := 2

  // 3. JavaScript / TypeScript / JSON
  else if (Ext = '.js') or (Ext = '.jsx') or (Ext = '.ts') or (Ext = '.tsx') or
          (Ext = '.mjs') or (Ext = '.cjs') or (Ext = '.json') or (Ext = '.json5') or
          (Ext = '.jsonc') or (Ext = '.map') or (Ext = '.webmanifest') then
    cmbSyntax.ItemIndex := 3

  // 4. HTML & Web Templates
  else if (Ext = '.html') or (Ext = '.htm') or (Ext = '.xhtml') or (Ext = '.shtml') or
          (Ext = '.asp') or (Ext = '.jsp') or (Ext = '.vue') or (Ext = '.svelte') or
          (Ext = '.twig') then
    cmbSyntax.ItemIndex := 4

  // 5. XML / SVG
  else if (Ext = '.xml') or (Ext = '.svg') or (Ext = '.xaml') or (Ext = '.plist') or
          (Ext = '.rss') or (Ext = '.atom') or (Ext = '.xsd') or (Ext = '.xsl') or
          (Ext = '.xslt') or (Ext = '.resx') or (Ext = '.manifest') or (Ext = '.pom') or
          (Ext = '.kml') or (Ext = '.gpx') or (Ext = '.config') or (Ext = '.nuspec') or
          (Ext = '.props') or (Ext = '.targets') or (Ext = '.wxs') or (Ext = '.wxi') or
          (Ext = '.csproj') or (Ext = '.vbproj') or (Ext = '.fsproj') or (Ext = '.vcxproj') or
          (Ext = '.lpi') or (Ext = '.lps') then
    cmbSyntax.ItemIndex := 5

  // 6. CSS & Stylesheets
  else if (Ext = '.css') or (Ext = '.scss') or (Ext = '.sass') or (Ext = '.less') or (Ext = '.pcss') then
    cmbSyntax.ItemIndex := 6

  // 7. PHP
  else if (Ext = '.php') or (Ext = '.php3') or (Ext = '.php4') or (Ext = '.php5') or
          (Ext = '.php7') or (Ext = '.php8') or (Ext = '.phtml') or (Ext = '.phps') then
    cmbSyntax.ItemIndex := 7

  // 8. C / C++ / C# / Go / Rust
  else if (Ext = '.c') or (Ext = '.cpp') or (Ext = '.cc') or (Ext = '.cxx') or
          (Ext = '.h') or (Ext = '.hpp') or (Ext = '.hxx') or (Ext = '.hh') or
          (Ext = '.cs') or (Ext = '.ino') or (Ext = '.cu') or (Ext = '.cuh') or
          (Ext = '.m') or (Ext = '.mm') or (Ext = '.idl') or (Ext = '.go') or (Ext = '.rs') then
    cmbSyntax.ItemIndex := 8

  // 9. Java & Kotlin / JVM
  else if (Ext = '.java') or (Ext = '.kt') or (Ext = '.kts') or (Ext = '.groovy') or (Ext = '.gradle') then
    cmbSyntax.ItemIndex := 9

  // 10. SQL & Databases
  else if (Ext = '.sql') or (Ext = '.ddl') or (Ext = '.dml') or (Ext = '.pgsql') or
          (Ext = '.plsql') or (Ext = '.cql') then
    cmbSyntax.ItemIndex := 10

  // 11. Batch / Windows Command
  else if (Ext = '.bat') or (Ext = '.cmd') or (Ext = '.btm') then
    cmbSyntax.ItemIndex := 11

  // 12. INI & Config / YAML / TOML
  else if (Ext = '.ini') or (Ext = '.cfg') or (Ext = '.conf') or (Ext = '.inf') or
          (Ext = '.properties') or (Ext = '.desktop') or (Ext = '.service') or
          (Ext = '.gitconfig') or (Ext = '.toml') or (Ext = '.yaml') or (Ext = '.yml') then
    cmbSyntax.ItemIndex := 12

  // 13. Unix Shell Script / Bash / Zsh / PowerShell
  else if (Ext = '.sh') or (Ext = '.bash') or (Ext = '.zsh') or (Ext = '.ksh') or
          (Ext = '.csh') or (Ext = '.tcsh') or (Ext = '.fish') or
          (Ext = '.ps1') or (Ext = '.psm1') or (Ext = '.psd1') then
    cmbSyntax.ItemIndex := 13

  // 14. Perl
  else if (Ext = '.pl') or (Ext = '.pm') or (Ext = '.t') or (Ext = '.pod') or (Ext = '.cgi') then
    cmbSyntax.ItemIndex := 14

  // 15. Visual Basic / VBScript
  else if (Ext = '.vb') or (Ext = '.vbs') or (Ext = '.bas') or (Ext = '.cls') or
          (Ext = '.frm') or (Ext = '.vba') then
    cmbSyntax.ItemIndex := 15

  // 16. Diff & Patch
  else if (Ext = '.diff') or (Ext = '.patch') then
    cmbSyntax.ItemIndex := 16

  // 17. TeX & LaTeX
  else if (Ext = '.tex') or (Ext = '.ltx') or (Ext = '.sty') or
          (Ext = '.bib') or (Ext = '.dtx') or (Ext = '.ins') then
    cmbSyntax.ItemIndex := 17

  // 18. Form (LFM / DFM)
  else if (Ext = '.lfm') or (Ext = '.dfm') or (Ext = '.fmx') then
    cmbSyntax.ItemIndex := 18

  // 19. PO Gettext
  else if (Ext = '.po') or (Ext = '.pot') then
    cmbSyntax.ItemIndex := 19

  // 20. Markdown
  else if (Ext = '.md') or (Ext = '.markdown') or (Ext = '.mdown') or (Ext = '.mkd') or
          (Ext = '.mkdn') or (Ext = '.mdwn') or (Ext = '.mdtxt') or (Ext = '.mdtext') then
    cmbSyntax.ItemIndex := 20

  else
    cmbSyntax.ItemIndex := 0;

  ApplySyntax(cmbSyntax.ItemIndex);
end;

procedure TfrmMain.ApplySyntax(Index: Integer);
begin
  SynEdit1.Highlighter := GetOrCreateHighlighter(Index);
  SynEdit1.Invalidate;
end;

procedure TfrmMain.cmbSyntaxChange(Sender: TObject);
begin
  ApplySyntax(cmbSyntax.ItemIndex);
end;

procedure TfrmMain.btnNewFileClick(Sender: TObject);
begin
  if not PromptSaveIfModified then Exit;

  SynEdit1.Clear;
  FCachedCharCount := 0;
  FCurrentFileName := '';
  FIsModified := False;
  lblCurrentFile.Caption := 'Untitled';
  Caption := 'Ace''s Utilities';
  cmbSyntax.ItemIndex := 0;
  ApplySyntax(0);
  UpdateNotepadStatus;
  UpdateSaveButtonState;
  if SynEdit1.CanFocus then
    SynEdit1.SetFocus;
end;

procedure TfrmMain.btnCloseFileClick(Sender: TObject);
begin
  if not PromptSaveIfModified then Exit;

  SynEdit1.Clear;
  FCachedCharCount := 0;
  FCurrentFileName := '';
  FIsModified := False;
  lblCurrentFile.Caption := 'Untitled';
  Caption := 'Ace''s Utilities';
  cmbSyntax.ItemIndex := 0;
  ApplySyntax(0);
  UpdateNotepadStatus;
  UpdateSaveButtonState;
  SetStatus(' Closed file.');
end;

procedure TfrmMain.btnOpenFileClick(Sender: TObject);
begin
  OpenDialog1.Title := 'Open File';
  OpenDialog1.Filter := FDefaultOpenFilter;
  if OpenDialog1.Execute then
    OpenFileInNotepad(OpenDialog1.FileName);
end;

procedure TfrmMain.btnSaveFileClick(Sender: TObject);
begin
  SaveCurrentFile;
end;

procedure TfrmMain.btnSaveAsClick(Sender: TObject);
var
  PrevFileName: string;
begin
  if FCurrentFileName <> '' then
    SaveDialog1.FileName := FCurrentFileName
  else
    SaveDialog1.FileName := SuggestFileName(SynEdit1.Lines);

  if SaveDialog1.Execute then
  begin
    PrevFileName := FCurrentFileName;
    FCurrentFileName := SaveDialog1.FileName;
    if SaveCurrentFile then
    begin
      RememberRecentFile(FCurrentFileName);
      AutoDetectHighlighter(FCurrentFileName);
    end
    else
      FCurrentFileName := PrevFileName;
    UpdateSaveButtonState;
  end;
end;

procedure TfrmMain.btnUndoClick(Sender: TObject);
begin
  SynEdit1.Undo;
end;

procedure TfrmMain.btnRedoClick(Sender: TObject);
begin
  SynEdit1.Redo;
end;

procedure TfrmMain.cbWordWrapClick(Sender: TObject);
begin
  if FLoadingSettings then Exit;
  if cbWordWrap.Checked then
  begin
    if FWrapPlugin = nil then
      FWrapPlugin := TLazSynEditLineWrapPlugin.Create(SynEdit1);
    SynEdit1.ScrollBars := ssVertical;
  end
  else
  begin
    SafelyFreeWrapPlugin(FWrapPlugin, SynEdit1);
    SynEdit1.ScrollBars := ssBoth;
  end;
  SaveAllOptions;
end;

procedure TfrmMain.cbReplaceAITellsClick(Sender: TObject);
begin
  if FLoadingSettings then Exit;

  if cbReplaceAITells.Checked then
  begin
    if MessageDlg('Replace AI Tells',
      'This feature automatically cleans common AI formatting artifacts:' + LineEnding +
      '  • Replaces em-dashes (—) and en-dashes (–) with hyphens (-)' + LineEnding +
      '  • Replaces curly double quotes (“ ”) with straight quotes (")' + LineEnding +
      '  • Replaces curly single quotes and apostrophes (‘ ’) with straight apostrophes ('')' + LineEnding + LineEnding +
      'This replacement runs ONLY when a file is opened or when text is pasted into the editor.' + LineEnding +
      '(It will NOT run on keypress, keydown, or typing events).' + LineEnding + LineEnding +
      'Do you want to enable this feature?',
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    begin
      cbReplaceAITells.Checked := False;
      Exit;
    end;
  end;

  SaveAllOptions;
end;

procedure TfrmMain.ApplyListFormatting(ANumbered: Boolean);
var
  TargetText, FormattedText: string;
  HasSelection: Boolean;
begin
  HasSelection := (SynEdit1.SelText <> '');
  if HasSelection then
    TargetText := SynEdit1.SelText
  else
    TargetText := SynEdit1.Text;

  if Trim(TargetText) = '' then Exit;

  if ANumbered then
    FormattedText := FormatAsNumberedList(TargetText, cbFormatHTML.Checked)
  else
    FormattedText := FormatAsBulletList(TargetText, cbFormatHTML.Checked);

  if HasSelection then
  begin
    SynEdit1.SelText := FormattedText;
  end
  else
  begin
    SynEdit1.Lines.BeginUpdate;
    try
      SynEdit1.SelectAll;
      SynEdit1.SelText := FormattedText;
      SynEdit1.CaretX := 1;
      SynEdit1.CaretY := 1;
    finally
      SynEdit1.Lines.EndUpdate;
    end;
  end;
end;

procedure TfrmMain.cbFormatHTMLClick(Sender: TObject);
begin
  btnFormatBullet.Visible := cbFormatHTML.Checked;
  if Assigned(miFormatBullet) then
    miFormatBullet.Visible := cbFormatHTML.Checked;
  if Assigned(miFormatHTML) then
    miFormatHTML.Checked := cbFormatHTML.Checked;
  if not FLoadingSettings then
    SaveAllOptions;
end;

procedure TfrmMain.btnFormatNumberedClick(Sender: TObject);
begin
  ApplyListFormatting(True);
end;

procedure TfrmMain.btnFormatBulletClick(Sender: TObject);
begin
  ApplyListFormatting(False);
end;

procedure TfrmMain.miFormatHTMLClick(Sender: TObject);
begin
  cbFormatHTML.Checked := not cbFormatHTML.Checked;
  cbFormatHTMLClick(cbFormatHTML);
end;

procedure TfrmMain.SynEdit1Paste(Sender: TObject; var AText: String;
  var AMode: TSynSelectionMode; ALogStartPos: TPoint;
  var AnAction: TSynCopyPasteAction);
begin
  if cbReplaceAITells.Checked then
    AText := CleanAITells(AText);
end;

procedure TfrmMain.btnFontColorClick(Sender: TObject);
begin
  if FCustomFontColor <> clNone then
    ColorDialog1.Color := FCustomFontColor
  else
    ColorDialog1.Color := SynEdit1.Font.Color;

  if ColorDialog1.Execute then
  begin
    FCustomFontColor := ColorDialog1.Color;
    SynEdit1.Font.Color := FCustomFontColor;
    SaveAllOptions;
  end;
end;

procedure TfrmMain.btnFindDialogClick(Sender: TObject);
begin
  pnlFindReplace.Visible := not pnlFindReplace.Visible;
  if pnlFindReplace.Visible then
  begin
    if SynEdit1.SelText <> '' then
      edtFindText.Text := SynEdit1.SelText;
    edtFindText.SetFocus;
  end;
end;

procedure TfrmMain.btnCloseFindClick(Sender: TObject);
begin
  pnlFindReplace.Visible := False;
end;

procedure TfrmMain.btnFindNextClick(Sender: TObject);
begin
  FindInEditor(False);
end;

procedure TfrmMain.FindInEditor(ABackwards: Boolean);
var
  FindOpts: TSynSearchOptions;
begin
  // F3 / Shift+F3 with nothing to look for opens the find bar instead
  if edtFindText.Text = '' then
  begin
    ShowFindBar(False);
    Exit;
  end;
  if PageControl1.ActivePage <> tabNotepad then
    ActivateTab(tabNotepad);

  FindOpts := [ssoFindContinue];
  if cbMatchCase.Checked then
    Include(FindOpts, ssoMatchCase);
  if cbWholeWord.Checked then
    Include(FindOpts, ssoWholeWord);
  if ABackwards then
    Include(FindOpts, ssoBackwards);

  if SynEdit1.SearchReplace(edtFindText.Text, '', FindOpts) = 0 then
  begin
    // Wrap around: search again from the start (or the end when going backwards)
    Exclude(FindOpts, ssoFindContinue);
    Include(FindOpts, ssoEntireScope);
    if SynEdit1.SearchReplace(edtFindText.Text, '', FindOpts) = 0 then
      ShowMessage('Text "' + edtFindText.Text + '" not found.')
    else
      SetStatus(' Search wrapped around the document.');
  end;
end;

procedure TfrmMain.ShowFindBar(AFocusReplace: Boolean);
begin
  if PageControl1.ActivePage <> tabNotepad then
    ActivateTab(tabNotepad);
  pnlFindReplace.Visible := True;
  // Seed the search box with a single-line selection
  if SynEdit1.SelAvail and (Pos(#10, SynEdit1.SelText) = 0) then
    edtFindText.Text := SynEdit1.SelText;
  if AFocusReplace and (edtFindText.Text <> '') then
  begin
    if edtReplaceText.CanFocus then
      edtReplaceText.SetFocus;
    edtReplaceText.SelectAll;
  end
  else
  begin
    if edtFindText.CanFocus then
      edtFindText.SetFocus;
    edtFindText.SelectAll;
  end;
end;

procedure TfrmMain.btnReplaceNextClick(Sender: TObject);
var
  FindOpts: TSynSearchOptions;
begin
  if edtFindText.Text = '' then Exit;

  FindOpts := [ssoReplace];
  if cbMatchCase.Checked then
    Include(FindOpts, ssoMatchCase);
  if cbWholeWord.Checked then
    Include(FindOpts, ssoWholeWord);

  if SynEdit1.SearchReplace(edtFindText.Text, edtReplaceText.Text, FindOpts) = 0 then
    ShowMessage('Text not found to replace.');
end;

procedure TfrmMain.btnReplaceAllClick(Sender: TObject);
var
  FindOpts: TSynSearchOptions;
  Count: Integer;
begin
  if edtFindText.Text = '' then Exit;

  FindOpts := [ssoReplaceAll];
  if cbMatchCase.Checked then
    Include(FindOpts, ssoMatchCase);
  if cbWholeWord.Checked then
    Include(FindOpts, ssoWholeWord);

  Count := SynEdit1.SearchReplace(edtFindText.Text, edtReplaceText.Text, FindOpts);
  ShowMessage(Format('Replaced %d occurrence(s).', [Count]));
end;

procedure TfrmMain.SynEdit1Change(Sender: TObject);
begin
  if not FIsModified then
  begin
    FIsModified := True;
    if FCurrentFileName <> '' then
    begin
      lblCurrentFile.Caption := '*' + ExtractFileName(FCurrentFileName) + ' (' + FCurrentFileName + ')';
      Caption := 'Ace''s Utilities - *' + ExtractFileName(FCurrentFileName);
    end
    else
    begin
      lblCurrentFile.Caption := '*Untitled';
      Caption := 'Ace''s Utilities - *Untitled';
    end;
  end;
  RecalcNotepadCharCount;
  UpdateNotepadStatus;
  UpdateSaveButtonState;
end;

procedure TfrmMain.SynEdit1Enter(Sender: TObject);
begin
  UpdateSaveButtonState;
end;

procedure TfrmMain.SynEdit1Exit(Sender: TObject);
begin
  UpdateSaveButtonState;
end;

procedure TfrmMain.SynEdit1StatusChange(Sender: TObject; Changes: TSynStatusChanges);
begin
  UpdateNotepadStatus;
  UpdateSaveButtonState;
end;

procedure TfrmMain.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_INSERT) or (Key = VK_CAPITAL) or (Key = VK_NUMLOCK) then
    UpdateKeyboardAndTimerStatus;

  // Handle Ctrl+A across all text editors / controls
  if (ssCtrl in Shift) and not (ssAlt in Shift) and ((Key = VK_A) or (Key = ord('A'))) then
  begin
    if (ActiveControl = SynEdit1) or ((PageControl1 <> nil) and (PageControl1.ActivePage = tabNotepad) and (SynEdit1 <> nil)) then
    begin
      SynEdit1.SelectAll;
      Key := 0;
      Exit;
    end
    else if ActiveControl is TCustomEdit then
    begin
      TCustomEdit(ActiveControl).SelectAll;
      Key := 0;
      Exit;
    end
    else if ActiveControl is TCustomMemo then
    begin
      TCustomMemo(ActiveControl).SelectAll;
      Key := 0;
      Exit;
    end;
  end;

  // Esc: stop a running search, or close the Notepad find bar.
  // (Not a menu shortcut: dialogs and in-place editors need Esc themselves.)
  if (Key = VK_ESCAPE) and (Shift = []) then
  begin
    if FSearching then
    begin
      btnStopClick(nil);
      Key := 0;
      Exit;
    end
    else if (PageControl1.ActivePage = tabNotepad) and pnlFindReplace.Visible then
    begin
      btnCloseFindClick(nil);
      if SynEdit1.CanFocus then
        SynEdit1.SetFocus;
      Key := 0;
      Exit;
    end;
  end;

  // Save / Save As / tab switching etc. are MainMenu1 shortcuts (see miFileMenuClick)

  // Delphi tip: Never let Form-level KeyPreview interfere with typing in active editor/edit controls!
  if (ActiveControl = SynEdit1) or (ActiveControl is TCustomEdit) or (ActiveControl is TCustomMemo) then
    Exit;
end;

procedure TfrmMain.popNotepadPopup(Sender: TObject);
begin
  UpdateSaveButtonState;
  miCut.Enabled := (SynEdit1.SelText <> '');
  miCopy.Enabled := (SynEdit1.SelText <> '');
  {$IFDEF WINDOWS}
  miPaste.Enabled := IsClipboardFormatAvailable(CF_UNICODETEXT) or IsClipboardFormatAvailable(CF_TEXT);
  {$ELSE}
  miPaste.Enabled := Clipboard.HasFormat(PredefinedClipboardFormat(pcfText));
  {$ENDIF}
  miDelete.Enabled := (SynEdit1.SelText <> '');
  miUndo.Enabled := SynEdit1.CanUndo;
  miRedo.Enabled := SynEdit1.CanRedo;
  miSelectAll.Enabled := (SynEdit1.Lines.Count > 0);
  miNotepadSave.Enabled := btnSaveFile.Enabled;
  miNotepadSaveAs.Enabled := btnSaveAs.Enabled;
  if Assigned(miNotepadClose) and Assigned(btnCloseFile) then
    miNotepadClose.Enabled := btnCloseFile.Enabled;
  if Assigned(miFormatBullet) and Assigned(cbFormatHTML) then
    miFormatBullet.Visible := cbFormatHTML.Checked;
  if Assigned(miFormatHTML) and Assigned(cbFormatHTML) then
    miFormatHTML.Checked := cbFormatHTML.Checked;
end;

procedure TfrmMain.miCutClick(Sender: TObject);
begin
  SynEdit1.CutToClipboard;
  CheckAndCollectClipboard;
  {$IFDEF WINDOWS}
  FLastClipboardSeq := GetClipboardSequenceNumber;
  {$ENDIF}
end;

procedure TfrmMain.miCopyClick(Sender: TObject);
begin
  SynEdit1.CopyToClipboard;
  CheckAndCollectClipboard;
  {$IFDEF WINDOWS}
  FLastClipboardSeq := GetClipboardSequenceNumber;
  {$ENDIF}
end;

procedure TfrmMain.miPasteClick(Sender: TObject);
begin
  SynEdit1.PasteFromClipboard;
end;

procedure TfrmMain.miDeleteClick(Sender: TObject);
begin
  SynEdit1.ClearSelection;
end;

procedure TfrmMain.miSelectAllClick(Sender: TObject);
begin
  SynEdit1.SelectAll;
end;

procedure TfrmMain.miUndoClick(Sender: TObject);
begin
  SynEdit1.Undo;
end;

procedure TfrmMain.miRedoClick(Sender: TObject);
begin
  SynEdit1.Redo;
end;

{ ----------------------------------------------------------------------------
  Memory & Notes Tab Implementation
  ---------------------------------------------------------------------------- }

function TfrmMain.GetMemoryCapacityFromIndex(AIndex: Integer): Integer;
begin
  case AIndex of
    1: Result := 5;
    2: Result := 4;
    3: Result := 3;
    4: Result := 2;
    5: Result := 1;
    else Result := 0; // 0 = None
  end;
end;

function TfrmMain.GetMemoryIndexFromCapacity(ACapacity: Integer): Integer;
begin
  case ACapacity of
    5: Result := 1;
    4: Result := 2;
    3: Result := 3;
    2: Result := 4;
    1: Result := 5;
    else Result := 0; // 0 = None
  end;
end;

function TfrmMain.CountLines(const S: string): Integer;
var
  i, Cnt: Integer;
begin
  if S = '' then
  begin
    Result := 0;
    Exit;
  end;
  Cnt := 1;
  for i := 1 to Length(S) do
    if S[i] = #10 then
      Inc(Cnt);
  Result := Cnt;
end;

function TfrmMain.MakeSnippet(const S: string): string;
var
  i: Integer;
  Res: string;
begin
  Res := '';
  for i := 1 to Length(S) do
  begin
    if (S[i] = #13) or (S[i] = #10) or (S[i] = #9) then
      Res := Res + ' '
    else
      Res := Res + S[i];
    if Length(Res) >= 80 then Break;
  end;
  Result := Trim(Res);
end;

function TfrmMain.GetNotesPath: string;
begin
  Result := ExtractFilePath(Application.ExeName) + 'AceUtils_Notes.txt';
end;

procedure TfrmMain.LoadQuickNotes;
var
  Path: string;
begin
  Path := GetNotesPath;
  if FileExists(Path) then
  begin
    try
      mmoQuickNotes.Lines.LoadFromFile(Path);
      lblNotesStats.Caption := Format('%d chars | %d lines', [Length(mmoQuickNotes.Text), mmoQuickNotes.Lines.Count]);
      FNotesModified := False;
    except
      // ignore
    end;
  end;
end;

procedure TfrmMain.SaveQuickNotes;
var
  Path: string;
begin
  Path := GetNotesPath;
  try
    mmoQuickNotes.Lines.SaveToFile(Path);
    FNotesModified := False;
    FNotesDirtyTick := 0;
  except
    // ignore
  end;
end;

procedure TfrmMain.FlushQuickNotesIfDirty(AForce: Boolean);
begin
  if not FNotesModified then Exit;
  if AForce or ((FNotesDirtyTick > 0) and ((GetTickCount64 - FNotesDirtyTick) >= 1500)) then
    SaveQuickNotes;
end;

{$IFDEF WINDOWS}
function TfrmMain.GetWinClipboardText(out AText: string; out AOpened: Boolean): Boolean;
var
  hData: HANDLE;
  pData: Pointer;
begin
  Result := False;
  AOpened := False;
  AText := '';
  // Non-blocking: if another app holds the clipboard lock, let the next timer tick retry
  if not OpenClipboard(0) then
    Exit;
  AOpened := True;
  try
    if IsClipboardFormatAvailable(CF_UNICODETEXT) then
    begin
      hData := GetClipboardData(CF_UNICODETEXT);
      if hData <> 0 then
      begin
        pData := GlobalLock(hData);
        if pData <> nil then
        begin
          try
            AText := UTF8Encode(WideString(PWideChar(pData)));
            Result := (AText <> '');
          finally
            GlobalUnlock(hData);
          end;
        end;
      end;
    end
    else if IsClipboardFormatAvailable(CF_TEXT) then
    begin
      hData := GetClipboardData(CF_TEXT);
      if hData <> 0 then
      begin
        pData := GlobalLock(hData);
        if pData <> nil then
        begin
          try
            AText := AnsiToUTF8(PAnsiChar(pData));
            Result := (AText <> '');
          finally
            GlobalUnlock(hData);
          end;
        end;
      end;
    end;
  finally
    CloseClipboard;
  end;
end;
{$ENDIF}

function TfrmMain.CheckAndCollectClipboard: Boolean;
var
  ClipText: string;
  {$IFDEF WINDOWS}
  Opened: Boolean;
  HasText: Boolean;
  {$ENDIF}
begin
  Result := True;
  if FMemoryLimit <= 0 then Exit;

  {$IFDEF WINDOWS}
  HasText := GetWinClipboardText(ClipText, Opened);
  if not Opened then
    Exit(False); // Clipboard is currently locked by copying process; retry on next tick
  if not HasText then
    Exit(True);  // Opened successfully but format is not text; sequence can advance
  {$ELSE}
  try
    if not Clipboard.HasFormat(PredefinedClipboardFormat(pcfText)) then Exit(True);
    ClipText := Clipboard.AsText;
  except
    Exit(True);
  end;
  {$ENDIF}

  if Trim(ClipText) = '' then Exit(True);

  // Ignore if identical to the most recent fragment
  if (Length(FMemoryFragments) > 0) and (FMemoryFragments[0].Content = ClipText) then
    Exit(True);

  AddMemoryFragment(ClipText);
  Result := True;
end;

procedure TfrmMain.AddMemoryFragment(const AText: string);
var
  Frag: TMemoryFragment;
  i: Integer;
begin
  if FMemoryLimit <= 0 then Exit;
  if Trim(AText) = '' then Exit;

  // If this exact text already exists elsewhere in the list, remove it so we can push it to the top
  for i := 0 to High(FMemoryFragments) do
  begin
    if FMemoryFragments[i].Content = AText then
    begin
      DeleteMemoryFragmentInternal(i);
      Break;
    end;
  end;

  // Build fragment record
  Inc(FMemoryIdCounter);
  Frag.ID := FMemoryIdCounter;
  Frag.Content := AText;
  Frag.Timestamp := Now;
  Frag.CharCount := Length(AText);
  Frag.LineCount := CountLines(AText);
  Frag.Preview := MakeSnippet(AText);

  // Insert at top (index 0)
  SetLength(FMemoryFragments, Length(FMemoryFragments) + 1);
  for i := High(FMemoryFragments) downto 1 do
    FMemoryFragments[i] := FMemoryFragments[i - 1];
  FMemoryFragments[0] := Frag;

  // Prune to limit without an extra intermediate redraw
  if (FMemoryLimit > 0) and (Length(FMemoryFragments) > FMemoryLimit) then
    SetLength(FMemoryFragments, FMemoryLimit);

  // Refresh UI list view selecting the new fragment
  RefreshMemoryListView(True);
  UpdateMemoryStatusUI;
end;

procedure TfrmMain.DeleteMemoryFragmentInternal(AIndex: Integer);
var
  i: Integer;
begin
  if (AIndex < 0) or (AIndex > High(FMemoryFragments)) then Exit;
  for i := AIndex to High(FMemoryFragments) - 1 do
    FMemoryFragments[i] := FMemoryFragments[i + 1];
  SetLength(FMemoryFragments, Length(FMemoryFragments) - 1);
end;

procedure TfrmMain.PruneMemoryFragments;
begin
  if (FMemoryLimit > 0) and (Length(FMemoryFragments) > FMemoryLimit) then
  begin
    SetLength(FMemoryFragments, FMemoryLimit);
    RefreshMemoryListView;
    UpdateMemoryStatusUI;
  end;
end;

procedure TfrmMain.RefreshMemoryListView(ASelectFirst: Boolean);
var
  i: Integer;
  Item: TListItem;
  SavedSel: Integer;
begin
  lvMemory.Items.BeginUpdate;
  try
    SavedSel := -1;
    if (not ASelectFirst) and (lvMemory.Selected <> nil) then
      SavedSel := lvMemory.Selected.Index;

    lvMemory.Items.Clear;
    for i := 0 to High(FMemoryFragments) do
    begin
      Item := lvMemory.Items.Add;
      Item.Caption := IntToStr(i + 1);
      Item.SubItems.Add(FormatDateTime('m/d/yyyy h:nn:ss am/pm', FMemoryFragments[i].Timestamp));
      if FMemoryFragments[i].LineCount > 1 then
        Item.SubItems.Add(Format('%d c, %d L', [FMemoryFragments[i].CharCount, FMemoryFragments[i].LineCount]))
      else
        Item.SubItems.Add(Format('%d chars', [FMemoryFragments[i].CharCount]));
      Item.SubItems.Add(FMemoryFragments[i].Preview);
    end;

    if ASelectFirst and (lvMemory.Items.Count > 0) then
    begin
      lvMemory.Selected := lvMemory.Items[0];
      lvMemory.ItemIndex := 0;
      mmoMemPreview.Text := FMemoryFragments[0].Content;
      lblMemPreviewInfo.Caption := Format('%s | %d chars | %d lines', [
        FormatDateTime('m/d/yyyy h:nn:ss am/pm', FMemoryFragments[0].Timestamp),
        FMemoryFragments[0].CharCount,
        FMemoryFragments[0].LineCount
      ]);
    end
    else if (SavedSel >= 0) and (SavedSel < lvMemory.Items.Count) then
    begin
      lvMemory.Selected := lvMemory.Items[SavedSel];
      lvMemory.ItemIndex := SavedSel;
      mmoMemPreview.Text := FMemoryFragments[SavedSel].Content;
      lblMemPreviewInfo.Caption := Format('%s | %d chars | %d lines', [
        FormatDateTime('m/d/yyyy h:nn:ss am/pm', FMemoryFragments[SavedSel].Timestamp),
        FMemoryFragments[SavedSel].CharCount,
        FMemoryFragments[SavedSel].LineCount
      ]);
    end
    else if lvMemory.Items.Count > 0 then
    begin
      lvMemory.Selected := lvMemory.Items[0];
      lvMemory.ItemIndex := 0;
      mmoMemPreview.Text := FMemoryFragments[0].Content;
      lblMemPreviewInfo.Caption := Format('%s | %d chars | %d lines', [
        FormatDateTime('m/d/yyyy h:nn:ss am/pm', FMemoryFragments[0].Timestamp),
        FMemoryFragments[0].CharCount,
        FMemoryFragments[0].LineCount
      ]);
    end
    else
    begin
      mmoMemPreview.Text := '';
      lblMemPreviewInfo.Caption := '0 chars | 0 lines';
    end;

    lblMemCount.Caption := Format('%d fragment(s)', [Length(FMemoryFragments)]);
  finally
    lvMemory.Items.EndUpdate;
  end;
  UpdateMemoryButtonStates;
end;

procedure TfrmMain.UpdateMemoryStatusUI;
begin
  if FMemoryLimit <= 0 then
  begin
    lblMemoryBadge.Caption := '○ Disabled (Not collecting)';
    if FDarkMode then
      lblMemoryBadge.Font.Color := $00808080
    else
      lblMemoryBadge.Font.Color := clGray;
  end
  else if FMemoryLimit = 1 then
  begin
    lblMemoryBadge.Caption := '● Active (Collecting only 1 fragment)';
    if FDarkMode then
      lblMemoryBadge.Font.Color := $0034D399
    else
      lblMemoryBadge.Font.Color := $00059669;
  end
  else
  begin
    lblMemoryBadge.Caption := Format('● Active (Collecting last %d fragments)', [FMemoryLimit]);
    if FDarkMode then
      lblMemoryBadge.Font.Color := $0034D399
    else
      lblMemoryBadge.Font.Color := $00059669;
  end;
  UpdateMemoryButtonStates;
end;

procedure TfrmMain.UpdateMemoryButtonStates;
var
  HasSelection: Boolean;
  HasItems: Boolean;
  HasNotes: Boolean;
begin
  HasSelection := (lvMemory.Selected <> nil);
  HasItems := (Length(FMemoryFragments) > 0);
  HasNotes := (Trim(mmoQuickNotes.Text) <> '');

  btnMemoryTransferNotepad.Enabled := HasSelection or HasItems or HasNotes;
  btnMemoryCopy.Enabled := HasSelection or (Trim(mmoMemPreview.Text) <> '');
  btnMemorySendToNotes.Enabled := HasSelection or (Trim(mmoMemPreview.Text) <> '');
  btnMemoryDelete.Enabled := HasSelection;
  btnClearMemory.Enabled := HasItems;

  btnNotesTransferNotepad.Enabled := HasNotes;
  btnNotesCopy.Enabled := HasNotes;
  btnNotesClear.Enabled := HasNotes;

  if Assigned(miMemTransferNotepad) then
    miMemTransferNotepad.Enabled := HasSelection or HasItems;
  if Assigned(miMemTransferNotepadAppend) then
    miMemTransferNotepadAppend.Enabled := HasSelection or HasItems;
  if Assigned(miMemTransferNotepadNew) then
    miMemTransferNotepadNew.Enabled := HasSelection or HasItems;
  if Assigned(miMemCopyToClip) then
    miMemCopyToClip.Enabled := HasSelection;
  if Assigned(miMemSendToNotes) then
    miMemSendToNotes.Enabled := HasSelection;
  if Assigned(miMemDelete) then
    miMemDelete.Enabled := HasSelection;
  if Assigned(miMemClearAll) then
    miMemClearAll.Enabled := HasItems;
end;

procedure TfrmMain.TransferMemoryToNotepad(const AText: string; AMode: TMemoryTransferMode);
var
  TargetText: string;
begin
  TargetText := AText;
  if TargetText = '' then
  begin
    if (lvMemory.Selected <> nil) and (lvMemory.Selected.Index < Length(FMemoryFragments)) then
      TargetText := FMemoryFragments[lvMemory.Selected.Index].Content
    else if Trim(mmoMemPreview.Text) <> '' then
      TargetText := mmoMemPreview.Text
    else if Trim(mmoQuickNotes.Text) <> '' then
      TargetText := mmoQuickNotes.Text;
  end;

  if TargetText = '' then
  begin
    MessageDlg('Transfer to Notepad', 'No memory fragment or note content selected to transfer.', mtInformation, [mbOK], 0);
    Exit;
  end;

  case AMode of
    mtmNewDocument:
    begin
      if not PromptSaveIfModified then Exit;
      SynEdit1.Lines.Clear;
      SynEdit1.Text := TargetText;
      FCurrentFileName := '';
    end;
    mtmAppend:
    begin
      if (SynEdit1.Lines.Count = 0) or ((SynEdit1.Lines.Count = 1) and (SynEdit1.Lines[0] = '')) then
        SynEdit1.Text := TargetText
      else
      begin
        SynEdit1.Lines.Add('');
        SynEdit1.Lines.Add(TargetText);
      end;
    end;
    mtmInsertOrCaret:
    begin
      if (SynEdit1.Lines.Count = 0) or ((SynEdit1.Lines.Count = 1) and (SynEdit1.Lines[0] = '')) then
        SynEdit1.Text := TargetText
      else
        SynEdit1.SelText := TargetText;
    end;
  end;

  // Mark document as modified / unsaved
  SynEdit1.Modified := True;
  FIsModified := True;
  if FCurrentFileName <> '' then
    lblCurrentFile.Caption := '*' + ExtractFileName(FCurrentFileName) + ' (' + FCurrentFileName + ')'
  else
    lblCurrentFile.Caption := '*Untitled Document';

  ActivateTab(tabNotepad);
  RecalcNotepadCharCount;
  UpdateNotepadStatus;
  UpdateSaveButtonState;
  SetStatus(' Memory fragment transferred to Notepad (marked unsaved)');
  SynEdit1.SetFocus;
end;

procedure TfrmMain.cmbMemoryLimitChange(Sender: TObject);
begin
  FMemoryLimit := GetMemoryCapacityFromIndex(cmbMemoryLimit.ItemIndex);
  tmrClipboard.Enabled := (FMemoryLimit > 0);
  PruneMemoryFragments;
  UpdateMemoryStatusUI;
  SaveAllOptions;
end;

procedure TfrmMain.btnMemoryTransferNotepadClick(Sender: TObject);
begin
  TransferMemoryToNotepad('', mtmInsertOrCaret);
end;

procedure TfrmMain.btnMemoryCopyClick(Sender: TObject);
var
  Target: string;
begin
  if (lvMemory.Selected <> nil) and (lvMemory.Selected.Index < Length(FMemoryFragments)) then
    Target := FMemoryFragments[lvMemory.Selected.Index].Content
  else
    Target := mmoMemPreview.Text;

  if Target <> '' then
  begin
    Clipboard.AsText := Target;
    SetStatus(' Fragment copied to clipboard');
  end;
end;

procedure TfrmMain.btnMemorySendToNotesClick(Sender: TObject);
var
  Target: string;
begin
  if (lvMemory.Selected <> nil) and (lvMemory.Selected.Index < Length(FMemoryFragments)) then
    Target := FMemoryFragments[lvMemory.Selected.Index].Content
  else
    Target := mmoMemPreview.Text;

  if Target <> '' then
  begin
    if (mmoQuickNotes.Lines.Count = 0) or ((mmoQuickNotes.Lines.Count = 1) and (mmoQuickNotes.Lines[0] = '')) then
      mmoQuickNotes.Text := Target
    else
    begin
      mmoQuickNotes.Lines.Add('');
      mmoQuickNotes.Lines.Add('--- Fragment (' + FormatDateTime('m/d/yyyy h:nn:ss am/pm', Now) + ') ---');
      mmoQuickNotes.Lines.Add(Target);
    end;
    SaveQuickNotes;
    SetStatus(' Fragment appended to Quick Notes');
  end;
end;

procedure TfrmMain.btnMemoryDeleteClick(Sender: TObject);
begin
  if (lvMemory.Selected <> nil) and (lvMemory.Selected.Index < Length(FMemoryFragments)) then
  begin
    DeleteMemoryFragmentInternal(lvMemory.Selected.Index);
    RefreshMemoryListView;
    SetStatus(' Memory fragment removed');
  end;
end;

procedure TfrmMain.btnClearMemoryClick(Sender: TObject);
begin
  if Length(FMemoryFragments) = 0 then Exit;
  if MessageDlg('Clear Memory', 'Are you sure you want to clear all memory fragments?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    SetLength(FMemoryFragments, 0);
    RefreshMemoryListView;
    SetStatus(' All memory fragments cleared');
  end;
end;

procedure TfrmMain.lvMemorySelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
var
  Idx: Integer;
begin
  if Selected and (Item <> nil) then
  begin
    Idx := Item.Index;
    if (Idx >= 0) and (Idx < Length(FMemoryFragments)) then
    begin
      mmoMemPreview.Text := FMemoryFragments[Idx].Content;
      lblMemPreviewInfo.Caption := Format('%s | %d chars | %d lines', [
        FormatDateTime('m/d/yyyy h:nn:ss am/pm', FMemoryFragments[Idx].Timestamp),
        FMemoryFragments[Idx].CharCount,
        FMemoryFragments[Idx].LineCount
      ]);
    end;
  end;
  UpdateMemoryButtonStates;
end;

procedure TfrmMain.lvMemoryDblClick(Sender: TObject);
begin
  btnMemoryTransferNotepadClick(Sender);
end;

procedure TfrmMain.btnNotesTransferNotepadClick(Sender: TObject);
begin
  if Trim(mmoQuickNotes.Text) = '' then Exit;
  TransferMemoryToNotepad(mmoQuickNotes.Text, mtmInsertOrCaret);
end;

procedure TfrmMain.btnNotesCopyClick(Sender: TObject);
begin
  if mmoQuickNotes.Text <> '' then
  begin
    Clipboard.AsText := mmoQuickNotes.Text;
    SetStatus(' Quick Notes copied to clipboard');
  end;
end;

procedure TfrmMain.btnNotesClearClick(Sender: TObject);
begin
  if Trim(mmoQuickNotes.Text) = '' then Exit;
  if MessageDlg('Clear Notes', 'Are you sure you want to clear the Quick Notes scratchpad?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    mmoQuickNotes.Clear;
    SaveQuickNotes;
    SetStatus(' Quick Notes cleared');
  end;
end;

procedure TfrmMain.mmoQuickNotesChange(Sender: TObject);
begin
  FNotesModified := True;
  FNotesDirtyTick := GetTickCount64;
  lblNotesStats.Caption := Format('%d chars | %d lines', [Length(mmoQuickNotes.Text), mmoQuickNotes.Lines.Count]);
  UpdateMemoryButtonStates;
end;

procedure TfrmMain.miMemTransferNotepadClick(Sender: TObject);
begin
  TransferMemoryToNotepad('', mtmInsertOrCaret);
end;

procedure TfrmMain.miMemTransferNotepadAppendClick(Sender: TObject);
begin
  TransferMemoryToNotepad('', mtmAppend);
end;

procedure TfrmMain.miMemTransferNotepadNewClick(Sender: TObject);
begin
  TransferMemoryToNotepad('', mtmNewDocument);
end;

procedure TfrmMain.miMemCopyToClipClick(Sender: TObject);
begin
  btnMemoryCopyClick(Sender);
end;

procedure TfrmMain.miMemSendToNotesClick(Sender: TObject);
begin
  btnMemorySendToNotesClick(Sender);
end;

procedure TfrmMain.miMemDeleteClick(Sender: TObject);
begin
  btnMemoryDeleteClick(Sender);
end;

procedure TfrmMain.miMemClearAllClick(Sender: TObject);
begin
  btnClearMemoryClick(Sender);
end;

procedure TfrmMain.tmrClipboardTimer(Sender: TObject);
{$IFDEF WINDOWS}
var
  CurSeq: DWORD;
begin
  if FMemoryLimit <= 0 then Exit;
  try
    CurSeq := GetClipboardSequenceNumber;
    if CurSeq <> FLastClipboardSeq then
    begin
      if CheckAndCollectClipboard then
        FLastClipboardSeq := CurSeq;
    end;
  except
    // ignore
  end;
end;
{$ELSE}
begin
  if FMemoryLimit <= 0 then Exit;
  CheckAndCollectClipboard;
end;
{$ENDIF}

{ ----------------------------------------------------------------------------
  Keyboard Status, Timer, and About Tab Implementation
  ---------------------------------------------------------------------------- }

procedure TfrmMain.tmrStatusTimer(Sender: TObject);
begin
  UpdateKeyboardAndTimerStatus;
end;

procedure TfrmMain.FormKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_INSERT) or (Key = VK_CAPITAL) or (Key = VK_NUMLOCK) then
    UpdateKeyboardAndTimerStatus;
end;

procedure TfrmMain.FormResize(Sender: TObject);
var
  i, RightPanelsWidth: Integer;
begin
  if Visible and (not FLoadingSettings) and (WindowState = wsNormal) then
  begin
    FNormalBounds := BoundsRect;
    FHasNormalBounds := True;
  end;
  if (StatusBar1 = nil) or (StatusBar1.Panels.Count = 0) then Exit;
  // Sum the real (DPI-scaled) widths of the right-hand panels and reserve a
  // square for the size grip, so the clock/INS panels stay on screen at any scaling
  RightPanelsWidth := StatusBar1.ClientHeight;
  for i := 1 to StatusBar1.Panels.Count - 1 do
    Inc(RightPanelsWidth, StatusBar1.Panels[i].Width);
  StatusBar1.Panels[0].Width := Max(Scale96ToForm(200), StatusBar1.ClientWidth - RightPanelsWidth);
end;

procedure TfrmMain.StatusBar1DrawPanel(StatusBar: TStatusBar; Panel: TStatusPanel; const Rect: TRect);
var
  X, Y: Integer;
  DrawTxt: string;
  TxtW, TxtH: Integer;
  R: TRect;
begin
  if (StatusBar = nil) or (Panel = nil) then Exit;

  // Fill panel background using the themed status bar background
  StatusBar.Canvas.Brush.Color := StatusBar.Color;
  StatusBar.Canvas.FillRect(Rect);

  // Subtle separator between panels (except after the last panel)
  if (Panel.Index < StatusBar.Panels.Count - 1) and (Rect.Right > Rect.Left) then
  begin
    if FDarkMode then
      StatusBar.Canvas.Pen.Color := $003C3834
    else
      StatusBar.Canvas.Pen.Color := clBtnShadow;
    StatusBar.Canvas.Line(Rect.Right - 1, Rect.Top + 2, Rect.Right - 1, Rect.Bottom - 2);
  end;

  DrawTxt := Panel.Text;
  if DrawTxt = '' then Exit;

  // Configure high-contrast foreground font colors
  StatusBar.Canvas.Font.Assign(StatusBar.Font);
  if FDarkMode then
  begin
    if Panel.Index in [3, 4, 5] then
      StatusBar.Canvas.Font.Color := $0050D0FF   // Crisp amber/cyan highlight for active lock indicators
    else
      StatusBar.Canvas.Font.Color := $00F0F0F0;  // Clean readable light silver for status text, counts, and clock
  end
  else
  begin
    if Panel.Index in [3, 4, 5] then
      StatusBar.Canvas.Font.Color := $00902000   // Bold dark navy / crimson for active lock indicators
    else
      StatusBar.Canvas.Font.Color := clWindowText;
  end;

  StatusBar.Canvas.Brush.Style := bsClear;

  TxtW := StatusBar.Canvas.TextWidth(DrawTxt);
  TxtH := StatusBar.Canvas.TextHeight(DrawTxt);
  Y := Rect.Top + (Rect.Height - TxtH) div 2;

  case Panel.Alignment of
    taCenter:
      X := Rect.Left + (Rect.Width - TxtW) div 2;
    taRightJustify:
      X := Rect.Right - TxtW - 6;
  else
    X := Rect.Left + 6;
  end;

  R := Rect;
  R.Left := R.Left + 2;
  R.Right := R.Right - 2;
  R.Top := R.Top + 1;
  R.Bottom := R.Bottom - 1;
  StatusBar.Canvas.TextRect(R, X, Y, DrawTxt);
end;

procedure TfrmMain.UpdateKeyboardAndTimerStatus;
var
  TimeStr: string;
{$IFDEF WINDOWS}
  CapsLockOn, NumLockOn, InsertOn: Boolean;
  CapsStr, NumStr, InsStr: string;
{$ENDIF}
begin
  FlushQuickNotesIfDirty(False);

  {$IFDEF WINDOWS}
  CapsLockOn := (GetKeyState(VK_CAPITAL) and 1) <> 0;
  NumLockOn  := (GetKeyState(VK_NUMLOCK) and 1) <> 0;
  if (PageControl1 <> nil) and (PageControl1.ActivePage = tabNotepad) and (SynEdit1 <> nil) then
    InsertOn := not SynEdit1.InsertMode
  else
    InsertOn := (GetKeyState(VK_INSERT) and 1) <> 0;

  if CapsLockOn then CapsStr := 'CAPS' else CapsStr := '';
  if NumLockOn then NumStr := 'NUM' else NumStr := '';
  if InsertOn then InsStr := 'OVR' else InsStr := 'INS';

  if StatusBar1.Panels[3].Text <> CapsStr then
    StatusBar1.Panels[3].Text := CapsStr;
  if StatusBar1.Panels[4].Text <> NumStr then
    StatusBar1.Panels[4].Text := NumStr;
  if StatusBar1.Panels[5].Text <> InsStr then
    StatusBar1.Panels[5].Text := InsStr;
  {$ENDIF}

  TimeStr := FormatDateTime('hh:nn:ss am/pm', Now);
  if StatusBar1.Panels[6].Text <> TimeStr then
    StatusBar1.Panels[6].Text := TimeStr;
end;

procedure TfrmMain.pnlLinkWebClick(Sender: TObject);
begin
  OpenURL('http://twilightsurfers.net');
end;

procedure TfrmMain.pnlLinkFavAmpClick(Sender: TObject);
begin
  OpenURL('https://player.favamp.com');
end;

procedure TfrmMain.pnlLinkRankGalacticClick(Sender: TObject);
begin
  OpenURL('https://rankgalactic.com');
end;

procedure TfrmMain.pnlLinkXClick(Sender: TObject);
begin
  OpenURL('https://x.com/TwilightSurfers');
end;

procedure TfrmMain.pnlLinkGithubClick(Sender: TObject);
begin
  OpenURL('https://github.com/TwilightSurfers/AceUtitlies');
end;

procedure TfrmMain.LoadAboutContent;
begin
  if FAboutLoaded then Exit;
  FAboutLoaded := True;

  try
    imgLinkWeb.Picture.PNG.LoadFromLazarusResource('search-the-web');
  except
  end;
  try
    imgLinkFavAmp.Picture.PNG.LoadFromLazarusResource('favAMP');
  except
  end;
  try
    imgLinkRankGalactic.Picture.PNG.LoadFromLazarusResource('Rank-Galactic-SEO');
  except
  end;
  try
    imgLinkX.Picture.PNG.LoadFromLazarusResource('x-logo');
  except
  end;
  try
    imgLinkGithub.Picture.PNG.LoadFromLazarusResource('maven-mvp');
  except
  end;

  mmoAboutFeatures.Lines.Clear;
  mmoAboutFeatures.Lines.Add('=== ACE''S UTILITIES (AceUtils) ===');
  mmoAboutFeatures.Lines.Add('Fast Windows Search, Modern Notepad Replacement & Shell Management');
  mmoAboutFeatures.Lines.Add('Developed by Twilight Surfers Development | Released under the MIT License.');
  mmoAboutFeatures.Lines.Add('');
  mmoAboutFeatures.Lines.Add('KEY CAPABILITIES:');
  mmoAboutFeatures.Lines.Add('-----------------');
  mmoAboutFeatures.Lines.Add('1. CONTEXT MENU MANAGEMENT & WINDOWS 11 ASSOCIATION TAKEOVER:');
  mmoAboutFeatures.Lines.Add('   - Reclaims .txt and .md associations hijacked by Windows 11 UWP Notepad.');
  mmoAboutFeatures.Lines.Add('   - Cleans UserChoice/UserChoiceLatest per-user with ZERO admin rights.');
  mmoAboutFeatures.Lines.Add('   - Audits HKCU shell verbs across *, Directory, Background, .txt, .md, Applications.');
  mmoAboutFeatures.Lines.Add('   - Identifies and highlights broken/stale verbs pointing to missing executables.');
  mmoAboutFeatures.Lines.Add('   - Allows one-click purging, label editing, and command-line remapping.');
  mmoAboutFeatures.Lines.Add('   - Interactive multi-column header sorting with Ascending/Descending indicators.');
  mmoAboutFeatures.Lines.Add('');
  mmoAboutFeatures.Lines.Add('2. REAL WINDOWS FILE SEARCH:');
  mmoAboutFeatures.Lines.Add('   - Safe Breadth-First Search (BFS) directory traversal engine.');
  mmoAboutFeatures.Lines.Add('   - Automatic NTFS junction & reparse point loop prevention ($00000400).');
  mmoAboutFeatures.Lines.Add('   - Fast pattern search with wildcards (*.pas, *.md) or substring matching.');
  mmoAboutFeatures.Lines.Add('   - Content searching inside files with configurable case sensitivity.');
  mmoAboutFeatures.Lines.Add('   - Results list multi-column sorting by Name, Folder, True Byte Size, Date, Type.');
  mmoAboutFeatures.Lines.Add('   - Copy Filename Only, Copy File Path Only, Copy File Path and Name.');
  mmoAboutFeatures.Lines.Add('');
  mmoAboutFeatures.Lines.Add('3. THE REAL EXPLORER:');
  mmoAboutFeatures.Lines.Add('   - Full classic Explorer view with folders first and permanent Details columns.');
  mmoAboutFeatures.Lines.Add('   - Smart Address Bar: Automatically detects pasted file paths (with or without quotes), navigates to the parent folder, selects the file, and previews it.');
  mmoAboutFeatures.Lines.Add('   - Full navigation history (Back/Forward/Up/Refresh) and quick jump chips for Desktop, Downloads, Docs, Pics, C:\, Home.');
  mmoAboutFeatures.Lines.Add('   - Configurable default start folder with 1-click Set Default.');
  mmoAboutFeatures.Lines.Add('   - Instant Preview toggle and comprehensive context menus.');
  mmoAboutFeatures.Lines.Add('   - Always sorted: folders first, then by Type, Name, Size or Date (click a column or Go > Sort By; remembered).');
  mmoAboutFeatures.Lines.Add('');
  mmoAboutFeatures.Lines.Add('4. FLOATING LIVE PREVIEW:');
  mmoAboutFeatures.Lines.Add('   - Modeless floating preview window updating in real-time as results are clicked.');
  mmoAboutFeatures.Lines.Add('   - Image scaling preview (.png, .jpg, .bmp, .ico, .gif) with dimension readouts.');
  mmoAboutFeatures.Lines.Add('   - TSynEdit code preview with line numbers and syntax coloring.');
  mmoAboutFeatures.Lines.Add('   - PDF preview powered by PDFium: multi-page, fit-to-window, Prev/Next, mouse wheel, PgUp/PgDn.');
  mmoAboutFeatures.Lines.Add('   - High-res shell icon rendering and 16-column Hex + ASCII byte peek.');
  mmoAboutFeatures.Lines.Add('');
  mmoAboutFeatures.Lines.Add('5. NOTEPAD REPLACEMENT:');
  mmoAboutFeatures.Lines.Add('   - Editor powered by TSynEdit with dirty tracking and a Recent Files list.');
  mmoAboutFeatures.Lines.Add('   - Replace AI Tells option: automatically converts em-dashes to hyphens, curly quotes to straight quotes, and curly apostrophes to straight ones on open and paste.');
  mmoAboutFeatures.Lines.Add('   - Text Formatting: Numbered list and HTML list (<ol>, <ul>) support, applicable to selection or whole document.');
  mmoAboutFeatures.Lines.Add('   - Dedicated custom Markdown highlighter (headers, code blocks, lists, links).');
  mmoAboutFeatures.Lines.Add('   - 20 highlighters: Pascal, Python, JS/TS/JSON, HTML, XML/SVG, CSS, PHP, C/C++/C#, Java, SQL, Batch, INI/Config, Shell, Perl, VB, Diff, TeX, LFM, PO, Markdown.');
  mmoAboutFeatures.Lines.Add('   - Slide-down Find & Replace bar with regex, match case, and whole words.');
  mmoAboutFeatures.Lines.Add('');
  mmoAboutFeatures.Lines.Add('6. NATIVE WINDOWS 11 POLISH:');
  mmoAboutFeatures.Lines.Add('   - Native DWM dark title bar via dwmapi.dll Desktop Window Manager attribute.');
  mmoAboutFeatures.Lines.Add('   - System tray minimize/close with quick actions context menu.');
  mmoAboutFeatures.Lines.Add('   - Live keyboard status (CAPS, NUM, INS) and ticking System Clock in status bar.');
  mmoAboutFeatures.Lines.Add('   - Embedded 16x16 chaicon modern icon set (727 icons under MIT License).');
  mmoAboutFeatures.Lines.Add('');
  mmoAboutFeatures.Lines.Add('7. DYNAMIC TAB STYLING & NOTEBOOK CUSTOMIZATION:');
  mmoAboutFeatures.Lines.Add('   - Switch between Classic Tabs, Modern Flat Buttons, and Push Buttons on the fly.');
  mmoAboutFeatures.Lines.Add('   - Active tab highlight dot indicator (●) for fast visual reference.');
  mmoAboutFeatures.Lines.Add('   - Modern 28px tab height toggle for comfortable desktop and touch ergonomics.');
  mmoAboutFeatures.Lines.Add('   - Instant live Win32 window recreation ensuring real-time style rendering.');
  mmoAboutFeatures.Lines.Add('');
  mmoAboutFeatures.Lines.Add('8. MEMORY & NOTES CLIPBOARD MANAGER:');
  mmoAboutFeatures.Lines.Add('   - Configurable memory fragment collector with modes: None, Last 5, Last 4, Last 3, Last 2, Only 1.');
  mmoAboutFeatures.Lines.Add('   - Non-blocking Windows clipboard monitoring for cut/copy operations across all applications.');
  mmoAboutFeatures.Lines.Add('   - One-click Transfer to Notepad: inserts at caret or appends, and marks file as unsaved (*).');
  mmoAboutFeatures.Lines.Add('   - Embedded persistent Quick Notes scratchpad automatically saved across sessions.');
  mmoAboutFeatures.Lines.Add('   - Right-click context menu for quick copy, transfer to Notepad, and pinning to notes.');
  mmoAboutFeatures.Lines.Add('');
  mmoAboutFeatures.Lines.Add('9. MENU BAR & KEYBOARD:');
  mmoAboutFeatures.Lines.Add('   - Full File / Edit / View / Go / Tools / Help menu bar (dark-mode aware).');
  mmoAboutFeatures.Lines.Add('   - Ctrl+1..Ctrl+6 jump to tabs, Ctrl+Tab / Ctrl+Shift+Tab cycle them.');
  mmoAboutFeatures.Lines.Add('   - Context-aware Ctrl+F, F5 and Ctrl+L; Explorer Alt+arrows; Notepad Ctrl+G, F3, Ctrl+H, Ctrl+W.');
  mmoAboutFeatures.Lines.Add('   - Recent Files list (last 10) and Help > Keyboard Shortcuts (F1).');

  lblAboutTitle.Caption := 'Ace''s Utilities  v1.6.2';

  mmoAboutBuildLog.Lines.Clear;
  mmoAboutBuildLog.Lines.Add('================================================================');
  mmoAboutBuildLog.Lines.Add('ACE''S UTILITIES - BUILD HISTORY & CHANGELOG');
  mmoAboutBuildLog.Lines.Add('================================================================');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.6.2] - 2026-12-04');
  mmoAboutBuildLog.Lines.Add('  * Dark Mode ListView Row Highlight Fix: Eliminated solid #000000 single-cell text-box cutouts inside selected rows across The Real Explorer, File Search, Memory & Notes, and Context Menu Management by handling Win32 NM_CUSTOMDRAW directly with CLR_NONE ($FFFFFFFF), LVS_EX_DOUBLEBUFFER, and authoritative LVM_GETITEMSTATE(LVIS_SELECTED) across every column; disabled bright spreadsheet gridlines in Dark Mode while keeping them in Light Mode.');
  mmoAboutBuildLog.Lines.Add('  * Complete Native Dark Mode Polish: Custom-painted dark tabs with native icons, hover states, and an active accent bar on both main and About tab strips (while preserving LCL EraseBkgndStack balance and 100% native Light Mode); applied native Windows 11 dark visual themes to all buttons, comboboxes, edits, memos, and SynEdit scrollbars across MainForm and PreviewForm.');
  mmoAboutBuildLog.Lines.Add('  * Status Bar, TreeView, Splitter & Light Mode Refinements: Removed bright Win95 3D status bar bevels and clock-tick flashes in Dark Mode, added dark TreeView tree lines/expand signs/unfocused selection and H+V scrollbar corner painting, dark splitters, flat elevated About cards, native Light Mode SynEdit selection colors, and ForceLight uxtheme mode when switching back to Light Mode.');
  mmoAboutBuildLog.Lines.Add('  * Startup INI Guard: Prevented LFM checkbox streaming (cbSubfolders.OnChange) from firing SaveAllOptions before LoadAllOptions completes.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.6.1] - 2026-12-04');
  mmoAboutBuildLog.Lines.Add('  * Preview Always Fix: Removed the destructive cbExpPreviewAlways.Checked := False inside TfrmPreview.FormHide, which wiped out PreviewAlways=1 on app shutdown, Open in Editor, Search preview toggle, and preview close.');
  mmoAboutBuildLog.Lines.Add('  * Reliable State Persistence: Persist Search checkboxes, Enable Preview, LastSearchPath, ActiveTab, window bounds/maximized state (clamped via AceCore.ClampWindowBounds), and splitter widths immediately on change and before window teardown in FormCloseQuery; flushed INI updates explicitly.');
  mmoAboutBuildLog.Lines.Add('  * Explorer Preview UX & DPI Polish: Checking Preview Always with no file selected no longer pops up an empty unthemed preview window; clicking the Preview toolbar button while Preview Always is active re-opens a dismissed preview; scaled checkbox widths for high-DPI and widened Preview Always layout.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.6.0] - 2026-11-27');
  mmoAboutBuildLog.Lines.Add('  * Fast Cold Startup: Lazy-instantiated all 40 syntax highlighters (Notepad + Preview), deferred About tab assets and Context Menu registry scanning until visited, eliminated triple Explorer population and redundant theme passes at launch, and added extension-based shell icon caching (SHGFI_USEFILEATTRIBUTES).');
  mmoAboutBuildLog.Lines.Add('  * Binary Preview Protection: Replaced the simple null-byte check with an authoritative binary classifier in AceCore (known binary extensions, magic headers, control-byte & invalid UTF-8 detection), capped text preview reads at 128 KB, and guarded Notepad against opening binary files.');
  mmoAboutBuildLog.Lines.Add('  * Glitch-Free Refreshes: Wrapped Explorer navigation, refresh, and theme switching in atomic WM_SETREDRAW + RedrawWindow blocks; cached per-handle ListView/TreeView theming to eliminate tab-switch flicker; batched File Search result insertions; debounced Quick Notes auto-save; cached Notepad char count; and avoided unnecessary status bar repaints.');
  mmoAboutBuildLog.Lines.Add('  * Explorer Navigation Polish: Widened and clearly labeled Back/Forward/Up/Refresh/+Folder buttons in MainForm.lfm, added TNavHistory with deduplication and destination tooltips, added mouse Back/Forward thumb button support (WM_APPCOMMAND), fixed Up at drive roots, added multi-select Copy/Recycle Bin delete, and prevented accidental folder delete/rename when nothing is selected.');
  mmoAboutBuildLog.Lines.Add('  * Streaming Content Search & Fixes: Rewrote content search to stream 64 KB chunks and skip binaries, expanded environment variables in Context Menu validation, fixed Applications scope remapping, restored OpenDialog filter after browsing executables, and kept Preview non-focus-stealing during arrow-key browsing.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.5.0] - 2026-10-26');
  mmoAboutBuildLog.Lines.Add('  * Main Menu Bar: Added File / Edit / View / Go / Tools / Help menus that expose every tab and toolbar action, with a custom-drawn dark menu bar in Dark Mode. The old header strip (tray, association, dark mode and tab-style buttons) now lives in the menus.');
  mmoAboutBuildLog.Lines.Add('  * Tab Hotkeys: Ctrl+1..Ctrl+6 open a tab directly, Ctrl+Tab / Ctrl+Shift+Tab cycle through tabs, and switching tabs puts keyboard focus in the main control of that tab.');
  mmoAboutBuildLog.Lines.Add('  * Tab Order: Tabs now follow everyday use: The Real Explorer, File Search, Notepad, Memory & Notes, Context Menu, About.');
  mmoAboutBuildLog.Lines.Add('  * PDF Preview: The floating preview renders PDF pages with PDFium (pdfium.dll), with page navigation (buttons, mouse wheel, PgUp/PgDn/Home/End) and a Windows thumbnail fallback.');
  mmoAboutBuildLog.Lines.Add('  * Explorer Sorting Fix: The Real Explorer is now always sorted (folders first). TShellListView never applied its own sort because PopulateWithRoot sorts inside BeginUpdate; every repopulate is now followed by an explicit sort. Sort column and direction are remembered (default: Type).');
  mmoAboutBuildLog.Lines.Add('  * Keyboard Workflow: Context-aware Ctrl+F (find in Notepad, search current folder from Explorer), F5 (refresh / run search), Ctrl+L (address bar), Alt+Left/Right/Up navigation, Ctrl+G go to line, F3 / Shift+F3 find next / previous with wrap-around, Ctrl+H replace, Ctrl+W close file, Esc stops a search or closes the find bar. Ctrl+Y is now Redo in Notepad.');
  mmoAboutBuildLog.Lines.Add('  * Enter Key Fix: Enter in a search field starts the search; Enter in the Find bar finds (Shift+Enter backwards) instead of triggering a hidden File Search default button.');
  mmoAboutBuildLog.Lines.Add('  * Recent Files: File > Open Recent keeps the last 10 opened or saved files.');
  mmoAboutBuildLog.Lines.Add('  * Status Bar: The size grip (bottom-right drag handle) is now repainted dark in Dark Mode, and the right-hand status panels are sized from their real DPI-scaled widths so CAPS / NUM / INS / clock no longer get clipped at 125-150% display scaling.');
  mmoAboutBuildLog.Lines.Add('  * Caption Fixes: Captions containing "&" (Memory & Notes, Quick Notes & Scratchpad, ...) no longer render as accelerator underscores.');
  mmoAboutBuildLog.Lines.Add('  * Unit Tests: Search pattern, list formatting, sorting, tab cycling, recent files and PDF rendering logic moved to AceCore / AcePdf and covered by an fpcunit suite (tests\run-tests.ps1).');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.4.5] - 2026-10-01');
  mmoAboutBuildLog.Lines.Add('  * Single-Instance External File Opening & IPC Fix: Resolved critical bug where opening an external file via Explorer ("Open in Ace...") while an instance was already running resulted in the secondary process exiting without triggering file opening.');
  mmoAboutBuildLog.Lines.Add('  * Win32 WM_COPYDATA IPC Message Channel: Integrated robust inter-process communication using WM_COPYDATA and RegisterWindowMessage, transferring command-line arguments and file paths to the active instance.');
  mmoAboutBuildLog.Lines.Add('  * Target Window Identification: Implemented AceUtils_MainWindow window property via SetProp to ensure the secondary process accurately targets TfrmMain rather than the internal Lazarus TApplication helper handle.');
  mmoAboutBuildLog.Lines.Add('  * Asynchronous Document Dispatch: Queued incoming file opens via Application.QueueAsyncCall to prevent SendMessage IPC re-entrancy and safely handle modified-document save prompts.');
  mmoAboutBuildLog.Lines.Add('  * Window Restoration & Focus Elevation: Added AllowSetForegroundWindow and window unhiding so the running instance cleanly restores from system tray or taskbar and activates immediately.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.4.4] - 2026-09-18');
  mmoAboutBuildLog.Lines.Add('  * File Explorer, Listings & Headers Dark Mode Contrast Fix: Resolved dark text issue across ShellTreeViewExplorer, ShellTreeView1, ShellListViewExplorer, lvResults, lvMemory, and lvContextMenu.');
  mmoAboutBuildLog.Lines.Add('  * TreeView ThemedDraw Isolation: Excluded tvoThemedDraw in dark mode and implemented ShellTreeViewCustomDrawItem, eliminating Windows native black font drawing on folder trees.');
  mmoAboutBuildLog.Lines.Add('  * ListView Full Item & SubItem Custom Draw: Implemented unified ListViewCustomDrawItem and ListViewCustomDrawSubItem for all listviews, ensuring item names, sizes, types, and timestamps render in high-contrast light silver ($00F0F0F0 / $00D8D8D8) with deep slate selection ($006B4D2B).');
  mmoAboutBuildLog.Lines.Add('  * Win32 Header Control Subclassing: Subclassed parent ListView windows using SetWindowSubclass to intercept SysHeader32 NM_CUSTOMDRAW notifications (CDDS_ITEMPREPAINT), painting dark slate column headers ($0025211E) with crisp light silver titles ($00F0F0F0) and subtle column separators.');
  mmoAboutBuildLog.Lines.Add('  * Dynamic Tab Activation Theme Refresh: Added RefreshListViewTheme and RefreshTreeViewTheme upon PageControl tab switching to ensure lazily-allocated controls immediately receive dark mode window themes and header subclasses.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.4.3] - 2026-09-18');
  mmoAboutBuildLog.Lines.Add('  * SynEdit Dark Mode Gutter & Line Numbers Fix: Resolved bug where SynEdit gutter parts retained default clBtnFace background and rendered line numbers invisible in dark mode. Synchronized gutter background, line numbers, current-line highlight, separators, and code-folding parts across Notepad and Live Preview.');
  mmoAboutBuildLog.Lines.Add('  * Bottom Status Bar Dark Mode Contrast Fix: Implemented owner-drawn panels (psOwnerDraw via StatusBar1DrawPanel) with high-contrast light text ($00F0F0F0) and amber/cyan indicator highlights ($0050D0FF), eliminating unreadable dark text on dark status bar backgrounds.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.4.1] - 2026-09-07');
  mmoAboutBuildLog.Lines.Add('  * Notepad SynEdit Keystroke Invariant: Restored SynEdit keystroke table defaults via Keystrokes.ResetDefaults, resolving Backspace and navigation key swallowing caused by LCL streaming.');
  mmoAboutBuildLog.Lines.Add('  * Universal Ctrl+A Select All: Added universal Ctrl+A dispatch across SynEdit, TCustomEdit, and TCustomMemo controls.');
  mmoAboutBuildLog.Lines.Add('  * KeyPreview Isolation & Delphi Typing Guard: Restricted KeyPreview exclusively to the main form (removed from PreviewForm) and guarded FormKeyDown so form-level preview never intercepts editor typing.');
  mmoAboutBuildLog.Lines.Add('  * Expanded Syntax Highlighters: Added highlighters for XML/SVG, PHP, C/C++, Java, SQL, Batch, INI/Config, Shell Script, Perl, Visual Basic, Diff, TeX/LaTeX, LFM Form, and PO Gettext.');
  mmoAboutBuildLog.Lines.Add('  * Notepad SynEdit Keyboard & Cursor Tuning: Configured modern editor cursor/indentation options (eoTabIndent, eoEnhanceHomeKey, eoEnhanceEndKey).');
  mmoAboutBuildLog.Lines.Add('  * Context Menu Keystroke Decoupling: Removed global form-level ShortCut properties from popup menus to prevent keystroke interception.');
  mmoAboutBuildLog.Lines.Add('  * AltGr Key Support: Guarded Ctrl shortcuts against AltGr (Ctrl+Alt) modifier combinations, allowing international symbols (@, [, ], {, }, \, ~, €) to type smoothly.');
  mmoAboutBuildLog.Lines.Add('  * Tab Navigation & Editor Focus: Automatically shifts keyboard focus to SynEdit on tab switch, Open File, and New File creation.');
  mmoAboutBuildLog.Lines.Add('  * Save & Save As for New/Blank Files: Enabled saving and Save As for new/blank untitled documents (e.g. creating empty text, config, or code files).');
  mmoAboutBuildLog.Lines.Add('  * Status Bar Performance: Eliminated redundant status bar panel repaint messages on general typing.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.4.0] - 2026-09-05');
  mmoAboutBuildLog.Lines.Add('  * New Tab "Memory & Notes": Added clipboard memory manager and persistent scratchpad.');
  mmoAboutBuildLog.Lines.Add('  * Configurable Memory Limits: Dropdown manager with options: None (Off), Last 5 memory, Last 4, Last 3, Last 2, Only one.');
  mmoAboutBuildLog.Lines.Add('  * Non-Blocking Cut/Copy Capture: Sequence-tracked clipboard capture without thread lockup or UI stalls.');
  mmoAboutBuildLog.Lines.Add('  * Transfer to Notepad: Seamlessly transfers fragments or notes into Notepad tab and flags document as unsaved (*).');
  mmoAboutBuildLog.Lines.Add('  * Persistent Quick Notes: Auto-saves scratchpad to AceUtils_Notes.txt and reloads on startup.');
  mmoAboutBuildLog.Lines.Add('  * UI Context Menu & Quick Actions: Copy, delete, clear, pin to notes, and transfer options.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.3.2] - 2026-09-05');
  mmoAboutBuildLog.Lines.Add('  * Dynamic Tab Style Switcher: Fixed runtime tab style switcher (Classic Tabs, Modern Flat Buttons, Push Buttons) by recreating native Win32 window handle and forcing real-time repaint.');
  mmoAboutBuildLog.Lines.Add('  * Tab Layout Live Refresh: Realigned notebook pages, preserved active tab index, and added immediate form/control invalidation when changing tab style, height, or active dot.');
  mmoAboutBuildLog.Lines.Add('  * Global Status Bar Multi-Panel Initialization: Fixed missing status bar panels by disabling SimplePanel, properly aligning to alBottom, and adding auto-fitting FormResize layout.');
  mmoAboutBuildLog.Lines.Add('  * Live Keyboard & Clock Indicators: Enabled real-time display of CAPS, NUM, INS/OVR states and ticking system clock across all 7 status bar panels.');
  mmoAboutBuildLog.Lines.Add('  * Documentation & Developer Guidelines: Added Sections 8 and 9 to AGENTS.md documenting Lazarus LCL tab control recreation and TStatusBar SimplePanel invariants.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.3.1] - 2026-09-04');
  mmoAboutBuildLog.Lines.Add('  * Smart File Path Handling: Pasting full file paths or filenames into Explorer address bar automatically resolves to parent folder, selects target item, and previews it.');
  mmoAboutBuildLog.Lines.Add('  * Robust Path Normalization: Strips single, double, and mismatched quotes across Explorer and Search inputs.');
  mmoAboutBuildLog.Lines.Add('  * SynHighlighterMarkdown & Live Preview: Fixed highlighter GetEol contract and token loop advancement that caused TLazSynEditLineWrapPlugin to hang when previewing Markdown files.');
  mmoAboutBuildLog.Lines.Add('  * Clipboard Shortcut Fix: Removed global form shortcuts from popNotepad menu items so all edit fields natively handle Windows paste.');
  mmoAboutBuildLog.Lines.Add('  * Instant Search Cancellation: Fixed Stop button hang during long scans by pumping messages every 50ms / 32 items regardless of match state.');
  mmoAboutBuildLog.Lines.Add('  * Search Optimization: Search patterns are pre-parsed once per search instead of allocating/freeing TStringList on every enumerated file.');
  mmoAboutBuildLog.Lines.Add('  * Race Condition Guard: Stop button disables immediately on click and pending queued clicks are drained to prevent phantom actions.');
  mmoAboutBuildLog.Lines.Add('  * Search Path Smart Detection: Search tab path input also auto-extracts directory if a file path is pasted.');
  mmoAboutBuildLog.Lines.Add('  * Single Instance Guard & Tray Restore: Enforces single-instance execution via named mutex. Duplicate launches wake up and restore the existing window from the system tray and flash the title bar.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.3.0] - 2026-09-03');
  mmoAboutBuildLog.Lines.Add('  * Added "The Real Explorer" tab with permanent Details view and folders first.');
  mmoAboutBuildLog.Lines.Add('  * Configured default launch folder to user Desktop with 1-click Set Default.');
  mmoAboutBuildLog.Lines.Add('  * Added full navigation history (Back/Fwd/Up/Refresh), address bar, and quick jump chips.');
  mmoAboutBuildLog.Lines.Add('  * Integrated floating live preview for on-the-fly image, syntax, and hex inspection.');
  mmoAboutBuildLog.Lines.Add('  * Added complete context menu with Recycle Bin delete, rename, and Notepad tab routing.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.2.0] - 2026-09-03');
  mmoAboutBuildLog.Lines.Add('  * Added comprehensive About tab with project info, MIT License, and links.');
  mmoAboutBuildLog.Lines.Add('  * Integrated Twilight Surfers Development credentials and exe VersionInfo.');
  mmoAboutBuildLog.Lines.Add('  * Added live keyboard status indicators in StatusBar (CAPS, NUM, INS/OVR).');
  mmoAboutBuildLog.Lines.Add('  * Added real-time ticking System Clock panel to StatusBar.');
  mmoAboutBuildLog.Lines.Add('  * Added clickable link cards with proportional image thumbnails for web/X/GitHub.');
  mmoAboutBuildLog.Lines.Add('  * Embedded About tab chaicon-info glyph and social image assets.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.1.5] - 2026-09-03');
  mmoAboutBuildLog.Lines.Add('  * Added interactive multi-column header sorting to Context Menu Mgtmt tab.');
  mmoAboutBuildLog.Lines.Add('  * Column sorting toggles between Ascending (▲) and Descending (▼).');
  mmoAboutBuildLog.Lines.Add('  * Auto-persists active sort column and direction across list refreshes.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.1.0] - 2026-09-03');
  mmoAboutBuildLog.Lines.Add('  * Added TImageList (16x16) and connected to PageControl1 notebook tabs.');
  mmoAboutBuildLog.Lines.Add('  * Imported modern chaicon package: 727 MIT-licensed 16x16 PNG glyphs.');
  mmoAboutBuildLog.Lines.Add('  * Compiled tabicons.lrs resource embedding glyphs for 100% portable standalone binary.');
  mmoAboutBuildLog.Lines.Add('  * Assigned custom icons: Search, Notepad, Context Menu, and About tabs.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.0.5] - 2026-09-03');
  mmoAboutBuildLog.Lines.Add('  * Built "Context Menu Mgtmt" tab for auditing HKCU user shell verbs.');
  mmoAboutBuildLog.Lines.Add('  * Added automatic stale entry detection with red visual highlight for missing targets.');
  mmoAboutBuildLog.Lines.Add('  * Added one-click stale verb cleanup and shell verb removal via SHChangeNotify.');
  mmoAboutBuildLog.Lines.Add('  * Added verb command-line remapping with interactive executable file browser.');
  mmoAboutBuildLog.Lines.Add('  * Added "Take Back .txt & .md Associations" to reclaim Windows 11 defaults.');
  mmoAboutBuildLog.Lines.Add('  * Added cross-platform {$IFDEF WINDOWS} guards for seamless Linux compilation.');
  mmoAboutBuildLog.Lines.Add('');
  mmoAboutBuildLog.Lines.Add('[v1.0.0] - 2026-09-03');
  mmoAboutBuildLog.Lines.Add('  * Initial release under Ace''s Utilities (AceUtils).');
  mmoAboutBuildLog.Lines.Add('  * Fast BFS search engine with junction loop skip and content search.');
  mmoAboutBuildLog.Lines.Add('  * Floating live preview with image scaling, syntax preview, and hex peek.');
  mmoAboutBuildLog.Lines.Add('  * Built-in SynEdit Notepad editor with custom Markdown syntax highlighter.');
  mmoAboutBuildLog.Lines.Add('  * Native Windows 11 DWM dark title bar and system tray background integration.');

  mmoAboutLicense.Lines.Clear;
  mmoAboutLicense.Lines.Add('MIT License');
  mmoAboutLicense.Lines.Add('');
  mmoAboutLicense.Lines.Add('Copyright (c) 2026 Twilight Surfers Development');
  mmoAboutLicense.Lines.Add('');
  mmoAboutLicense.Lines.Add('Permission is hereby granted, free of charge, to any person obtaining a copy');
  mmoAboutLicense.Lines.Add('of this software and associated documentation files (the "Software"), to deal');
  mmoAboutLicense.Lines.Add('in the Software without restriction, including without limitation the rights');
  mmoAboutLicense.Lines.Add('to use, copy, modify, merge, publish, distribute, sublicense, and/or sell');
  mmoAboutLicense.Lines.Add('copies of the Software, and to permit persons to whom the Software is');
  mmoAboutLicense.Lines.Add('furnished to do so, subject to the following conditions:');
  mmoAboutLicense.Lines.Add('');
  mmoAboutLicense.Lines.Add('The above copyright notice and this permission notice shall be included in all');
  mmoAboutLicense.Lines.Add('copies or substantial portions of the Software.');
  mmoAboutLicense.Lines.Add('');
  mmoAboutLicense.Lines.Add('THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR');
  mmoAboutLicense.Lines.Add('IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,');
  mmoAboutLicense.Lines.Add('FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE');
  mmoAboutLicense.Lines.Add('AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER');
  mmoAboutLicense.Lines.Add('LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,');
  mmoAboutLicense.Lines.Add('OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE');
  mmoAboutLicense.Lines.Add('SOFTWARE.');
end;

{ ----------------------------------------------------------------------------
  The Real Explorer Implementation
  ---------------------------------------------------------------------------- }

function TfrmMain.GetUserDesktopPath: string;
{$IFDEF WINDOWS}
var
  PathBuf: array[0..MAX_PATH] of Char;
{$ENDIF}
begin
  Result := '';
  {$IFDEF WINDOWS}
  if SHGetFolderPath(0, CSIDL_DESKTOPDIRECTORY, 0, 0, PathBuf) = S_OK then
    Result := PathBuf;
  if (Result = '') or (not DirectoryExists(Result)) then
    Result := SysUtils.GetEnvironmentVariable('USERPROFILE') + '\Desktop';
  if not DirectoryExists(Result) then
    Result := SysUtils.GetEnvironmentVariable('ONEDRIVE') + '\Desktop';
  {$ENDIF}
  if (Result = '') or (not DirectoryExists(Result)) then
    Result := GetUserDir + 'Desktop';
  if not DirectoryExists(Result) then
    Result := GetUserDir;
end;

function TfrmMain.GetUserSpecialPath(const AFoId: string): string;
{$IFDEF WINDOWS}
var
  PathBuf: array[0..MAX_PATH] of Char;
  OneDriveDir: string;
{$ENDIF}
begin
  Result := '';
  {$IFDEF WINDOWS}
  if SameText(AFoId, 'Documents') then
  begin
    if SHGetFolderPath(0, CSIDL_PERSONAL, 0, 0, PathBuf) = S_OK then
      Result := PathBuf;
    if (Result = '') or (not DirectoryExists(Result)) then
      Result := SysUtils.GetEnvironmentVariable('USERPROFILE') + '\Documents';
  end
  else if SameText(AFoId, 'Pictures') then
  begin
    if SHGetFolderPath(0, CSIDL_MYPICTURES, 0, 0, PathBuf) = S_OK then
      Result := PathBuf;
    if (Result = '') or (not DirectoryExists(Result)) then
      Result := SysUtils.GetEnvironmentVariable('USERPROFILE') + '\Pictures';
  end
  else if SameText(AFoId, 'Downloads') then
  begin
    Result := SysUtils.GetEnvironmentVariable('USERPROFILE') + '\Downloads';
    if not DirectoryExists(Result) then
    begin
      OneDriveDir := SysUtils.GetEnvironmentVariable('ONEDRIVE');
      if (OneDriveDir <> '') and DirectoryExists(OneDriveDir + '\Downloads') then
        Result := OneDriveDir + '\Downloads';
    end;
  end
  else
    Result := SysUtils.GetEnvironmentVariable('USERPROFILE');
  {$ELSE}
  Result := GetUserDir + AFoId;
  {$ENDIF}
  if (Result = '') or (not DirectoryExists(Result)) then
    Result := GetUserDir;
end;

function TfrmMain.GetExplorerSelectedItemPath: string;
begin
  Result := '';
  if Assigned(ShellListViewExplorer.Selected) then
    Result := ShellListViewExplorer.GetPathFromItem(ShellListViewExplorer.Selected);
end;

function TfrmMain.GetExplorerSelectedPath: string;
begin
  Result := GetExplorerSelectedItemPath;
  if Result = '' then
    Result := ShellListViewExplorer.Root;
end;

procedure TfrmMain.UpdateExplorerNavButtons;
var
  Target, ParentDir, LabelName: string;
  FocusLost: Boolean;
begin
  FocusLost := False;

  btnExpBack.Enabled := (FExpHistory <> nil) and FExpHistory.CanGoBack;
  if btnExpBack.Enabled then
  begin
    Target := FExpHistory.BackTarget;
    LabelName := ExtractFileName(ExcludeTrailingPathDelimiter(Target));
    if LabelName = '' then LabelName := Target;
    btnExpBack.Hint := 'Back to ' + LabelName + ' (Alt+Left)';
  end
  else
  begin
    btnExpBack.Hint := 'Back (Alt+Left)';
    if ActiveControl = btnExpBack then FocusLost := True;
  end;

  btnExpForward.Enabled := (FExpHistory <> nil) and FExpHistory.CanGoForward;
  if btnExpForward.Enabled then
  begin
    Target := FExpHistory.ForwardTarget;
    LabelName := ExtractFileName(ExcludeTrailingPathDelimiter(Target));
    if LabelName = '' then LabelName := Target;
    btnExpForward.Hint := 'Forward to ' + LabelName + ' (Alt+Right)';
  end
  else
  begin
    btnExpForward.Hint := 'Forward (Alt+Right)';
    if ActiveControl = btnExpForward then FocusLost := True;
  end;

  ParentDir := GetParentDirectory(ShellListViewExplorer.Root);
  btnExpUp.Enabled := (ParentDir <> '');
  if btnExpUp.Enabled then
  begin
    LabelName := ExtractFileName(ExcludeTrailingPathDelimiter(ParentDir));
    if LabelName = '' then LabelName := ParentDir;
    btnExpUp.Hint := 'Up to ' + LabelName + ' (Alt+Up / Backspace)';
  end
  else
  begin
    btnExpUp.Hint := 'Up one level (Alt+Up / Backspace)';
    if ActiveControl = btnExpUp then FocusLost := True;
  end;

  // Keep keyboard focus alive if the user clicked a nav button that just hit the boundary
  if FocusLost and ShellListViewExplorer.CanFocus then
    ShellListViewExplorer.SetFocus;
end;

procedure TfrmMain.EnsureExplorerSystemImageList;
{$IFDEF WINDOWS}
var
  SFI: TSHFileInfoW;
  SysImageList: HIMAGELIST;
  OldStyle: NativeInt;
begin
  if ShellListViewExplorer.HandleAllocated then
  begin
    SysImageList := HIMAGELIST(SHGetFileInfoW('', 0, SFI, SizeOf(SFI),
      SHGFI_SYSICONINDEX or SHGFI_SMALLICON));
    if SysImageList <> 0 then
    begin
      OldStyle := GetWindowLongPtr(ShellListViewExplorer.Handle, GWL_STYLE);
      SetWindowLongPtr(ShellListViewExplorer.Handle, GWL_STYLE, OldStyle or LVS_SHAREIMAGELISTS);
      ListView_SetImageList(ShellListViewExplorer.Handle, SysImageList, LVSIL_SMALL);
    end;
  end;
end;
{$ELSE}
begin
end;
{$ENDIF}

function TfrmMain.GetExplorerIconIndex(const APath: string; AIsFolder: Boolean): Integer;
{$IFDEF WINDOWS}
var
  SFI: TSHFileInfoW;
  Ext, FakeName: string;
  CacheIdx: Integer;
  PerFileIcon: Boolean;
begin
  Result := -1;
  if APath = '' then Exit;

  if AIsFolder then
  begin
    if FExpFolderIconIndex < 0 then
    begin
      FillChar(SFI, SizeOf(SFI), 0);
      if SHGetFileInfoW('folder', FILE_ATTRIBUTE_DIRECTORY, SFI, SizeOf(SFI),
         SHGFI_SYSICONINDEX or SHGFI_SMALLICON or SHGFI_USEFILEATTRIBUTES) <> 0 then
        FExpFolderIconIndex := SFI.iIcon;
    end;
    Exit(FExpFolderIconIndex);
  end;

  Ext := LowerCase(ExtractFileExt(APath));
  // Only executables, icons, shortcuts, and cursors carry unique per-file embedded icons
  PerFileIcon := (Ext = '.exe') or (Ext = '.ico') or (Ext = '.lnk') or
                 (Ext = '.cur') or (Ext = '.ani') or (Ext = '.scr') or (Ext = '.cpl');

  if not PerFileIcon then
  begin
    if Ext = '' then
      FakeName := 'file'
    else
      FakeName := 'file' + Ext;

    if (FExpIconCache <> nil) and FExpIconCache.Find(FakeName, CacheIdx) then
      Exit(Integer(PtrInt(FExpIconCache.Objects[CacheIdx])));

    FillChar(SFI, SizeOf(SFI), 0);
    if SHGetFileInfoW(PWideChar(UTF8Decode(FakeName)), FILE_ATTRIBUTE_NORMAL, SFI, SizeOf(SFI),
       SHGFI_SYSICONINDEX or SHGFI_SMALLICON or SHGFI_USEFILEATTRIBUTES) <> 0 then
    begin
      Result := SFI.iIcon;
      if FExpIconCache <> nil then
        FExpIconCache.AddObject(FakeName, TObject(PtrInt(Result)));
    end;
    Exit;
  end;

  // Per-file icon lookup for .exe/.ico/.lnk
  FillChar(SFI, SizeOf(SFI), 0);
  if SHGetFileInfoW(PWideChar(UTF8Decode(APath)), 0, SFI, SizeOf(SFI),
     SHGFI_SYSICONINDEX or SHGFI_SMALLICON) <> 0 then
    Result := SFI.iIcon;
end;
{$ELSE}
begin
  Result := -1;
end;
{$ENDIF}

procedure TfrmMain.AutoFitListViewColumns(ALV: TWinControl; AColumns: TListColumns;
  MaxColWidth: Integer = 450; ADeferRedraw: Boolean = False);
var
  i, ItemW, HdrW, FinalW: Integer;
  Cap: string;
  LV: TCustomListView;
begin
  if (ALV = nil) or (AColumns = nil) or (AColumns.Count = 0) then Exit;
  {$IFDEF WINDOWS}
  if not ALV.HandleAllocated then Exit;

  if ALV is TCustomListView then
    LV := TCustomListView(ALV)
  else
    LV := nil;

  if not ADeferRedraw then
    SendMessage(ALV.Handle, WM_SETREDRAW, WPARAM(False), 0);
  try
    for i := 0 to AColumns.Count - 1 do
    begin
      if (LV <> nil) and (LV.Items.Count > 0) then
      begin
        SendMessage(ALV.Handle, LVM_SETCOLUMNWIDTH, WPARAM(i), LPARAM(LVSCW_AUTOSIZE));
        ItemW := SendMessage(ALV.Handle, LVM_GETCOLUMNWIDTH, WPARAM(i), 0);
      end
      else
        ItemW := 0;

      Cap := AColumns[i].Caption;
      if LV <> nil then
        HdrW := LV.Canvas.TextWidth(Cap) + 24
      else
        HdrW := Length(Cap) * 8 + 24;

      FinalW := Max(ItemW, HdrW);

      // Ensure first column has enough space for icon and caption
      if (i = 0) and (FinalW < 60) then
        FinalW := 60;

      if (MaxColWidth > 0) and (FinalW > MaxColWidth) then
        FinalW := MaxColWidth;

      AColumns[i].Width := FinalW;
    end;
  finally
    if not ADeferRedraw then
    begin
      SendMessage(ALV.Handle, WM_SETREDRAW, WPARAM(True), 0);
      RedrawWindow(ALV.Handle, nil, 0,
        RDW_ERASE or RDW_FRAME or RDW_INVALIDATE or RDW_ALLCHILDREN);
    end;
  end;
  {$ENDIF}
end;

procedure TfrmMain.EnsureExplorerInitialized;
begin
  if FExplorerInitialized then Exit;
  FExplorerInitialized := True;
  if (FExpDefaultFolder = '') or (not DirectoryExists(FExpDefaultFolder)) then
    FExpDefaultFolder := GetUserDesktopPath;
  NavigateExplorerTo(FExpDefaultFolder, True);
end;

procedure TfrmMain.RefreshExplorerView(const ASelectName: string);
var
  CurPath, PrevSelName: string;
  i: Integer;
begin
  CurPath := ShellListViewExplorer.Root;
  if (CurPath = '') or (not DirectoryExists(CurPath)) then Exit;

  if ASelectName <> '' then
    PrevSelName := ASelectName
  else if ShellListViewExplorer.Selected <> nil then
    PrevSelName := ShellListViewExplorer.Selected.Caption
  else
    PrevSelName := '';

  {$IFDEF WINDOWS}
  if ShellListViewExplorer.HandleAllocated then
    SendMessage(ShellListViewExplorer.Handle, WM_SETREDRAW, WPARAM(False), 0);
  {$ENDIF}
  try
    ShellListViewExplorer.UpdateView;
    EnsureExplorerSystemImageList;
    SortExplorerList;
    FExpNeedsSort := False;
    AutoFitListViewColumns(ShellListViewExplorer, ShellListViewExplorer.Columns, 450, True);

    if PrevSelName <> '' then
    begin
      for i := 0 to ShellListViewExplorer.Items.Count - 1 do
      begin
        if SameText(ShellListViewExplorer.Items[i].Caption, PrevSelName) then
        begin
          ShellListViewExplorer.ItemIndex := i;
          ShellListViewExplorer.Selected := ShellListViewExplorer.Items[i];
          ShellListViewExplorer.Items[i].MakeVisible(False);
          Break;
        end;
      end;
    end;
  finally
    {$IFDEF WINDOWS}
    if ShellListViewExplorer.HandleAllocated then
    begin
      SendMessage(ShellListViewExplorer.Handle, WM_SETREDRAW, WPARAM(True), 0);
      RedrawWindow(ShellListViewExplorer.Handle, nil, 0,
        RDW_ERASE or RDW_FRAME or RDW_INVALIDATE or RDW_ALLCHILDREN);
    end;
    {$ENDIF}
  end;
  UpdateExplorerNavButtons;
  SetStatus(Format(' Explorer: %s (%d items)', [CurPath, ShellListViewExplorer.Items.Count]));
end;

procedure TfrmMain.NavigateExplorerTo(const APath: string; AddToHistory: Boolean = True);
var
  CleanPath, TargetFile, TargetName: string;
  i: Integer;
  SameFolder: Boolean;
begin
  CleanPath := StripPathQuotes(APath);

  if CleanPath = '' then Exit;

  TargetFile := '';
  // Smart detection: if user pasted a file path, navigate to parent directory and preview the file
  if FileExists(CleanPath) and (not DirectoryExists(CleanPath)) then
  begin
    TargetFile := CleanPath;
    CleanPath := ExtractFileDir(CleanPath);
  end
  else if (not DirectoryExists(CleanPath)) and DirectoryExists(ExtractFileDir(CleanPath)) and (ExtractFileName(CleanPath) <> '') then
  begin
    if FileExists(CleanPath) then
      TargetFile := CleanPath;
    CleanPath := ExtractFileDir(CleanPath);
  end;

  CleanPath := NormalizeDirPath(CleanPath);

  if not DirectoryExists(CleanPath) then
  begin
    MessageDlg('Cannot Find Folder', 'The path "' + CleanPath + '" does not exist.', mtError, [mbOK], 0);
    Exit;
  end;

  FExplorerInitialized := True;
  SameFolder := SameText(NormalizeDirPath(ShellListViewExplorer.Root), CleanPath);

  FExpNavigating := True;
  {$IFDEF WINDOWS}
  if ShellListViewExplorer.HandleAllocated then
    SendMessage(ShellListViewExplorer.Handle, WM_SETREDRAW, WPARAM(False), 0);
  {$ENDIF}
  try
    if (not SameFolder) or (ShellListViewExplorer.Items.Count = 0) then
      ShellListViewExplorer.Root := CleanPath;

    edtExpPath.Text := CleanPath;
    EnsureExplorerSystemImageList;

    if AddToHistory and (FExpHistory <> nil) then
      FExpHistory.Push(CleanPath);

    SortExplorerList;
    FExpNeedsSort := (not ShellListViewExplorer.HandleAllocated);
    AutoFitListViewColumns(ShellListViewExplorer, ShellListViewExplorer.Columns, 450, True);

    // If a target file was identified, select it in the explorer list and preview it
    if TargetFile <> '' then
    begin
      TargetName := ExtractFileName(TargetFile);
      for i := 0 to ShellListViewExplorer.Items.Count - 1 do
      begin
        if SameText(ShellListViewExplorer.Items[i].Caption, TargetName) then
        begin
          ShellListViewExplorer.ItemIndex := i;
          ShellListViewExplorer.Selected := ShellListViewExplorer.Items[i];
          ShellListViewExplorer.Items[i].MakeVisible(False);
          Break;
        end;
      end;
    end;

    // Sync left folder tree without re-triggering navigation
    if not SameText(NormalizeDirPath(ShellTreeViewExplorer.Path), CleanPath) then
    begin
      try
        ShellTreeViewExplorer.Path := CleanPath;
      except
      end;
    end;

    UpdateExplorerNavButtons;
    SetStatus(Format(' Explorer: %s (%d items)', [CleanPath, ShellListViewExplorer.Items.Count]));
  finally
    {$IFDEF WINDOWS}
    if ShellListViewExplorer.HandleAllocated then
    begin
      SendMessage(ShellListViewExplorer.Handle, WM_SETREDRAW, WPARAM(True), 0);
      RedrawWindow(ShellListViewExplorer.Handle, nil, 0,
        RDW_ERASE or RDW_FRAME or RDW_INVALIDATE or RDW_ALLCHILDREN);
    end;
    {$ENDIF}
    FExpNavigating := False;
  end;

  if (TargetFile <> '') and FileExists(TargetFile) then
    PreviewExplorerFile(TargetFile, False);
end;

procedure TfrmMain.btnExpBackClick(Sender: TObject);
var
  Target: string;
begin
  if FExpHistory = nil then Exit;
  while FExpHistory.CanGoBack do
  begin
    Target := FExpHistory.GoBack;
    if DirectoryExists(Target) then
    begin
      NavigateExplorerTo(Target, False);
      Exit;
    end;
  end;
  UpdateExplorerNavButtons;
end;

procedure TfrmMain.btnExpForwardClick(Sender: TObject);
var
  Target: string;
begin
  if FExpHistory = nil then Exit;
  while FExpHistory.CanGoForward do
  begin
    Target := FExpHistory.GoForward;
    if DirectoryExists(Target) then
    begin
      NavigateExplorerTo(Target, False);
      Exit;
    end;
  end;
  UpdateExplorerNavButtons;
end;

procedure TfrmMain.btnExpUpClick(Sender: TObject);
var
  ParentPath: string;
begin
  ParentPath := GetParentDirectory(ShellListViewExplorer.Root);
  if (ParentPath <> '') and DirectoryExists(ParentPath) then
    NavigateExplorerTo(ParentPath);
end;

procedure TfrmMain.btnExpRefreshClick(Sender: TObject);
var
  CurPath: string;
begin
  CurPath := ShellListViewExplorer.Root;
  if not DirectoryExists(CurPath) then Exit;
  RefreshExplorerView;
  SetStatus(Format(' Refreshed: %s (%d items)', [CurPath, ShellListViewExplorer.Items.Count]));
end;

procedure TfrmMain.btnExpDefaultClick(Sender: TObject);
begin
  NavigateExplorerTo(FExpDefaultFolder);
end;

procedure TfrmMain.btnExpSetDefaultClick(Sender: TObject);
var
  CurPath: string;
begin
  CurPath := ShellListViewExplorer.Root;
  if DirectoryExists(CurPath) then
  begin
    FExpDefaultFolder := CurPath;
    SaveAllOptions;
    MessageDlg('Default Folder Saved', 'The Real Explorer will now always open to:'#13#10 + CurPath,
      mtInformation, [mbOK], 0);
  end;
end;

procedure TfrmMain.btnExpPreviewClick(Sender: TObject);
var
  SelPath: string;
begin
  // If Preview Always is already ON but the user previously dismissed the window,
  // clicking the Preview button re-opens the preview for the selected file.
  if cbExpPreviewAlways.Checked and Assigned(frmPreview) and (not frmPreview.Visible) then
  begin
    SelPath := GetExplorerSelectedItemPath;
    if (SelPath <> '') and FileExists(SelPath) and (not DirectoryExists(SelPath)) then
    begin
      PreviewExplorerFile(SelPath, False);
      Exit;
    end;
  end;
  cbExpPreviewAlways.Checked := not cbExpPreviewAlways.Checked;
end;

procedure TfrmMain.miExpPreviewClick(Sender: TObject);
begin
  cbExpPreviewAlways.Checked := not cbExpPreviewAlways.Checked;
end;

procedure TfrmMain.cbExpPreviewAlwaysChange(Sender: TObject);
var
  SelPath: string;
begin
  if FLoadingSettings or FExpPreviewSyncing then Exit;
  FExpPreviewSyncing := True;
  try
    if cbExpPreviewAlways.Checked then
    begin
      SelPath := GetExplorerSelectedItemPath;
      if (SelPath <> '') and FileExists(SelPath) and (not DirectoryExists(SelPath)) then
        PreviewExplorerFile(SelPath, False)
      else
        SetStatus(' Preview Always enabled - select a file to preview.');
    end
    else
    begin
      if Assigned(frmPreview) and frmPreview.Visible then
        frmPreview.Hide;
      SetStatus(' Preview Always disabled.');
    end;

    if Assigned(miExpPreview) then
      miExpPreview.Checked := cbExpPreviewAlways.Checked;

    SaveAllOptions;
  finally
    FExpPreviewSyncing := False;
  end;
end;

procedure TfrmMain.PreviewExplorerFile(const APath: string; AAutoTriggered: Boolean);
var
  FS: TFileStream;
  SizeBytes: Int64;
  SizeStr, DateStr, TypeStr, FileName: string;
  CanPreview: Boolean;
begin
  if (APath = '') or (not FileExists(APath)) or DirectoryExists(APath) then Exit;
  if Assigned(frmPreview) and frmPreview.Visible and (frmPreview.CurrentPath = APath) then Exit;

  CanPreview := IsPreviewableFile(APath);
  // On automatic selection change, never pop open the preview window for binary files.
  // If the preview window is already open, update it to the clean binary Info Card so stale text isn't left behind.
  if AAutoTriggered and (not CanPreview) and ((not Assigned(frmPreview)) or (not frmPreview.Visible)) then
    Exit;

  FileName := ExtractFileName(APath);
  try
    FS := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
    try
      SizeBytes := FS.Size;
    finally
      FS.Free;
    end;
  except
    SizeBytes := 0;
  end;

  SizeStr := FormatFileSize(SizeBytes);
  DateStr := FormatDateTime('yyyy-mm-dd hh:nn', SafeFileDateToDateTime(FileAge(APath)));
  TypeStr := UpperCase(ExtractFileExt(APath));
  if TypeStr = '' then TypeStr := 'File';

  if Assigned(frmPreview) then
  begin
    frmPreview.ShowFile(APath, FileName, SizeStr, DateStr, TypeStr, SizeBytes, FDarkMode);
    if not frmPreview.Visible then
    begin
      if AAutoTriggered then
        frmPreview.ShowNoActivate
      else
      begin
        frmPreview.Show;
        frmPreview.BringToFront;
      end;
    end;
  end;
end;

procedure TfrmMain.btnExpNewFolderClick(Sender: TObject);
var
  FolderName, NewPath: string;
begin
  FolderName := 'New Folder';
  if InputQuery('New Folder', 'Enter name for the new folder:', FolderName) then
  begin
    FolderName := Trim(FolderName);
    if not IsValidFileName(FolderName) then
    begin
      MessageDlg('Invalid Folder Name',
        'Folder names cannot be empty, end with a dot/space, or contain \ / : * ? " < > |.',
        mtWarning, [mbOK], 0);
      Exit;
    end;
    NewPath := IncludeTrailingPathDelimiter(ShellListViewExplorer.Root) + FolderName;
    if CreateDir(NewPath) then
    begin
      RefreshExplorerView(FolderName);
      SetStatus(' Created folder: ' + NewPath);
    end
    else
      MessageDlg('Error', 'Could not create folder: ' + NewPath, mtError, [mbOK], 0);
  end;
end;

procedure TfrmMain.btnJumpDesktopClick(Sender: TObject);
begin
  NavigateExplorerTo(GetUserDesktopPath);
end;

procedure TfrmMain.btnJumpDownloadsClick(Sender: TObject);
begin
  NavigateExplorerTo(GetUserSpecialPath('Downloads'));
end;

procedure TfrmMain.btnJumpDocumentsClick(Sender: TObject);
begin
  NavigateExplorerTo(GetUserSpecialPath('Documents'));
end;

procedure TfrmMain.btnJumpPicturesClick(Sender: TObject);
begin
  NavigateExplorerTo(GetUserSpecialPath('Pictures'));
end;

procedure TfrmMain.btnJumpDriveCClick(Sender: TObject);
begin
  NavigateExplorerTo('C:\');
end;

procedure TfrmMain.btnJumpUserHomeClick(Sender: TObject);
begin
  NavigateExplorerTo(GetUserDir);
end;

procedure TfrmMain.edtExpPathKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    NavigateExplorerTo(edtExpPath.Text);
  end;
end;

procedure TfrmMain.btnExpGoClick(Sender: TObject);
begin
  NavigateExplorerTo(edtExpPath.Text);
end;

procedure TfrmMain.ShellTreeViewExplorerSelectionChanged(Sender: TObject);
var
  NodePath: string;
begin
  if FExpNavigating then Exit;
  if ShellTreeViewExplorer.Selected <> nil then
  begin
    NodePath := ShellTreeViewExplorer.GetPathFromNode(ShellTreeViewExplorer.Selected);
    if (NodePath <> '') and DirectoryExists(NodePath) then
      NavigateExplorerTo(NodePath);
  end;
end;

procedure TfrmMain.ShellListViewExplorerDblClick(Sender: TObject);
var
  SelPath: string;
begin
  SelPath := GetExplorerSelectedItemPath;
  if SelPath = '' then Exit;

  if DirectoryExists(SelPath) then
  begin
    NavigateExplorerTo(SelPath);
    Exit;
  end;

  if IsTextFile(SelPath) then
    OpenFileInNotepad(SelPath)
  else
    OpenDocument(SelPath);
end;

procedure TfrmMain.ShellListViewExplorerSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
var
  SelPath: string;
begin
  if FExpNavigating or (not Selected) or (Item = nil) then Exit;
  SelPath := ShellListViewExplorer.GetPathFromItem(Item);
  if (cbExpPreviewAlways.Checked or (Assigned(frmPreview) and frmPreview.Visible)) and FileExists(SelPath) then
    PreviewExplorerFile(SelPath, True);
end;

procedure TfrmMain.ShellListViewExplorerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_RETURN:
    begin
      Key := 0;
      ShellListViewExplorerDblClick(Sender);
    end;
    VK_F2:
    begin
      Key := 0;
      miExpRenameClick(Sender);
    end;
    VK_DELETE:
    begin
      Key := 0;
      miExpDeleteClick(Sender);
    end;
    VK_BACK:
    begin
      Key := 0;
      btnExpUpClick(Sender);
    end;
  end;
end;

procedure TfrmMain.popExplorerPopup(Sender: TObject);
var
  HasSel, IsSelFile: Boolean;
  SelPath: string;
begin
  HasSel := (ShellListViewExplorer.Selected <> nil);
  SelPath := GetExplorerSelectedItemPath;
  IsSelFile := HasSel and (SelPath <> '') and FileExists(SelPath) and (not DirectoryExists(SelPath));
  miExpOpen.Enabled := HasSel;
  miExpOpenAssociated.Enabled := HasSel;
  miExpNotepad.Enabled := IsSelFile and (not IsKnownBinaryExtension(SelPath)) and (not IsKnownImageExtension(SelPath));
  miExpPreview.Enabled := HasSel or cbExpPreviewAlways.Checked or (Assigned(frmPreview) and frmPreview.Visible);
  miExpPreview.Checked := cbExpPreviewAlways.Checked;
  miExpReveal.Enabled := True;
  miExpCopyPath.Enabled := HasSel;
  miExpCopyName.Enabled := HasSel;
  miExpRename.Enabled := HasSel and (ShellListViewExplorer.SelCount = 1);
  miExpDelete.Enabled := HasSel;
end;

procedure TfrmMain.miExpOpenClick(Sender: TObject);
begin
  ShellListViewExplorerDblClick(Sender);
end;

procedure TfrmMain.miExpOpenAssociatedClick(Sender: TObject);
var
  SelPath: string;
begin
  SelPath := GetExplorerSelectedItemPath;
  if SelPath = '' then Exit;

  {$IFDEF WINDOWS}
  ShellExecute(0, 'open', PChar(SelPath), nil, nil, SW_SHOWNORMAL);
  {$ELSE}
  OpenDocument(SelPath);
  {$ENDIF}
end;

procedure TfrmMain.miExpNotepadClick(Sender: TObject);
var
  SelPath: string;
begin
  SelPath := GetExplorerSelectedItemPath;
  if (SelPath <> '') and FileExists(SelPath) and (not DirectoryExists(SelPath)) then
    OpenFileInNotepad(SelPath);
end;

procedure TfrmMain.miExpRevealClick(Sender: TObject);
var
  SelPath: string;
begin
  SelPath := GetExplorerSelectedPath;
  if SelPath = '' then
    SelPath := ShellListViewExplorer.Root;
  {$IFDEF WINDOWS}
  if FileExists(SelPath) then
    ShellExecute(Handle, 'open', 'explorer.exe', PChar('/select,"' + SelPath + '"'), nil, SW_SHOWNORMAL)
  else
    ShellExecute(Handle, 'open', PChar(SelPath), nil, nil, SW_SHOWNORMAL);
  {$ELSE}
  OpenDocument(ExtractFileDir(SelPath));
  {$ENDIF}
end;

procedure TfrmMain.miExpCopyPathClick(Sender: TObject);
var
  SL: TStringList;
  i: Integer;
  SelPath: string;
begin
  if ShellListViewExplorer.SelCount > 1 then
  begin
    SL := TStringList.Create;
    try
      for i := 0 to ShellListViewExplorer.Items.Count - 1 do
        if ShellListViewExplorer.Items[i].Selected then
          SL.Add(ShellListViewExplorer.GetPathFromItem(ShellListViewExplorer.Items[i]));
      if SL.Count > 0 then
      begin
        Clipboard.AsText := TrimRight(SL.Text);
        SetStatus(Format(' Copied %d paths to clipboard', [SL.Count]));
      end;
    finally
      SL.Free;
    end;
  end
  else
  begin
    SelPath := GetExplorerSelectedItemPath;
    if SelPath <> '' then
    begin
      Clipboard.AsText := SelPath;
      SetStatus(' Copied path: ' + SelPath);
    end;
  end;
end;

procedure TfrmMain.miExpCopyNameClick(Sender: TObject);
var
  SL: TStringList;
  i: Integer;
  SelPath: string;
begin
  if ShellListViewExplorer.SelCount > 1 then
  begin
    SL := TStringList.Create;
    try
      for i := 0 to ShellListViewExplorer.Items.Count - 1 do
        if ShellListViewExplorer.Items[i].Selected then
          SL.Add(ShellListViewExplorer.Items[i].Caption);
      if SL.Count > 0 then
      begin
        Clipboard.AsText := TrimRight(SL.Text);
        SetStatus(Format(' Copied %d names to clipboard', [SL.Count]));
      end;
    finally
      SL.Free;
    end;
  end
  else
  begin
    SelPath := GetExplorerSelectedItemPath;
    if SelPath <> '' then
    begin
      Clipboard.AsText := ExtractFileName(SelPath);
      SetStatus(' Copied name: ' + ExtractFileName(SelPath));
    end;
  end;
end;

procedure TfrmMain.miExpRenameClick(Sender: TObject);
var
  SelPath, OldName, NewName, NewPath, Dir: string;
begin
  SelPath := GetExplorerSelectedItemPath;
  if SelPath = '' then Exit;

  OldName := ExtractFileName(SelPath);
  NewName := OldName;
  if InputQuery('Rename', 'Enter new name for "' + OldName + '":', NewName) then
  begin
    NewName := Trim(NewName);
    if (NewName <> '') and (NewName <> OldName) then
    begin
      if not IsValidFileName(NewName) then
      begin
        MessageDlg('Invalid Name',
          'Names cannot be empty, end with a dot/space, or contain \ / : * ? " < > |.',
          mtWarning, [mbOK], 0);
        Exit;
      end;
      Dir := ExtractFileDir(SelPath);
      NewPath := IncludeTrailingPathDelimiter(Dir) + NewName;
      if RenameFile(SelPath, NewPath) then
      begin
        RefreshExplorerView(NewName);
        SetStatus(' Renamed to: ' + NewPath);
      end
      else
        MessageDlg('Error', 'Could not rename to: ' + NewPath, mtError, [mbOK], 0);
    end;
  end;
end;

procedure TfrmMain.miExpDeleteClick(Sender: TObject);
var
  Paths: TStringList;
  i, Res: Integer;
  PromptText, P: string;
  {$IFDEF WINDOWS}
  ShOp: TSHFileOpStructW;
  DoubleNullStr: UnicodeString;
  {$ENDIF}
begin
  if ShellListViewExplorer.Selected = nil then Exit;

  Paths := TStringList.Create;
  try
    for i := 0 to ShellListViewExplorer.Items.Count - 1 do
      if ShellListViewExplorer.Items[i].Selected then
      begin
        P := ShellListViewExplorer.GetPathFromItem(ShellListViewExplorer.Items[i]);
        if P <> '' then
          Paths.Add(P);
      end;

    if Paths.Count = 0 then Exit;

    if Paths.Count = 1 then
      PromptText := 'Are you sure you want to send this item to the Recycle Bin?' + LineEnding + Paths[0]
    else
      PromptText := Format('Are you sure you want to send %d selected items to the Recycle Bin?', [Paths.Count]);

    Res := MessageDlg('Confirm Delete', PromptText, mtConfirmation, [mbYes, mbNo], 0);
    if Res <> mrYes then Exit;

    {$IFDEF WINDOWS}
    DoubleNullStr := '';
    for i := 0 to Paths.Count - 1 do
      DoubleNullStr := DoubleNullStr + UTF8Decode(Paths[i]) + #0;
    DoubleNullStr := DoubleNullStr + #0;

    FillChar(ShOp, SizeOf(ShOp), 0);
    ShOp.Wnd := Handle;
    ShOp.wFunc := FO_DELETE;
    ShOp.pFrom := PWideChar(DoubleNullStr);
    ShOp.fFlags := FOF_ALLOWUNDO or FOF_SILENT or FOF_NOCONFIRMATION;
    SHFileOperationW(@ShOp);
    {$ELSE}
    for i := 0 to Paths.Count - 1 do
      if DirectoryExists(Paths[i]) then
        RemoveDir(Paths[i])
      else
        DeleteFile(Paths[i]);
    {$ENDIF}
  finally
    Paths.Free;
  end;

  RefreshExplorerView;
end;

procedure TfrmMain.ShellListViewExplorerFileAdded(Sender: TObject; Item: TListItem);
var
  ItemPath: string;
  FTime: LongInt;
  IsDir: Boolean;
  IconIdx: Integer;
begin
  if Item = nil then Exit;
  ItemPath := ShellListViewExplorer.GetPathFromItem(Item);
  if Item is TShellListItem then
  begin
    IsDir := TShellListItem(Item).isFolder;
    FTime := TShellListItem(Item).FileInfo.Time;
  end
  else
  begin
    IsDir := DirectoryExists(ItemPath);
    FTime := FileAge(ItemPath);
  end;

  // Modernize Size column (Column 1, SubItems[0]): blank if folder, consistent KB/MB/GB format
  if Item.SubItems.Count > 0 then
  begin
    if IsDir then
      Item.SubItems[0] := ''
    else if (Item is TShellListItem) then
      Item.SubItems[0] := FormatFileSize(TShellListItem(Item).FileInfo.Size, False)
    else
      Item.SubItems[0] := FormatFileSize(0, False);
  end;

  if FTime <> -1 then
    Item.SubItems.Add(FormatDateTime('yyyy-mm-dd hh:nn', SafeFileDateToDateTime(FTime)))
  else
    Item.SubItems.Add('');

  {$IFDEF WINDOWS}
  IconIdx := GetExplorerIconIndex(ItemPath, IsDir);
  if IconIdx >= 0 then
    Item.ImageIndex := IconIdx;
  {$ENDIF}
end;

procedure TfrmMain.UpdateExplorerSortIndicators;
var
  i: Integer;
  BaseCaption: string;
begin
  for i := 0 to ShellListViewExplorer.Columns.Count - 1 do
  begin
    BaseCaption := ShellListViewExplorer.Columns[i].Caption;
    BaseCaption := StringReplace(BaseCaption, '  ▲', '', [rfReplaceAll]);
    BaseCaption := StringReplace(BaseCaption, '  ▼', '', [rfReplaceAll]);
    if i = FExpSortColumn then
    begin
      if FExpSortAscending then
        BaseCaption := BaseCaption + '  ▲'
      else
        BaseCaption := BaseCaption + '  ▼';
    end;
    ShellListViewExplorer.Columns[i].Caption := BaseCaption;
  end;
end;

procedure TfrmMain.SortExplorerList;
begin
  // LCL quirk: TShellListView.PopulateWithRoot calls Sort inside
  // Items.BeginUpdate, and TCustomListView.BeginUpdate sets
  // lffPreparingSorting, which makes that Sort a no-op. So every repopulate
  // (Root change, UpdateView, first handle creation) must be followed by an
  // explicit sort, which runs through ShellListViewExplorerCompare.
  if ShellListViewExplorer.Items.Count > 1 then
    ShellListViewExplorer.AlphaSort;
end;

procedure TfrmMain.SetExplorerSort(AColumn: Integer; AAscending: Boolean);
begin
  if (AColumn < EXP_COL_NAME) or (AColumn > EXP_COL_DATE) then Exit;
  FExpSortColumn := AColumn;
  FExpSortAscending := AAscending;
  {$IFDEF WINDOWS}
  if ShellListViewExplorer.HandleAllocated then
    SendMessage(ShellListViewExplorer.Handle, WM_SETREDRAW, WPARAM(False), 0);
  {$ENDIF}
  try
    UpdateExplorerSortIndicators;
    SortExplorerList;
    FExpNeedsSort := False;
    AutoFitListViewColumns(ShellListViewExplorer, ShellListViewExplorer.Columns, 450, True);
  finally
    {$IFDEF WINDOWS}
    if ShellListViewExplorer.HandleAllocated then
    begin
      SendMessage(ShellListViewExplorer.Handle, WM_SETREDRAW, WPARAM(True), 0);
      RedrawWindow(ShellListViewExplorer.Handle, nil, 0,
        RDW_ERASE or RDW_FRAME or RDW_INVALIDATE or RDW_ALLCHILDREN);
    end;
    {$ENDIF}
  end;
  SaveAllOptions;
end;

procedure TfrmMain.ShellListViewExplorerColumnClick(Sender: TObject; Column: TListColumn);
begin
  if Column = nil then Exit;
  if FExpSortColumn = Column.Index then
    SetExplorerSort(Column.Index, not FExpSortAscending)
  else
    // Like Windows Explorer: sizes and dates start largest / newest first
    SetExplorerSort(Column.Index, not (Column.Index in [EXP_COL_SIZE, EXP_COL_DATE]));
end;

procedure TfrmMain.ShellListViewExplorerCompare(Sender: TObject; Item1, Item2: TListItem;
  Data: Integer; var Compare: Integer);

  function EntryOf(AItem: TListItem): TExplorerEntry;
  begin
    Result.Name := AItem.Caption;
    if AItem is TShellListItem then
    begin
      Result.IsFolder := TShellListItem(AItem).isFolder;
      Result.Size := TShellListItem(AItem).FileInfo.Size;
      Result.Time := TShellListItem(AItem).FileInfo.Time;
    end
    else
    begin
      Result.IsFolder := False;
      Result.Size := 0;
      Result.Time := 0;
    end;
  end;

begin
  Compare := 0;
  if (Item1 = nil) or (Item2 = nil) then Exit;
  Compare := CompareExplorerEntries(EntryOf(Item1), EntryOf(Item2), FExpSortColumn, FExpSortAscending);
end;

{ ----------------------------------------------------------------------------
  Main Menu, Tab Navigation & Keyboard Shortcuts

  Shortcut rules (see AGENTS.md section 2):
  - Clipboard / undo / select-all keys (Ctrl+X/C/V/Z/Y/A) are NOT menu
    shortcuts; native edits and SynEdit handle them. The Edit menu items act on
    whichever control has focus when clicked.
  - Every other shortcut lives on MainMenu1. Each top-level menu's OnClick
    refreshes Enabled states, and LCL runs it before dispatching a shortcut,
    so a shortcut that does not apply to the active tab is disabled and the
    key falls through to the focused control instead of being swallowed.
  ---------------------------------------------------------------------------- }

procedure TfrmMain.ActivateTab(ATab: TTabSheet);
begin
  if (ATab = nil) or (not ATab.TabVisible) then Exit;
  if PageControl1.ActivePage <> ATab then
  begin
    PageControl1.ActivePage := ATab;
    // Programmatic page changes do not fire OnChange; run the same refresh path
    PageControl1Change(PageControl1);
  end;

  // Put the keyboard where it is most useful on each tab
  if ATab = tabExplorer then
  begin
    if ShellListViewExplorer.CanFocus then
      ShellListViewExplorer.SetFocus;
  end
  else if ATab = tabSearch then
  begin
    if edtPattern.CanFocus then
      edtPattern.SetFocus;
  end
  else if ATab = tabNotepad then
  begin
    if SynEdit1.CanFocus then
      SynEdit1.SetFocus;
  end
  else if ATab = tabMemory then
  begin
    if lvMemory.CanFocus then
      lvMemory.SetFocus;
  end
  else if ATab = tabContextMenu then
  begin
    if lvContextMenu.CanFocus then
      lvContextMenu.SetFocus;
  end;
end;

procedure TfrmMain.CycleTab(ADelta: Integer);
var
  VisibleTabs: array of Boolean;
  i, Idx: Integer;
begin
  SetLength(VisibleTabs, PageControl1.PageCount);
  for i := 0 to PageControl1.PageCount - 1 do
    VisibleTabs[i] := PageControl1.Pages[i].TabVisible;
  Idx := CycleTabIndex(PageControl1.ActivePageIndex, ADelta, VisibleTabs);
  if (Idx >= 0) and (Idx < PageControl1.PageCount) then
    ActivateTab(PageControl1.Pages[Idx]);
end;

function TfrmMain.TabForMenuItem(AItem: TObject): TTabSheet;
begin
  if AItem = miViewExplorer then Result := tabExplorer
  else if AItem = miViewSearch then Result := tabSearch
  else if AItem = miViewNotepad then Result := tabNotepad
  else if AItem = miViewMemory then Result := tabMemory
  else if AItem = miViewContextMenu then Result := tabContextMenu
  else if (AItem = miViewAbout) or (AItem = miHelpAbout) then Result := tabAbout
  else Result := nil;
end;

procedure TfrmMain.miViewTabClick(Sender: TObject);
begin
  ActivateTab(TabForMenuItem(Sender));
end;

procedure TfrmMain.miViewNextTabClick(Sender: TObject);
begin
  CycleTab(1);
end;

procedure TfrmMain.miViewPrevTabClick(Sender: TObject);
begin
  CycleTab(-1);
end;

procedure TfrmMain.miViewMenuClick(Sender: TObject);
begin
  miViewExplorer.Checked := PageControl1.ActivePage = tabExplorer;
  miViewSearch.Checked := PageControl1.ActivePage = tabSearch;
  miViewNotepad.Checked := PageControl1.ActivePage = tabNotepad;
  miViewMemory.Checked := PageControl1.ActivePage = tabMemory;
  miViewContextMenu.Checked := PageControl1.ActivePage = tabContextMenu;
  miViewAbout.Checked := PageControl1.ActivePage = tabAbout;
  miViewContextMenu.Visible := tabContextMenu.TabVisible;
  miViewDarkMode.Checked := FDarkMode;
  miViewPreview.Checked := Assigned(frmPreview) and frmPreview.Visible;
  UpdateTabOptionsMenu;
end;

procedure TfrmMain.miViewPreviewClick(Sender: TObject);
begin
  // Toggles the preview setting that belongs to the current tab
  if PageControl1.ActivePage = tabExplorer then
    cbExpPreviewAlways.Checked := not cbExpPreviewAlways.Checked
  else if PageControl1.ActivePage = tabSearch then
    cbEnablePreview.Checked := not cbEnablePreview.Checked
  else if Assigned(frmPreview) and frmPreview.Visible then
    frmPreview.Hide;
end;

{ File menu & Recent Files }

procedure TfrmMain.miFileMenuClick(Sender: TObject);
var
  OnNotepad: Boolean;
begin
  OnNotepad := PageControl1.ActivePage = tabNotepad;
  UpdateSaveButtonState;
  miFileSave.Enabled := btnSaveFile.Enabled;
  miFileSaveAs.Enabled := btnSaveAs.Enabled;
  miFileClose.Enabled := OnNotepad and btnCloseFile.Enabled;
  miFileRecent.Enabled := (FRecentFiles <> nil) and (FRecentFiles.Count > 0);
end;

procedure TfrmMain.RememberRecentFile(const AFileName: string);
begin
  if FRecentFiles = nil then Exit;
  AddRecentFile(FRecentFiles, AFileName, MAX_RECENT_FILES);
  RebuildRecentMenu;
  SaveAllOptions;
end;

procedure TfrmMain.RebuildRecentMenu;
var
  i: Integer;
  MI: TMenuItem;
  Cap: string;
begin
  if (miFileRecent = nil) or (FRecentFiles = nil) then Exit;
  miFileRecent.Clear;
  for i := 0 to FRecentFiles.Count - 1 do
  begin
    MI := TMenuItem.Create(miFileRecent);
    // "name  -  shortened folder"; &1..&9 then &0 as accelerators; '&' in paths must be doubled
    Cap := ExtractFileName(FRecentFiles[i]) + '   ' + ShortenPath(ExtractFileDir(FRecentFiles[i]), 60);
    Cap := StringReplace(Cap, '&', '&&', [rfReplaceAll]);
    if i < 9 then
      MI.Caption := '&' + IntToStr(i + 1) + '  ' + Cap
    else
      MI.Caption := '&0  ' + Cap;
    MI.Tag := i;
    MI.OnClick := @miRecentFileClick;
    miFileRecent.Add(MI);
  end;
  if FRecentFiles.Count > 0 then
  begin
    MI := TMenuItem.Create(miFileRecent);
    MI.Caption := '-';
    miFileRecent.Add(MI);
    MI := TMenuItem.Create(miFileRecent);
    MI.Caption := 'C&lear Recent Files';
    MI.OnClick := @miRecentClearClick;
    miFileRecent.Add(MI);
  end;
  miFileRecent.Enabled := FRecentFiles.Count > 0;
end;

procedure TfrmMain.miRecentFileClick(Sender: TObject);
var
  Idx: Integer;
  FileName: string;
begin
  if not (Sender is TMenuItem) then Exit;
  Idx := TMenuItem(Sender).Tag;
  if (Idx < 0) or (Idx >= FRecentFiles.Count) then Exit;
  FileName := FRecentFiles[Idx];
  if FileExists(FileName) then
    OpenFileInNotepad(FileName)
  else
  begin
    MessageDlg('Recent Files', 'The file no longer exists and will be removed from the list:' +
      LineEnding + FileName, mtWarning, [mbOK], 0);
    FRecentFiles.Delete(Idx);
    RebuildRecentMenu;
    SaveAllOptions;
  end;
end;

procedure TfrmMain.miRecentClearClick(Sender: TObject);
begin
  FRecentFiles.Clear;
  RebuildRecentMenu;
  SaveAllOptions;
end;

{ Edit menu: clipboard items act on whichever control has focus }

procedure TfrmMain.miEditMenuClick(Sender: TObject);
var
  Ctl: TWinControl;
  IsSyn, IsEdit, HasSel, CanWrite, OnNotepad: Boolean;
begin
  Ctl := ActiveControl;
  IsSyn := (Ctl = SynEdit1);
  IsEdit := (not IsSyn) and (Ctl is TCustomEdit);
  OnNotepad := PageControl1.ActivePage = tabNotepad;

  if IsSyn then
  begin
    HasSel := SynEdit1.SelAvail;
    CanWrite := not SynEdit1.ReadOnly;
    miEditUndo.Enabled := SynEdit1.CanUndo;
    miEditRedo.Enabled := SynEdit1.CanRedo;
  end
  else if IsEdit then
  begin
    HasSel := TCustomEdit(Ctl).SelLength > 0;
    CanWrite := not TCustomEdit(Ctl).ReadOnly;
    miEditUndo.Enabled := TCustomEdit(Ctl).CanUndo;
    miEditRedo.Enabled := False;
  end
  else
  begin
    HasSel := False;
    CanWrite := False;
    miEditUndo.Enabled := False;
    miEditRedo.Enabled := False;
  end;

  miEditCut.Enabled := HasSel and CanWrite;
  miEditCopy.Enabled := HasSel;
  {$IFDEF WINDOWS}
  miEditPaste.Enabled := CanWrite and (IsClipboardFormatAvailable(CF_UNICODETEXT) or IsClipboardFormatAvailable(CF_TEXT));
  {$ELSE}
  miEditPaste.Enabled := CanWrite and Clipboard.HasFormat(PredefinedClipboardFormat(pcfText));
  {$ENDIF}
  miEditSelectAll.Enabled := IsSyn or IsEdit;

  // Ctrl+F is contextual and always available; the rest are Notepad-only
  miEditFindNext.Enabled := OnNotepad;
  miEditFindPrev.Enabled := OnNotepad;
  miEditReplace.Enabled := OnNotepad;
  miEditGoToLine.Enabled := OnNotepad;
  miEditFormat.Enabled := OnNotepad;
  miEditFontColor.Enabled := OnNotepad;
  miEditWordWrap.Checked := cbWordWrap.Checked;
  miEditReplaceAITells.Checked := cbReplaceAITells.Checked;
  miEditFormatHTML.Checked := cbFormatHTML.Checked;
  miEditFormatBullet.Visible := cbFormatHTML.Checked;
end;

procedure TfrmMain.miEditUndoClick(Sender: TObject);
begin
  if ActiveControl = SynEdit1 then
    SynEdit1.Undo
  else if ActiveControl is TCustomEdit then
    TCustomEdit(ActiveControl).Undo;
end;

procedure TfrmMain.miEditRedoClick(Sender: TObject);
begin
  if ActiveControl = SynEdit1 then
    SynEdit1.Redo;
end;

procedure TfrmMain.miEditCutClick(Sender: TObject);
begin
  if ActiveControl = SynEdit1 then
    miCutClick(Sender)
  else if ActiveControl is TCustomEdit then
    TCustomEdit(ActiveControl).CutToClipboard;
end;

procedure TfrmMain.miEditCopyClick(Sender: TObject);
begin
  if ActiveControl = SynEdit1 then
    miCopyClick(Sender)
  else if ActiveControl is TCustomEdit then
    TCustomEdit(ActiveControl).CopyToClipboard;
end;

procedure TfrmMain.miEditPasteClick(Sender: TObject);
begin
  if ActiveControl = SynEdit1 then
    SynEdit1.PasteFromClipboard
  else if ActiveControl is TCustomEdit then
    TCustomEdit(ActiveControl).PasteFromClipboard;
end;

procedure TfrmMain.miEditSelectAllClick(Sender: TObject);
begin
  if ActiveControl = SynEdit1 then
    SynEdit1.SelectAll
  else if ActiveControl is TCustomEdit then
    TCustomEdit(ActiveControl).SelectAll;
end;

procedure TfrmMain.miEditFindClick(Sender: TObject);
begin
  // Ctrl+F means "find" wherever you are
  if PageControl1.ActivePage = tabNotepad then
    ShowFindBar(False)
  else if PageControl1.ActivePage = tabExplorer then
    miToolsFindFilesClick(Sender) // search inside the folder being browsed
  else
  begin
    ActivateTab(tabSearch);
    edtPattern.SelectAll;
  end;
end;

procedure TfrmMain.miEditFindPrevClick(Sender: TObject);
begin
  FindInEditor(True);
end;

procedure TfrmMain.miEditReplaceClick(Sender: TObject);
begin
  ShowFindBar(True);
end;

procedure TfrmMain.miEditGoToLineClick(Sender: TObject);
var
  S: string;
  LineNo: Integer;
begin
  if PageControl1.ActivePage <> tabNotepad then
    ActivateTab(tabNotepad);
  S := IntToStr(SynEdit1.CaretY);
  if not InputQuery('Go to Line', Format('Line number (1 - %d):', [Max(1, SynEdit1.Lines.Count)]), S) then
    Exit;
  LineNo := StrToIntDef(Trim(S), -1);
  if (LineNo < 1) or (LineNo > Max(1, SynEdit1.Lines.Count)) then
  begin
    MessageDlg('Go to Line', 'Please enter a line number between 1 and ' +
      IntToStr(Max(1, SynEdit1.Lines.Count)) + '.', mtWarning, [mbOK], 0);
    Exit;
  end;
  SynEdit1.CaretXY := Classes.Point(1, LineNo);
  SynEdit1.TopLine := Max(1, LineNo - SynEdit1.LinesInWindow div 2);
  if SynEdit1.CanFocus then
    SynEdit1.SetFocus;
end;

procedure TfrmMain.miEditWordWrapClick(Sender: TObject);
begin
  cbWordWrap.Checked := not cbWordWrap.Checked; // fires cbWordWrapClick
end;

procedure TfrmMain.miEditReplaceAITellsClick(Sender: TObject);
begin
  cbReplaceAITells.Checked := not cbReplaceAITells.Checked; // fires cbReplaceAITellsClick (confirms first)
end;

{ Go menu (The Real Explorer) }

procedure TfrmMain.miGoMenuClick(Sender: TObject);
var
  OnExplorer: Boolean;
begin
  OnExplorer := PageControl1.ActivePage = tabExplorer;
  UpdateExplorerNavButtons;
  // Disabled items let Alt+arrows reach the focused control on other tabs
  miGoBack.Enabled := OnExplorer and btnExpBack.Enabled;
  miGoForward.Enabled := OnExplorer and btnExpForward.Enabled;
  miGoUp.Enabled := OnExplorer and btnExpUp.Enabled;
  miGoNewFolder.Enabled := OnExplorer;
  miGoSetDefault.Enabled := OnExplorer;
  miSortName.Checked := FExpSortColumn = EXP_COL_NAME;
  miSortType.Checked := FExpSortColumn = EXP_COL_TYPE;
  miSortSize.Checked := FExpSortColumn = EXP_COL_SIZE;
  miSortDate.Checked := FExpSortColumn = EXP_COL_DATE;
  miSortAscending.Checked := FExpSortAscending;
  miSortDescending.Checked := not FExpSortAscending;
end;

procedure TfrmMain.miGoJumpClick(Sender: TObject);
begin
  if Sender = miGoDefault then btnExpDefaultClick(Sender)
  else if Sender = miGoDesktop then btnJumpDesktopClick(Sender)
  else if Sender = miGoDownloads then btnJumpDownloadsClick(Sender)
  else if Sender = miGoDocuments then btnJumpDocumentsClick(Sender)
  else if Sender = miGoPictures then btnJumpPicturesClick(Sender)
  else if Sender = miGoDriveC then btnJumpDriveCClick(Sender)
  else if Sender = miGoUserHome then btnJumpUserHomeClick(Sender);
  ActivateTab(tabExplorer);
end;

procedure TfrmMain.miGoRefreshClick(Sender: TObject);
begin
  // F5 means "refresh / run" for the active tab
  if PageControl1.ActivePage = tabExplorer then
    btnExpRefreshClick(Sender)
  else if PageControl1.ActivePage = tabSearch then
  begin
    if not FSearching then
      btnSearchClick(Sender);
  end
  else if PageControl1.ActivePage = tabContextMenu then
    btnRefreshContextMenuClick(Sender)
  else if PageControl1.ActivePage = tabMemory then
  begin
    CheckAndCollectClipboard;
    UpdateMemoryStatusUI;
  end;
end;

procedure TfrmMain.miGoAddressClick(Sender: TObject);
begin
  if PageControl1.ActivePage = tabSearch then
  begin
    if edtSearchPath.CanFocus then
      edtSearchPath.SetFocus;
    edtSearchPath.SelectAll;
  end
  else
  begin
    ActivateTab(tabExplorer);
    if edtExpPath.CanFocus then
      edtExpPath.SetFocus;
    edtExpPath.SelectAll;
  end;
end;

procedure TfrmMain.miSortByClick(Sender: TObject);
var
  Col: Integer;
begin
  if Sender = miSortName then Col := EXP_COL_NAME
  else if Sender = miSortSize then Col := EXP_COL_SIZE
  else if Sender = miSortDate then Col := EXP_COL_DATE
  else Col := EXP_COL_TYPE;
  if Col = FExpSortColumn then Exit;
  SetExplorerSort(Col, not (Col in [EXP_COL_SIZE, EXP_COL_DATE]));
end;

procedure TfrmMain.miSortDirectionClick(Sender: TObject);
begin
  SetExplorerSort(FExpSortColumn, Sender = miSortAscending);
end;

{ Tools & Help menus }

procedure TfrmMain.miToolsMenuClick(Sender: TObject);
begin
  miToolsStopSearch.Enabled := FSearching;
  miToolsRunInTray.Checked := cbRunInTray.Checked;
  {$IFNDEF WINDOWS}
  miToolsAssociate.Visible := False;
  miToolsTakeover.Visible := False;
  miToolsRescan.Visible := False;
  {$ENDIF}
end;

procedure TfrmMain.miToolsFindFilesClick(Sender: TObject);
var
  Folder, SelPath: string;
begin
  Folder := '';
  if PageControl1.ActivePage = tabExplorer then
  begin
    // A selected folder wins over the folder being browsed
    SelPath := '';
    if ShellListViewExplorer.Selected <> nil then
      SelPath := ShellListViewExplorer.GetPathFromItem(ShellListViewExplorer.Selected);
    if (SelPath <> '') and DirectoryExists(SelPath) then
      Folder := SelPath
    else
      Folder := ShellListViewExplorer.Root;
  end
  else if (PageControl1.ActivePage = tabNotepad) and (FCurrentFileName <> '') then
    Folder := ExtractFileDir(FCurrentFileName);

  if (Folder <> '') and DirectoryExists(Folder) then
  begin
    edtSearchPath.Text := Folder;
    FSelectedPath := Folder;
  end;
  ActivateTab(tabSearch);
  edtPattern.SelectAll;
  SetStatus(' Search in: ' + edtSearchPath.Text + '   (Enter to start, Esc to stop)');
end;

procedure TfrmMain.miToolsRunInTrayClick(Sender: TObject);
begin
  cbRunInTray.Checked := not cbRunInTray.Checked; // fires cbRunInTrayChange
end;

procedure TfrmMain.miHelpShortcutsClick(Sender: TObject);
begin
  MessageDlg('Keyboard Shortcuts',
    'TABS' + LineEnding +
    '  Ctrl+1 ... Ctrl+6        Explorer, Search, Notepad, Memory, Context Menu, About' + LineEnding +
    '  Ctrl+Tab / Ctrl+Shift+Tab   Next / previous tab' + LineEnding +
    LineEnding +
    'FILE & NOTEPAD' + LineEnding +
    '  Ctrl+N / Ctrl+O          New / open file' + LineEnding +
    '  Ctrl+S / Ctrl+Shift+S    Save / save as' + LineEnding +
    '  Ctrl+W                   Close file' + LineEnding +
    '  Ctrl+F / Ctrl+H          Find / replace (Enter = next, Shift+Enter = previous, Esc = close)' + LineEnding +
    '  F3 / Shift+F3            Find next / previous' + LineEnding +
    '  Ctrl+G                   Go to line' + LineEnding +
    '  Ctrl+Z / Ctrl+Y          Undo / redo' + LineEnding +
    LineEnding +
    'THE REAL EXPLORER' + LineEnding +
    '  Alt+Left / Alt+Right     Back / forward' + LineEnding +
    '  Alt+Up or Backspace      Up one level' + LineEnding +
    '  Alt+Home                 Default folder' + LineEnding +
    '  Ctrl+L                   Address bar' + LineEnding +
    '  F5                       Refresh' + LineEnding +
    '  Enter / F2 / Delete      Open / rename / recycle' + LineEnding +
    '  Ctrl+Shift+N             New folder' + LineEnding +
    LineEnding +
    'SEARCH' + LineEnding +
    '  Ctrl+F (from Explorer)   Search the current folder' + LineEnding +
    '  Ctrl+Shift+F             Find files in the current folder' + LineEnding +
    '  Enter or F5 / Esc        Start / stop search' + LineEnding +
    LineEnding +
    'VIEW' + LineEnding +
    '  Ctrl+Shift+P             Toggle preview window (PDF: wheel / PgUp / PgDn)' + LineEnding +
    '  Ctrl+Shift+D             Toggle dark mode' + LineEnding +
    '  F1                       This list',
    mtInformation, [mbOK], 0);
end;

{ Enter / Esc inside fields }

procedure TfrmMain.SearchFieldKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    if not FSearching then
      btnSearchClick(Sender);
  end;
end;

procedure TfrmMain.FindBarKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_RETURN:
      begin
        Key := 0;
        if Sender = edtReplaceText then
          btnReplaceNextClick(Sender)
        else
          FindInEditor(ssShift in Shift);
      end;
    VK_ESCAPE:
      begin
        Key := 0;
        btnCloseFindClick(Sender);
        if SynEdit1.CanFocus then
          SynEdit1.SetFocus;
      end;
  end;
end;

initialization
  {$I tabicons.lrs}
end.
