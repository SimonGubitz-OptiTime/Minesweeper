unit Statistik;

interface

uses
  Types,
  Speicher,
  Utils,
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes, System.Math, System.JSON,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Grids;

type
  TForm2 = class(TForm)
    StringGrid1: TStringGrid;
    procedure FormShow(Sender: TObject);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
  end;

var
  Form2: TForm2;

implementation

{$R *.dfm}


procedure TForm2.FormShow(Sender: TObject);
var
  StatistikLabels: array[0..7] of String;
  Statistiken: TStatistikArray;
  I: Integer;
  J: Integer;
  GewonnenString: String;
begin

  StatistikLabels[0] := '#';
  StatistikLabels[1] := 'Gewonnen';
  StatistikLabels[2] := 'Sekunden Vergangen';
  StatistikLabels[3] := 'Zeilen';
  StatistikLabels[4] := 'Spalten';
  StatistikLabels[5] := 'Bomben';
  StatistikLabels[6] := 'Entschärfte Bomben';
  StatistikLabels[7] := 'Schwierigkeit';

  for I := 0 to Length(StatistikLabels)-1 do
    StringGrid1.Cells[I, 0] := StatistikLabels[I];


  // Lade die Statistik
  Statistiken := Speicher.LoadStatistic();

  if (Length(Statistiken) = 0) then
    Exit;


  StringGrid1.RowCount := Max(Length(Statistiken), 4);

  // für jede Statistik
  for I := 0 to Length(Statistiken)-1 do
  begin
    // für jedes Typ-Feld ( # | SekundenVergangen | Zeilen | Spalten | Bomben | EntschärfteBomben | Schwierigkeit )

    GewonnenString := '✔';
    if (Statistiken[I].Gewonnen = 0) then
      GewonnenString := '✖';


    StringGrid1.Cells[0, I + 1] := IntToStr(I+1);
    StringGrid1.Cells[1, I + 1] := GewonnenString;
    StringGrid1.Cells[2, I + 1] := IntToStr(Statistiken[I].SekundenVergangen);
    StringGrid1.Cells[3, I + 1] := IntToStr(Statistiken[I].Zeilen);
    StringGrid1.Cells[4, I + 1] := IntToStr(Statistiken[I].Spalten);
    StringGrid1.Cells[5, I + 1] := IntToStr(Statistiken[I].Bomben);
    StringGrid1.Cells[6, I + 1] := IntToStr(Statistiken[I].EntschaerfteBomben);
    StringGrid1.Cells[7, I + 1] := FloatToStrF(Statistiken[I].Schwierigkeit, ffNumber, 2, 1)+'%';

    for J := 0 to Length(StatistikLabels)-1 do
      SetColumnFullWidth(StringGrid1, J);

  end;


end;

end.
