{$define JSON} // oder INI oder INI_REG

unit MinesweeperUnit;


interface

uses
  Statistik,
  Types,
  Speicher,
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes, System.Math, System.ImageList, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.Menus,
  Vcl.ComCtrls, Vcl.Grids, Vcl.ImgList, Xml.xmldom,
  Xml.XMLIntf, Xml.XMLDoc;


type
  TForm1 = class(TForm)
    MinesweeperPanel: TPanel;
    SekundenVergangenTimer: TTimer;
    BombsAmountLabel: TLabel;
    SekundenVergangenLabel: TLabel;
    MinesweeperGrid: TGridPanel;
    FlagBombImageList: TImageList;
    NumbersImageList: TImageList;
    Statistiken: TButton;
    SymbolImageList: TImageList;
    BlackImageList: TImageList;
    BombenEingabeLabel: TLabel;
    SpielStartButton: TButton;
    BombenEingabeFeld: TEdit;
    ZeilenEingabeFeld: TEdit;
    ZeilenEingabeLabel: TLabel;
    SpaltenEingabeFeld: TEdit;
    SpaltenEingabeLabel: TLabel;
    FehlerLabel: TLabel;
    AbbrechenButton: TButton;
    procedure AbbrechenButtonClick(Sender: TObject);
    procedure FeldAufdecken(index, BombenUmrum: Integer);
    procedure NullfelderAufdecken(index: Integer; columns: Integer);
    procedure SpaltenEingabeFeldChange(Sender: TObject);
    procedure OnGridButtonClick(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure SpielBeenden(SpielErgebnis: TSpielErgebnis);
    procedure CreateGrid(const Zeilen, Spalten: Integer);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    function InputValidationOnlyNums(Text: String; MaxAmount: Integer = -1; MaxAmountFehlerBeschreibung: String = ''): Boolean;
    procedure ZeilenEingabeFeldChange(Sender: TObject);
    procedure ShowBombs();
    procedure SekundenVergangenTimerTimer(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure SpielStartButtonClick(Sender: TObject);
    procedure StatistikenClick(Sender: TObject);
  private
    Form2: TForm2;
  public
    { Public-Deklarationen }
  end;

var
  Form1: TForm1;
  GridButtonArray: array of TButton;
  FelderÜbrig: Integer;
  AufgedeckteNullfelder: array of Boolean; // um nicht ewig die gleiche Funktion aufzurufen

  SpielStatus: TMinesweeperZustand;
  // SekundenVergangen: Integer;
  // Zeilen: Integer;
  // Spalten: Integer;
  // Bomben: array of Boolean;
  // EntschaerfteBomben: array of Boolean;
  // AngeklickteFelder: array of Integer;

implementation

{$R *.dfm}

procedure BombenArrayMixen();
var
  copyI, I, arrayLength: Integer;
  temp: Boolean;
begin
  arrayLength := Length(SpielStatus.Bomben);
  for I := arrayLength - 1 downto 0 do
  begin
    copyI := Random(I + 1);
    temp := SpielStatus.Bomben[i];
    SpielStatus.Bomben[I] := SpielStatus.Bomben[copyI];
    SpielStatus.Bomben[copyI] := temp;
  end;
end;

function CountBombsAround(index: Integer; columns: Integer): Integer;
var
    NeighborArray: array[0..5] of Integer;
    UmliegendeBomben, currentIteration, i: Integer;
    SearchIndex, IndexRow, SearchRow: Integer;
    RowCondition: Boolean;
begin
    UmliegendeBomben := 0;

    NeighborArray[0] := -columns - 1;
    NeighborArray[1] := -columns;
    NeighborArray[2] := -columns + 1;
    NeighborArray[3] := columns - 1;
    NeighborArray[4] := columns;
    NeighborArray[5] := columns + 1;


    for i := 0 to Length(NeighborArray) - 1 do
    begin


      currentIteration := NeighborArray[i];

      SearchIndex := index + CurrentIteration;
      IndexRow := Floor(index / columns);
      SearchRow := Floor((SearchIndex) / columns);
      if (index > (SearchIndex)) then
        RowCondition := SearchRow = IndexRow - 1
      else if (index < (SearchIndex)) then
        RowCondition := SearchRow = IndexRow + 1;

      // if it isn't < 0
      if (SearchIndex >= 0) and (SearchIndex <= Length(SpielStatus.Bomben)-1) then
      begin
        if (SpielStatus.Bomben[SearchIndex]) and RowCondition then
        begin
          Inc(UmliegendeBomben)
        end;
      end;



    end;


    // Check the immediate neighbors left and right


    if (Length(SpielStatus.Bomben) = 0) then
      ShowMessage('Bomben = 0, warum?');

    // the one to the left exists and it is on the same row
    IndexRow := Floor(index / columns);
    SearchRow := Floor((index-1) / columns);
    if (index - 1 > 0) and (IndexRow = SearchRow) then
      if (SpielStatus.Bomben[index - 1]) then // error, warum auch immer
        Inc(UmliegendeBomben);

    IndexRow := Floor(index / columns);
    SearchRow := Floor((index+1) / columns);
    if (index + 1 < Length(SpielStatus.Bomben)-1) and (IndexRow = SearchRow) then
      if (SpielStatus.Bomben[index + 1]) then
        Inc(UmliegendeBomben);


    Result := UmliegendeBomben;

end;

procedure TForm1.AbbrechenButtonClick(Sender: TObject);
begin
  SpielStatus.SekundenVergangen := 0;
  SpielBeenden(TSpielErgebnis.Abbrechen);
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  Res: Boolean;
  I, Zellen, AnzahlBomben: Integer;
  tempStatus: TMinesweeperZustand;
begin

  AnzahlBomben := 0;

  {$IFDEF JSON}
    Res := LoadStateFromJSON(tempStatus);
  {$ELSEIF Defined(INI)}
    Res := LoadStateFromIni(tempStatus);
  {$ELSEIF Defined(INI_REG)}
    Res := LoadStateFromIniReg(tempStatus);
  {$ENDIF}

  if Res then
  begin

    if MessageDlg('Speicher-Datei gefunden. Möchten sie mit dem gespeicherten Zustand fortfahren?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      SpielStatus := tempStatus;
      CreateGrid(SpielStatus.Zeilen, SpielStatus.Spalten);

      Zellen := SpielStatus.Zeilen * SpielStatus.Spalten;
      SetLength(AufgedeckteNullfelder, Zellen);
      // FelderÜbrig := Zellen - Length(SpielStatus.AngeklickteFelder);

      BombsAmountLabel.Caption := IntToStr(FelderÜbrig);


      SekundenVergangenTimer.Enabled := true;


      // EndGameLabel.Visible := false;
      BombenEingabeLabel.Enabled := false;
      BombenEingabeFeld.Enabled := false;
      ZeilenEingabeLabel.Enabled := false;
      ZeilenEingabeFeld.Enabled := false;
      SpaltenEingabeLabel.Enabled := false;
      SpaltenEingabeFeld.Enabled := false;


      // Bomben nur mit Debugger anzeigen
      {$IFDEF DEBUG}
        // ShowBombs;
      {$ENDIF}

      for I := 0 to Length(SpielStatus.Bomben)-1 do
        if (SpielStatus.Bomben[i]) then
          Inc(AnzahlBomben);

      FelderÜbrig := SpielStatus.Zeilen * SpielStatus.Spalten - AnzahlBomben - Length(SpielStatus.AngeklickteFelder);
      BombsAmountLabel.Caption := IntToStr(FelderÜbrig);
      

      // Für alle bereits angeklickten Felder -> aufdecken
      for I := 0 to Length(SpielStatus.AngeklickteFelder) - 1 do
        FeldAufdecken(SpielStatus.AngeklickteFelder[I], CountBombsAround(SpielStatus.AngeklickteFelder[I], SpielStatus.Spalten));

    end
    else
    begin
      {$IFDEF JSON}
        ClearStateFromJSON();
      {$ELSEIF Defined(INI)}
        ClearStateFromIni();
      {$ELSEIF Defined(INI_REG)}
        ClearStateFromIniReg();
      {$ENDIF}
    end;

  end;


end;

// Diese funktion nimmt an, dass dieses Feld tatsächlich existiert und checkt nicht nochmal
procedure TForm1.FeldAufdecken(index, BombenUmrum: Integer);
var
  I: Integer;
  WurdeSchonAngeklickt: Boolean;
begin

  
  with GridButtonArray[index] do
  begin
    Caption := '';
    Images := NumbersImageList;
    ImageIndex := BombenUmrum;
    ImageAlignment := iaCenter;
  end;

  if (FelderÜbrig <= 0) then
  begin
    SpielBeenden(TSpielErgebnis.Gewonnen);
    Exit;
  end;


  WurdeSchonAngeklickt := false;

  // Logik, dass nur einmal pro Feld etwas geschieht
  if (Length(SpielStatus.AngeklickteFelder) > 0) then

    // Potentielles Performanace-Upgrade 1. Sortieren 2. Binär Suche
    for I := 0 to Length(SpielStatus.AngeklickteFelder)-1 do
      if SpielStatus.AngeklickteFelder[i] = index then
      begin
        WurdeSchonAngeklickt := true;
        break;
      end;

  if not(WurdeSchonAngeklickt) and not(SpielStatus.EntschaerfteBomben[index]) then
  begin
    Dec(FelderÜbrig);
    BombsAmountLabel.Caption := IntToStr(FelderÜbrig);
    SetLength(SpielStatus.AngeklickteFelder, Length(SpielStatus.AngeklickteFelder) + 1);
    SpielStatus.AngeklickteFelder[High(SpielStatus.AngeklickteFelder)] := index;

    if (FelderÜbrig <= 0) then
    begin
      SpielBeenden(TSpielErgebnis.Gewonnen);
      Exit;
    end;
  end;
end;
 
procedure TForm1.NullfelderAufdecken(index: Integer; columns: Integer);
var 
	NeighborArray: array[0..5] of Integer;
	CurrentIteration, i, SearchIndex, IndexRow, SearchRow, BombenUmrum: Integer;
  RowCondition: Boolean;
begin


  if (Length(AufgedeckteNullfelder) < index) or ((Length(AufgedeckteNullfelder) > index) and (AufgedeckteNullfelder[index])) then
    Exit;

  AufgedeckteNullfelder[index] := true;

  if not(SpielStatus.Bomben[index]) then
    FeldAufdecken(index, 0);


	NeighborArray[0] := -columns - 1;
	NeighborArray[1] := -columns;
	NeighborArray[2] := -columns + 1;
	NeighborArray[3] := columns - 1;
	NeighborArray[4] := columns;
	NeighborArray[5] := columns + 1;
 
    // do this for all of the Operation
	for i := 0 to Length(NeighborArray) - 1 do
	begin

		CurrentIteration := NeighborArray[i];

    SearchIndex := index + CurrentIteration;
		IndexRow := Floor(index / columns);
		SearchRow := Floor((SearchIndex) / columns);


		if (index > (SearchIndex)) then
      RowCondition := SearchRow = IndexRow - 1
		else if (index < (SearchIndex)) then
      RowCondition := SearchRow = IndexRow+ 1 ;

    // if it isn't < 0
    if ((SearchIndex) >= 0) and ((SearchIndex) <= Length(SpielStatus.Bomben)-1) then
      if RowCondition then
      begin

        BombenUmrum := CountBombsAround(SearchIndex, columns);

        if (BombenUmrum = 0) then
          NullfelderAufdecken(SearchIndex, columns)
        else
          FeldAufdecken(SearchIndex, BombenUmrum);
      end;


	end;
 
	// Check the immediate neighbors left and right
	// the one to the left exists and it is on the same row
	IndexRow := Floor(index / columns);
	SearchRow := Floor((index-1) / columns);
  SearchIndex := index - 1;
	if (SearchIndex > 0) and (IndexRow = SearchRow) then
  begin
    BombenUmrum := CountBombsAround(SearchIndex, columns);
		if (BombenUmrum = 0) then
      NullfelderAufdecken(SearchIndex, columns)
    else
      FeldAufdecken(SearchIndex, BombenUmrum);
  end;
    
	IndexRow := Floor(index / columns);
	SearchRow := Floor((index+1) / columns);
  SearchIndex := index + 1;
	if (SearchIndex < Length(SpielStatus.Bomben)-1) and (IndexRow = SearchRow) then
  begin
    BombenUmrum := CountBombsAround(SearchIndex, columns);
		if (BombenUmrum = 0) then
      NullfelderAufdecken(SearchIndex, columns)
    else
      FeldAufdecken(SearchIndex, BombenUmrum);
  end;
end;


procedure TForm1.SpielBeenden(SpielErgebnis: TSpielErgebnis);
var
  i: Integer;
begin

  // SpielStatus speichern
  if (SpielErgebnis <> TSpielErgebnis.Abbrechen) then
  begin
    SaveStatistic(SpielStatus, SpielErgebnis);
  end;

  for i := 0 to Length(GridButtonArray) - 1 do
  begin
    GridButtonArray[i].OnMouseDown := nil;

    // GridButtonArray[i].Enabled := false;
  end;


  // SpielStatus resetten
  SpielStatus := Default(TMinesweeperZustand);

  MinesweeperPanel.Caption := 'Game Over';
  MinesweeperPanel.Font.Color := clRed;
  if (SpielErgebnis = TSpielErgebnis.Gewonnen) then
  begin
    MinesweeperPanel.Caption := 'Won';
    MinesweeperPanel.Font.Color := clGreen;
  end;


  SekundenVergangenTimer.Enabled := false;
  AbbrechenButton.Enabled := false;

  // EndGameLabel.Visible := true;
  BombenEingabeLabel.Enabled := true;
  BombenEingabeFeld.Enabled := true;
  ZeilenEingabeLabel.Enabled := true;
  ZeilenEingabeFeld.Enabled := true;
  SpaltenEingabeLabel.Enabled := true;
  SpaltenEingabeFeld.Enabled := true;


  // MinesweeperGrid.Visible := false;

  // Get the state and write it into the statistics
  
end;

procedure TForm1.CreateGrid(const Zeilen, Spalten: Integer);
var
  button: TButton;
  i: Integer;
begin

  MinesweeperGrid.Visible := true;

	MinesweeperGrid.RowCollection.BeginUpdate;
	MinesweeperGrid.ColumnCollection.BeginUpdate;

  for i := 0 to MinesweeperGrid.ControlCount -1 do
    MinesweeperGrid.Controls[0].Free;

  MinesweeperGrid.RowCollection.Clear;
  MinesweeperGrid.ColumnCollection.Clear;

  // Add Zeilen
  for i := 0 to Zeilen - 1 do
  begin
    with MinesweeperGrid.RowCollection.Add do
    begin
      SizeStyle := ssAbsolute;
      Value := 36;
    end;
  end;

  // Add Spalten
  for i := 0 to Spalten - 1 do
  begin
  with MinesweeperGrid.ColumnCollection.Add do
    begin
      SizeStyle := ssAbsolute;
      Value := 36;
    end;
  end;


  // Buttons in jede Zelle
  for i := 0 to Spalten * Zeilen - 1 do
  begin
    button := TButton.Create(self);
    with button do
    begin
      Name := 'Btn' + IntToStr(i);
      Visible := true;
      Parent := MinesweeperGrid;
      Align := alClient;
      AlignWithMargins := true;
      Caption := '';
      Font.Size := 15;
      Padding.Top := 0;
      Padding.Bottom := 0;
      Padding.Left := 0;
      Padding.Right := 0;
      Margins.Top := 0;
      Margins.Bottom := 0;
      Margins.Left := 0;
      Margins.Right := 0;

      Images := BlackImageList;
      ImageIndex := 0;
      ImageAlignment := iaCenter;


      OnMouseDown := OnGridButtonClick;
    end;

    // add to global GridButtonArray
    SetLength(GridButtonArray, Length(GridButtonArray) + 1);
    GridButtonArray[Length(GridButtonArray) - 1] := button;


  end;



	MinesweeperGrid.RowCollection.EndUpdate;
	MinesweeperGrid.ColumnCollection.EndUpdate;
end;

procedure TForm1.OnGridButtonClick(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ButtonIndex, BombenUmrum: Integer;
begin

  if not (Sender is TButton) then
    raise Exception.Create('Fehlermeldung - Sender is  not a Button');


  // Weil der Name jedes Button Btn{idx} ist
  ButtonIndex := StrToInt(Copy(TButton(Sender).Name, 4, Length(TButton(Sender).Name)));


  if (Button = mbLeft) then
  begin

    // Wenn eine nicht entschärfte Bombe angeklickt wird
    if (SpielStatus.Bomben[ButtonIndex]) and not(SpielStatus.EntschaerfteBomben[ButtonIndex]) then
    begin

      // alle Bomben zeigen
      ShowBombs;

      TButton(Sender).Images := FlagBombImageList;
      TButton(Sender).ImageIndex := 2;

      SpielBeenden(TSpielErgebnis.Verloren);
      Exit;
    end;

    // Wenn das geklickte Feld KEINE bereits Entschärfte Bombe enthält und keine Bombe hat
    if not(SpielStatus.EntschaerfteBomben[ButtonIndex]) then
    begin
      BombenUmrum := CountBombsAround(ButtonIndex, SpielStatus.Spalten); 
      if BombenUmrum > 0 then
      begin
        FeldAufdecken(ButtonIndex, BombenUmrum);
      end
      else
        NullfelderAufdecken(ButtonIndex, SpielStatus.Spalten);
    end;

  end
  else if (Button = mbRight) then
  begin

    // wenn eine Bombe wirklich gefunden wurde, wird sie entschärft
    if (SpielStatus.Bomben[ButtonIndex]) then
      SpielStatus.EntschaerfteBomben[ButtonIndex] := not(SpielStatus.EntschaerfteBomben[ButtonIndex]);

    TButton(Sender).Caption := '';
    TButton(Sender).Images := FlagBombImageList; // entweder FlagBombImageList oder BlackImageList
    if ((SpielStatus.Bomben[ButtonIndex]) and not(SpielStatus.EntschaerfteBomben[ButtonIndex])) then
      TButton(Sender).Images := BlackImageList;

    TButton(Sender).ImageIndex := 0; // index 0 - Flagge, index 1 - Bombe, index 2 - rote Bombe
    if ((SpielStatus.Bomben[ButtonIndex]) and not(SpielStatus.EntschaerfteBomben[ButtonIndex])) then
      TButton(Sender).ImageIndex := 1;
      
    TButton(Sender).ImageAlignment := iaCenter;
  end;
end;

function TForm1.InputValidationOnlyNums(Text: String; MaxAmount: Integer = -1; MaxAmountFehlerBeschreibung: String = ''): Boolean;
var
  placeholder: Integer;
begin
      if not TryStrToInt(BombenEingabeFeld.Text, placeholder) then
      begin
        FehlerLabel.Caption := 'Fehler - Nur Zahlen eingeben';
        FehlerLabel.Visible := true;
        SpielStartButton.Enabled := false;
        Result := false;
      end
      else
      begin

        if (MaxAmount <> -1) and (StrToInt(Text) > MaxAmount) then
        begin
          FehlerLabel.Caption := 'Fehler - Eingabe für ' + MaxAmountFehlerBeschreibung + ' ist >' + IntToStr(MaxAmount);
          FehlerLabel.Visible := true;
          SpielStartButton.Enabled := false;
          Result := false;
          Exit;
        end;



        FehlerLabel.Visible := false;
        SpielStartButton.Enabled := true;
        Result := true;
      end;
end;

procedure TForm1.FormClose(Sender: TObject; var Action: TCloseAction);
var
  I: Integer;
begin

  // Empty Array and Clear Memory
  for i := Length(GridButtonArray) - 1 downto 0 do
  begin
    GridButtonArray[i].Free;
  end;
  SetLength(GridButtonArray, 0);
  SetLength(AufgedeckteNullfelder, 0);

  // Bei Schließung, den Zustand in den definierten Dateitypen Speichern
  {$IFDEF JSON}
    SaveStateToJSON(SpielStatus);
  {$ELSEIF Defined(INI)}
    SaveStateToIni(SpielStatus);
  {$ELSEIF Defined(INI_REG)}
    SaveStateToIniReg(SpielStatus);
  {$ENDIF}

  SekundenVergangenTimer.Enabled := false;
  
end;

procedure TForm1.SpaltenEingabeFeldChange(Sender: TObject);
begin
  InputValidationOnlyNums(SpaltenEingabeFeld.Text);
end;

procedure TForm1.ZeilenEingabeFeldChange(Sender: TObject);
begin
  InputValidationOnlyNums(ZeilenEingabeFeld.Text);
end;

procedure TForm1.ShowBombs();
var
  I: Integer;
begin
  for I := 0 to Length(SpielStatus.Bomben) -1 do
    // nur NICHT ENTSCHÄRFTE Bomben aufdecken, sonst die Flagge da lassen
    if ((SpielStatus.Bomben[i]) and not(SpielStatus.EntschaerfteBomben[i])) then
    begin
      GridButtonArray[i].Caption := '';
      GridButtonArray[i].Images := FlagBombImageList;
      GridButtonArray[i].ImageIndex := 1;
      GridButtonArray[i].ImageAlignment := iaCenter;
    end;

end;

procedure TForm1.SekundenVergangenTimerTimer(Sender: TObject);
var
  Sekunden: Integer;
  SekundenStringFormatiert: String;
begin

  Inc(SpielStatus.SekundenVergangen);

  Sekunden := SpielStatus.SekundenVergangen;
  if ((Sekunden / 60) > 1) then
    SekundenStringFormatiert := IntToStr(Floor(Sekunden / 60)) + 'min'
  else
    SekundenStringFormatiert := IntToStr(Sekunden) + 'sek';

  SekundenVergangenLabel.Caption := SekundenStringFormatiert;
end;

procedure TForm1.SpielStartButtonClick(Sender: TObject);
var
  i, BombenEingabe, Zellen: Integer;
begin

  //
  MinesweeperPanel.Caption := 'Minesweeper';
  MinesweeperPanel.Font.Color := clWindowText;


  // Empty Array and Clear Memory
  for i := Length(GridButtonArray) - 1 downto 0 do
  begin
    GridButtonArray[i].Free;
  end;
  SetLength(GridButtonArray, 0);
  SetLength(AufgedeckteNullfelder, 0);

  SpielStatus.SekundenVergangen := 0;
  SekundenVergangenLabel.Caption := '0sek';

  if (not(InputValidationOnlyNums(BombenEingabeFeld.Text)) or not(InputValidationOnlyNums(ZeilenEingabeFeld.Text, 10, 'Zeilen')) or not(InputValidationOnlyNums(SpaltenEingabeFeld.Text, 17, 'Spalten'))) then
  begin
    ShowMessage('Fehler bei der Eingabe');
    Exit;
  end;

  BombenEingabe := StrToInt(BombenEingabeFeld.Text);
  SpielStatus.Zeilen := StrToInt(ZeilenEingabeFeld.Text);
  SpielStatus.Spalten := StrToInt(SpaltenEingabeFeld.Text);


  if (BombenEingabe >= (SpielStatus.Zeilen * SpielStatus.Spalten)) then
  begin
    FehlerLabel.Caption := 'Fehler - SpielStatus.Bomben müssen KLEINER als das Produkt von Spalten und Zeilen sein.';
    FehlerLabel.Visible := true;
    SpielStartButton.Enabled := false;
    Exit;
  end
  else
  begin
    FehlerLabel.Visible := false;
    SpielStartButton.Enabled := true;
  end;

  // EndGameLabel.Visible := false;
  BombenEingabeLabel.Enabled := false;
  BombenEingabeFeld.Enabled := false;
  ZeilenEingabeLabel.Enabled := false;
  ZeilenEingabeFeld.Enabled := false;
  SpaltenEingabeLabel.Enabled := false;
  SpaltenEingabeFeld.Enabled := false;

  Zellen := SpielStatus.Zeilen * SpielStatus.Spalten;
  SetLength(SpielStatus.Bomben, Zellen);
  SetLength(SpielStatus.EntschaerfteBomben, Zellen);
  SetLength(AufgedeckteNullfelder, Zellen);
  for i := 0 to Zellen - 1 do
  begin

    SpielStatus.EntschaerfteBomben[i] := false;

    if (i <= BombenEingabe -1) then
      SpielStatus.Bomben[i] := true
    else
      SpielStatus.Bomben[i] := false;
  end;

  BombenArrayMixen;


  CreateGrid(SpielStatus.Zeilen, SpielStatus.Spalten);

  FelderÜbrig := 0;
  FelderÜbrig := Zellen - BombenEingabe;

  BombsAmountLabel.Caption := IntToStr(FelderÜbrig);

  SetLength(SpielStatus.AngeklickteFelder, 0);

  // ShowMessage(IntToStr(Length(GridButtonArray)));

  // Bomben nur mit Debugger anzeigen
  {$IFDEF DEBUG}
    // ShowBombs;
  {$ENDIF}

  AbbrechenButton.Enabled := true;
  SekundenVergangenTimer.Enabled := true;


end;

procedure TForm1.StatistikenClick(Sender: TObject);
begin
  try
    // Statistik zeigen
    Form2 := TForm2.Create(nil);

    Form2.Show;

  finally
    Form2.Free;
  end;
end;

end.