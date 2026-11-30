// Shot_Clear — UI capture runner: plays a full HARD board programmatically so
// the capture shows the Clear dialog with the final time.
var $param : Text
var $window : Integer

SeedIfNeeded()
Game_Build(3)

SET MENU BAR(1)
$window:=Open form window("Game"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("Game"; New object("difficultyNo"; 3); *)

CALL FORM($window; Formula(Shot_ClearAll))
CALL WORKER("shotQuit"; Formula(DELAY PROCESS(Current process; 600)))
CALL WORKER("shotQuit"; Formula(QUIT 4D))
