{ tCamKit – "Xem nhanh" trên trang chủ (0.9): ghim tối đa 6 kênh / bố cục đã lưu (DataDir/home.json), ô kênh có hình trực tiếp nhẹ
  (luồng phụ, 1 hình / giây, rộng 320 – chỉ chạy khi trang chủ đang hiện: Active), ô bố cục là thẻ chữ. Bấm → OnPickChan / OnPickView.
  Kênh riêng tư bị ẩn (tcc_lock.PrivateHidden) không hiện. home.json chỉ chứa mã thiết bị + số kênh / tên bố cục – không tài khoản, địa chỉ. }
unit tcc_quick;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics, ExtCtrls, tcc_cams, tcc_stream;

type
  TQuickPin = record
    IsView: Boolean;
    CamId, ViewName: string;
    Ch: Integer;
  end;
  TQuickPins = array of TQuickPin;

  TPickChanEvent = procedure(const CamId: string; Ch: Integer) of object;
  TPickViewEvent = procedure(const ViewName: string) of object;

  TQuickStrip = class(TCustomControl)
  private
    FPins: TQuickPins;
    FCams: TCameras;
    FStreams: array of TCamStream;
    FGrave: array of TCamStream;   // đã Stop, chờ luồng tự kết thúc rồi mới Free (Free = WaitFor – camera ngoại tuyến đơ tới 2,5 giây / ô)
    FBmps: array of TBitmap;
    FSeq: array of Integer;
    FTimer: TTimer;
    FActive: Boolean;
    FHot: Integer;
    FOnPickChan: TPickChanEvent;
    FOnPickView: TPickViewEvent;
    procedure SetActive(V: Boolean);
    procedure StopStreams;
    procedure Reap(Final: Boolean);
    procedure StartStreams;
    procedure TickH(Sender: TObject);
    function TileRect(I: Integer): TRect;
    function TileAt(X, Y: Integer): Integer;
  protected
    procedure Paint; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    { đọc lại ghim + danh sách camera (bỏ kênh riêng tư đang ẩn, thiết bị đã xoá) }
    procedure Reload;
    function Count: Integer;
    property Active: Boolean read FActive write SetActive;
    property OnPickChan: TPickChanEvent read FOnPickChan write FOnPickChan;
    property OnPickView: TPickViewEvent read FOnPickView write FOnPickView;
  end;

const
  MAX_PINS = 6;

function LoadPins: TQuickPins;
procedure SavePins(const P: TQuickPins);
function PinIndexChan(const P: TQuickPins; const CamId: string; Ch: Integer): Integer;
function PinIndexView(const P: TQuickPins; const AName: string): Integer;
{ thêm / bỏ ghim – False nếu đã đủ MAX_PINS khi thêm }
function TogglePinChan(const CamId: string; Ch: Integer): Boolean;
function TogglePinView(const AName: string): Boolean;
{ tên bố cục đã lưu (views.json của tLive) – cho Cài đặt › Khi mở app }
function SavedViewNames: TStrArr;

implementation

uses
  Math, Types, fpjson, jsonparser, tcc_ui, tcc_sys, tcc_i18n, tcc_lock;

function PinsFile: string;
begin
  Result := IncludeTrailingPathDelimiter(DataDir) + 'home.json';
end;

function ReadAll(const FN: string): string;
var
  sl: TStringList;
begin
  Result := '';
  if not FileExists(FN) then
    Exit;
  sl := TStringList.Create;
  try
    try
      sl.LoadFromFile(FN);
      Result := sl.Text;
    except
    end;
  finally
    sl.Free;
  end;
end;

function LoadPins: TQuickPins;
var
  d: TJSONData;
  a: TJSONArray;
  i: Integer;
  o: TJSONObject;
  p: TQuickPin;
  t: string;
begin
  Result := nil;
  t := ReadAll(PinsFile);
  if t = '' then
    Exit;
  try
    d := GetJSON(t);
  except
    Exit;
  end;
  try
    if not (d is TJSONObject) then
      Exit;
    a := TJSONObject(d).Get('pins', TJSONArray(nil));
    if a = nil then
      Exit;
    for i := 0 to a.Count - 1 do
      if (a[i] is TJSONObject) and (Length(Result) < MAX_PINS) then
      begin
        o := TJSONObject(a[i]);
        p := Default(TQuickPin);
        p.IsView := o.Get('kind', 'chan') = 'view';   {noi18n}
        p.CamId := o.Get('cam', '');
        p.Ch := o.Get('ch', 1);
        p.ViewName := o.Get('view', '');
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := p;
      end;
  finally
    d.Free;
  end;
