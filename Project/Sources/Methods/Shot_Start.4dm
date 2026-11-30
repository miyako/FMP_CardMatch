// Shot_Start — UI capture runner: opens the Start screen and quits the
// instance after a delay so the shell can screenshot the window by PID.
var $param : Text
var $window : Integer

SET MENU BAR(1)
$window:=Open form window("Start"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("Start"; {}; *)

CALL WORKER("shotQuit"; Formula(DELAY PROCESS(Current process; 600)))
CALL WORKER("shotQuit"; Formula(QUIT 4D))
