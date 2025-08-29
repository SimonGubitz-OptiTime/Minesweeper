unit Speicher;

interface

uses
  Types,
  Utils,
  System.Classes, System.SysUtils, System.IniFiles, System.Win.Registry, System.JSON.Serializers,
  Xml.XMLIntf, Xml.XMLDoc,
  Vcl.Dialogs, Vcl.Forms;



const Section: String = 'TMinesweeperZustand';

// Helper-Funktionen - Vielleicht in "Utils" verlegen
function MarshalBoolArrayIntoString(ArrayToMarshal: TBoolArray; var UnmarshaledString: String): Boolean;
function UnmarshalBoolArrayIntoString(StringToUnmarshal: String; var UnmarshaledArray: TBoolArray): Boolean;
function MarshalIntArrayIntoString(ArrayToMarshal: TIntArray; var UnmarshaledString: String): Boolean;
function UnmarshalIntArrayIntoString(StringToUnmarshal: String; var UnmarshaledArray: TIntArray): Boolean;

function SaveStateToIni(Status: TMinesweeperZustand): Boolean;
function SaveStateToIniReg(Status: TMinesweeperZustand): Boolean;
function SaveStateToJSON(Status: TMinesweeperZustand): Boolean;

procedure ClearStateFromIni();
procedure ClearStateFromIniReg();
procedure ClearStateFromJSON();

function LoadStateFromIni(var Status: TMinesweeperZustand): Boolean;
function LoadStateFromIniReg(var Status: TMinesweeperZustand): Boolean;
function LoadStateFromJSON(var Status: TMinesweeperZustand): Boolean;

procedure SaveStatistic(Status: TMinesweeperZustand; SpielErgebnis: TSpielErgebnis);
function LoadStatistic(): TStatistikArray;


implementation

function MarshalBoolArrayIntoString(ArrayToMarshal: TBoolArray; var UnmarshaledString: String): Boolean;
var
  delimiter, CurrentString, ResultString: String;
  I: Integer;
begin

  ResultString := '';

  for I := 0 to Length(ArrayToMarshal) -1 do
  begin

    CurrentString := BoolToStr(ArrayToMarshal[i]);
    delimiter := ',';
    if i = Length(ArrayToMarshal) -1 then
      delimiter := '';

    ResultString := ResultString + CurrentString + delimiter;

  end;

  UnmarshaledString := ResultString;
  Result := true;

end;

function UnmarshalBoolArrayIntoString(StringToUnmarshal: String; var UnmarshaledArray: TBoolArray): Boolean;
var
  ArrayIndexCounter, I: Integer;
  tempDigits: String;
begin

  // if (Length(StringToUnmarshal) = 0) then
  //   Exit(false);

  tempDigits := '';
  ArrayIndexCounter := 0;

  SetLength(UnmarshaledArray, 0);

  for I := 1 to Length(StringToUnmarshal) do
  begin
    
    if (((StringToUnmarshal[I] >= '0') and (StringToUnmarshal[I] <= '9')) or (StringToUnmarshal[I] = '-')) then
      tempDigits := tempDigits + StringToUnmarshal[I];

    if ((StringToUnmarshal[I] = ',') or (I = Length(StringToUnmarshal))) then
    begin
      Inc(ArrayIndexCounter);

      // Add the finalized digits to the Array
      SetLength(UnmarshaledArray, Length(UnmarshaledArray)+1);
      UnmarshaledArray[High(UnmarshaledArray)] := Utils.StrToBool(tempDigits);

      tempDigits := '';
      
    end;
  end;

  Result := true;

end;

function MarshalIntArrayIntoString(ArrayToMarshal: TIntArray; var UnmarshaledString: String): Boolean;
var
  delimiter, CurrentString, ResultString: String;
  I: Integer;
begin

  ResultString := '';

  for I := 0 to Length(ArrayToMarshal) -1 do
  begin

    CurrentString := IntToStr(ArrayToMarshal[i]);
    delimiter := ',';
    if i = Length(ArrayToMarshal) -1 then
      delimiter := '';

    ResultString := ResultString + CurrentString + delimiter;

  end;

  UnmarshaledString := ResultString;
  Result := true;

