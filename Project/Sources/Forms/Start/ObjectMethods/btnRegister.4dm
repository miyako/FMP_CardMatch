// btnRegister — open the カードの絵柄登録 screen as a modal dialog.
If (FORM Event.code=On Clicked)
	var $window : Integer
	$window:=Open form window("Register"; Movable form dialog box; Horizontally centered; Vertically centered)
	DIALOG("Register")
	CLOSE WINDOW
End if
