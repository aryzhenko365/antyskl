unit uMain;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, LazUTF8, Forms, Controls, Graphics, Dialogs, StdCtrls, ComCtrls, ExtCtrls,
  uContent;

type
  TSection = record
    Title: string;
    Content: string;
  end;

  { TMainForm }

  TMainForm = class(TForm)
    BtnSearch: TButton;
    EditSearch: TEdit;
    LabelSearch: TLabel;
    ListResults: TListBox;
    MemoContent: TMemo;
    PanelLeft: TPanel;
    PanelRight: TPanel;
    Splitter1: TSplitter;
    Splitter2: TSplitter;
    TreeSections: TTreeView;
    procedure BtnSearchClick(Sender: TObject);
    procedure EditSearchKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormCreate(Sender: TObject);
    procedure ListResultsClick(Sender: TObject);
    procedure TreeSectionsSelectionChanged(Sender: TObject);
  private
    FSections: array of TSection;
    FAllText: string;
    function AssetsPath(const Rel: string): string;
    procedure LoadContent;
    procedure ParseSections;
    procedure BuildTree;
    procedure ShowSection(const Index: Integer; const Highlight: string = '');
    procedure RunSearch(const Query: string);
  public
  end;

var
  MainForm: TMainForm;

implementation

{$R *.lfm}

