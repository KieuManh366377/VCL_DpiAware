unit uDpiAwareForm;

{
  TDpiAwareForm - lop CHA dung chung cho MOI Form tao runtime (CreateNew,
  khong .dfm) trong cac du an COM Add-in Excel - dong goi lai pattern DPI
  scaling da test that OK tren may Scale 175% qua 3 unit: uFormUngHo.pas,
  uRuleConfigForm.pas, uSuggestionPopup.pas (xem chi tiet ghi chu tai
  cac unit do va tai lieu DPI_Scaling_Form_RuntimeCreate.md).

  QUYET DINH THIET KE (2026-08-11) - vi sao KHONG dung .dfm cho cac Form
  nay: co che DPI ngam cua .dfm (TReader tu so sanh PixelsPerInch luu
  trong .dfm voi Screen.PixelsPerInch hien tai, tu goi scale) dung CHUNG
  GOC RE voi ScaleForPPI - da xac nhan that bai (double-scale Font) khi
  Form chay TRONG tien trinh host (Excel), khong phai EXE VCL thuan. Doi
  sang .dfm khong chac fix duoc gi, con co the vap lai dung bug do, cong
  them rui ro EResNotFound tung gap khi load resource .dfm tu DLL Add-in.

  CACH DUNG - Form con ke thua tu lop nay thay vi TForm truc tiep:

  TFormXyz = class(TDpiAwareForm)
  private
  procedure TaoGiaoDien;
  public
  constructor CreateForXyz(AOwner: TComponent); // ten rieng tuy Form,
  // KHONG can ghi de lai CreateNew - lop cha da lo xong phan lay DPI.
  end;

  Trong constructor rieng cua Form con, goi thu tu:

  constructor TFormXyz.CreateForXyz(AOwner: TComponent);
  begin
  inherited CreateNew(AOwner); // FDPI da san sang ngay sau dong nay
  // (TDpiAwareForm.CreateNew da tu lay Screen.PixelsPerInch).
  TaoGiaoDien;
  end;

  Ben trong TaoGiaoDien, dung S(...) va DatFontChuan(...) nhu cac unit
  da co - vi du:

  ClientWidth := S(440);
  lblAbc.SetBounds(S(LE), S(LE), S(200), S(17));
  DatFontChuan('Segoe UI', 10);

  HELPER BO SUNG (2026-08-14) - dong bo voi uDpiAwareFrame.pas: neu
  Form co TCheckBox/TRadioButton, dung AutoSizeButtonControl(...) de
  tu tinh Width/Height khop Caption + Font that su, thay vi doan so
  co dinh (de bi cat chu o Scale cao - da xac nhan bug nay thuc te o
  cap Frame, TFrameService, 2026-08-14). KHONG dung property AutoSize
  (TCheckBox/TRadioButton khong publish lai, loi E2362 luc compile).

  LUU Y - KHONG ap dung cho Form: override ScaleForPPI de chan VCL tu
  scale (co trong uDpiAwareFrame.pas, TDpiAwareFrame/TDpiScrollFrame).
  Bug "double-scale khi reparent" CHI xay ra voi Frame (tao Owner-only
  roi moi gan Parent sau) - Form la cua so cap cao nhat, khong bao gio
  bi "reparent", nen KHONG gap bug nay. Chan ScaleForPPI tren Form con
  co hai: mat kha nang VCL tu dieu chinh dung khi keo cua so sang man
  hinh khac co DPI khac (da man hinh) - day la hanh vi CO LOI, khong
  phai bug, nen KHONG chan.

  Delphi 13.1 / Windows x64
}

interface

uses
  Winapi.Windows, System.Classes,
  System.SysUtils, Vcl.Forms,
  Vcl.StdCtrls, Vcl.Graphics;

type
  TDpiAwareForm = class(TForm)
  private
    FDPI: Integer; // DPI man hinh thuc te, lay 1 lan luc CreateNew
  protected
    { Quy doi 1 gia tri pixel THIET KE o chuan 96 DPI (100%) sang pixel
      thuc te theo DPI man hinh hien tai. Dung cho MOI con so trong
      SetBounds/ClientWidth/ClientHeight/do rong cot/khoang cach cong
      dong - xem huong dan chi tiet tai cac unit da ap dung. }
    function S(const AValue: Integer): Integer;

    { Dat Font cho Form (cac control con ke thua qua ParentFont mac
      dinh) - tu tinh Font.Height truc tiep theo DPI thuc te, KHONG
      dung Font.Size (da xac nhan gay double-scale khi ket hop voi co
      che DPI ngam cua VCL - xem ghi chu dau unit). }
    procedure DatFontChuan(const ATenFont: string; ACoChuPoint: Integer);

    { HELPER DUNG CHUNG (2026-08-14) - do kich thuoc that cua 1 doan
      text theo dung 1 Font cu the. Khac ban tren TDpiAwareFrame
      (uDpiAwareFrame.pas): TForm co san Canvas PUBLIC (khong can
      TBitmap tam) - dung truc tiep Self.Canvas. Dung de tu tinh
      Width/Height cho control co Caption thay vi doan so co dinh -
      xem AutoSizeButtonControl ben duoi. }
    function MeasureTextWidth(const AText: string; AFont: TFont): Integer;
    function MeasureTextHeight(const AText: string; AFont: TFont): Integer;

    { HELPER DUNG CHUNG (2026-08-14) - tu dong tinh Width/Height cho 1
      TCheckBox/TRadioButton khop dung Caption + Font THAT SU dang
      dung, khong bi cat chu o Scale cao. KHONG dung property AutoSize
      - TCheckBox/TRadioButton KHONG publish lai (van protected o
      TControl, gan truc tiep loi E2362 luc compile - da xac nhan that
      khi lam tren TDpiAwareFrame). 2 OVERLOAD RIENG cho tung class cu
      the, vi lop trung gian TButtonControl KHONG tu publish lai
      Caption/Font. AExtraWidth/AExtraHeight la don vi THIET KE (chua
      scale, tu S() ben trong) - mac dinh 28/8 phu hop hau het truong
      hop. }
    procedure AutoSizeButtonControl(AControl: TCheckBox;
      AExtraWidth: Integer = 28; AExtraHeight: Integer = 8); overload;
    procedure AutoSizeButtonControl(AControl: TRadioButton;
      AExtraWidth: Integer = 28; AExtraHeight: Integer = 8); overload;

    { DPI thuc te da lay - chi doc, dung khi can tinh toan gi do ngoai
      pham vi S()/DatFontChuan() (hiem khi can toi). }
    property DPI: Integer read FDPI;
  public
    { FIX (2026-08-11) - PHAI dung "override", KHONG duoc dung
      "reintroduce". CreateNew cua TCustomForm la ham "virtual" - khi
      Form dung .dfm (goi Create binh thuong, khong phai CreateNew
      truc tiep nhu 3 Form Excel Add-in truoc do), CHINH VCL BEN TRONG
      TCustomForm.Create tu goi CreateNew(AOwner) qua co che virtual
      dispatch. Neu dung "reintroduce" (nhu ban dau, DA XAC NHAN LOI
      THUC TE: Form chay co rum lai chi con thanh tieu de, vi FDPI
      khong bao gio duoc gan, mac dinh = 0 khien moi S(x) = 0), ham cua
      minh KHONG tham gia bang virtual - lenh goi ngam trong VCL van
      chay ban goc cua TCustomForm, khong chay qua override cua minh. }
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
  end;

