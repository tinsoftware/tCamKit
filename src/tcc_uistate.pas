{ tCamKit – đổi ngôn ngữ / cỡ chữ áp dụng ngay (không mở lại app): chụp / khôi phục trạng thái giao diện khi dựng lại và
  kiểm soát "khối trường giao diện" (FUiFirst … FUiLast) của cửa sổ chính và từng chế độ. Mẫu: tNetKit tnk_uistate.

  TUiSnap – duyệt cây component theo chủ sở hữu (Owner), mỗi component một "đường dẫn" = chuỗi <lớp>#<thứ tự trong các anh
  em cùng lớp> từ gốc xuống, VD 'TPanel#3/TTccCombo#0'. Giao diện dựng bằng mã theo cùng trình tự nên bản mới có cùng đường
  dẫn; component tạo muộn (menu chuột phải dựng khi bấm) chỉ nối vào cuối danh sách anh em nên không làm lệch cái khác.
  Chỉ giữ thứ người dùng chọn / gõ – không đụng chữ đã dịch:
    - TTccCombo: mục đang chọn (cùng số mục), chữ gõ tay nếu là ô nhập được (csDropDown)
    - TTccSpin: giá trị · TEdit (không nằm trong TTccCombo / TTccSpin): chữ · TCheckBox (tcc_field): đánh dấu
  Gán lại bằng mã không bắn OnChange của TTccCombo / TTccSpin; TEdit / TCheckBox thì có – chế độ tự tính lại sau khi khôi phục.

  Khối trường giao diện: mọi trường trỏ tới component do bước dựng giao diện tạo khai báo liền nhau giữa hai trường Pointer
  (đầu / cuối khối), trong khối CHỈ kiểu lớp TComponent (hoặc mảng tĩnh của chúng). Sau khi huỷ giao diện cũ, UiBlockClear gán
  nil ô nào trỏ vào component vừa huỷ; UiBlockCheck (chạy thử – TCC_RELIVE_LOG) kiểm tra mọi ô là nil hoặc component còn sống. }
unit tcc_uistate;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, contnrs, Controls, StdCtrls, Menus, tcc_combo, tcc_field;

type
  TUiSnap = class
  private
    FKeys: TFPStringHashTable;   // đường dẫn → giá trị
    FCount, FRestored: Integer;
    procedure Walk(Root: TComponent; const Prefix: string; Restore: Boolean);
    procedure Put(const Path, V: string);
    function Get(const Path: string; out V: string): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Capture(Root: TComponent);
    { trả về số component đã khôi phục }
    function Restore(Root: TComponent): Integer;
    property Count: Integer read FCount;
  end;

{ thêm C, mọi component nó sở hữu (đệ quy), mục menu (cả mục tạo không Owner – chỉ nằm trong cây Items) và control con vào L;
  bỏ qua component có trong Keep (giữ lại khi dựng lại) và mọi thứ bên dưới nó. Keep = nil: không bỏ gì }
procedure UiCollect(C: TComponent; L, Keep: TFPList);
{ gán nil mọi ô trong khối (từ sau First tới trước Last) trỏ vào một phần tử của Freed }
procedure UiBlockClear(First, Last: Pointer; Freed: TFPList);
{ '' nếu mọi ô trong khối là nil hoặc có trong Live; không thì mô tả ô sai đầu tiên (Tag = tên lớp để dễ tìm) }
function UiBlockCheck(First, Last: Pointer; Live: TFPList; const Tag: string): string;

implementation

constructor TUiSnap.Create;
begin
  FKeys := TFPStringHashTable.Create;
end;

destructor TUiSnap.Destroy;
begin
  FKeys.Free;
  inherited Destroy;
end;

