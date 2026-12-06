unit uDpiAwareFrame;

(*
  TDpiAwareFrame - lop CHA dung chung cho MOI TFrame co UI build BANG
  CODE (BuildLayout voi pixel cung), dung song song voi TDpiAwareForm
  (uDpiAwareForm.pas) cho TForm - CUNG 1 pattern, khac o cho TFrame
  khong co CreateNew nen hook vao constructor Create thong thuong.

  AP DUNG CHO: du an BridgeAdmin (VCL EXE doc lap, Delphi 13.1) - cac
  Frame nhu TFrameMaint, TFrameClientStatus... co .dfm gan nhu RONG
  (chi Left/Top/Width/Height, KHONG co control nao) - toan bo UI that
  su build trong BuildLayout bang pixel cung.

  CACH DUNG - Frame con ke thua tu lop nay thay vi TFrame truc tiep:

  TFrameXyz = class(TDpiAwareFrame)
  private
  procedure BuildLayout;
  public
  constructor Create(AOwner: TComponent); override;
  end;

  constructor TFrameXyz.Create(AOwner: TComponent);
  begin
  inherited Create(AOwner); // FDPI da san sang ngay sau dong nay
  BuildLayout;
  end;

  Ben trong BuildLayout, dung S(...) va DatFontChuan(...) y het cach
  dung trong TDpiAwareForm - vi du:

  FPanelTop.Height := S(44);
  FLblHead.Left := S(12);
  FLblHead.Font.Height := -MulDiv(13, DPI, 72); // Font rieng khac
  // Font chung cua Frame

  ============================================================
  CHECKLIST BAT BUOC khi tao Frame moi (BuildLayout bang code) - rut
  ra tu cac loi THAT SU da gap va sua trong du an BridgeAdmin
  (2026-08-12 -> 2026-08-14), doc truoc khi viet Frame moi:
  ============================================================

  1. Ke thua TDpiAwareFrame (hoac TDpiScrollFrame - xem #5) thay vi
  TFrame truc tiep. Sua hint trong .dpr tu {TenFrame: TFrame} sang
  {TenFrame: TDpiAwareFrame} - neu khong, Form Designer cua IDE se
  bao loi "Property TabOrder does not exist" va neu lo bam Ignore
  All co the GHI HONG .dfm (them nham ClientHeight/Font.*/TextHeight
  - la property cua Form, khong ton tai tren TFrame).

  2. BOC S(...) quanh MOI con so pixel thiet ke (96 DPI) trong
  BuildLayout - Left/Top/Width/Height, ke ca cac bieu thuc dung
  hang so (VD: S(BTN_W + 12), khong phai S(BTN_W) + 12).

  3. Doi MOI cho gan truc tiep Font.Size := N tren control con (khong
  theo ParentFont cua Frame) sang Font.Height := -MulDiv(N, DPI, 72)
  - bao gom ca nhung cho nam trong ham Fill*/Reload chay LAI nhieu
  lan, khong chi trong BuildLayout goi 1 lan.

  4. Neu co ham dung layout TACH RIENG (khong phai method cua Frame,
  vi du MakeRow/MakeInfoRow nhan APanel lam tham so) - ham do
  KHONG the goi S()/DPI truc tiep. Them tham so ADPI: Integer, tu
  tinh scale bang MulDiv(x, ADPI, 96) trong than ham; noi goi
  truyen DPI (property ke thua) vao tham so nay.

  5. Frame co NHIEU noi dung xep doc (nhieu Panel Align:=alTop cong
  don) CO THE vuot qua vung hien thi that o Scale cao du da S()
  dung (vi du: 4 hang card cua Dashboard, 900+ px o 175% trong khi
  cua so chi co the cao ~900-1000px) - PHAI ke thua TDpiScrollFrame
  (xem duoi) thay vi TDpiAwareFrame de tu dong co thanh cuon, KHONG
  duoc gia dinh "may nguoi dung se co cua so du lon".

  6. MOI control co Caption rieng (TCheckBox, TRadioButton...) PHAI
  tu tinh Width VA Height theo dung noi dung text - KHONG duoc de
  mac dinh VCL (thuong qua hep/thap, cat chu khi font scale len o
  Scale cao). Dung AutoSizeButtonControl(...) ben duoi, KHONG dung
  property AutoSize (TCheckBox/TRadioButton KHONG publish lai
  AutoSize - bien protected o TControl, gan truc tiep se loi E2362
  luc compile).

  7. TUYET DOI KHONG mo Form Designer (double-click) cho cac Frame
  nay trong IDE - dung "View as Text" (chuot phai vao file .pas
  trong Project Manager) de sua code, tranh kich hoat co che doc
  .dfm qua Designer gay loi #1 o tren.

  Delphi 13.1 / Windows x64
*)

interface

uses
  Winapi.Windows,
  System.Types,
  System.Classes,
  System.SysUtils,
  System.UITypes,
  Vcl.Forms,
  Vcl.Controls,
  Vcl.StdCtrls,
  Vcl.Graphics;

type
  TDpiAwareFrame = class(TFrame)
  private
    FDPI: Integer; // DPI man hinh thuc te, lay 1 lan luc Create
  protected
    { Quy doi 1 gia tri pixel THIET KE o chuan 96 DPI (100%) sang pixel
      thuc te theo DPI man hinh hien tai - dung y het TDpiAwareForm.S. }
    function S(const AValue: Integer): Integer;

    { Dat Font cho Frame (cac control con ke thua qua ParentFont mac
      dinh, tru khi tu gan Font rieng - cho nhung cho AY, dung
      Font.Height := -MulDiv(N, DPI, 72) truc tiep tren control do). }
    procedure DatFontChuan(const ATenFont: string; ACoChuPoint: Integer);

    { HELPER DUNG CHUNG (2026-08-14) - do kich thuoc that cua 1 doan
      text theo dung 1 Font cu the, dung TBitmap TAM (Canvas cua no la
      public - khac TFrame/TPanel deu KHONG public Canvas, da xac nhan
      that qua loi bien dich E2362 luc dau tim cach khac). Dung de tu
      tinh Width/Height cho control co Caption thay vi doan so co dinh
      - xem CHECKLIST #6 o tren va AutoSizeButtonControl ben duoi. }
    function MeasureTextWidth(const AText: string; AFont: TFont): Integer;
    function MeasureTextHeight(const AText: string; AFont: TFont): Integer;

    { HELPER DUNG CHUNG (2026-08-14) - tu dong tinh Width/Height cho 1
      TCheckBox/TRadioButton khop dung Caption + Font THAT SU dang
      dung, khong con bi cat chu o Scale cao. Dung thay cho property
      AutoSize (KHONG dung duoc - xem CHECKLIST #6).
      AExtraWidth/AExtraHeight la don vi THIET KE (chua scale, se tu
      S() ben trong) - danh cho khoang trong glyph checkbox/radio +
      le, mac dinh 28/8 phu hop hau het truong hop, co the tuy chinh
      neu Caption dai bat thuong hoac Font to hon binh thuong.
      2 OVERLOAD RIENG (khong dung chung TButtonControl duoc) - vi
      TButtonControl la lop trung gian TRUU TUONG, KHONG tu publish
      lai Caption/Font (van protected o TControl) - chi cac lop CU THE
      nhu TCheckBox/TRadioButton moi publish - da xac nhan qua loi
      bien dich E2362 luc dau dung tham so TButtonControl chung. }
    procedure AutoSizeButtonControl(AControl: TCheckBox;
      AExtraWidth: Integer = 28; AExtraHeight: Integer = 8); overload;
    procedure AutoSizeButtonControl(AControl: TRadioButton;
      AExtraWidth: Integer = 28; AExtraHeight: Integer = 8); overload;

    property DPI: Integer read FDPI;
  public
    constructor Create(AOwner: TComponent); override;

    { FIX DPI SCALE (2026-08-12) - CHAN co che ScaleForPPI tu dong cua
      VCL (per-monitor V2). DA XAC NHAN THAT qua log: khi gan Parent
      cho 1 Frame da BuildLayout xong (da tu scale dung 1 lan bang
      S()), VCL TU DONG goi ScaleForPPI them 1 LAN NUA ngay luc reparent
      - cong don len tren scale thu cong, lam Frame phinh to hon ca
      Parent. Minh da tu scale dung 1 lan trong BuildLayout roi nen
      KHONG can va KHONG duoc de VCL scale tiep - override rong
      (KHONG goi inherited) de chan hoan toan. }
    procedure ScaleForPPI(NewPPI: Integer); override;
  end;

  { TDpiScrollFrame (2026-08-14) - ke thua TDpiAwareFrame, co san MOT
    TScrollBox (property ScrollBox) da gan Align:=alClient + lan chuot
    hoat dong dung (xem CHECKLIST #5). Dung cho Frame nao co nhieu noi
    dung xep doc co the vuot qua vung hien thi o Scale cao.

    CACH DUNG:

    TFrameXyz = class(TDpiScrollFrame)
    private
    procedure BuildLayout;
    end;

    procedure TFrameXyz.BuildLayout;
    begin
    // Header (neu can) - Parent := Self, Align := alTop nhu binh
    // thuong, GIU CO DINH phia tren, KHONG nam trong ScrollBox:
    FPanelTop := TPanel.Create(Self);
    FPanelTop.Parent := Self;
    FPanelTop.Align := alTop;
    ...

    // Noi dung co the dai/nhieu - Parent := ScrollBox (KHONG
    // phai Self) de tu dong co thanh cuon khi can:
    FPanelRow1 := TPanel.Create(Self);
    FPanelRow1.Parent := ScrollBox;
    FPanelRow1.Align := alTop;
    ...
    end;

    KHONG can tu tao TScrollBox, KHONG can tu override DoMouseWheel -
    ca 2 da co san va da test that (Dashboard, 2026-08-14). }
  TDpiScrollFrame = class(TDpiAwareFrame)
  private
    FScrollBox: TScrollBox;
  protected
    { Bat su kien lan chuot du dang o control con nao ben trong Frame
      (khong chi khi con tro nam truc tiep tren ScrollBox) - xem giai
      thich chi tiet trong CHECKLIST #5 va tai UnitFrameDash.pas
      CHANGELOG (2026-08-14). }
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer;
      MousePos: TPoint): Boolean; override;
  public
    constructor Create(AOwner: TComponent); override;
    property ScrollBox: TScrollBox read FScrollBox;
  end;

implementation

uses
  Winapi.Messages, Winapi.CommCtrl, Vcl.ComCtrls;

{ Cuon ListView hoac Memo nam DUOI con tro bang banh xe, neu control do con cho de cuon theo huong yeu cau.
  Tra True neu da cuon (nuot su kien); tra False neu khong phai ListView/Memo, hoac da cuon het co huong do - luc do
  su kien duoc chuyen tiep cho ScrollBox cua trang (cuon ca trang).
  Ly do can ham nay: TDpiScrollFrame.DoMouseWheel o duoi bat MOI su kien lan chuot noi len tu control con va cuon
  ScrollBox; neu ScrollBox khong cuon duoc (noi dung vua khung) thi ListView ben trong khong bao gio nhan duoc banh xe. }
function WheelScrollInner(AControl: TControl; AWheelDelta, ALine: Integer): Boolean;
var
  LInfo: TScrollInfo;
  LNotches, LRowHeight: Integer;
  LRect: TRect;
  LHandle: HWND;
begin
  Result := False;
  LNotches := AWheelDelta div WHEEL_DELTA;
  if LNotches = 0 then
    Exit;
  if AControl is TCustomListView then
    LHandle := TCustomListView(AControl).Handle
  else if AControl is TCustomMemo then
    LHandle := TCustomMemo(AControl).Handle
  else
    Exit;
  LInfo.cbSize := SizeOf(LInfo);
  LInfo.fMask := SIF_ALL;
  if not GetScrollInfo(LHandle, SB_VERT, LInfo) then
    Exit;
  // Khong co khoang cuon (noi dung vua khung)
  if (LInfo.nPage = 0) or (Integer(LInfo.nPage) > LInfo.nMax - LInfo.nMin) then
    Exit;
  if LNotches > 0 then
  begin
    // Cuon len: da o dau
    if LInfo.nPos <= LInfo.nMin then
      Exit;
  end
  else if LInfo.nPos + Integer(LInfo.nPage) > LInfo.nMax then
    // Cuon xuong: da o cuoi
    Exit;
  if AControl is TCustomListView then
  begin
    LRowHeight := ALine;
    if ListView_GetItemRect(LHandle, 0, LRect, LVIR_BOUNDS) and (LRect.Bottom > LRect.Top) then
      LRowHeight := LRect.Bottom - LRect.Top;
    ListView_Scroll(LHandle, 0, -LNotches * 3 * LRowHeight);
  end
  else
    SendMessage(LHandle, EM_LINESCROLL, 0, -LNotches * 3);
  Result := True;
end;

constructor TDpiAwareFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  { Lay DPI NGAY sau khi Frame duoc tao (va .dfm - neu co noi dung -
    da duoc load xong), TRUOC KHI class con kip goi BuildLayout (class
    con luon goi BuildLayout O DONG KE TIEP, sau dong inherited Create
    nay, trong constructor cua no). }
  FDPI := Screen.PixelsPerInch;
end;

procedure TDpiAwareFrame.ScaleForPPI(NewPPI: Integer);
begin
  // FIX DPI SCALE (2026-08-12) - CO Y KHONG lam gi, KHONG goi inherited.
  // Xem giai thich chi tiet o phan khai bao (interface).
end;

function TDpiAwareFrame.S(const AValue: Integer): Integer;
begin
  { Xem giai thich chi tiet o TDpiAwareForm.S (uDpiAwareForm.pas) -
    cung 1 luoi an toan, tranh control co rum ve 0px neu FDPI chua kip
    gan. }
  if FDPI <= 0 then
    Exit(AValue);
  Result := MulDiv(AValue, FDPI, 96);
end;

procedure TDpiAwareFrame.DatFontChuan(const ATenFont: string;
  ACoChuPoint: Integer);
begin
  Font.Name := ATenFont;
  Font.Height := -MulDiv(ACoChuPoint, FDPI, 72);
end;

function TDpiAwareFrame.MeasureTextWidth(const AText: string;
  AFont: TFont): Integer;
var
  Bmp: TBitmap;
begin
  Bmp := TBitmap.Create;
  try
    Bmp.Canvas.Font := AFont;
    Result := Bmp.Canvas.TextWidth(AText);
  finally
    Bmp.Free;
  end;
end;

function TDpiAwareFrame.MeasureTextHeight(const AText: string;
  AFont: TFont): Integer;
var
  Bmp: TBitmap;
begin
  Bmp := TBitmap.Create;
  try
    Bmp.Canvas.Font := AFont;
    Result := Bmp.Canvas.TextHeight(AText);
  finally
    Bmp.Free;
  end;
end;

procedure TDpiAwareFrame.AutoSizeButtonControl(AControl: TCheckBox;
  AExtraWidth: Integer; AExtraHeight: Integer);
begin
  { 2026-11-05: do ra thuc te chu van bi cat o mot so cho (do tren bitmap tam lech voi phong that luc ve), nen cong them
    bien an toan 12,5% do rong chu. }
  AControl.Width := MeasureTextWidth(AControl.Caption, AControl.Font) +
    MeasureTextWidth(AControl.Caption, AControl.Font) div 8 + S(AExtraWidth);
  AControl.Height := MeasureTextHeight(AControl.Caption, AControl.Font) +
    S(AExtraHeight);
end;

procedure TDpiAwareFrame.AutoSizeButtonControl(AControl: TRadioButton;
  AExtraWidth: Integer; AExtraHeight: Integer);
begin
  { 2026-11-05: do ra thuc te chu van bi cat o mot so cho (do tren bitmap tam lech voi phong that luc ve), nen cong them
    bien an toan 12,5% do rong chu. }
  AControl.Width := MeasureTextWidth(AControl.Caption, AControl.Font) +
    MeasureTextWidth(AControl.Caption, AControl.Font) div 8 + S(AExtraWidth);
  AControl.Height := MeasureTextHeight(AControl.Caption, AControl.Font) +
    S(AExtraHeight);
end;

{ TDpiScrollFrame }
constructor TDpiScrollFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner); // FDPI da san sang sau dong nay
  FScrollBox := TScrollBox.Create(Self);
  FScrollBox.Parent := Self;
  FScrollBox.Align := alClient;
  FScrollBox.BevelKind := bkNone;
  FScrollBox.BorderStyle := bsNone;
  FScrollBox.Color := clWhite;
  { LUU Y: FScrollBox tao O DAY (truoc khi BuildLayout cua class con
    chay) nhung VAN duoc dock DUNG phia duoi Header du Header duoc tao
    SAU (trong BuildLayout, voi Align:=alTop) - VCL tinh lai vi tri
    Align cho MOI control moi lan co thay doi, khong phu thuoc thu tu
    tao. Da xac nhan that qua UnitFrameDash.pas (2026-08-14). }
end;

function TDpiScrollFrame.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer;
  MousePos: TPoint): Boolean;
const
  LINES_PER_NOTCH = 3; // so dong cuon moi nac lan chuot (120 = 1 nac)
var
  Delta: Integer;
begin
  { FIX (2026-08-14) - TScrollBox chi tu nhan su kien lan chuot khi con
    tro nam TRUC TIEP tren no - nhung ScrollBox thuong bi phu kin boi
    cac control con (Panel/Label/Memo...) nen con tro luon nam tren
    control con, khong bao gio cham truc tiep ScrollBox -> lan chuot
    khong tac dung neu khong co fix nay (da xac nhan qua phan anh
    nguoi dung that, UnitFrameDash.pas). Override DoMouseWheel o cap
    Frame bat su kien du dang o control con nao, tu cuon ScrollBox
    thu cong. }
  { FIX (2026-11-04) - ListView/Memo con phai duoc cuon TRUOC: neu dung truoc, khung trang nuot su kien (tra True) du
    ScrollBox khong cuon duoc, nen danh sach ben trong khong cuon bang banh xe. }
  if WheelScrollInner(FindVCLWindow(MousePos), WheelDelta, S(24)) then
  begin
    Result := True;
    Exit;
  end;
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  if Result then
    Exit;
  if not Assigned(FScrollBox) then
    Exit;

  Delta := (WheelDelta div WHEEL_DELTA) * S(24) * LINES_PER_NOTCH;
  FScrollBox.VertScrollBar.Position :=
    FScrollBox.VertScrollBar.Position - Delta;
  Result := True;
end;

end.
