// Shot_ClearAll — runs in the Game form process (via CALL FORM): flips every
// matching pair in sequence; the last match opens the Clear dialog, which
// blocks this loop until the instance quits.
// %attributes = {"invisible": true, "lang": "ja"}
var $i; $j : Integer

For ($i; 0; Form.cards-1)
	If (Not(Form.slotMatched[$i]))
		For ($j; $i+1; Form.cards-1)
			If (Form.slotMaster[$j]=Form.slotMaster[$i])
				Game_Flip($i+1)
				Game_Flip($j+1)
			End if
		End for
	End if
End for