procedure TUiSnap.Put(const Path, V: string);
begin
  FKeys.Add(Path, #1 + V);   // #1: phân biệt chữ rỗng với "không có"
  Inc(FCount);
end;

function TUiSnap.Get(const Path: string; out V: string): Boolean;
begin
  V := FKeys.Items[Path];
  Result := V <> '';
  if Result then
    Delete(V, 1, 1);
end;

procedure TUiSnap.Walk(Root: TComponent; const Prefix: string; Restore: Boolean);
var
  i, k, n: Integer;
  c: TComponent;
  cnt: TStringList;
  path, v, cls: string;
  cb: TTccCombo;
  sp: TTccSpin;
  ed: tcc_field.TEdit;
  ck: tcc_field.TCheckBox;
  p: SizeInt;
begin
  cnt := TStringList.Create;
  try
    cnt.Sorted := True;
    for i := 0 to Root.ComponentCount - 1 do
    begin
      c := Root.Components[i];
      cls := c.ClassName;
      k := cnt.IndexOf(cls);
      if k < 0 then
        k := cnt.AddObject(cls, TObject(PtrInt(0)));
      n := PtrInt(cnt.Objects[k]);
      cnt.Objects[k] := TObject(PtrInt(n + 1));
      path := Prefix + '/' + cls + '#' + IntToStr(n);
      if c is TTccCombo then
      begin
        cb := TTccCombo(c);
        if Restore then
        begin
          if Get(path, v) then
          begin
            p := Pos('|', v);   // số mục|chỉ số|chữ
            if (p > 0) and (StrToIntDef(Copy(v, 1, p - 1), -1) = cb.Items.Count) then
            begin
              Delete(v, 1, p);
              p := Pos('|', v);
              if p > 0 then
              begin
                k := StrToIntDef(Copy(v, 1, p - 1), -2);
                Delete(v, 1, p);
                if (k >= -1) and (k < cb.Items.Count) and (cb.ItemIndex <> k) then
                  cb.ItemIndex := k;
                if (cb.Style = csDropDown) and (cb.Text <> v) then
                  cb.Text := v;
                Inc(FRestored);
              end;
            end;
          end;
        end
        else
          Put(path, IntToStr(cb.Items.Count) + '|' + IntToStr(cb.ItemIndex) + '|' + cb.Text);
      end
      else if c is TTccSpin then
      begin
        sp := TTccSpin(c);
        if Restore then
        begin
          if Get(path, v) and (StrToIntDef(v, sp.Value) <> sp.Value) then
          begin
            sp.Value := StrToIntDef(v, sp.Value);
            Inc(FRestored);
          end;
        end
        else
          Put(path, IntToStr(sp.Value));
      end
      else if (c is tcc_field.TEdit) and not (Root is TTccCombo) and not (Root is TTccSpin) then
      begin
        ed := tcc_field.TEdit(c);
        if Restore then
        begin
          if Get(path, v) and (ed.Text <> v) then
          begin
            ed.Text := v;
            Inc(FRestored);
          end;
        end
        else
          Put(path, ed.Text);
      end
      else if c is tcc_field.TCheckBox then
      begin
        ck := tcc_field.TCheckBox(c);
        if Restore then
        begin
          if Get(path, v) and ((v = '1') <> ck.Checked) then
          begin
            ck.Checked := v = '1';
            Inc(FRestored);
          end;
        end
        else
          Put(path, IntToStr(Ord(ck.Checked)));
      end;
      if c.ComponentCount > 0 then
        Walk(c, path, Restore);
    end;
  finally
    cnt.Free;
  end;
end;

procedure TUiSnap.Capture(Root: TComponent);
begin
  FKeys.Clear;
  FCount := 0;
  Walk(Root, '', False);
end;

function TUiSnap.Restore(Root: TComponent): Integer;
begin
  FRestored := 0;
  Walk(Root, '', True);
  Result := FRestored;
end;

procedure AddMenuItems(L: TFPList; M: TMenuItem);
var
  j: Integer;
begin
  for j := 0 to M.Count - 1 do
  begin
    if L.IndexOf(M.Items[j]) < 0 then
      L.Add(M.Items[j]);
    AddMenuItems(L, M.Items[j]);
  end;
end;

procedure UiCollect(C: TComponent; L, Keep: TFPList);
var
  j: Integer;
begin
  if (Keep <> nil) and (Keep.IndexOf(C) >= 0) then
    Exit;
  if L.IndexOf(C) < 0 then
    L.Add(C);
  for j := 0 to C.ComponentCount - 1 do
    UiCollect(C.Components[j], L, Keep);
  if C is TMenu then
    AddMenuItems(L, TMenu(C).Items);
  if C is TWinControl then
    for j := 0 to TWinControl(C).ControlCount - 1 do
      if L.IndexOf(TWinControl(C).Controls[j]) < 0 then
        UiCollect(TWinControl(C).Controls[j], L, Keep);
end;

procedure UiBlockClear(First, Last: Pointer; Freed: TFPList);
var
  p: PPointer;
begin
  p := PPointer(First);
  Inc(p);
  while PtrUInt(p) < PtrUInt(Last) do
  begin
    if (p^ <> nil) and (Freed.IndexOf(p^) >= 0) then
      p^ := nil;
    Inc(p);
  end;
end;

function UiBlockCheck(First, Last: Pointer; Live: TFPList; const Tag: string): string;
var
  p: PPointer;
  n: Integer;
begin
  Result := '';
  if PtrUInt(Last) <= PtrUInt(First) then
    Exit(Tag + ': FUiLast <= FUiFirst');  {noi18n}
  p := PPointer(First);
  Inc(p);
  n := 0;
  while PtrUInt(p) < PtrUInt(Last) do
  begin
    if (p^ <> nil) and (Live.IndexOf(p^) < 0) then
      Exit(Format('%s slot %d: %p not a live component', [Tag, n, p^]));  {noi18n}
    Inc(p);
    Inc(n);
  end;
end;

end.
