// Test_CountPairs — counts masterNo values that appear exactly twice on the
// current Choice board.
// %attributes = {"invisible": true, "lang": "ja"}
#DECLARE -> $result : Integer

var $choices : 4D.EntitySelection
var $choice : 4D.Entity
var $counts : Collection  // slot masterNo-1
var $i : Integer

$counts:=New collection
For ($i; 1; 9)
	$counts.push(0)
End for
$choices:=ds.Choice.all()
For each ($choice; $choices)
	$counts[$choice.masterNo-1]:=$counts[$choice.masterNo-1]+1
End for each
$result:=0
For ($i; 0; 8)
	If ($counts[$i]=2)
		$result+=1
	End if
End for
