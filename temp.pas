unit SpeicherUnit;

interface

//uses



type MinesweeperStatus = record
  SekundenVergangen: Integer;
  Zeilen: Integer;
  Spalten: Integer;
  Bomben: array of Boolean;
  EntschärfteBomben: array of Integer; // indicies
  AngeklickteFelder: array of Integer;
end;


function SaveToIni(Status: MinesweeperStatus): Boolean;
function SaveToIniReg(Status: MinesweeperStatus): Boolean;
function SaveToXML(Status: MinesweeperStatus): Boolean;
function SaveToJSON(Status: MinesweeperStatus): Boolean;

implementation

function SaveToIni(Status: MinesweeperStatus): Boolean;
begin
end;

function SaveToIniReg(Status: MinesweeperStatus): Boolean;
begin
end;

function SaveToXML(Status: MinesweeperStatus): Boolean;
begin
end;

function SaveToJSON(Status: MinesweeperStatus): Boolean;
begin
end;


end.
