// Game_Finish — the board is cleared: stop the clock, update the best time and
// the log, show the Clear dialog, then close the Game screen (the Start screen
// resumes behind it).
// %attributes = {"invisible": true, "lang": "ja"}
#DECLARE

var $memory : 4D.Entity
var $params : Object
var $isBest : Boolean
var $window : Integer
var $logLine : Text

SET TIMER(0)

$memory:=ds.Memory.query("difficultyNo = :1"; Form.difficultyNo).first()
$isBest:=False
If ($memory#Null)
	$isBest:=($memory.bestSec=0) | (Form.elapsedSec<$memory.bestSec)
	If ($isBest)
		$memory.bestSec:=Form.elapsedSec
	End if
	$memory.elapsedText:=FormatSeconds(Form.elapsedSec)
	$logLine:=String(Current date)+" "+$memory.nameText+" "+FormatSeconds(Form.elapsedSec)
	If ($isBest)
		$logLine:=$logLine+" ベスト更新"
	End if
	$memory.gameLog:=Choose($memory.gameLog=""; $logLine; $memory.gameLog+Char(Carriage return)+$logLine)
	$memory.save()
End if

$params:=New object("clearTime"; FormatSeconds(Form.elapsedSec); \
	"bestMessage"; Choose($isBest; "ベストタイム更新！ "+FormatSeconds(Form.elapsedSec); \
	"ベストタイム "+FormatSeconds($memory.bestSec)))

$window:=Open form window("Clear"; Movable form dialog box; Horizontally centered; Vertically centered)
DIALOG("Clear"; $params)
CLOSE WINDOW

// leave the Game screen; the Start screen dialog resumes
CANCEL
