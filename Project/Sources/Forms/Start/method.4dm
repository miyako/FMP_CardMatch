// Form method of the Start screen.
// On Load: build the best-time caption from Memory.
var $event : Object
var $memories : 4D.EntitySelection
var $memory : 4D.Entity
var $parts : Collection

$event:=FORM Event

Case of
	: ($event.code=On Load)
		$parts:=New collection
		$memories:=ds.Memory.all().orderBy("difficultyNo asc")
		For each ($memory; $memories)
			If ($memory.bestSec>0)
				$parts.push($memory.nameText+" "+FormatSeconds($memory.bestSec))
			Else
				$parts.push($memory.nameText+" --")
			End if
		End for each
		Form.bestText:="ベストタイム　"+$parts.join("　")
End case