end;

procedure SavePins(const P: TQuickPins);
var
  o: TJSONObject;
  a: TJSONArray;
  i: Integer;
  sl: TStringList;
begin
  o := TJSONObject.Create;
  sl := TStringList.Create;
  try
    a := TJSONArray.Create;
    for i := 0 to High(P) do
      if P[i].IsView then
        a.Add(TJSONObject.Create(['kind', 'view', 'view', P[i].ViewName]))   {noi18n}
      else
        a.Add(TJSONObject.Create(['kind', 'chan', 'cam', P[i].CamId, 'ch', P[i].Ch]));   {noi18n}
    o.Add('pins', a);
    sl.Text := o.FormatJSON;
    sl.WriteBOM := False;
    try
      sl.SaveToFile(PinsFile);
    except
    end;
  finally
    sl.Free;
    o.Free;
  end;
end;

function PinIndexChan(const P: TQuickPins; const CamId: string; Ch: Integer): Integer;
var
  i: Integer;
begin
  for i := 0 to High(P) do
    if not P[i].IsView and (P[i].CamId = CamId) and (P[i].Ch = Ch) then
      Exit(i);
  Result := -1;
end;

function PinIndexView(const P: TQuickPins; const AName: string): Integer;
var
  i: Integer;
begin
  for i := 0 to High(P) do
    if P[i].IsView and SameText(P[i].ViewName, AName) then
      Exit(i);
  Result := -1;
end;

function TogglePinChan(const CamId: string; Ch: Integer): Boolean;
var
  p: TQuickPins;
  k: Integer;
begin
  Result := True;
  p := LoadPins;
  k := PinIndexChan(p, CamId, Ch);
  if k >= 0 then
    Delete(p, k, 1)
  else
  begin
    if Length(p) >= MAX_PINS then
      Exit(False);
    SetLength(p, Length(p) + 1);
    p[High(p)] := Default(TQuickPin);
    p[High(p)].CamId := CamId;
    p[High(p)].Ch := Ch;
  end;
  SavePins(p);
end;

function TogglePinView(const AName: string): Boolean;
var
  p: TQuickPins;
  k: Integer;
begin
  Result := True;
  p := LoadPins;
  k := PinIndexView(p, AName);
  if k >= 0 then
    Delete(p, k, 1)
  else
  begin
    if Length(p) >= MAX_PINS then
      Exit(False);
    SetLength(p, Length(p) + 1);
    p[High(p)] := Default(TQuickPin);
    p[High(p)].IsView := True;
    p[High(p)].ViewName := AName;
  end;
  SavePins(p);
end;

function SavedViewNames: TStrArr;
var
  d: TJSONData;
  a: TJSONArray;
  i: Integer;
  t: string;
begin
  Result := nil;
  t := ReadAll(IncludeTrailingPathDelimiter(DataDir) + 'views.json');
  if t = '' then
    Exit;
  try
    d := GetJSON(t);
  except
    Exit;
  end;
  try
    if d is TJSONObject then
    begin
      a := TJSONObject(d).Get('views', TJSONArray(nil));
      if a <> nil then
        for i := 0 to a.Count - 1 do
          if a[i] is TJSONObject then
          begin
            SetLength(Result, Length(Result) + 1);
            Result[High(Result)] := TJSONObject(a[i]).Get('name', '');
          end;
    end;
  finally
    d.Free;
  end;
end;

{ ───────── TQuickStrip ───────── }

constructor TQuickStrip.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  DoubleBuffered := True;
  FHot := -1;
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 500;
  FTimer.Enabled := False;
  FTimer.OnTimer := @TickH;
end;

destructor TQuickStrip.Destroy;
var
  i: Integer;
begin
  FTimer.Enabled := False;
  StopStreams;
  Reap(True);
  for i := 0 to High(FBmps) do
    FBmps[i].Free;
  inherited Destroy;
end;

function TQuickStrip.Count: Integer;
begin
  Result := Length(FPins);
