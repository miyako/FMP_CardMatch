// Register_ShowCard — displays the picture of the card selected in the
// drop-down (0-based index → masterNo).
// %attributes = {"invisible": true, "lang": "ja"}
#DECLARE

var $index : Integer
var $master : 4D.Entity

$index:=0
If (Value type(Form.cardDrop)=Is object)
	$index:=Form.cardDrop.index
End if
If ($index<0)
	$index:=0
End if

$master:=ds.CardMaster.query("masterNo = :1"; $index+1).first()
If ($master#Null)
	Form.regPicture:=$master.cardPicture
End if
