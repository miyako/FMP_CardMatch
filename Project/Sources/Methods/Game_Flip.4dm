// Game_Flip — turns a card face up and resolves the pair.
// $cell is the 1-based buttonGrid cell number, which equals the board slot
// (both are numbered row-major from the top left).
// %attributes = {"invisible": true, "lang": "ja"}
#DECLARE($cell : Integer)

var $slot; $a; $b; $i : Integer
var $done : Boolean
var $choice : 4D.Entity

If ($cell<1) | ($cell>Form.cards)
	return
End if
$slot:=$cell-1

If (Form.slotMatched[$slot]) | (Form.slotPushed[$slot])
	return
End if
If (Form.pushed.length>=2)
	return
End if

// flip face up
Form.slotPushed[$slot]:=True
Form["card"+String($slot+1)]:=Form.facePics[Form.slotMaster[$slot]-1]
Form.pushed.push($slot)

If (Form.pushed.length=2)
	$a:=Form.pushed[0]
	$b:=Form.pushed[1]
	If (Form.slotMaster[$a]=Form.slotMaster[$b])
		// match: both stay revealed (the original flg_済 flag)
		Form.slotMatched[$a]:=True
		Form.slotMatched[$b]:=True
		$choice:=ds.Choice.query("ID = :1"; Form.slotIDs[$a]).first()
		If ($choice#Null)
			$choice.isMatched:=True
			$choice.save()
		End if
		$choice:=ds.Choice.query("ID = :1"; Form.slotIDs[$b]).first()
		If ($choice#Null)
			$choice.isMatched:=True
			$choice.save()
		End if
		Form.pushed:=New collection
		// cleared?
		$done:=True
		For ($i; 0; Form.cards-1)
			If (Not(Form.slotMatched[$i]))
				$done:=False
			End if
		End for
		If ($done)
			Game_Finish()
		End if
	Else
		// mismatch: show the original message, flip back on the next tick
		Form.messageText:="Sorry...Not correct"
		Form.waitingFlip:=True
		Form.waitedSec:=0
	End if
End if
