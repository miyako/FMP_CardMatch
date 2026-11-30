// Shot_FlipPair — runs in the Game form process (via CALL FORM): flips the
// first matching pair so the capture shows face-up cards.
// %attributes = {"invisible": true, "lang": "ja"}
var $i; $j : Integer

For ($i; 0; Form.cards-1)
	For ($j; $i+1; Form.cards-1)
		If (Form.slotMaster[$i]=Form.slotMaster[$j])
			Game_Flip($i+1)
			Game_Flip($j+1)
			return
		End if
	End for
End for
