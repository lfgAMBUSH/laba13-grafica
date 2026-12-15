unit Unit1;

{$mode objfpc}{$H+}

interface

uses
 Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
 ExtCtrls, Math;

type
 TVertex = record
  x,y:double;
 end;
 TVertices = array of TVertex;

 TForm1 = class(TForm)
  Button1: TButton;
  Button2: TButton;
  Button3: TButton;
  Button4: TButton;
  ColorDialog1: TColorDialog;
  Image1: TImage;
  Label1: TLabel;
  RadioGroup1: TRadioGroup;
  procedure FormCreate(Sender:TObject);
  procedure Image1MouseDown(Sender:TObject; Button:TMouseButton; Shift:TShiftState; X,Y:Integer);
  procedure Button1Click(Sender:TObject);
  procedure Button2Click(Sender:TObject);
  procedure Button3Click(Sender:TObject);
  procedure Button4Click(Sender:TObject);
 private
  p,w,r:TVertices;
  filled:boolean;
  fillcolor:TColor;
  procedure DrawPolygon(const a:TVertices; drawColor:TColor; dash:boolean);
  procedure FillPolygon(const a:TVertices; drawColor:TColor);
  procedure DrawScene;
 public
 end;

var Form1:TForm1;

implementation

{$R *.lfm}

procedure AddVertex(var a:TVertices; x,y:double);
var n:integer;
begin
 n:=Length(a);
 SetLength(a,n+1);
 a[n].x:=x;
 a[n].y:=y;
end;

function Side(a,b,c:TVertex):double;
begin
 Result:=(b.x-a.x)*(c.y-a.y)-(b.y-a.y)*(c.x-a.x);
end;

function Convex(const a:TVertices):boolean;
var i,n:integer; s,d:double;
begin
 Result:=false;
 n:=Length(a);
 if n<3 then exit;
 s:=0;
 for i:=0 to n-1 do
 begin
  d:=Side(a[i],a[(i+1) mod n],a[(i+2) mod n]);
  if Abs(d)>0.000001 then
  begin
   if s=0 then s:=d
   else if s*d<0 then exit;
  end;
 end;
 Result:=s<>0;
end;

function Intersect(a,b,p1,p2:TVertex):TVertex;
var d1,d2,t:double;
begin
 d1:=Side(a,b,p1);
 d2:=Side(a,b,p2);
 if Abs(d1-d2)<0.000001 then t:=0
 else t:=d1/(d1-d2);
 Result.x:=p1.x+t*(p2.x-p1.x);
 Result.y:=p1.y+t*(p2.y-p1.y);
end;

function ClipPolygon(const poly,window:TVertices):TVertices;
var input:TVertices;
 i,j,n:integer;
 s,e,inter:TVertex;
 orient:double;
 insS,insE:boolean;
begin
 Result:=Copy(poly,0,Length(poly));
 orient:=0;
 n:=Length(window);
 for i:=0 to n-1 do
  orient:=orient+window[i].x*window[(i+1) mod n].y-window[(i+1) mod n].x*window[i].y;
 if orient<0 then orient:=-1 else orient:=1;
 for i:=0 to n-1 do
 begin
  input:=Copy(Result,0,Length(Result));
  SetLength(Result,0);
  if Length(input)=0 then break;
  s:=input[High(input)];
  for j:=0 to High(input) do
  begin
   e:=input[j];
   insS:=Side(window[i],window[(i+1) mod n],s)*orient>=-0.000001;
   insE:=Side(window[i],window[(i+1) mod n],e)*orient>=-0.000001;
   if insS<>insE then
   begin
    inter:=Intersect(window[i],window[(i+1) mod n],s,e);
    AddVertex(Result,inter.x,inter.y);
   end;
   if insE then AddVertex(Result,e.x,e.y);
   s:=e;
  end;
 end;
end;

procedure TForm1.FormCreate(Sender:TObject);
begin
 filled:=false;
 fillcolor:=clYellow;
 DrawScene;
end;

procedure TForm1.DrawPolygon(const a:TVertices; drawColor:TColor; dash:boolean);
var i,n:integer;
 c:TCanvas;
