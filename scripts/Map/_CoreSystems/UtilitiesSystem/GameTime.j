function GetGameTime takes nothing returns real
	return TimerGetElapsed(GameTimer)
endfunction

function O6X takes nothing returns boolean
	return GetTimeOfDay()> 6. and GetTimeOfDay()< 18.
endfunction