end;

function UnmarshalIntArrayIntoString(StringToUnmarshal: String; var UnmarshaledArray: TIntArray): Boolean;
var
  ArrayIndexCounter, I: Integer;
  tempDigits: String;
begin

  tempDigits := '';
  ArrayIndexCounter := 0;

  SetLength(UnmarshaledArray, 0);

  for I := 1 to Length(StringToUnmarshal) do
  begin
    
    if ((StringToUnmarshal[I] >= '0') and (StringToUnmarshal[I] <= '9')) then
    tempDigits := tempDigits + StringToUnmarshal[I];

    if ((StringToUnmarshal[I] = ',') or (I = Length(StringToUnmarshal))) then
    begin
      Inc(ArrayIndexCounter);

      // Add the finalized digits to the Array
      SetLength(UnmarshaledArray, Length(UnmarshaledArray)+1);
      UnmarshaledArray[High(UnmarshaledArray)] := StrToInt(tempDigits);

      tempDigits := '';

    end;
  end;

  Result := true;

end;



function SaveStateToIni(Status: TMinesweeperZustand): Boolean;
var
  iniFile: TMemIniFile;
  BombenRes, EntschaerfteBombenRes, AngeklickteFelderRes: String;
begin

  iniFile := TMemIniFile.Create(ChangeFileExt(Application.ExeName, '.ini'));

  try

    MarshalBoolArrayIntoString(Status.Bomben, BombenRes);
    MarshalBoolArrayIntoString(Status.EntschaerfteBomben, EntschaerfteBombenRes);
    MarshalIntArrayIntoString(Status.AngeklickteFelder, AngeklickteFelderRes);

    iniFile.WriteInteger (Section, 'SekundenVergangen', Status.SekundenVergangen);
    iniFile.WriteInteger (Section, 'Zeilen', Status.Zeilen);
    iniFile.WriteInteger (Section, 'Spalten', Status.Spalten);
    iniFile.WriteString  (Section, 'Bomben', BombenRes);
    iniFile.WriteString  (Section, 'EntschaerfteBomben', EntschaerfteBombenRes);
    iniFile.WriteString  (Section, 'AngeklickteFelder', AngeklickteFelderRes);

    iniFile.UpdateFile;

  // except
  // on E: Exception do
    // Result := false;
  finally
    iniFile.Free;
    Result := true;
  end;


end;


function SaveStateToIniReg(Status: TMinesweeperZustand): Boolean;
var
  iniFile: TRegistryIniFile;
  BombenRes, EntschaerfteBombenRes, AngeklickteFelderRes: String;
begin

  iniFile := TRegistryIniFile.Create(ChangeFileExt(Application.ExeName, '.ini'));

  try

    MarshalBoolArrayIntoString(Status.Bomben, BombenRes);
    MarshalBoolArrayIntoString(Status.EntschaerfteBomben, EntschaerfteBombenRes);
    MarshalIntArrayIntoString(Status.AngeklickteFelder, AngeklickteFelderRes);

    iniFile.WriteInteger (Section, 'SekundenVergangen', Status.SekundenVergangen);
    iniFile.WriteInteger (Section, 'Zeilen', Status.Zeilen);
    iniFile.WriteInteger (Section, 'Spalten', Status.Spalten);
    iniFile.WriteString  (Section, 'Bomben', BombenRes);
    iniFile.WriteString  (Section, 'EntschaerfteBomben', EntschaerfteBombenRes);
    iniFile.WriteString  (Section, 'AngeklickteFelder', AngeklickteFelderRes);

    iniFile.UpdateFile;

  // except
  // on E: Exception do
    // Result := false;
  finally
    iniFile.Free;
    Result := true;
  end;


end;


function SaveStateToJSON(Status: TMinesweeperZustand): Boolean;
var
  Serializer: TJSONSerializer;
  FileName: String;
  JSONString: String;
  FileStream: TFileStream;
  StreamWriter: TStreamWriter;