end;

procedure TQuickStrip.Reload;
var
  all: TQuickPins;
  i, ci: Integer;
begin
  StopStreams;
  for i := 0 to High(FBmps) do
    FBmps[i].Free;
  FBmps := nil;
  FCams := LoadCamsPeek;   // chỉ hiển thị – không đổi dấu tệp mà tLive dùng để gộp khi lưu
  all := LoadPins;
  FPins := nil;
  for i := 0 to High(all) do
  begin
    if not all[i].IsView then
    begin
      ci := CamIndexOf(FCams, all[i].CamId);
      if (ci < 0) or PrivateHidden(ChanPrivate(FCams[ci], all[i].Ch)) then
        Continue;
    end
    else if all[i].ViewName = '' then
      Continue;
    SetLength(FPins, Length(FPins) + 1);
    FPins[High(FPins)] := all[i];
  end;
  SetLength(FBmps, Length(FPins));
  SetLength(FSeq, Length(FPins));
  for i := 0 to High(FBmps) do
  begin
    FBmps[i] := nil;
    FSeq[i] := -1;
  end;
  if FActive then
    StartStreams;
  Invalidate;
end;

procedure TQuickStrip.StopStreams;
var
  i: Integer;
begin
  for i := 0 to High(FStreams) do
    if FStreams[i] <> nil then
    begin
      FStreams[i].Stop;
      SetLength(FGrave, Length(FGrave) + 1);
      FGrave[High(FGrave)] := FStreams[i];
    end;
  FStreams := nil;
  if Length(FGrave) > 0 then
    FTimer.Enabled := True;   // TickH dọn FGrave kể cả khi trang chủ đã ẩn
end;

procedure TQuickStrip.Reap(Final: Boolean);
var
  i, n: Integer;
begin
  n := 0;
  for i := 0 to High(FGrave) do
    if Final or FGrave[i].Finished then
      FGrave[i].Free
    else
    begin
      FGrave[n] := FGrave[i];
      Inc(n);
    end;
  SetLength(FGrave, n);
end;

procedure TQuickStrip.StartStreams;
var
  i, ci: Integer;
  urls, labels: TStrArr;
begin
  StopStreams;
  SetLength(FStreams, Length(FPins));
  for i := 0 to High(FPins) do
  begin
    FStreams[i] := nil;
    if FPins[i].IsView then
      Continue;
    ci := CamIndexOf(FCams, FPins[i].CamId);
    if ci < 0 then
      Continue;
    urls := StreamUrlsCh(FCams[ci], FPins[i].Ch, False, labels);
    if Length(urls) > 0 then
      FStreams[i] := TCamStream.CreateMulti(urls, labels, 1, 320);
  end;
end;

procedure TQuickStrip.SetActive(V: Boolean);
begin
  if V = FActive then
    Exit;
  FActive := V;
  FTimer.Enabled := V;
  if V then
    StartStreams
  else
    StopStreams;
end;

procedure TQuickStrip.TickH(Sender: TObject);
var
  i, seq: Integer;
  f: TBytes;
  ms: TBytesStream;
  jp: TJPEGImage;
  dirty: Boolean;
begin
  Reap(False);
  if not FActive then
  begin
    if Length(FGrave) = 0 then
      FTimer.Enabled := False;
    Exit;
  end;
  dirty := False;
  for i := 0 to High(FStreams) do
    if (FStreams[i] <> nil) and (i <= High(FBmps)) then
    begin
      seq := FSeq[i];
      f := FStreams[i].Frame(seq);
      if (Length(f) = 0) or (seq = FSeq[i]) then
        Continue;
      FSeq[i] := seq;
      ms := TBytesStream.Create(f);
      jp := TJPEGImage.Create;
      try
        try
          jp.LoadFromStream(ms);
          if FBmps[i] = nil then
            FBmps[i] := TBitmap.Create;
          FBmps[i].Assign(jp);
          dirty := True;
        except
        end;
      finally
        jp.Free;
        ms.Free;
      end;
    end;
  if dirty then
    Invalidate;
end;

function TQuickStrip.TileRect(I: Integer): TRect;
var
  n, gap, w: Integer;