function NormalizeLineEndings(const S: string): string;
begin
  Result := StringReplace(S, #13#10, #10, [rfReplaceAll]);
  Result := StringReplace(Result, #13, #10, [rfReplaceAll]);
end;

function IsSectionHeader(const Line: string): Boolean;
var
  i: Integer;
  dotPos: Integer;
  prefix: string;
begin
  // Looks like: "1. ..." or "2. ..." at line start
  Result := False;
  if Line = '' then Exit;
  dotPos := Pos('.', Line);
  if dotPos <= 1 then Exit;
  prefix := Copy(Line, 1, dotPos - 1);
  for i := 1 to Length(prefix) do
    if not (prefix[i] in ['0'..'9']) then Exit;
  Result := True;
end;

function StripBOM(const S: string): string;
begin
  Result := S;
  if (Length(Result) >= 1) and (Result[1] = #$FEFF) then
    Delete(Result, 1, 1);
end;

{ TMainForm }

procedure TMainForm.FormCreate(Sender: TObject);
begin
  Caption := 'Антисклерозник (Pascal) — офлайн довідник';
  LoadContent;
  ParseSections;
  BuildTree;
  if Length(FSections) > 0 then
    ShowSection(0);
end;

procedure TMainForm.TreeSectionsSelectionChanged(Sender: TObject);
var
  idx: PtrInt;
begin
  if (TreeSections.Selected = nil) then Exit;
  idx := PtrInt(TreeSections.Selected.Data);
  if (idx >= 0) and (idx < Length(FSections)) then
    ShowSection(idx, Trim(EditSearch.Text));
end;

procedure TMainForm.BtnSearchClick(Sender: TObject);
begin
  RunSearch(Trim(EditSearch.Text));
end;

procedure TMainForm.EditSearchKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = 13 then
    RunSearch(Trim(EditSearch.Text));
end;

procedure TMainForm.ListResultsClick(Sender: TObject);
var
  idx: Integer;
  secIdx: Integer;
  n: TTreeNode;
begin
  idx := ListResults.ItemIndex;
  if idx < 0 then Exit;
  secIdx := PtrInt(ListResults.Items.Objects[idx]);
  if (secIdx >= 0) and (secIdx < Length(FSections)) then
  begin
    // select corresponding tree node (linear scan is fine for small N)
    if TreeSections.Items.Count > 0 then
    begin
      // find node by Data
      n := TreeSections.Items.GetFirstNode;
      while n <> nil do
      begin
        if PtrInt(n.Data) = secIdx then
        begin
          TreeSections.Selected := n;
          Break;
        end;
        n := n.GetNext;
      end;
    end;
    ShowSection(secIdx, Trim(EditSearch.Text));
  end;
end;

function TMainForm.AssetsPath(const Rel: string): string;
begin
  Result := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'assets' + PathDelim + Rel;
end;

procedure TMainForm.LoadContent;
var
  fn: string;
  fs: TFileStream;
  raw: RawByteString;
begin
  // "Fast run" mode: embedded content is the default.
  // If someone still ships assets/content.txt, we prefer the file (easy updates without rebuild).
  fn := AssetsPath('content.txt');
  if FileExists(fn) then
  begin
    fs := TFileStream.Create(fn, fmOpenRead or fmShareDenyNone);
    try
      SetLength(raw, fs.Size);
      if Length(raw) > 0 then
        fs.ReadBuffer(Pointer(raw)^, Length(raw));
      // Treat external content.txt as UTF-8 bytes regardless of host ANSI code page.
      FAllText := NormalizeLineEndings(StripBOM(string(UTF8String(raw))));
    finally
      fs.Free;
    end;
  end
  else
    FAllText := NormalizeLineEndings(string(EmbeddedContentUTF8));
end;

procedure TMainForm.ParseSections;
var
  lines: TStringList;
  i: Integer;
  curTitle: string;
  curBody: TStringList;
  procedure Flush;
  var
    n: Integer;
  begin
    if curTitle = '' then Exit;
    n := Length(FSections);
    SetLength(FSections, n + 1);
    FSections[n].Title := curTitle;
    FSections[n].Content := TrimRight(curBody.Text);
  end;
begin
  lines := TStringList.Create;
  curBody := TStringList.Create;
  try
    lines.Text := FAllText;
    curTitle := '';
    curBody.Clear;

    for i := 0 to lines.Count - 1 do
    begin
      if IsSectionHeader(TrimLeft(lines[i])) then
      begin
        if curTitle <> '' then
        begin
          Flush;
          curBody.Clear;
        end;
        curTitle := Trim(lines[i]);
      end
      else
      begin
        if curTitle = '' then
          curTitle := 'Вступ';
        curBody.Add(lines[i]);
      end;
    end;
    Flush;
  finally
    curBody.Free;
    lines.Free;
  end;
end;

procedure TMainForm.BuildTree;
var
  i: Integer;
begin
  TreeSections.Items.BeginUpdate;
  try
    TreeSections.Items.Clear;
    for i := 0 to High(FSections) do
      TreeSections.Items.AddObject(nil, FSections[i].Title, TObject(PtrInt(i)));
  finally
    TreeSections.Items.EndUpdate;
  end;
  if TreeSections.Items.Count > 0 then
    TreeSections.Selected := TreeSections.Items[0];
end;

procedure TMainForm.ShowSection(const Index: Integer; const Highlight: string);
var
  textToShow: string;
  p: SizeInt;
begin
  if (Index < 0) or (Index >= Length(FSections)) then Exit;
  MemoContent.Lines.BeginUpdate;
  try
    MemoContent.Text := FSections[Index].Title + LineEnding + LineEnding + FSections[Index].Content;
  finally
    MemoContent.Lines.EndUpdate;
  end;

  // Move caret to first match (simple navigation; visual highlight depends on widgetset)
  if Highlight <> '' then
  begin
    textToShow := MemoContent.Text;
    p := UTF8Pos(UTF8LowerCase(Highlight), UTF8LowerCase(textToShow));
    if p > 0 then
    begin
      MemoContent.SelStart := p - 1;
      MemoContent.SelLength := Length(Highlight);
    end;
  end
  else
  begin
    MemoContent.SelStart := 0;
    MemoContent.SelLength := 0;
  end;
end;

procedure TMainForm.RunSearch(const Query: string);
var
  q: string;
  i: Integer;
  hay: string;
  hitPos: SizeInt;
  snippet: string;
  orig: string;
  origLower: string;
  posInBody: SizeInt;
  startPos: SizeInt;
  maxLen: SizeInt;
begin
  ListResults.Items.BeginUpdate;
  try
    ListResults.Clear;
    if Query = '' then Exit;

    q := UTF8LowerCase(Query);
    for i := 0 to High(FSections) do
    begin
      hay := UTF8LowerCase(FSections[i].Title + #10 + FSections[i].Content);
      hitPos := UTF8Pos(q, hay);
      if hitPos > 0 then
      begin
        // make a short snippet around first hit (from original content)
        orig := FSections[i].Content;
        origLower := UTF8LowerCase(orig);
        posInBody := UTF8Pos(q, origLower);
        if posInBody <= 0 then
          snippet := ''
        else
        begin
          startPos := posInBody - 30;
          if startPos < 1 then startPos := 1;
          maxLen := 80;
          snippet := Copy(orig, startPos, maxLen);
          snippet := StringReplace(snippet, LineEnding, ' ', [rfReplaceAll]);
        end;

        if snippet <> '' then
          ListResults.Items.AddObject(FSections[i].Title + ' — ' + snippet, TObject(PtrInt(i)))
        else
          ListResults.Items.AddObject(FSections[i].Title, TObject(PtrInt(i)));
      end;
    end;
  finally
    ListResults.Items.EndUpdate;
  end;

  if ListResults.Count > 0 then
  begin
    ListResults.ItemIndex := 0;
    ListResultsClick(ListResults);
  end;
end;

end.