begin

  FileName := ChangeFileExt(Application.ExeName, '.json');

  try

    Serializer := TJSONSerializer.Create;
    JSONString := Serializer.Serialize<TMinesweeperZustand>(Status);

    FileStream := TFileStream.Create(FileName, fmCreate);
    StreamWriter := TStreamWriter.Create(FileStream);

    StreamWriter.Write(JSONString);

  finally
    StreamWriter.Free;
    FileStream.Free;
    Serializer.Free;
  end;

  Result := true;  

end;


procedure ClearStateFromIni();
var iniFile: TMemIniFile;
begin

  iniFile := TMemIniFile.Create(ChangeFileExt(Application.ExeName, '.ini'));

  try
    iniFile.Clear;
  finally
    iniFile.UpdateFile;
    iniFile.Free;
  end;

end;

procedure ClearStateFromIniReg();
begin
end;

procedure ClearStateFromJSON();
var 
  FileName: String;
  JSONFile: TextFile;
begin

  FileName := ChangeFileExt(Application.ExeName, '.json');

  AssignFile(JSONFile, FileName);
  Rewrite(JSONFile); 
  CloseFile(JSONFile);
end;


function LoadStateFromIni(var Status: TMinesweeperZustand): Boolean;
var
  iniFile: TMemIniFile;
  Bomben, EntschaerfteBomben: TBoolArray;
  AngeklickteFelder: TIntArray;
  tempResRet: Boolean;
begin

  iniFile := TMemIniFile.Create(ChangeFileExt(Application.ExeName, '.ini'));

  try
    
    Status.SekundenVergangen  := iniFile.ReadInteger(Section, 'SekundenVergangen', Status.SekundenVergangen);
    Status.Zeilen             := iniFile.ReadInteger(Section, 'Zeilen', Status.Zeilen);
    Status.Spalten            := iniFile.ReadInteger(Section, 'Spalten', Status.Spalten);
    if ((Status.SekundenVergangen = 0) or (Status.Zeilen = 0) or (Status.Spalten = 0)) then
      Exit(false);

    tempResRet := UnmarshalBoolArrayIntoString(iniFile.ReadString(Section, 'Bomben', '0'), Status.Bomben);
    if not(tempResRet) or (Length(Status.Bomben) = 0) then
      Exit(false);
      
    tempResRet := UnmarshalBoolArrayIntoString(iniFile.ReadString(Section, 'EntschaerfteBomben', '0'), Status.EntschaerfteBomben);
    if not(tempResRet) then
      Exit(false);

    tempResRet := UnmarshalIntArrayIntoString(iniFile.ReadString(Section, 'AngeklickteFelder', '0'), Status.AngeklickteFelder);
    if not(tempResRet) then
      Exit(false);

  finally
    iniFile.Free;
  end;

  Result := true;

end;


function LoadStateFromIniReg(var Status: TMinesweeperZustand): Boolean;
var
  iniRegFile: TRegistryIniFile;
  Bomben, EntschaerfteBomben: TBoolArray;
  AngeklickteFelder: TIntArray;
  tempResRet: Boolean;
begin

  iniRegFile := TRegistryIniFile.Create(ChangeFileExt(Application.ExeName, '.ini'));

  try
    
    Status.SekundenVergangen  := iniRegFile.ReadInteger(Section, 'SekundenVergangen', Status.SekundenVergangen);
    Status.Zeilen             := iniRegFile.ReadInteger(Section, 'Zeilen', Status.Zeilen);
    Status.Spalten            := iniRegFile.ReadInteger(Section, 'Spalten', Status.Spalten);
    if ((Status.SekundenVergangen = 0) or (Status.Zeilen = 0) or (Status.Spalten = 0)) then
      Exit(false);

    tempResRet := UnmarshalBoolArrayIntoString(iniRegFile.ReadString(Section, 'Bomben', '0'), Status.Bomben);
    if not(tempResRet) or (Length(Status.Bomben) = 0) then
      Exit(false);
      
    tempResRet := UnmarshalBoolArrayIntoString(iniRegFile.ReadString(Section, 'EntschaerfteBomben', '0'), Status.EntschaerfteBomben);
    if not(tempResRet) then
      Exit(false);

    tempResRet := UnmarshalIntArrayIntoString(iniRegFile.ReadString(Section, 'AngeklickteFelder', '0'), Status.AngeklickteFelder);
    if not(tempResRet) then
      Exit(false);

  finally
    iniRegFile.Free;
  end;

  Result := true;