begin
  n := Max(1, Length(FPins));
  gap := S(12);
  w := Min(S(240), (ClientWidth - (n - 1) * gap) div n);
  Result := Rect(I * (w + gap), 0, I * (w + gap) + w, ClientHeight);
end;

function TQuickStrip.TileAt(X, Y: Integer): Integer;
var
  i: Integer;
begin
  for i := 0 to High(FPins) do
    if PtInRect(TileRect(i), Point(X, Y)) then
      Exit(i);
  Result := -1;
end;

procedure TQuickStrip.Paint;
var
  i, ci: Integer;
  r, d: TRect;
  t: string;
  bw, bh, dw, dh: Integer;
begin
  Canvas.Brush.Color := Color;
  Canvas.FillRect(ClientRect);
  for i := 0 to High(FPins) do
  begin
    r := TileRect(i);
    Canvas.Pen.Color := IfThen(i = FHot, ClrPrimary, ClrLine);
    Canvas.Brush.Color := HexToColor('#0B1220');
    Canvas.Rectangle(r);
    if FPins[i].IsView then
    begin
      t := FPins[i].ViewName;
      Canvas.Font.Name := UIFontHead;
      Canvas.Font.Style := [fsBold];
      Canvas.Font.Size := FS(10);
      Canvas.Font.Color := clWhite;
      Canvas.Brush.Style := bsClear;
      Canvas.TextOut(r.Left + S(12), r.Top + (r.Bottom - r.Top) div 2 - S(18), t);
      Canvas.Font.Style := [];
      Canvas.Font.Size := FS(8);
      Canvas.Font.Color := HexToColor('#94A3B8');
      Canvas.TextOut(r.Left + S(12), r.Top + (r.Bottom - r.Top) div 2 + S(4), _('Bố cục đã lưu'));
      Canvas.Brush.Style := bsSolid;
      Continue;
    end;
    if (i <= High(FBmps)) and (FBmps[i] <> nil) and (FBmps[i].Width > 0) then
    begin
      bw := FBmps[i].Width;
      bh := FBmps[i].Height;
      dw := r.Right - r.Left - 2;
      dh := dw * bh div Max(1, bw);
      if dh > r.Bottom - r.Top - 2 then
      begin
        dh := r.Bottom - r.Top - 2;
        dw := dh * bw div Max(1, bh);
      end;
      d := Rect(r.Left + (r.Right - r.Left - dw) div 2, r.Top + (r.Bottom - r.Top - dh) div 2, 0, 0);
      d.Right := d.Left + dw;
      d.Bottom := d.Top + dh;
      Canvas.StretchDraw(d, FBmps[i]);
    end;
    // tên kênh (dữ liệu cá nhân – nền xanh lá như lưới tLive)
    ci := CamIndexOf(FCams, FPins[i].CamId);
    if ci >= 0 then
    begin
      if IsNvr(FCams[ci]) then
        t := FCams[ci].Name + ' · ' + ChanName(FCams[ci], FPins[i].Ch)
      else
        t := FCams[ci].Name;
      Canvas.Font.Name := UIFontHead;
      Canvas.Font.Style := [fsBold];
      Canvas.Font.Size := FS(8);
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := ClrMy;
      d := Rect(r.Left + 1, r.Top + 1, Min(r.Right - 1, r.Left + Canvas.TextWidth(t) + S(14)), r.Top + Canvas.TextHeight('Ag') + S(6));
      Canvas.FillRect(d);
      Canvas.Font.Color := clWhite;
      Canvas.Brush.Style := bsClear;
      Canvas.TextRect(d, d.Left + S(6), d.Top + S(3), t);
      Canvas.Brush.Style := bsSolid;
    end;
  end;
end;

procedure TQuickStrip.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  h: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  h := TileAt(X, Y);
  if h <> FHot then
  begin
    FHot := h;
    if h >= 0 then
      Cursor := crHandPoint
    else
      Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TQuickStrip.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  i: Integer;
begin
  inherited MouseUp(Button, Shift, X, Y);
  i := TileAt(X, Y);
  if (i < 0) or (Button <> mbLeft) then
    Exit;
  if FPins[i].IsView then
  begin
    if Assigned(FOnPickView) then
      FOnPickView(FPins[i].ViewName);
  end
  else if Assigned(FOnPickChan) then
    FOnPickChan(FPins[i].CamId, FPins[i].Ch);
end;

end.
