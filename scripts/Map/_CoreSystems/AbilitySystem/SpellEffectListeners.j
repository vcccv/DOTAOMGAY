function UJA takes nothing returns nothing
	local integer k = 0
	loop
	exitwhen HaveSavedString(AbilityDataHashTable,'SPLL', k) == false
		call ExecuteFunc(LoadStr(AbilityDataHashTable,'SPLL', k))
		set k = k + 1
	endloop
endfunction
function RegisterSpellEffectFunc takes string s returns nothing
	local integer i = 0
	loop
	exitwhen HaveSavedString(AbilityDataHashTable,'SPLL', i) == false
		if LoadStr(AbilityDataHashTable,'SPLL', i) == s then
			return
		endif
		set i = i + 1
	endloop
	call SaveStr(AbilityDataHashTable,'SPLL', i, s)
endfunction
