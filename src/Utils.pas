unit Utils;


interface

uses
  SysUtils, Vcl.Grids;


function StrToBool(S: String): Boolean;
function SchwierigkeitBerechnen(Zellen: Integer; AnzahlBomben: Integer): Extended;
procedure SetColumnFullWidth(var Grid: TStringGrid; ACol: Integer);
function CountBoolArray(ArrayToSearch: array of Boolean; SearchVal: Boolean): Integer;

implementation


// Besser als https://docwiki.embarcadero.com/Libraries/Sydney/de/System.SysUtils.StrToBool
function StrToBool(S: String): Boolean;
var
    tempInt: Integer;
begin
    if not(TryStrToInt(S, tempInt)) then
        raise EConvertError.Create('Fehler bei Umwandlung in temporären Integer zur weiterverarbeitung zum Bool');

    if (StrToInt(S) = 0) then
        Result := false
    else if (StrToInt(S) = -1) then
        Result := true
    else
        raise EConvertError.Create('Fehler bei Umwandlung in Bool - Integer nicht -1, oder 0');
end;

function SchwierigkeitBerechnen(Zellen: Integer; AnzahlBomben: Integer): Extended;
begin
  Result := (AnzahlBomben / Zellen) * 100; // Prozent
end;

procedure SetColumnFullWidth(var Grid: TStringGrid; ACol: Integer);
var
  I, str_Width, col_Width: Integer;
const
  margins: Integer = 15;
begin
  { set the width of the defined column in a string grid to the width of the widest string }
   str_Width := 0;
   col_Width := 0;
   for i := 0 To Grid.RowCount - 1 do
   begin
     // get the pixel width of the complete string
     Col_Width := Grid.Canvas.TextWidth(Grid.Cells[Acol, i]);

     // if its greater, then put it in str_width
     if col_width > str_width then
      str_width := col_width;
   end;
   Grid.ColWidths[Acol] := str_width + margins;

end;


//function SearchArray<T:>(Array: array of T; SearchVal: T)
//begin
//
//end;

function CountBoolArray(ArrayToSearch: array of Boolean; SearchVal: Boolean): Integer;
var
  i: Integer;
begin

  Result := 0;

  for I := 0 to Length(ArrayToSearch)-1 do
    if ArrayToSearch[I] then
      Inc(Result);
end;

end.