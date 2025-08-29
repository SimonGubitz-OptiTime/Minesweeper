unit Types;

interface

// um die Lesbarkeit im Code zu erhöhen
type TSpielErgebnis = (Verloren = 0, Gewonnen = 1, Abbrechen = 2);

type TIntArray = array of Integer;
type TBoolArray = array of Boolean;

type TMinesweeperZustand = record
  SekundenVergangen: Integer;
  Zeilen: Integer;
  Spalten: Integer;
  Bomben: TBoolArray;
  EntschaerfteBomben: TBoolArray;
  AngeklickteFelder: TIntArray;
end;

type TStatistik = record
  Gewonnen: Integer; // (Gewonnen = 1, Verloren = 0) sonst schreibt es nicht in die statistik.json
  SekundenVergangen: Integer;
  Zeilen: Integer;
  Spalten: Integer;
  Bomben: Integer;
  EntschaerfteBomben: Integer;
  Schwierigkeit: Extended; // wird als Zellen / Bomben dargestellt
end;


type TStatistikArray = array of TStatistik;

implementation

end.