// Game_Tick — form timer: advances the count-up clock and resolves the
// mismatch flip-back one second after the second card is revealed.
// %attributes = {"invisible": true, "lang": "ja"}
#DECLARE

var $i; $slot : Integer

Form.elapsedSec:=Form.elapsedSec+1
Form.timerText:=FormatSeconds(Form.elapsedSec)

If (Form.waitingFlip)
	Form.waitedSec:=Form.waitedSec+1
	If (Form.waitedSec>=1)
		Form.waitingFlip:=False
		Form.messageText:=""
		For ($i; 0; Form.pushed.length-1)
			$slot:=Form.pushed[$i]
			Form.slotPushed[$slot]:=False
			Form["card"+String($slot+1)]:=Form.backPic
		End for
		Form.pushed:=New collection
	End if
End if
