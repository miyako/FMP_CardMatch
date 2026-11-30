// Shot_Game — UI capture runner: opens the Game screen (HARD) and flips one
// matching pair so the capture shows face-up cards and the running clock.
var $param : Text
var $window : Integer

SeedIfNeeded()
Game_Build(3)

SET MENU BAR(1)
$window:=Open form window("Game"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("Game"; New object("difficultyNo"; 3); *)

CALL FORM($window; Formula(Shot_FlipPair))
CALL WORKER("shotQuit"; Formula(DELAY PROCESS(Current process; 600)))
CALL WORKER("shotQuit"; Formula(QUIT 4D))