end;


function LoadStateFromJSON(var Status: TMinesweeperZustand): Boolean;
var
  FileName: String;
  Serializer: TJSONSerializer;
  FileStream: TFileStream;
  StreamReader: TStreamReader;
  JSONString: String;
  tempStatus: TMinesweeperZustand;
  doesFileExist: Boolean;
begin

  FileStream := nil;
  StreamReader := nil;
  Serializer := nil;


  FileName := ChangeFileExt(Application.ExeName, '.json');

  if not(FileExists(FileName)) then
    Exit(false);
    

  try

    FileStream := TFileStream.Create(FileName, fmOpenRead);
    StreamReader := TStreamReader.Create(FileStream);

    JSONString := StreamReader.ReadToEnd();
    if ((JSONString = '') or (JSONString = '[]')) then
    begin
      Result := false;
      Exit; // Nicht bei leerem Feld/Datei crashen
    end;

    Serializer := TJSONSerializer.Create;
    tempStatus := Serializer.Deserialize<TMinesweeperZustand>(JSONString);

    if ((tempStatus.SekundenVergangen           = 0)
      or (tempStatus.Zeilen                     = 0)
      or (tempStatus.Spalten                    = 0)
      or (Length(tempStatus.Bomben)             = 0)
      or (Length(tempStatus.EntschaerfteBomben)  = 0)
      or (Length(tempStatus.AngeklickteFelder)  = 0)
    ) then
      Exit(false);

    // wenn es sicher ist, übertragen
    Status := tempStatus;


  finally
    Serializer.Free;
    StreamReader.Free;
    FileStream.Free;
  end;

  Result := true;

end;

procedure ClearStatistic();
var 
  FileName: String;
  JSONFile: TextFile;
begin

  FileName := ChangeFileExt(Application.ExeName, '') + '-statistik.json';

  AssignFile(JSONFile, FileName);
  Rewrite(JSONFile); 
  CloseFile(JSONFile);
end;

procedure SaveStatistic(Status: TMinesweeperZustand; SpielErgebnis: TSpielErgebnis);
var
  FileName: String;
  Serializer: TJSONSerializer;
  FileStream: TFileStream;
  StreamReader: TStreamReader;
  StreamWriter: TStreamWriter;
  tempStatistik: TStatistik;
  Statistik: TStatistikArray;
  JSONString: String;
  I, AnzahlBomben, AnzahlEntschaerfteBomben: Integer;
  hatBereitsElemente: Boolean;
  fileHandle: THandle;
  fileMode: Word;
