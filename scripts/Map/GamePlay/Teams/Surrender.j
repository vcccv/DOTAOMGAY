// 投降
function TSO takes nothing returns nothing
	local integer i = 1
	local integer k = 5
	local integer TTO = 0
	local integer pid = GetPlayerId(GetTriggerPlayer())
	if FA[pid]== false then
		if pid > 6 then
			set k = 11
			set i = 7
		endif
		loop
			if FA[i] then
				set TTO = TTO + 1
			endif
			set i = i + 1
		exitwhen i > k
		endloop
		if TTO == 4 then
			call GameEndStoreChacheData()
			if pid < 7 then
				call KillUnit(WorldTree)
			else
				call KillUnit(FrozenThrone)
			endif
		endif
		set FA[pid] = true
	endif
endfunction

function T9O takes nothing returns nothing
	if Mode__FastFinish then
		call YYE(GetPlayerId(GetTriggerPlayer()), false)
	endif
endfunction
function UVO takes nothing returns nothing
	if Mode__FastFinish then
		call Y0E(GetTriggerPlayer())
	endif
endfunction

function UCO takes nothing returns nothing
	if B3 and CV then
		call ExecuteFunc("TSO")
	endif
endfunction
