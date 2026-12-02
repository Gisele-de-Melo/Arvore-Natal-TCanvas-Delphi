//------------------------------------------------------------------------------------------------------------
//********* Sobre ************
//Autor: Gisele de Melo
//Esse código foi desenvolvido com o intuito de aprendizado para o blog codedelphi.com, portanto não me
//responsabilizo pelo uso do mesmo.
//
//********* About ************
//Author: Gisele de Melo
//This code was developed for learning purposes for the codedelphi.com blog, therefore I am not responsible for
//its use.
//------------------------------------------------------------------------------------------------------------
unit Unit1;

interface
uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.Math,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.ExtCtrls;
const
  SnowCount = 70;
type
  TSnowFlake = record
    X: Integer;
    Y: Integer;
    Speed: Integer;
    Size: Integer;
  end;
  TForm1 = class(TForm)
    PaintBox1: TPaintBox;
    Timer1: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure PaintBox1Paint(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
  private
    FFlakes: array[0..SnowCount - 1] of TSnowFlake;
    procedure InitializeSnow;
    procedure DrawTree(ACanvas: TCanvas;
      AWidth, AHeight: Integer);
    procedure DrawStar(ACanvas: TCanvas;
      CenterX, CenterY, Radius: Integer);
    procedure DrawLights(ACanvas: TCanvas;
      CenterX, TopY, TreeHeight: Integer);
    procedure DrawSnow(ACanvas: TCanvas);
    procedure DrawScene(ACanvas: TCanvas;
      AWidth, AHeight: Integer);
  public
  end;
var
  Form1: TForm1;

implementation
{$R *.dfm}

procedure TForm1.FormCreate(Sender: TObject);
begin
  Randomize;
  Caption := 'Árvore de Natal Animada';
  Position := poScreenCenter;
  ClientWidth := 600;
  ClientHeight := 650;
  Timer1.Interval := 70;
  Timer1.Enabled := True;
  InitializeSnow;
end;

procedure TForm1.InitializeSnow;
var
  I: Integer;
begin
  for I := Low(FFlakes) to High(FFlakes) do
  begin
    FFlakes[I].X := Random(PaintBox1.Width);
    FFlakes[I].Y := Random(PaintBox1.Height);
    FFlakes[I].Speed := Random(4) + 1;
    FFlakes[I].Size := Random(3) + 2;
  end;
end;

procedure TForm1.DrawStar(ACanvas: TCanvas;
  CenterX, CenterY, Radius: Integer);
var
  Points: array[0..9] of TPoint;
  I: Integer;
  Angle: Double;
  CurrentRadius: Integer;
begin
  for I := 0 to 9 do
  begin
    Angle := -Pi / 2 + I * Pi / 5;
    if I mod 2 = 0 then
      CurrentRadius := Radius
    else
      CurrentRadius := Radius div 2;
    Points[I].X := CenterX +
      Round(Cos(Angle) * CurrentRadius);
    Points[I].Y := CenterY +
      Round(Sin(Angle) * CurrentRadius);
  end;
  ACanvas.Pen.Color := RGB(255, 215, 0);
  ACanvas.Brush.Color := RGB(255, 215, 0);
  ACanvas.Polygon(Points);
end;

procedure TForm1.DrawLights(ACanvas: TCanvas;
  CenterX, TopY, TreeHeight: Integer);
var
  Row, Col: Integer;
  X, Y: Integer;
  HalfWidth: Integer;
  LayerIndex: Integer;
  LightColor: TColor;
  Colors: array[0..5] of TColor;
begin
  Colors[0] := RGB(255, 50, 50);
  Colors[1] := RGB(255, 220, 30);
  Colors[2] := RGB(50, 180, 255);
  Colors[3] := RGB(255, 100, 200);
  Colors[4] := RGB(255, 255, 255);
  Colors[5] := RGB(255, 50, 50);
  for Row := 0 to 5 do
  begin
    if Row = 0 then
    begin
      // Mantém a primeira fileira na posição original
      Y := TopY + 70;
      HalfWidth := 45;
    end
    else
    begin
      // Identifica a camada correspondente
      LayerIndex := Row - 1;
      // Posiciona as luzes na base do triângulo
      Y := TopY + 150 + (LayerIndex * 65) + 8;
      // Distribui as luzes acompanhando
      // a largura de cada camada
      HalfWidth := 90 + (LayerIndex * 30);
    end;
    // Quantidade de lâmpadas por fileira
    for Col := 0 to Row + 2 do
    begin
      X := CenterX - HalfWidth +
        (Col * HalfWidth * 2) div (Row + 2);
      LightColor := Colors[Random(Length(Colors))];
      ACanvas.Pen.Color := LightColor;
      ACanvas.Brush.Color := LightColor;
      ACanvas.Ellipse(
        X - 5,
        Y - 5,
        X + 5,
        Y + 5
      );
    end;
  end;
end;

procedure TForm1.DrawTree(ACanvas: TCanvas;
  AWidth, AHeight: Integer);
var
  CenterX: Integer;
  TopY: Integer;
  Points: array[0..2] of TPoint;
  I: Integer;
  HalfWidth: Integer;
  LayerHeight: Integer;
begin
  CenterX := AWidth div 2;
  TopY := 100;
  LayerHeight := 65;
  // Tronco da árvore
  ACanvas.Brush.Color := RGB(110, 65, 30);
  ACanvas.Pen.Color := RGB(110, 65, 30);
  ACanvas.Rectangle(
    CenterX - 30,
    AHeight - 145,
    CenterX + 30,
    AHeight - 55
  );
  // Desenha as cinco camadas da árvore
  for I := 0 to 4 do
  begin
    HalfWidth := 100 + (I * 30);
    Points[0] := Point(
      CenterX,
      TopY + (I * LayerHeight)
    );
    Points[1] := Point(
      CenterX - HalfWidth,
      TopY + 150 + (I * LayerHeight)
    );
    Points[2] := Point(
      CenterX + HalfWidth,
      TopY + 150 + (I * LayerHeight)
    );
    ACanvas.Brush.Color := RGB(15, 105 + I * 8, 45);
    ACanvas.Pen.Color := RGB(10, 65, 30);
    ACanvas.Polygon(Points);
  end;
  // Desenha os enfeites luminosos
  DrawLights(ACanvas, CenterX, TopY, 400);
  // Estrela no topo
  DrawStar(ACanvas, CenterX, TopY - 5, 28);
end;

procedure TForm1.DrawSnow(ACanvas: TCanvas);
var
  I: Integer;
begin
  ACanvas.Pen.Color := clWhite;
  ACanvas.Brush.Color := clWhite;
  for I := Low(FFlakes) to High(FFlakes) do
  begin
    ACanvas.Ellipse(
      FFlakes[I].X,
      FFlakes[I].Y,
      FFlakes[I].X + FFlakes[I].Size,
      FFlakes[I].Y + FFlakes[I].Size
    );
  end;
end;

procedure TForm1.DrawScene(ACanvas: TCanvas;
  AWidth, AHeight: Integer);
var
  MessageText: string;
begin
  // Fundo da aplicação
  ACanvas.Brush.Color := RGB(10, 20, 45);
  ACanvas.FillRect(Rect(0, 0, AWidth, AHeight));
  // Desenha a árvore
  DrawTree(ACanvas, AWidth, AHeight);
  // Desenha a neve
  DrawSnow(ACanvas);
  // Mensagem de Natal
  MessageText := 'Feliz Natal!';
  ACanvas.Font.Name := 'Segoe UI';
  ACanvas.Font.Size := 22;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := RGB(255, 220, 100);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(
    (AWidth - ACanvas.TextWidth(MessageText)) div 2,
    AHeight - 35,
    MessageText
  );
  ACanvas.Brush.Style := bsSolid;
end;

procedure TForm1.PaintBox1Paint(Sender: TObject);
begin
  DrawScene(
    PaintBox1.Canvas,
    PaintBox1.Width,
    PaintBox1.Height
  );
end;

procedure TForm1.Timer1Timer(Sender: TObject);
var
  I: Integer;
begin
  for I := Low(FFlakes) to High(FFlakes) do
  begin
    // Atualiza a posição vertical da neve
    Inc(FFlakes[I].Y, FFlakes[I].Speed);
    // Quando o floco sair da tela,
    // ele retorna ao topo em uma nova posição.
    if FFlakes[I].Y > PaintBox1.Height then
    begin
      FFlakes[I].Y := 0;
      FFlakes[I].X := Random(PaintBox1.Width);
      FFlakes[I].Speed := Random(4) + 1;
    end;
  end;
  // Solicita que a área seja redesenhada
  PaintBox1.Invalidate;
end;

end.
