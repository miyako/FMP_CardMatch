// grid — shared On Clicked handler of the three buttonGrid overlays.
// The visible grid matches the difficulty; its cell number equals the board
// slot (both are numbered row-major from the top left).
If (FORM Event.code=On Clicked)
	Game_Flip(Form.gridCell)
End if
