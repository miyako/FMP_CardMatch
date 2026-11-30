// Shot_GameFactory — form-data factory for dialog_screenshot_with_data on the
// Game screen: seeds, builds the HARD board, passes the difficulty.
// %attributes = {"invisible": true, "lang": "ja"}
#DECLARE($formName : Text) -> $result : Object

SeedIfNeeded()
Game_Build(3)
$result:=New object("difficultyNo"; 3)
