// Form method of the Game screen: layout on load, clock on timer.
var $event : Object

$event:=FORM Event

Case of
	: ($event.code=On Load)
		Game_Layout()
	: ($event.code=On Timer)
		Game_Tick()
End case
