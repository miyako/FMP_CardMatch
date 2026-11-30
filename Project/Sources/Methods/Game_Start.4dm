// Game_Start — builds the Choice board for a difficulty and opens the Game
// screen as a nested dialog (4dstartup hub pattern: the Start screen stays
// open behind the Game window).
// %attributes = {"invisible": true, "lang": "ja"}
#DECLARE($difficultyNo : Integer)

var $status : Object
var $window : Integer

$status:=Game_Build($difficultyNo)
If (Not($status.success))
	return
End if

$window:=Open form window("Game"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE("絵あわせ"; $window)
DIALOG("Game"; New object("difficultyNo"; $difficultyNo); *)