begin

  FileStream := nil;
  StreamReader := nil;
  StreamWriter := nil;
  Serializer := nil;

  hatBereitsElemente := true;
  AnzahlBomben := 0;
  AnzahlEntschaerfteBomben := 0;


  FileName := ChangeFileExt(Application.ExeName, '') + '-statistik.json';

  // if (FileExists(FileName)) then
  // begin
  try // Lesen

    if (FileExists(FileName)) then
    begin
      FileStream := TFileStream.Create(FileName, fmOpenRead);
      StreamReader := TStreamReader.Create(FileStream);

      JSONString := StreamReader.ReadToEnd();

      if ((JSONString = '') or (JSONString = '[]')) then
        hatBereitsElemente := false; // Nicht weiter, weil sonst ein fälschliches Statistiken Objekt erstellt wird

    end 
    else if not(FileExists(FileName)) then
    begin
      FileStream := TFileStream.Create(FileName, fmCreate);
      hatBereitsElemente := false;
    end;

  finally
    Serializer.Free;
    StreamReader.Free;
    FileStream.Free;
  end;


  SetLength(Statistik, Length(Statistik) + 1);


  AnzahlBomben := Utils.CountBoolArray(Status.Bomben, true);
  AnzahlEntschaerfteBomben := Utils.CountBoolArray(Status.EntschaerfteBomben, true);

  tempStatistik.Gewonnen := 1; // Gewonnen
  if (SpielErgebnis = TSpielErgebnis.Verloren) then
    tempStatistik.Gewonnen := 0; // Verloren

  tempStatistik.SekundenVergangen := Status.SekundenVergangen;
  tempStatistik.Zeilen := Status.Zeilen;
  tempStatistik.Spalten := Status.Spalten;
  tempStatistik.Bomben := AnzahlBomben;
  tempStatistik.EntschaerfteBomben := AnzahlEntschaerfteBomben;
  tempStatistik.Schwierigkeit := SchwierigkeitBerechnen(Status.Zeilen * Status.Spalten, AnzahlBomben);
  
  // Datei leeren, da sonst das neue einfach drangehängt würde
  ClearStatistic;

  try // Schreiben
    FileStream := TFileStream.Create(FileName, fmOpenWrite);
    Serializer := TJSONSerializer.Create;
    StreamWriter := TStreamWriter.Create(FileStream);

    // Wenn es Elemente gibt, dann kann man Deserializieren sonst gäbe es einen Fehler
    if (hatBereitsElemente) then
      Statistik := Serializer.Deserialize<TStatistikArray>(JSONString);

    SetLength(Statistik, Length(Statistik) + 1);
    Statistik[High(Statistik)] := tempStatistik; // Das hiesige Ergebnis hinten dran hängen

    // Und das neue wieder rein schreiben
    JSONString := Serializer.Serialize<TStatistikArray>(Statistik);
    StreamWriter.Write(JSONString);
    
  finally
    FileStream.Free;
    Serializer.Free;
    StreamWriter.Free;
  end;


  // end;
  
  if not(hatBereitsElemente) then
  begin

    fileHandle := FileCreate(FileName);
    FileClose(fileHandle);

    try
      FileStream := TFileStream.Create(FileName, fmOpenReadWrite);
      StreamWriter := TStreamWriter.Create(FileStream);



     AnzahlBomben := Utils.CountBoolArray(Status.Bomben, true);
     AnzahlEntschaerfteBomben := Utils.CountBoolArray(Status.EntschaerfteBomben, true);

      tempStatistik.Gewonnen := 1; // Gewonnen
      if (SpielErgebnis = TSpielErgebnis.Verloren) then
        tempStatistik.Gewonnen := 0; // Verloren

      tempStatistik.SekundenVergangen := Status.SekundenVergangen;
      tempStatistik.Zeilen := Status.Zeilen;
      tempStatistik.Spalten := Status.Spalten;
      tempStatistik.Bomben := AnzahlBomben;
      tempStatistik.EntschaerfteBomben := AnzahlEntschaerfteBomben;
      tempStatistik.Schwierigkeit := SchwierigkeitBerechnen(Status.Zeilen * Status.Spalten, AnzahlBomben);

      SetLength(Statistik, 1);
      Statistik[0] := tempStatistik;


      StreamWriter := TStreamWriter.Create(FileStream);

      Serializer := TJSONSerializer.Create;
      JSONString := Serializer.Serialize<TStatistikArray>(Statistik);
      StreamWriter.Write(JSONString);

    finally
      Serializer.Free;
      StreamWriter.Free;
      FileStream.Free;
    end;
  end;

end;

function LoadStatistic(): TStatistikArray;
var
  FileName: String;
  Serializer: TJSONSerializer;
  FileStream: TFileStream;
  StreamReader: TStreamReader;
  Statistik: TStatistikArray;
  JSONString: String;
begin


  FileName := ChangeFileExt(Application.ExeName, '') + '-statistik.json';

  if (FileExists(FileName)) then
    try
      FileStream := TFileStream.Create(FileName, fmOpenRead);
      StreamReader := TStreamReader.Create(FileStream);

      JSONString := StreamReader.ReadToEnd();

      if ((JSONString = '') or (JSONString = '[]')) then
        Exit(Statistik); // Nicht bei leerem Feld/Datei crashen

      Serializer := TJSONSerializer.Create;
      Statistik := Serializer.Deserialize<TStatistikArray>(JSONString);

      Result := Statistik;
    finally
      Serializer.Free;
      StreamReader.Free;
      FileStream.Free;
    end
  else
  begin
    SetLength(Statistik, 0);
    Result := Statistik;
  end;
end;

end.
