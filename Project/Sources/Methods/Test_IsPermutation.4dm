// Test_IsPermutation — checks that Choice.sortNo covers 1..$n exactly once.
// %attributes = {"invisible": true, "lang": "ja"}
#DECLARE($n : Integer) -> $result : Boolean

var $choices : 4D.EntitySelection
var $choice : 4D.Entity
var $seen : Collection
var $i : Integer

$seen:=New collection
$result:=True
$choices:=ds.Choice.all()
For each ($choice; $choices)
	If ($seen.indexOf($choice.sortNo)>=0)
		$result:=False
	End if
	$seen.push($choice.sortNo)
End for each
If ($seen.length#$n)
	$result:=False
End if
For ($i; 1; $n)
	If ($seen.indexOf($i)<0)
		$result:=False
	End if
End for