implementation

constructor TDpiAwareForm.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
  inherited CreateNew(AOwner, Dummy);
  { Lay DPI NGAY sau khi cua so duoc tao, TRUOC KHI form con kip build
    bat ky control nao (form con goi TaoGiaoDien sau loi goi inherited
    CreateNew nay) - dam bao FDPI luon san sang truoc moi lan goi S(). }
  FDPI := Screen.PixelsPerInch;
end;

function TDpiAwareForm.S(const AValue: Integer): Integer;
begin
  { LUOI AN TOAN: neu FDPI vi ly do nao do CHUA duoc gan (vi du: co
    doan code khac goi CreateNew ma khong di qua duong inherited chuan,
    hoac DCU cu chua build lai) - tra ve NGUYEN gia tri goc thay vi
    MulDiv(AValue, 0, 96) = 0. Tranh Form co rum ve 0x0 (da gap thuc te)
    - thay vao do Form se hien dung kich thuoc o 100% (chua scale dung
    DPI that, nhung VAN NHIN THAY duoc de con debug tiep), khong bien
    mat hoan toan. }
  if FDPI <= 0 then
    Exit(AValue);
  Result := MulDiv(AValue, FDPI, 96);
end;

procedure TDpiAwareForm.DatFontChuan(const ATenFont: string;
  ACoChuPoint: Integer);
begin
  Font.Name := ATenFont;
  Font.Height := -MulDiv(ACoChuPoint, FDPI, 72);
end;

function TDpiAwareForm.MeasureTextWidth(const AText: string;
  AFont: TFont): Integer;
var
  OldFont: TFont;
begin
  { TForm co san Canvas PUBLIC - khac TDpiAwareFrame phai dung TBitmap
    tam (TFrame/TPanel deu KHONG public Canvas). Luu lai Font cu cua
    Canvas truoc khi doi, tra lai sau do - tranh anh huong ban ve khac
    cua chinh Form neu co. }
  OldFont := TFont.Create;
  try
    OldFont.Assign(Canvas.Font);
    Canvas.Font := AFont;
    Result := Canvas.TextWidth(AText);
    Canvas.Font := OldFont;
  finally
    OldFont.Free;
  end;
end;

function TDpiAwareForm.MeasureTextHeight(const AText: string;
  AFont: TFont): Integer;
var
  OldFont: TFont;
begin
  OldFont := TFont.Create;
  try
    OldFont.Assign(Canvas.Font);
    Canvas.Font := AFont;
    Result := Canvas.TextHeight(AText);
    Canvas.Font := OldFont;
  finally
    OldFont.Free;
  end;
end;

procedure TDpiAwareForm.AutoSizeButtonControl(AControl: TCheckBox;
  AExtraWidth: Integer; AExtraHeight: Integer);
begin
  { 2026-11-05: do ra thuc te chu van bi cat o mot so cho (do tren bitmap tam lech voi phong that luc ve), nen cong them
    bien an toan 12,5% do rong chu. }
  AControl.Width := MeasureTextWidth(AControl.Caption, AControl.Font) +
    MeasureTextWidth(AControl.Caption, AControl.Font) div 8 + S(AExtraWidth);
  AControl.Height := MeasureTextHeight(AControl.Caption, AControl.Font) +
    S(AExtraHeight);
end;

procedure TDpiAwareForm.AutoSizeButtonControl(AControl: TRadioButton;
  AExtraWidth: Integer; AExtraHeight: Integer);
begin
  { 2026-11-05: do ra thuc te chu van bi cat o mot so cho (do tren bitmap tam lech voi phong that luc ve), nen cong them
    bien an toan 12,5% do rong chu. }
  AControl.Width := MeasureTextWidth(AControl.Caption, AControl.Font) +
    MeasureTextWidth(AControl.Caption, AControl.Font) div 8 + S(AExtraWidth);
  AControl.Height := MeasureTextHeight(AControl.Caption, AControl.Font) +
    S(AExtraHeight);
end;

end.
