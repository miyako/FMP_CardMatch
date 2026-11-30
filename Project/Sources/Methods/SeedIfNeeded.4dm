// SeedIfNeeded — seeds the sample data when the data file is empty.
// Idempotent: does nothing when Memory already holds a row.
// Source of truth: fm/絵合わせ.fmp12 dumped with tools/4dfmp12/fmp2json.
// Difficulty → card set mapping comes from the CardMaster flg_easy/flg_normal/
// flg_hard check boxes dumped from the original file:
//   EASY   {1, 2, 4}      NORMAL {1, 2, 5, 6, 7}      HARD {1..9}
#DECLARE($params : Object)

var $memory : 4D.Entity

$memory:=ds.Memory.all().first()
If ($memory#Null)
	return
End if

SeedSampleData()
