program Minesweeper;

uses
  Vcl.Forms,
  MinesweeperUnit in 'MinesweeperUnit.pas' {Form1},
  Speicher in 'Speicher.pas',
  Utils in 'Utils.pas',
  Statistik in 'Statistik.pas' {Form2},
  types in 'types.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.CreateForm(TForm2, Form2);
  Application.Run;
end.