begin
 n:=Length(a);
 if n=0 then exit;
 c:=Image1.Picture.Bitmap.Canvas;
 c.Pen.Color:=drawColor;
 c.Pen.Width:=1;
 if dash then c.Pen.Style:=psDash else c.Pen.Style:=psSolid;
 for i:=1 to n-1 do
  c.Line(Round(a[i-1].x),Round(a[i-1].y),Round(a[i].x),Round(a[i].y));
 if n>=3 then c.Line(Round(a[n-1].x),Round(a[n-1].y),Round(a[0].x),Round(a[0].y));
 c.Pen.Style:=psSolid;
 c.Brush.Color:=drawColor;
 for i:=0 to n-1 do
  c.Ellipse(Round(a[i].x)-3,Round(a[i].y)-3,Round(a[i].x)+4,Round(a[i].y)+4);
end;

procedure TForm1.FillPolygon(const a:TVertices; drawColor:TColor);
var i,j,k,y,n,count,lo,hi:integer;
 x0,x1,yy,tmp,ymin,ymax:double;
 xx:array of double;
 c:TCanvas;
begin
 n:=Length(a);
 if n<3 then exit;
 SetLength(xx,n);
 ymin:=a[0].y; ymax:=a[0].y;
 for i:=1 to n-1 do
 begin
  if a[i].y<ymin then ymin:=a[i].y;
  if a[i].y>ymax then ymax:=a[i].y;
 end;
 c:=Image1.Picture.Bitmap.Canvas;
 c.Pen.Style:=psSolid;
 c.Pen.Color:=drawColor;
 c.Pen.Width:=1;
 for y:=Max(0,Floor(ymin)) to Min(Image1.Height-1,Ceil(ymax)) do
 begin
  yy:=y+0.5;
  count:=0;
  for i:=0 to n-1 do
  begin
   j:=(i+1) mod n;
   if ((a[i].y<=yy) and (a[j].y>yy)) or ((a[j].y<=yy) and (a[i].y>yy)) then
   begin
    xx[count]:=a[i].x+(yy-a[i].y)*(a[j].x-a[i].x)/(a[j].y-a[i].y);
    Inc(count);
   end;
  end;
  for i:=0 to count-2 do
   for j:=i+1 to count-1 do
    if xx[i]>xx[j] then begin tmp:=xx[i];xx[i]:=xx[j];xx[j]:=tmp;end;
  for k:=0 to count div 2-1 do
  begin
   lo:=Max(0,Ceil(xx[2*k]-0.5));
   hi:=Min(Image1.Width-1,Floor(xx[2*k+1]-0.5));
   if lo<=hi then c.Line(lo,y,hi,y);
  end;
 end;
end;

procedure TForm1.DrawScene;
var b:TBitmap;
begin
 b:=Image1.Picture.Bitmap;
 b.PixelFormat:=pf24bit;
 b.SetSize(Image1.Width,Image1.Height);
 b.Canvas.Brush.Color:=clWhite;
 b.Canvas.FillRect(Rect(0,0,b.Width,b.Height));
 if filled then FillPolygon(r,fillcolor);
 DrawPolygon(p,clGray,false);
 DrawPolygon(w,clRed,true);
 DrawPolygon(r,clBlue,false);
 Image1.Invalidate;
end;

procedure TForm1.Image1MouseDown(Sender:TObject; Button:TMouseButton; Shift:TShiftState; X,Y:Integer);
begin
 if Button<>mbLeft then exit;
 if RadioGroup1.ItemIndex=0 then AddVertex(p,X,Y)
 else AddVertex(w,X,Y);
 SetLength(r,0);
 filled:=false;
 DrawScene;
end;

procedure TForm1.Button1Click(Sender:TObject);
begin
 if (Length(p)<3) or (Length(w)<3) then
 begin
  ShowMessage('Нужно задать не меньше трёх вершин у каждого многоугольника.');
  exit;
 end;
 if not Convex(w) then
 begin
  ShowMessage('Окно отсечения должно быть выпуклым.');
  exit;
 end;
 r:=ClipPolygon(p,w);
 filled:=false;
 DrawScene;
 if Length(r)<3 then ShowMessage('Многоугольники не пересекаются.');
end;

procedure TForm1.Button2Click(Sender:TObject);
begin
 if Length(r)<3 then
 begin
  ShowMessage('Сначала нажмите "Отсечь".');
  exit;
 end;
 filled:=true;
 DrawScene;
end;

procedure TForm1.Button3Click(Sender:TObject);
begin
 SetLength(p,0);
 SetLength(w,0);
 SetLength(r,0);
 filled:=false;
 DrawScene;
end;

procedure TForm1.Button4Click(Sender:TObject);
begin
 ColorDialog1.Color:=fillcolor;
 if ColorDialog1.Execute then
 begin
  fillcolor:=ColorDialog1.Color;
  if filled then DrawScene;
 end;
end;

end.
