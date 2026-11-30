// Form method of the カードの絵柄登録 screen.
// On Load: build the card drop-down and show the selected card picture.
var $event : Object
var $values : Collection
var $i : Integer

$event:=FORM Event

Case of
	: ($event.code=On Load)
		$values:=New collection
		For ($i; 1; 9)
			$values.push("カード "+String($i))
		End for
		Form.cardDrop:=New object("values"; $values; "index"; 0; "currentValue"; "")
		Register_ShowCard()
End case
