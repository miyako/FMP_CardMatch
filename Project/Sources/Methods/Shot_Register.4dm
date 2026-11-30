// Shot_Register — UI capture runner: opens the カードの絵柄登録 screen.
var $param : Text
var $window : Integer

SeedIfNeeded()

SET MENU BAR(1)
$window:=Open form window("Register"; Movable form dialog box; Horizontally centered; Vertically centered)
DIALOG("Register"; {}; *)

CALL WORKER("shotQuit"; Formula(DELAY PROCESS(Current process; 600)))
CALL WORKER("shotQuit"; Formula(QUIT 4D))
