// btnSave — write the edited picture back into CardMaster.
If (FORM Event.code=On Clicked)
	var $master : 4D.Entity
	var $status : Object

	If (Value type(Form.cardDrop)=Is object) && (Form.cardDrop.index>=0)
		$master:=ds.CardMaster.query("masterNo = :1"; Form.cardDrop.index+1).first()
		If ($master#Null)
			$master.cardPicture:=Form.regPicture
			$status:=$master.save()
			If (Not($status.success))
				ALERT("ほぞんできませんでした: "+$status.statusText)
			End if
		End if
	End if
End if
